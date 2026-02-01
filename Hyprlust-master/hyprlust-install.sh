#!/bin/bash

# Hyprlust Installation Wizard
# A safe installation script with backup, restore, and merge capabilities

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.hyprlust-backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
CURRENT_BACKUP="$BACKUP_DIR/backup_$TIMESTAMP"
CONFIG_ITEMS=(
    ".config/hypr"
    ".config/waybar"
    ".config/kitty"
    ".config/rofi"
    ".config/swaync"
    ".config/wlogout"
    ".config/yazi"
    ".config/nvim"
    ".config/btop"
    ".config/fastfetch"
    ".config/mpd"
    ".config/mpv"
    ".config/wallust"
    ".config/matugen"
    ".config/swappy"
    ".config/zathura"
    ".config/newsboat"
    ".config/rmpc"
    ".config/spicetify"
    ".config/gtk-2.0"
    ".config/gtk-3.0"
    ".config/gtk-4.0"
    ".config/Kvantum"
    ".config/qt5ct"
    ".config/qt6ct"
    ".config/nwg-look"
    ".config/BeatPrints"
    ".config/lobster-rs"
    ".config/mpDris2"
    ".config/Seanime"
    ".config/smassh"
    ".config/sptlrx"
    ".config/streamrip"
    ".config/trakt-scrobbler"
    ".config/Upscayl"
    ".config/yt-x"
)
THEME_ITEMS=(
    ".themes/adw-gtk3"
    ".themes/adw-gtk3-dark"
    ".themes/Colloid-Dark"
    ".themes/Graphite-Dark"
)
ZSH_ITEMS=(
    ".zsh/zsh-autosuggestions"
    ".zsh/zsh-completions"
    ".zsh/zsh-syntax-highlighting"
    ".zshrc"
)

# Helper functions
print_header() {
    echo -e "\n${BOLD}${CYAN}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}${MAGENTA}$1${NC}"
    echo -e "${BOLD}${CYAN}═══════════════════════════════════════════════════════════${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Create backup directory if it doesn't exist
create_backup_dir() {
    mkdir -p "$BACKUP_DIR"
    print_success "Backup directory ready: $BACKUP_DIR"
}

# Backup existing configurations
backup_configs() {
    print_header "Creating Backup"

    local items_to_backup=()

    # Collect all items that exist
    for item in "${CONFIG_ITEMS[@]}" "${THEME_ITEMS[@]}" "${ZSH_ITEMS[@]}"; do
        if [ -e "$HOME/$item" ]; then
            items_to_backup+=("$item")
        fi
    done

    if [ ${#items_to_backup[@]} -eq 0 ]; then
        print_info "No existing configurations found to backup."
        return 0
    fi

    mkdir -p "$CURRENT_BACKUP"

    print_info "Backing up ${#items_to_backup[@]} items to: $CURRENT_BACKUP"

    local backed_up=0
    for item in "${items_to_backup[@]}"; do
        local item_dir=$(dirname "$item")
        mkdir -p "$CURRENT_BACKUP/$item_dir"

        if cp -r "$HOME/$item" "$CURRENT_BACKUP/$item_dir/" 2>/dev/null; then
            ((backed_up++))
            echo -e "  ${GREEN}→${NC} $item"
        else
            print_warning "Failed to backup: $item"
        fi
    done

    # Create backup manifest
    cat > "$CURRENT_BACKUP/manifest.txt" <<EOF
Backup created: $(date)
Hostname: $(hostname)
User: $USER
Items backed up: $backed_up
EOF

    print_success "Backup completed: $backed_up items saved"
    echo -e "${BOLD}Backup location:${NC} $CURRENT_BACKUP"
}

# List available backups
list_backups() {
    print_header "Available Backups"

    if [ ! -d "$BACKUP_DIR" ] || [ -z "$(ls -A "$BACKUP_DIR" 2>/dev/null)" ]; then
        print_info "No backups found."
        return 1
    fi

    local backups=($(ls -1dt "$BACKUP_DIR"/backup_* 2>/dev/null))

    if [ ${#backups[@]} -eq 0 ]; then
        print_info "No backups found."
        return 1
    fi

    echo -e "${BOLD}Found ${#backups[@]} backup(s):${NC}\n"

    local i=1
    for backup in "${backups[@]}"; do
        local backup_name=$(basename "$backup")
        local backup_date=$(echo "$backup_name" | sed 's/backup_//' | sed 's/_/ /')
        local item_count=0

        if [ -f "$backup/manifest.txt" ]; then
            item_count=$(grep "Items backed up:" "$backup/manifest.txt" | cut -d':' -f2 | tr -d ' ')
        else
            item_count=$(find "$backup" -mindepth 1 -maxdepth 2 -type d -o -type f | wc -l)
        fi

        echo -e "${CYAN}[$i]${NC} ${BOLD}$backup_date${NC}"
        echo -e "    Path: $backup"
        echo -e "    Items: $item_count"
        echo ""
        ((i++))
    done

    return 0
}

# Restore from backup
restore_backup() {
    if ! list_backups; then
        return 1
    fi

    local backups=($(ls -1dt "$BACKUP_DIR"/backup_* 2>/dev/null))

    echo -e "${BOLD}Select backup to restore:${NC}"
    read -p "Enter number (or 'c' to cancel): " choice

    if [ "$choice" = "c" ] || [ "$choice" = "C" ]; then
        print_info "Restore cancelled."
        return 0
    fi

    if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt ${#backups[@]} ]; then
        print_error "Invalid selection."
        return 1
    fi

    local selected_backup="${backups[$((choice-1))]}"

    print_warning "This will overwrite current configurations with backup from:"
    echo -e "  ${BOLD}$selected_backup${NC}"
    read -p "Continue? (yes/no): " confirm

    if [ "$confirm" != "yes" ]; then
        print_info "Restore cancelled."
        return 0
    fi

    # Create a safety backup before restoring
    print_info "Creating safety backup before restore..."
    backup_configs

    print_header "Restoring Backup"

    local restored=0

    # Restore all items from backup
    cd "$selected_backup"
    while IFS= read -r -d '' item; do
        local rel_path="${item#./}"
        local dest="$HOME/$rel_path"
        local dest_dir=$(dirname "$dest")

        mkdir -p "$dest_dir"

        if cp -r "$item" "$dest_dir/" 2>/dev/null; then
            ((restored++))
            echo -e "  ${GREEN}→${NC} $rel_path"
        else
            print_warning "Failed to restore: $rel_path"
        fi
    done < <(find . -mindepth 2 -maxdepth 2 \( -type d -o -type f \) -print0)

    print_success "Restore completed: $restored items restored"
    print_info "A safety backup was created at: $CURRENT_BACKUP"
}

# Install configurations (with optional merge)
install_configs() {
    local mode=$1  # "replace" or "merge"

    print_header "Installing Hyprlust Configurations"

    if [ "$mode" = "merge" ]; then
        print_info "Mode: Merge (keeps existing configs, adds new files)"
    else
        print_info "Mode: Replace (overwrites existing configs)"
    fi

    # Always create backup first
    backup_configs

    echo ""
    print_info "Installing configurations..."

    local installed=0
    local skipped=0

    # Install .config items
    for item in "${CONFIG_ITEMS[@]}"; do
        local src="$SCRIPT_DIR/$item"
        local dest="$HOME/$item"

        if [ ! -e "$src" ]; then
            continue
        fi

        local dest_dir=$(dirname "$dest")
        mkdir -p "$dest_dir"

        if [ "$mode" = "merge" ] && [ -e "$dest" ]; then
            # Merge mode: copy only new files
            if [ -d "$src" ]; then
                cp -rn "$src"/* "$dest/" 2>/dev/null || true
                ((installed++))
                echo -e "  ${CYAN}→${NC} $item ${YELLOW}(merged)${NC}"
            fi
        else
            # Replace mode: overwrite
            rm -rf "$dest"
            cp -r "$src" "$dest_dir/"
            ((installed++))
            echo -e "  ${GREEN}→${NC} $item"
        fi
    done

    # Install themes
    for item in "${THEME_ITEMS[@]}"; do
        local src="$SCRIPT_DIR/$item"
        local dest="$HOME/$item"

        if [ ! -e "$src" ]; then
            continue
        fi

        mkdir -p "$HOME/.themes"

        if [ "$mode" = "merge" ] && [ -e "$dest" ]; then
            ((skipped++))
            echo -e "  ${YELLOW}⊗${NC} $item ${YELLOW}(skipped - exists)${NC}"
        else
            rm -rf "$dest"
            cp -r "$src" "$HOME/.themes/"
            ((installed++))
            echo -e "  ${GREEN}→${NC} $item"
        fi
    done

    # Install zsh items
    for item in "${ZSH_ITEMS[@]}"; do
        local src="$SCRIPT_DIR/$item"
        local dest="$HOME/$item"

        if [ ! -e "$src" ]; then
            continue
        fi

        if [ "$item" = ".zshrc" ]; then
            # Special handling for .zshrc
            if [ -f "$dest" ] && [ "$mode" = "merge" ]; then
                # Backup current .zshrc and append new content
                cp "$dest" "$dest.backup_$TIMESTAMP"
                cat >> "$dest" <<EOF

# ============================================
# Hyprlust additions (added $TIMESTAMP)
# ============================================
EOF
                cat "$src" >> "$dest"
                ((installed++))
                echo -e "  ${CYAN}→${NC} $item ${YELLOW}(appended, backup at .zshrc.backup_$TIMESTAMP)${NC}"
            else
                cp "$src" "$dest"
                ((installed++))
                echo -e "  ${GREEN}→${NC} $item"
            fi
        else
            local dest_dir=$(dirname "$dest")
            mkdir -p "$dest_dir"

            if [ "$mode" = "merge" ] && [ -e "$dest" ]; then
                ((skipped++))
                echo -e "  ${YELLOW}⊗${NC} $item ${YELLOW}(skipped - exists)${NC}"
            else
                rm -rf "$dest"
                cp -r "$src" "$dest_dir/"
                ((installed++))
                echo -e "  ${GREEN}→${NC} $item"
            fi
        fi
    done

    echo ""
    print_success "Installation completed: $installed items installed"
    if [ $skipped -gt 0 ]; then
        print_info "Skipped: $skipped items (merge mode)"
    fi
    print_info "Backup saved at: $CURRENT_BACKUP"
}

# Show installation info
show_info() {
    print_header "Hyprlust Configuration Info"

    echo -e "${BOLD}Repository:${NC} Minimal Hyprland setup"
    echo -e "${BOLD}Source:${NC} https://github.com/NischalDawadi/Hyprlust"
    echo ""

    echo -e "${BOLD}Configuration Categories:${NC}"
    echo -e "  ${CYAN}•${NC} Window Manager: hypr (Hyprland)"
    echo -e "  ${CYAN}•${NC} Status Bar: waybar"
    echo -e "  ${CYAN}•${NC} Terminal: kitty"
    echo -e "  ${CYAN}•${NC} Launcher: rofi"
    echo -e "  ${CYAN}•${NC} Notifications: swaync"
    echo -e "  ${CYAN}•${NC} File Manager: yazi"
    echo -e "  ${CYAN}•${NC} Editor: nvim"
    echo -e "  ${CYAN}•${NC} Music: mpd, rmpc"
    echo -e "  ${CYAN}•${NC} Theming: wallust, matugen, GTK themes"
    echo -e "  ${CYAN}•${NC} Shell: zsh with plugins"
    echo -e "  ${CYAN}•${NC} And more... (${#CONFIG_ITEMS[@]} total configs)"
    echo ""

    echo -e "${BOLD}Backup Location:${NC} $BACKUP_DIR"

    local backup_count=0
    if [ -d "$BACKUP_DIR" ]; then
        backup_count=$(ls -1d "$BACKUP_DIR"/backup_* 2>/dev/null | wc -l)
    fi
    echo -e "${BOLD}Existing Backups:${NC} $backup_count"
    echo ""
}

# Main menu
main_menu() {
    while true; do
        print_header "🌟 Hyprlust Installation Wizard 🌟"

        echo -e "${BOLD}What would you like to do?${NC}\n"
        echo -e "  ${CYAN}[1]${NC} Install (Replace existing configs)"
        echo -e "  ${CYAN}[2]${NC} Install (Merge with existing configs)"
        echo -e "  ${CYAN}[3]${NC} Backup current configurations"
        echo -e "  ${CYAN}[4]${NC} Restore from backup"
        echo -e "  ${CYAN}[5]${NC} List all backups"
        echo -e "  ${CYAN}[6]${NC} Show configuration info"
        echo -e "  ${CYAN}[q]${NC} Quit"
        echo ""

        read -p "Enter your choice: " choice

        case $choice in
            1)
                install_configs "replace"
                read -p "Press Enter to continue..."
                ;;
            2)
                install_configs "merge"
                read -p "Press Enter to continue..."
                ;;
            3)
                backup_configs
                read -p "Press Enter to continue..."
                ;;
            4)
                restore_backup
                read -p "Press Enter to continue..."
                ;;
            5)
                list_backups
                read -p "Press Enter to continue..."
                ;;
            6)
                show_info
                read -p "Press Enter to continue..."
                ;;
            q|Q)
                print_info "Thanks for using Hyprlust Installation Wizard!"
                exit 0
                ;;
            *)
                print_error "Invalid choice. Please try again."
                sleep 1
                ;;
        esac

        clear
    done
}

# Script entry point
main() {
    clear

    # Check if running from correct directory
    if [ ! -d "$SCRIPT_DIR/.config" ]; then
        print_error "This script must be run from the Hyprlust repository directory."
        echo -e "Expected to find .config directory in: $SCRIPT_DIR"
        exit 1
    fi

    # Create backup directory
    create_backup_dir

    # Show main menu
    main_menu
}

main
