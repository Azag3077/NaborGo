param(
  [string]$KeystorePath = "C:\Users\<you>\Documents\naborgo-upload.jks",
  [string]$StorePass    = "YourStrongPass!",
  [string]$Alias        = "upload",
  [string]$KeyPass      = "YourStrongPass!"
)

$env:ANDROID_KEYSTORE_PATH     = $KeystorePath
$env:ANDROID_KEYSTORE_PASSWORD = $StorePass
$env:ANDROID_KEY_ALIAS         = $Alias
$env:ANDROID_KEY_PASSWORD      = $KeyPass
Write-Host "Android signing env vars set for this session."
