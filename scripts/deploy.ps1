# One-command update: test -> build -> deploy (STEP 11).
# Run from the project root:   .\scripts\deploy.ps1
# Add -Rules to also test + deploy firestore.rules.
param([switch]$Rules)

$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')

function Invoke-Step($name, [scriptblock]$cmd) {
  Write-Host "`n==> $name" -ForegroundColor Cyan
  & $cmd
  if ($LASTEXITCODE -ne 0) { Write-Host "FAILED: $name" -ForegroundColor Red; exit $LASTEXITCODE }
}

Invoke-Step 'Analyze'   { flutter analyze }
Invoke-Step 'Tests'     { flutter test }

if ($Rules) {
  Invoke-Step 'Rules tests' {
    firebase emulators:exec --only firestore --project demo-portfolio-rules "npm --prefix rules-test test"
  }
  Invoke-Step 'Deploy rules' { firebase deploy --only firestore:rules }
}

Invoke-Step 'Build web' { flutter build web --release }
Invoke-Step 'Deploy hosting' { firebase deploy --only hosting }

Write-Host "`nLive: https://ratha-portfolio.web.app" -ForegroundColor Green
