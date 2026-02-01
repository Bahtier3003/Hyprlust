# Hyprlust Installation Guide

A comprehensive installation wizard with backup, restore, and merge capabilities for your Hyprland configuration.

## 🚀 Quick Start

```bash
# Clone the repository
git clone https://github.com/NischalDawadi/Hyprlust.git
cd Hyprlust

# Run the installation wizard
./hyprlust-install.sh
```

## ✨ Features

The installation wizard provides:

- **🔒 Safe Installation**: Automatic backups before any changes
- **🔄 Multiple Install Modes**: Replace or merge with existing configs
- **💾 Backup Management**: Create, list, and restore configuration backups
- **🎯 Smart Merging**: Intelligently combines new configs with your existing setup
- **📝 Detailed Logging**: Clear feedback on what's being installed
- **⚡ Interactive Menu**: User-friendly wizard interface

## 📦 What's Included

This configuration includes settings for 37+ applications:

### Core Components
- **Hyprland** - Wayland compositor configuration
- **Waybar** - Status bar
- **Kitty** - Terminal emulator
- **Rofi** - Application launcher
- **Swaync** - Notification daemon
- **Wlogout** - Logout menu

### Applications
- **Nvim** - Text editor configuration
- **Yazi** - File manager
- **Btop** - System monitor
- **Fastfetch** - System information
- **MPD/RMPC** - Music player daemon and client
- **Zathura** - PDF viewer
- **And many more...**

### Theming
- GTK themes (GTK-2.0, GTK-3.0, GTK-4.0)
- Qt themes (Qt5ct, Qt6ct)
- Kvantum themes
- Wallust/Matugen color scheme generators
- Custom themes in `.themes/` directory

### Shell
- Zsh configuration (`.zshrc`)
- Zsh plugins (autosuggestions, completions, syntax highlighting)

## 🎮 Usage Guide

### Installation Modes

#### 1. Replace Mode (Fresh Install)
```bash
./hyprlust-install.sh
# Select option [1]
```

This mode will:
- Create a timestamped backup of your current configurations
- Replace all existing configs with Hyprlust configs
- Recommended for: Fresh installations or complete overhaul

#### 2. Merge Mode (Keep Existing)
```bash
./hyprlust-install.sh
# Select option [2]
```

This mode will:
- Create a timestamped backup of your current configurations
- Copy only new files that don't exist in your setup
- Preserve your existing configurations
- Special handling for `.zshrc` (appends new content instead of replacing)
- Recommended for: Adding Hyprlust configs alongside your current setup

### Backup Operations

#### Create Manual Backup
```bash
./hyprlust-install.sh
# Select option [3]
```

Creates a timestamped backup of all your current configurations without installing anything.

#### Restore from Backup
```bash
./hyprlust-install.sh
# Select option [4]
```

Interactive restore process:
1. Shows all available backups with dates
2. Select which backup to restore
3. Creates a safety backup before restoring
4. Restores all configurations from the selected backup

#### List Backups
```bash
./hyprlust-install.sh
# Select option [5]
```

Displays all available backups with:
- Backup date and time
- Full path to backup
- Number of items backed up

## 📁 Backup Location

All backups are stored in: `~/.hyprlust-backups/`

Each backup is timestamped: `backup_YYYYMMDD_HHMMSS/`

### Backup Structure
```
~/.hyprlust-backups/
├── backup_20260117_143022/
│   ├── .config/
│   │   ├── hypr/
│   │   ├── waybar/
│   │   └── ...
│   ├── .themes/
│   ├── .zsh/
│   ├── .zshrc
│   └── manifest.txt
└── backup_20260116_091544/
    └── ...
```

## 🛡️ Safety Features

1. **Automatic Backups**: Every installation or restore creates a backup first
2. **Timestamped**: All backups are uniquely identified by timestamp
3. **Manifest Files**: Each backup includes a manifest with metadata
4. **Safety Restore**: Before restoring, creates another backup of current state
5. **Non-Destructive Merge**: Merge mode never overwrites existing files

## 📝 Installation Examples

### Example 1: First Time Installation

```bash
# Clone and enter directory
git clone https://github.com/NischalDawadi/Hyprlust.git
cd Hyprlust

# Run wizard
./hyprlust-install.sh

# Choose option 1 (Replace mode) for clean installation
# Your old configs will be backed up automatically
```

### Example 2: Adding to Existing Setup

```bash
cd Hyprlust

# Run wizard
./hyprlust-install.sh

# Choose option 2 (Merge mode)
# Only new files will be added, existing configs preserved
```

### Example 3: Testing Before Committing

```bash
cd Hyprlust

# 1. Create a backup of current state
./hyprlust-install.sh
# Select option [3] - Backup current configurations

# 2. Try the new configs
./hyprlust-install.sh
# Select option [1] - Install (Replace)

# 3. If you don't like it, restore your backup
./hyprlust-install.sh
# Select option [4] - Restore from backup
```

## 🔧 Manual Installation (Advanced)

If you prefer manual installation:

```bash
# Backup your current configs
cp -r ~/.config/hypr ~/.config/hypr.backup
cp -r ~/.config/waybar ~/.config/waybar.backup
# ... etc

# Copy configs
cp -r .config/* ~/.config/
cp -r .themes/* ~/.themes/
cp -r .zsh/* ~/.zsh/
cp .zshrc ~/.zshrc
```

## ⚠️ Important Notes

1. **Hyprland Required**: This is a Hyprland configuration. Ensure Hyprland is installed.

2. **Dependencies**: You may need to install the configured applications:
   ```bash
   # Arch Linux example
   paru -S hyprland waybar kitty rofi swaync wlogout \
           yazi btop fastfetch mpd rmpc zathura \
           wallust matugen zsh
   ```

3. **Zsh Plugins**: The `.zsh/` directory contains plugin repositories. You may need to:
   ```bash
   # Clone plugins if not included
   git clone https://github.com/zsh-users/zsh-autosuggestions ~/.zsh/zsh-autosuggestions
   git clone https://github.com/zsh-users/zsh-syntax-highlighting ~/.zsh/zsh-syntax-highlighting
   git clone https://github.com/zsh-users/zsh-completions ~/.zsh/zsh-completions
   ```

4. **Fonts**: Some configurations may require specific fonts. Check waybar and terminal configs.

5. **Wallpapers**: Get wallpapers from: https://github.com/NischalDawadi/Wallpapers

## 🆘 Troubleshooting

### Script won't run
```bash
# Make sure it's executable
chmod +x hyprlust-install.sh
```

### Backup not created
Check permissions:
```bash
ls -la ~/.hyprlust-backups/
mkdir -p ~/.hyprlust-backups/
```

### Restore failed
- Ensure the backup directory exists and contains valid backups
- Check file permissions in the backup directory

### Configs not working after install
- Check if required applications are installed
- Review application-specific documentation
- Check logs: `journalctl --user -u hyprland`

## 🎨 Customization

After installation, you can customize:

1. **Hyprland**: Edit `~/.config/hypr/hyprland.conf`
2. **Waybar**: Edit `~/.config/waybar/config` and `~/.config/waybar/style.css`
3. **Theme**: Use `wallust` or `matugen` to generate color schemes
4. **Keybindings**: Modify in `~/.config/hypr/hyprland.conf`

## 📤 Sharing Your Backup

You can share the installation wizard via GitHub Gist:

```bash
# Create a gist with the installation script
gh gist create hyprlust-install.sh --public --desc "Hyprlust Installation Wizard"
```

Then share the gist URL for easy distribution!

## 🤝 Contributing

Found an issue with the installer? Have suggestions?
- Report issues: https://github.com/NischalDawadi/Hyprlust/issues
- Original repo: https://github.com/NischalDawadi/Hyprlust

## 📜 License

This installation wizard is provided as-is for use with the Hyprlust configuration.

---

**Enjoy your Hyprlust setup!** 🌟
