# Security Policy

## Driver Integrity & Digital Signatures
All Windows driver binaries in `windows/driver/` are unmodified files extracted from HP's official package and are covered by `windows/driver/HP203064.CAT`, signed by **Microsoft Windows Hardware Compatibility Publisher (WHQL)**.

### Verify WHQL Signature (Windows PowerShell)
```powershell
Get-AuthenticodeSignature .\windows\driver\HP203064.CAT
```
Expected status: `Valid`.

### Verify File Checksums (SHA-256)
On Linux / macOS:
```bash
sha256sum -c SHA256SUMS.txt
```
On Windows PowerShell:
```powershell
Get-Content .\SHA256SUMS.txt | ForEach-Object {
    $parts = $_ -split '\s+', 2
    $actual = (Get-FileHash $parts[1] -Algorithm SHA256).Hash.ToLower()
    if ($actual -ne $parts[0]) { Write-Error "Mismatch: $($parts[1])" }
}
```

## Reporting a Vulnerability
If you discover a security issue in any installation script or workflow, please open a private report or a GitHub Issue without posting sensitive system details.
