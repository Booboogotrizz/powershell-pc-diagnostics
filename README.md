# PowerShell PC Diagnostics

A small collection of PowerShell scripts I reach for when something's wrong with a Windows machine — hardware, BSODs, sketchy drives, flaky network adapters, or someone else's PC with vendor crapware on it.

Most of these are 20–60 lines, no dependencies, and meant to be **read** before running. They wrap `Get-CimInstance`, `Get-WinEvent`, `Get-PnpDevice`, and similar — nothing exotic, just the patterns that took me a few painful debug sessions to assemble in one place.

## What's here

| Script | What it tells you |
|---|---|
| `diag_hardware.ps1` | CPU, GPU, RAM, motherboard, BIOS, OS version — the "what is this machine" report |
| `diag_board.ps1` | Detailed motherboard + BIOS info (rev, SMBIOS, system SKU). Use before posting hardware questions online. |
| `diag_crash.ps1` | Recent unexpected-shutdown / Kernel-Power 41 / BugCheck events from the System log. The first script I run when someone reports a BSOD. |
| `diag_dump.ps1` | Reads the latest minidump in `C:\Windows\Minidump\` with WinDbg's `!analyze -v` (requires Debugging Tools for Windows installed) |
| `diag_deep.ps1` | Broader sweep: critical errors in last 72h across System + Application logs, WHEA events, disk SMART, USB device tree |
| `diag_driveH.ps1` | Single-drive deep inspection — file system, label, sizes, SMART status. Edit the drive letter at the top before use. |
| `check_asus_tools.ps1` | Detects every ASUS-branded service, driver, and scheduled task on the box. Useful when ROG Armoury Crate, AI Suite, etc. are misbehaving or you want to remove them surgically. |
| `check_driverhub.ps1` | Same idea for ASUS DriverHub specifically (which has its own enumeration quirks). |
| `restart-10gbe-nic.ps1` | One-shot: restart a NIC by name, wait for link, renew DHCP, ping the gateway. Edit the adapter name on line 3. |

## Usage

All scripts are read-only diagnostics — none of them change configuration. Run from an elevated PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\diag_hardware.ps1
```

For longer outputs, pipe to a file:

```powershell
.\diag_crash.ps1 | Tee-Object crash-report.txt
```

## What's NOT here

- **Driver installation** — use the OEM's own tool
- **Memory testing** — use Memtest86+ from a USB
- **CPU/GPU stress testing** — use Prime95, OCCT, Furmark
- **Performance benchmarking** — Cinebench, Heaven, Valley
- **Anything destructive** — if a script could change config, it would say so on line 1

## Conventions

- Every script prints a section header before each chunk: `=== SECTION NAME ===`
- Long messages are truncated to 400 chars in the output (so logs are scrollable)
- Scripts with hardcoded inputs (drive letter, adapter name) state that in the top comment block

## License

MIT
