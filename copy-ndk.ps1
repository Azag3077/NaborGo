# Quick fix: Copy just the NDK to a path without spaces
$oldNdk = "C:\Users\Qudus Giwa\AppData\Local\Android\Sdk\ndk\27.0.12077973"
$newNdk = "C:\Android_NDK\27.0.12077973"

Write-Host "Copying NDK 27 to path without spaces..." -ForegroundColor Cyan

if (-not (Test-Path $oldNdk)) {
    Write-Host "ERROR: NDK not found at $oldNdk" -ForegroundColor Red
    exit 1
}

New-Item -ItemType Directory -Path "C:\Android_NDK" -Force | Out-Null
robocopy $oldNdk $newNdk /E /R:3 /W:5 /MT:8 /NP /NFL /NDL

if ($LASTEXITCODE -le 7) {
    Write-Host "SUCCESS! NDK copied to $newNdk" -ForegroundColor Green
    Write-Host ""
    Write-Host "Now add to android/app/build.gradle:" -ForegroundColor Yellow
    Write-Host "    ndk {" -ForegroundColor White
    Write-Host "        dir = file('C:/Android_NDK/27.0.12077973')" -ForegroundColor White
    Write-Host "        abiFilters 'armeabi-v7a', 'arm64-v8a', 'x86_64'" -ForegroundColor White
    Write-Host "    }" -ForegroundColor White
} else {
    Write-Host "ERROR: Copy failed" -ForegroundColor Red
}
