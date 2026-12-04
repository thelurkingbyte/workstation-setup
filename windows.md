# Windows 11 Setup

Guide to preparing Windows 11 for drivers, everyday tools, gaming runtimes, Tailscale, SSH, RDP, SMB file sharing, Sunshine streaming, and one-time UEFI switching to Ubuntu.

## 1. Windows Update & Hibernation / Fast Startup

1. Run **Settings → Windows Update** until all updates and reboots complete.
2. Open **PowerShell (Administrator)** and disable hibernation/Fast Startup so the shared NTFS drive is not left in a hibernated state:

```powershell
powercfg /h off
```

3. Check your Windows edition (Pro or higher is required to host built-in RDP) and motherboard model:

```powershell
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsHardwareAbstractionLayer
Get-CimInstance Win32_BaseBoard | Select-Object Manufacturer, Product
```

## 2. Drivers (Chipset & NVIDIA GTX 1050 Ti)

- **AMD Chipset:** Download the chipset package matching your **motherboard model** from your motherboard vendor or [AMD Support](https://www.amd.com/en/support) (do not rely solely on a CPU page). Reboot after installing.
- **NVIDIA GTX 1050 Ti:** Install a supported driver for GeForce 10 Series (Pascal) from [NVIDIA Drivers](https://www.nvidia.com/en-us/drivers/results/) (and optionally [NVIDIA App](https://www.nvidia.com/en-us/software/nvidia-app/)). Verify:

```powershell
nvidia-smi
```

## 3. Applications & Editors

Install core tools via `winget`:

```powershell
winget install --id 7zip.7zip -e
winget install --id TheDocumentFoundation.LibreOffice -e
winget install --id qBittorrent.qBittorrent -e
winget install --id Microsoft.VisualStudioCode -e
winget install --id MiKTeX.MiKTeX -e
```

Additional tools:
- **Markdown:** [MarkText](https://github.com/marktext/marktext) (or your preferred Markdown editor).
- **LaTeX:** [TeX Live](https://www.tug.org/texlive/) or MiKTeX + VS Code `LaTeX Workshop` (`James-Yu.latex-workshop`).

## 4. Gaming Runtimes

Install only what your titles need from official sources:
- **Visual C++ Redistributables (x86 & x64):** [TechPowerUp VC++ All-in-One](https://www.techpowerup.com/download/visual-c-redistributable-runtime-package-all-in-one/) or Microsoft's official redistributable pages.
- **DirectX End-User Runtimes (June 2010):** [Microsoft Download 8109](https://www.microsoft.com/en-us/download/details.aspx?id=8109) — extract and run `DXSETUP.exe`.
- **.NET:** [Microsoft .NET Downloads](https://dotnet.microsoft.com/en-us/download/dotnet).
- **OpenAL:** [OpenAL Downloads](https://openal.org/downloads/).
- **NVIDIA PhysX:** Current PhysX package and, only if required by legacy titles, [NVIDIA PhysX Legacy](https://www.nvidia.com/en-us/drivers/physx/).
- **XNA Framework (if needed):** [Microsoft Download 27598](https://www.microsoft.com/en-in/download/details.aspx?id=27598).

## 5. Tailscale, SSH, RDP & SMB Sharing

### Tailscale
1. Install Tailscale (for example via the official installer from [Tailscale](https://tailscale.com/download/windows) or your pinned MSI) and join your tailnet.
2. Rename the node to `workstation-win` in the Tailscale admin console and enable **Run unattended** in Tailscale preferences.

### OpenSSH Server
```powershell
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
Start-Service sshd
Set-Service sshd -StartupType Automatic
Set-NetFirewallRule -Name "OpenSSH-Server-In-TCP" -RemoteAddress 100.64.0.0/10
```

### Remote Desktop (Windows Pro+)
1. Open **Settings → System → Remote Desktop** and toggle **Remote Desktop** on (keep **Network Level Authentication** enabled).
2. Restrict RDP firewall rules to `100.64.0.0/10` rather than exposing TCP `3389` broadly.

### SMB Shared Folder
1. Create or pick your shared folder on the 1 TB data drive (e.g., `D:\Shared`).
2. Right-click **Properties → Sharing → Advanced Sharing**, check **Share this folder**, name it `Shared`, and grant permissions only to your intended user account(s).
3. Allow TCP `445` only from Tailscale (`100.64.0.0/10`):

```powershell
New-NetFirewallRule -DisplayName "SMB over Tailscale" -Direction Inbound -Action Allow -Protocol TCP -LocalPort 445 -RemoteAddress 100.64.0.0/10
```

## 6. Sunshine Game Streaming

Install [Sunshine](https://github.com/SunshineStream/Sunshine/releases), set your initial admin credentials in the web UI, and pair Moonlight over your LAN or Tailscale connection.

## 7. Switch to Ubuntu via UEFI BootNext

Inspect firmware entries and set a one-time boot target to Ubuntu's GUID:

```powershell
bcdedit /enum firmware /v
bcdedit /set "{fwbootmgr}" bootsequence "{YOUR-UBUNTU-GUID}"
shutdown /r /t 1
```
