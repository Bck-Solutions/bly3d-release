# Bootstrap Bly3D per Windows — un solo comando, il cliente non deve avere
# nulla di preinstallato (il runtime Node lo porta bly3dctl nella cartella):
#   powershell -ExecutionPolicy Bypass -Command "iwr https://raw.githubusercontent.com/Bck-Solutions/bly3d-release/main/install.ps1 -useb | iex"
# Scarica bly3dctl dall'ultima release e avvia l'installazione guidata.
$ErrorActionPreference = 'Stop'
try {
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  $rel = Invoke-RestMethod -Uri 'https://api.github.com/repos/Bck-Solutions/bly3d-release/releases/latest' -Headers @{ 'User-Agent' = 'bly3d-bootstrap' }
  Write-Host "[bly3d] bootstrap: release $($rel.tag_name)"
  $asset = $rel.assets | Where-Object { $_.name -eq 'bly3dctl-windows-x64.exe' } | Select-Object -First 1
  if (-not $asset) { throw 'bly3dctl-windows-x64.exe non trovato nella release' }
  $dst = Join-Path $env:TEMP 'bly3dctl.exe'
  Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $dst -UseBasicParsing
  & $dst install
  exit $LASTEXITCODE
} catch {
  Write-Host "[bly3d] ERRORE: $($_.Exception.Message)"
  exit 1
}
