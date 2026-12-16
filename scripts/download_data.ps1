# Download Ember's yearly and monthly electricity data into data/raw (Windows PowerShell).
# Run from the repository root:  .\scripts\download_data.ps1

$base = "https://files.ember-energy.org/public-downloads/generation/outputs"
New-Item -ItemType Directory -Force -Path "data/raw" | Out-Null
foreach ($f in @("release_generation_yearly_global.csv", "release_generation_monthly_global.csv")) {
    Write-Host "Downloading $f ..."
    Invoke-WebRequest -Uri "$base/$f" -OutFile "data/raw/$f"
}
Write-Host "Done. Files are in data/raw/"
