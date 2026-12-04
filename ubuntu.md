# Ubuntu Setup

Guide to configuring Ubuntu with NVIDIA drivers, NTFS shared storage + Samba, Tailscale + SSH + UFW, `uv`, `nvm`, agentic-AI CLIs, Android tooling, PostgreSQL + DBeaver, Sunshine, and UEFI boot switching to Windows.

## 1. System Update & Base Packages

```bash
sudo apt update
sudo apt full-upgrade -y

sudo apt install -y \
  openssh-server \
  ufw \
  curl wget git \
  htop nvtop \
  efibootmgr \
  ntfs-3g \
  micro \
  samba \
  build-essential \
  cmake \
  pkg-config \
  jq unzip \
  ca-certificates \
  gnupg \
  software-properties-common \
  adb fastboot
```

## 2. NVIDIA Driver (GTX 1050 Ti)

Check available drivers and install the recommended branch for your Ubuntu release, then reboot:

```bash
sudo ubuntu-drivers list
sudo ubuntu-drivers install
sudo reboot
```

Verify after reboot:

```bash
nvidia-smi
nvtop
```

## 3. Mount Shared NTFS Drive & Configure Samba

Find the UUID of your 1 TB NTFS partition:

```bash
lsblk -f
```

Create `/mnt/shared` and add a persistent mount entry in `/etc/fstab` (replace `YOUR-UUID` and verify `uid`/`gid` with `id -u` and `id -g`):

```bash
sudo mkdir -p /mnt/shared
```

```text
UUID=YOUR-UUID /mnt/shared ntfs3 defaults,nofail,uid=1000,gid=1000,umask=0022 0 0
```

Mount and verify:

```bash
sudo systemctl daemon-reload
sudo mount -a
```

Configure Samba for `Shared`:

```bash
sudo smbpasswd -a "$USER"
sudo nano /etc/samba/smb.conf
```

Add the share block (replace `YOUR_LINUX_USERNAME`):

```ini
[Shared]
   path = /mnt/shared
   browseable = yes
   read only = no
   valid users = YOUR_LINUX_USERNAME
   create mask = 0664
   directory mask = 0775
```

Validate and start `smbd`:

```bash
testparm
sudo systemctl enable --now smbd
sudo systemctl restart smbd
```

## 4. Tailscale, SSH & UFW Firewall

Install and start Tailscale, then rename the node to `workstation-linux` in the Tailscale admin dashboard:

```bash
curl -fsSL https://tailscale.com/install.sh | sh
sudo systemctl enable --now ssh
sudo tailscale up
```

Configure UFW to deny unsolicited public inbound traffic while permitting SSH, RDP, and SMB over `tailscale0`:

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow in on tailscale0 to any port 22 proto tcp
sudo ufw allow in on tailscale0 to any port 3389 proto tcp
sudo ufw allow in on tailscale0 to any port 445 proto tcp
sudo ufw enable
sudo ufw status verbose
```

## 5. Python (`uv`) & Node.js (`nvm`)

### Python via `uv`
```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
uv python install 3.12
```

### Node.js via `nvm`
```bash
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh | bash
# Reload your shell, then:
nvm install 24
nvm alias default 24
```

## 6. Agentic-AI CLIs, Indexing & Browser Tools

```bash
curl -fsSL https://opencode.ai/v2/install | bash
npm install -g @kilocode/cli
uv tool install --upgrade 'cocoindex-code[full]'
npm install --global rea-agents
rea setup
```

To index a repository with `cocoindex-code`:

```bash
cd /mnt/shared/Projects/YOUR_REPOSITORY
ccc index
ccc mcp
```

Additional tools referenced:
- **Orca:** [StablyAI Orca Releases](https://github.com/stablyai/orca/releases)
- **BrowserOS:** [BrowserOS](https://www.browseros.com/)
- **TeX Live:** [TeX Live Quick Install](https://www.tug.org/texlive/quickinstall.html)
- **MarkText:** [MarkText v0.24.0 Release](https://github.com/marktext/marktext/releases/tag/v0.24.0)

## 7. Android Tooling, PostgreSQL & DBeaver

### Android Studio
```bash
sudo snap install android-studio --classic
```

### PostgreSQL & DBeaver Community
```bash
sudo apt install -y postgresql postgresql-contrib
sudo systemctl enable --now postgresql

sudo wget -q -O - https://dbeaver.io/debs/dbeaver.gpg.key | sudo gpg --dearmor -o /usr/share/keyrings/dbeaver.gpg.key
echo "deb [signed-by=/usr/share/keyrings/dbeaver.gpg.key] https://dbeaver.io/debs/dbeaver-ce /" | sudo tee /etc/apt/sources.list.d/dbeaver.list
sudo apt update
sudo apt install -y dbeaver-ce
```

## 8. Switch to Windows via UEFI BootNext

Inspect UEFI boot entries and set a one-time boot to Windows Boot Manager (verify your actual `BootXXXX` ID first):

```bash
sudo efibootmgr -v
sudo efibootmgr -n 0001
sudo reboot
```
