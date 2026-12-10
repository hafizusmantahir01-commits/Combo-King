# Combo King one-time setup (Windows PowerShell).
# Run from the combo_king folder:   powershell -ExecutionPolicy Bypass -File .\setup.ps1
$ErrorActionPreference = 'Stop'

# AdMob app ids. These are Google's TEST ids. Replace with your own from https://admob.google.com before publishing
# (and the ad unit ids in lib\config.dart).
$AdmobAndroidAppId = 'ca-app-pub-3940256099942544~3347511713'
$AdmobIosAppId = 'ca-app-pub-3940256099942544~1458002511'

function Write-NoBom($path, $text) { [IO.File]::WriteAllText((Resolve-Path $path), $text) }

# A half-deleted android folder (files locked during delete) breaks the build, so check the real file.
if (-not (Test-Path 'android\app\src\main\AndroidManifest.xml')) {
  if (Test-Path 'android') {
    Write-Host 'Android folder is incomplete. Removing it...'
    Get-Process java, gradle -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Seconds 2
    Remove-Item -Recurse -Force 'android'
  }
}
Write-Host 'Creating any missing Android, iOS and Web files...'
flutter create --platforms=android,ios,web --org com.comboking --project-name combo_king .

Write-Host 'Getting packages...'
flutter pub get

# Android: app name + internet permission (needed for the game fonts)
$m = 'android\app\src\main\AndroidManifest.xml'
if (Test-Path $m) {
  $x = Get-Content $m -Raw
  if ($x -notmatch 'android.permission.INTERNET') {
    $x = $x -replace '<application', ('<uses-permission android:name="android.permission.INTERNET"/>' + "`r`n    <application")
  }
  $x = $x -replace 'android:label="[^"]*"', 'android:label="Combo King"'
  # Let the app open the email app (Contact us) on Android 11+
  if ($x -notmatch 'android:scheme="mailto"') {
    $q = '<intent><action android:name="android.intent.action.SENDTO"/><data android:scheme="mailto"/></intent>'
    if ($x -match '</queries>') { $x = $x -replace '</queries>', ($q + "`r`n    </queries>") }
    else { $x = $x -replace '</manifest>', ("    <queries>`r`n        " + $q + "`r`n    </queries>`r`n</manifest>") }
  }
  # AdMob app id (the app crashes on start without it)
  if ($x -match 'com.google.android.gms.ads.APPLICATION_ID') {
    $x = $x -replace '(android:name="com.google.android.gms.ads.APPLICATION_ID"\s+android:value=")[^"]*"', ('${1}' + $AdmobAndroidAppId + '"')
  } else {
    $x = $x -replace '</application>', ('    <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="' + $AdmobAndroidAppId + '"/>' + "`r`n    </application>")
  }
  Write-NoBom $m $x
  Write-Host 'Android: name, internet, email access and AdMob id set.'
}

# iOS: app name under the icon
$plist = 'ios\Runner\Info.plist'
if (Test-Path $plist) {
  $x = Get-Content $plist -Raw
  $x = $x -replace '(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)', '${1}Combo King${2}'
  $x = $x -replace '(<key>CFBundleName</key>\s*<string>)[^<]*(</string>)', '${1}Combo King${2}'
  if ($x -notmatch 'GADApplicationIdentifier') {
    $rx = [regex]'<dict>'
    $x = $rx.Replace($x, ("<dict>`n`t<key>GADApplicationIdentifier</key>`n`t<string>" + $AdmobIosAppId + '</string>'), 1)
  }
  Write-NoBom $plist $x
  Write-Host 'iOS: name and AdMob id set.'
}

# Web: page title and install name
if (Test-Path 'web\index.html') {
  $x = Get-Content 'web\index.html' -Raw
  $x = $x -replace '<title>[^<]*</title>', '<title>Combo King</title>'
  $x = $x -replace '(name="apple-mobile-web-app-title" content=")[^"]*"', '${1}Combo King"'
  Write-NoBom 'web\index.html' $x
}
if (Test-Path 'web\manifest.json') {
  $x = Get-Content 'web\manifest.json' -Raw
  $x = $x -replace '"name":\s*"[^"]*"', '"name": "Combo King"'
  $x = $x -replace '"short_name":\s*"[^"]*"', '"short_name": "Combo King"'
  Write-NoBom 'web\manifest.json' $x
  Write-Host 'Web: name set.'
}

Write-Host 'Making app icons...'
dart run flutter_launcher_icons

Write-Host 'Making the launch screen...'
dart run flutter_native_splash:create

Write-Host ''
Write-Host 'Done! Now run:  flutter build apk --release'
