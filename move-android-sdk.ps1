# Move Android SDK to a path without spaces
$oldPath = "C:\Users\Qudus Giwa\AppData\Local\Android\Sdk"
$newPath = "C:\AndroidSDK"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Android SDK Relocation Script" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $oldPath)) {
    Write-Host "ERROR: Android SDK not found at $oldPath" -ForegroundColor Red
    exit 1
}

if (Test-Path $newPath) {
    Write-Host "WARNING: $newPath already exists!" -ForegroundColor Yellow
    $continue = Read-Host "Delete it and continue? (yes/no)"
    if ($continue -ne "yes") {
        Write-Host "Operation cancelled." -ForegroundColor Yellow
        exit 0
    }
    Remove-Item -Path $newPath -Recurse -Force
}

Write-Host "Calculating SDK size..." -ForegroundColor Yellow
$size = (Get-ChildItem -Path $oldPath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1GB
Write-Host ("SDK size: {0:N2} GB" -f $size) -ForegroundColor Cyan
Write-Host ""
Write-Host "Moving from: $oldPath" -ForegroundColor White
Write-Host "Moving to:   $newPath" -ForegroundColor Green
Write-Host ""
$confirm = Read-Host "Continue? (yes/no)"
if ($confirm -ne "yes") {
    Write-Host "Cancelled." -ForegroundColor Yellow
    exit 0
}

Write-Host ""
Write-Host "Moving Android SDK..." -ForegroundColor Cyan
$result = robocopy $oldPath $newPath /E /MOVE /R:3 /W:5 /MT:8 /NP /NDL /NFL

if ($LASTEXITCODE -le 7) {
    Write-Host ""
    Write-Host "SUCCESS!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "1. flutter config --android-sdk $newPath" -ForegroundColor White
    Write-Host "2. Edit android/local.properties: sdk.dir=C:\\AndroidSDK" -ForegroundColor White
    Write-Host "3. Set ANDROID_HOME=$newPath" -ForegroundColor White
    Write-Host "4. Restart your terminal" -ForegroundColor White
} else {
    Write-Host "ERROR: Move failed" -ForegroundColor Red
    exit 1
}
