# Run once after cloning — generates platform folders and fetches packages.
param(
    [string]$FlutterPath = "flutter"
)

Write-Host "Product Catalog — setup" -ForegroundColor Cyan

& $FlutterPath --version
if ($LASTEXITCODE -ne 0) {
    Write-Error "Flutter not found. Install from https://docs.flutter.dev/get-started/install"
    exit 1
}

Set-Location $PSScriptRoot

Write-Host "Creating platform projects (if missing)..." -ForegroundColor Yellow
& $FlutterPath create . --project-name product_catalog

Write-Host "Fetching dependencies..." -ForegroundColor Yellow
& $FlutterPath pub get

Write-Host "Analyzing..." -ForegroundColor Yellow
& $FlutterPath analyze

Write-Host "Running tests..." -ForegroundColor Yellow
& $FlutterPath test

Write-Host "Done. Run: flutter run" -ForegroundColor Green
