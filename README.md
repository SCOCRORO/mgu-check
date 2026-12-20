# SCOC RO iDrive MGU Diagnostic — Simulation Demo

> **Not a real diagnostic tool.** `mgu.sh` and `mgu.ps1` are display-only simulations: they make no ENET/DoIP/SSH/network connection, read no BMW ECU or MGU data, run no filesystem/memory/security tests, verify no app signatures and save no actual report. VIN, IP, session IDs, versions, service states and hash-like strings are randomly generated demo values. The final “all OK” screen is not a vehicle-health result. Do not use or present this output as an actual BMW diagnostic report.

This repository is a terminal animation/demo for showcasing a possible SCOC diagnostic UI. It is not a product with implemented diagnostic protocols.

## Run the demo

macOS / Linux:
```bash
curl -fsSLo mgu.sh https://raw.githubusercontent.com/SCOCRORO/mgu-check/main/mgu.sh
# Inspect the downloaded script first, then run the harmless local demo:
bash mgu.sh
```

Windows (PowerShell):
```powershell
Invoke-WebRequest https://raw.githubusercontent.com/SCOCRORO/mgu-check/main/mgu.ps1 -OutFile mgu.ps1
# Inspect the downloaded script first, then run the harmless local demo:
Get-Content .\mgu.ps1
.\mgu.ps1
```

No administrator/root privileges, BMW, ENET cable, internet after download or diagnostic access are required. The demo only prints generated sample text and progress animation.
