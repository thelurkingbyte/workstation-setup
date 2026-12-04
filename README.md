# Workstation Setup

Setup guides for a dual-boot Windows 11 and Ubuntu workstation configured for Tailscale remote access, shared NTFS storage over SMB, local development, Android tooling, agentic-AI CLIs, and Sunshine/Moonlight streaming.

## Guides

- [Windows 11 Setup](windows.md)
- [Windows Emulation & DualSense Streaming](windows-emulation.md)
- [Ubuntu Setup](ubuntu.md)
- [Ubuntu Theme (SilentSDDM)](ubuntu-theme/README.md)

## Target Hardware

| Component | Role |
|---|---|
| CPU | AMD Ryzen 7 2700 |
| GPU | NVIDIA GeForce GTX 1050 Ti (4 GB) |
| Memory | 24 GB DDR4 |
| OS Drives | Two 120 GB SSDs (Windows 11 on one, Ubuntu on the other) |
| Shared Storage | 1 TB HDD (NTFS) |

> **Warning:** Back up critical data before modifying boot entries, mounts, or firewall rules. Never format the 1 TB shared data drive during setup.

## Core Principles

1. **Private Tailnet Only:** Bind SSH, SMB, and RDP/desktop access to Tailscale interfaces and `100.64.0.0/10` rather than router port forwarding.
2. **Safe Cross-OS NTFS Access:** Disable Windows Fast Startup/hibernation (`powercfg /h off`) and mount the NTFS volume cleanly in Ubuntu with explicit ownership/permissions.
3. **SSD for Active Workloads:** Keep databases, active Git repos, Android SDKs, and search/code indexes on SSD storage; use the 1 TB HDD for shared files, media, and archives.
4. **Isolated Language Toolchains:** Use `uv` for Python and `nvm` for Node.js instead of relying on system `pip` or distro Node packages for project work.
