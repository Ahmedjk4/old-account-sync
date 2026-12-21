param(
  [string]$User = "Ahmedjk4",
  [string]$Csv = ".\repos.csv"
)

if (-not $env:GITHUB_TOKEN) {
  Write-Error "Set GITHUB_TOKEN first"
  exit 1
}

$headers = @{
  Authorization = "Bearer $($env:GITHUB_TOKEN)"
  Accept = "application/vnd.github+json"
  "X-GitHub-Api-Version" = "2022-11-28"
}

$rows = Import-Csv $Csv
$work = Join-Path $PWD ".mirror"
New-Item -ItemType Directory -Force -Path $work | Out-Null

foreach ($row in $rows) {
  if ($row.status -eq "already-on-ahmedjk4") {
    Write-Host "skip $($row.name)"
    continue
  }

  $repoName = $row.target_repo
  $body = @{ name = $repoName; private = $false } | ConvertTo-Json

  try {
    Invoke-RestMethod -Method Post -Uri "https://api.github.com/user/repos" -Headers $headers -Body $body -ContentType "application/json" | Out-Null
    Write-Host "created $repoName"
  } catch {
    Write-Host "repo exists or cannot create: $repoName"
  }

  $mirrorPath = Join-Path $work "$repoName.git"
  if (Test-Path $mirrorPath) { Remove-Item -Recurse -Force $mirrorPath }

  git clone --mirror $row.source_url $mirrorPath
  if ($LASTEXITCODE -ne 0) { continue }

  Set-Location $mirrorPath
  git remote set-url --push origin "https://$User:$($env:GITHUB_TOKEN)@github.com/$User/$repoName.git"
  git push --mirror
  Set-Location $PSScriptRoot\..
}
