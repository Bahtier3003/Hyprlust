# 🚀 Hyprlust Quick Start

## One-Command Installation

```bash
git clone https://github.com/NischalDawadi/Hyprlust.git && cd Hyprlust && ./hyprlust-install.sh
```

## What It Does

The installation wizard will:
1. ✅ Show you an interactive menu
2. ✅ Create automatic backups before any changes
3. ✅ Let you choose between replace or merge modes
4. ✅ Safely install all configurations
5. ✅ Allow easy restoration if needed

## Choose Your Installation Mode

### 🔄 Option 1: Replace Mode
**Best for:** Fresh setups or complete overhaul
- Backs up your current configs
- Installs all Hyprlust configurations
- Replaces existing files

### 🤝 Option 2: Merge Mode
**Best for:** Adding to existing setup
- Backs up your current configs
- Adds only NEW files
- Keeps your existing configurations
- Safe for trying alongside your current setup

## After Installation

```bash
# Reload Hyprland
hyprctl reload

# Or restart Hyprland session
# Super + Shift + E (or your logout keybind)
```

## Need Help?

- Full docs: See [INSTALLATION.md](INSTALLATION.md)
- Issues: https://github.com/NischalDawadi/Hyprlust/issues
- Wallpapers: https://github.com/NischalDawadi/Wallpapers

## Backups

All backups are stored in: `~/.hyprlust-backups/`

You can restore anytime using the wizard menu option [4]!
