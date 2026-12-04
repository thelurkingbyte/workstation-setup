# Ubuntu theme installer

This folder installs [SilentSDDM](https://github.com/uiriansan/SilentSDDM) using its **default configuration only**.

## Behaviour

- Installs the upstream theme as `silent`.
- Retains only `configs/default.conf`; alternative presets are removed from the installed copy.
- Selects one random static JPG, JPEG, PNG, or WebP image from `/usr/share/wallpapers`.
- Uses that exact image for both the SDDM lock/login backgrounds and the invoking user's GNOME desktop (light and dark settings).
- Backs up an existing theme and `/etc/sddm.conf` before installing.
- Writes a small SDDM drop-in at `/etc/sddm.conf.d/10-workstation-theme.conf` rather than overwriting the main configuration.

## Install

Once this repository is public and GitHub Pages is enabled for the `docs` directory, the intended one-line command is:

```bash
curl -fsSL https://thelurkingbyte.github.io/workstation-setup/ubuntu-theme/install.sh | sudo bash
```

The equivalent raw-file command (does not require GitHub Pages) is:

```bash
curl -fsSL https://raw.githubusercontent.com/thelurkingbyte/workstation-setup/main/ubuntu-theme/install.sh | sudo bash
```

Review the script before running it. It requires sudo, an active GNOME user session for the desktop wallpaper change, and an Ubuntu system using apt and systemd.

## Compatibility notes

SilentSDDM upstream documents SDDM >= 0.21.0 and Qt >= 6.5. Ubuntu package names vary by release; if a Qt/QML dependency package is unavailable, the installer will stop rather than silently continue with a partial install. Confirm compatibility with your Ubuntu release before using this on a production login manager.

## Upstream attribution

This project is an installer/customization layer around SilentSDDM by [uiriansan](https://github.com/uiriansan/SilentSDDM). The upstream project is distributed under the license included in its repository. The installer downloads upstream source at install time and retains its upstream license file in the installed theme.
