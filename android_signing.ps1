# Combo King: release signing for Google Play (Windows PowerShell).
# Run once from the combo_king folder:   powershell -ExecutionPolicy Bypass -File .\android_signing.ps1
#
# It will:
#   1. Ask you for a key password (twice)
#   2. Create your upload key (combo-king-upload.jks) and write android\key.properties
#   3. Set the app id and connect the key to android\app\build.gradle.kts
#
# KEEP the .jks file and both passwords safe (Google Drive + a USB). If you lose them you cannot
# update the app on Play Store. Never commit them to git (they are in .gitignore).

$ErrorActionPreference = 'Stop'

# The Play Store package name. It can NEVER change after the first upload. Change it here first if needed.
$AppId = 'com.innovexa.comboking'
$Alias = 'upload'
$KeyFile = Join-Path $HOME 'combo-king-upload.jks'

$gradle = 'android\app\build.gradle.kts'
if (-not (Test-Path $gradle)) { throw "Missing $gradle. Run setup.ps1 first." }

# --- find keytool (comes with Android Studio's Java) ---
$keytool = (Get-Command keytool -ErrorAction SilentlyContinue).Source
if (-not $keytool) {
  $candidates = @(
    "$env:ProgramFiles\Android\Android Studio\jbr\bin\keytool.exe",
    "$env:ProgramFiles\Android\Android Studio\jre\bin\keytool.exe",
    "$env:JAVA_HOME\bin\keytool.exe"
  )
  $keytool = $candidates | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
}
if (-not $keytool) { throw 'keytool not found. Install Android Studio, or add its jbr\bin folder to PATH.' }

# --- 1. password (asked here, so it works even when the script is pasted with other commands) ---
function Read-Plain($prompt) {
  $sec = Read-Host -AsSecureString $prompt
  return [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
}

Write-Host ''
Write-Host 'Choose a password for your upload key (at least 6 characters).'
Write-Host 'Typing is invisible on purpose. Type it and press Enter. WRITE IT DOWN.'
while ($true) {
  $pw = Read-Plain 'Key password'
  if ($pw.Length -lt 6) { Write-Host 'Too short. Use at least 6 characters.'; continue }
  if ($pw -match '[\s"]') { Write-Host 'Please do not use spaces or quotes.'; continue }
  $pw2 = Read-Plain 'Type the same password again'
  if ($pw -ne $pw2) { Write-Host 'The two passwords are different. Try again.'; continue }
  break
}

# --- 2. keystore + key.properties ---
$ErrorActionPreference = 'Continue'   # keytool writes normal messages to stderr
if (Test-Path $KeyFile) {
  Write-Host "Key already exists: $KeyFile (keeping it)"
  $check = & $keytool -list -keystore $KeyFile -storepass $pw -alias $Alias 2>&1
  if ($LASTEXITCODE -ne 0) { Write-Host 'That password does not open the existing key. Run the script again with the correct password.'; exit 1 }
} else {
  $dname = 'CN=Innovexa Technologies, OU=Mobile, O=Innovexa Technologies, L=Lahore, ST=Punjab, C=PK'
  & $keytool -genkeypair -v -keystore $KeyFile -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 `
    -alias $Alias -storepass $pw -keypass $pw -dname $dname
  if (-not (Test-Path $KeyFile)) { Write-Host 'Key was not created. See the message above.'; exit 1 }
  Write-Host "Created your upload key: $KeyFile"
}
$ErrorActionPreference = 'Stop'

$storePath = $KeyFile -replace '\\', '/'
$props = "storePassword=$pw`r`nkeyPassword=$pw`r`nkeyAlias=$Alias`r`nstoreFile=$storePath`r`n"
[IO.File]::WriteAllText((Join-Path (Resolve-Path 'android') 'key.properties'), $props)
Write-Host 'Wrote android\key.properties'

# --- 3. build.gradle.kts ---
$g = Get-Content $gradle -Raw
if ($g -notmatch 'keystoreProperties') {
  $imports = "import java.util.Properties`r`nimport java.io.FileInputStream`r`n`r`n"
  $load = @'
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = (keystoreProperties["storeFile"] as String?)?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }
'@
  $g = $imports + $g
  $g = ([regex]'(?m)^android \{').Replace($g, $load.TrimEnd(), 1)
  $g = $g -replace 'signingConfig = signingConfigs.getByName\("debug"\)', 'signingConfig = signingConfigs.getByName("release")'
}
$g = $g -replace 'applicationId = "[^"]*"', ('applicationId = "' + $AppId + '"')
[IO.File]::WriteAllText((Resolve-Path $gradle), $g)
Write-Host "build.gradle.kts: release signing on, app id = $AppId"

Write-Host ''
Write-Host 'Done. Build the store files with:'
Write-Host '  flutter build appbundle --release   (upload this .aab to Play Store)'
Write-Host '  flutter build apk --release         (signed APK for testing on phones)'
