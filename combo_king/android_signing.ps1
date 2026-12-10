# Combo King: release signing for Google Play (Windows PowerShell).
# Run once from the combo_king folder:   powershell -ExecutionPolicy Bypass -File .\android_signing.ps1
#
# It will:
#   1. Create your upload key (combo-king-upload.jks) with keytool
#   2. Write android\key.properties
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

# --- 1. keystore ---
if (Test-Path $KeyFile) {
  Write-Host "Key already exists: $KeyFile (keeping it)"
} else {
  Write-Host 'Creating your upload key. Choose a strong password and WRITE IT DOWN.'
  & $keytool -genkey -v -keystore $KeyFile -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias $Alias
  if (-not (Test-Path $KeyFile)) { throw 'Key was not created.' }
}

# --- 2. key.properties ---
$sec = Read-Host -AsSecureString 'Enter the key password again (for key.properties)'
$pw = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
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
