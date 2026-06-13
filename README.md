# PowerShell Profile

Personal PowerShell profile split into small scripts under `Profile/`.

## Setup

Link or copy `Microsoft.PowerShell_profile.ps1` to the PowerShell profile path:

```powershell
$PROFILE
```

Install pinned modules locally when needed:

```powershell
.\Scripts\install-modules.ps1
```

## Local Values

Machine-specific values should stay out of Git. Put them in `Profile/secrets.ps1` or another ignored local file.

See `Profile/secrets.example.ps1` for optional settings.
