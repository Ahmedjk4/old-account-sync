# old-account-sync

Move/sync old GitHub and GitLab repos into `Ahmedjk4`.

## Contents

- `repos.csv` - repo inventory found in local nostalgia workspace
- `scripts/sync.ps1` - clone mirror from old remote, create GitHub repo in this account, push mirror

## Usage

1. Set token
```powershell
$env:GITHUB_TOKEN="YOUR_TOKEN"
```

2. Run
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\sync.ps1
```

Notes:
- Skips repos already under `Ahmedjk4`.
- For private old repos, add credentials/access before running.
