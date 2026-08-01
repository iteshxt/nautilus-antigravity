#!/usr/bin/env bash
set -e

# Terminal Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
RESET='\033[0m'

# Logging Functions
log_info() { echo -e "${BLUE}${BOLD}[INFO]${RESET} $1"; }
log_success() { echo -e "${GREEN}${BOLD}[SUCCESS]${RESET} $1"; }
log_warn() { echo -e "${YELLOW}${BOLD}[WARNING]${RESET} $1"; }
log_error() { echo -e "${RED}${BOLD}[ERROR]${RESET} $1"; }

# Success Banner
show_success() {
    echo -e "${GREEN}${BOLD}"
    cat << "EOF"
   ___ _   _  ___ ___ ___ ___ ___ 
  / __| | | |/ __/ __| __/ __/ __|
  \__ \ |_| | (_| (__| _|_\__ \__ \
  |___/\___/ \___\___|___|___/___/
EOF
    echo -e "${RESET}"
}

# Failure Banner
show_failure() {
    echo -e "${RED}${BOLD}"
    cat << "EOF"
  _____ _   ___ _     _____ ____  
 |  ___/ \ |_ _| |   |  ___|  _ \ 
 | |_ / _ \ | || |   | |_  | | | |
 |_|/_/   \_\___|____|____|____/  
EOF
    echo -e "${RESET}"
}


# Target directories
EXT_DIR="$HOME/.local/share/nautilus-python/extensions"
TARGET_FILE="$EXT_DIR/nautilus-antigravity.py"
TARGET_PKG_DIR="$EXT_DIR/NautilusAntigravity"

AUTO_YES=false
if [[ "$1" == "-y" || "$1" == "--yes" || ! -t 0 ]]; then
    AUTO_YES=true
fi

# Clean up pycache helper
clean_pycache() {
    local dir="$1"
    if [ -d "$dir" ]; then
        find "$dir" -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
    fi
}

# Main installer logic
main() {
    echo -e "${BLUE}${BOLD}===================================================${RESET}"
    echo -e "${BLUE}${BOLD}        Nautilus Antigravity IDE Installer         ${RESET}"
    echo -e "${BLUE}${BOLD}===================================================${RESET}"

    # 1. Check Dependencies
    log_info "Step 1/4: Checking system dependencies..."
    if python3 -c "import gi; gi.require_version('Nautilus', '4.0')" 2>/dev/null; then
        log_success "Nautilus python bindings are already installed."
    else
        log_warn "Nautilus Python bindings (python-nautilus) are missing."

        # Detect package manager
        if [ -f /etc/debian_version ]; then
            PM="apt"
            PKG="python3-nautilus"
            INSTALL_CMD="sudo apt-get update && sudo apt-get install -y $PKG"
        elif [ -f /etc/redhat-release ] || [ -f /etc/fedora-release ]; then
            PM="dnf"
            PKG="nautilus-python"
            INSTALL_CMD="sudo dnf install -y $PKG"
        elif [ -f /etc/arch-release ]; then
            PM="pacman"
            PKG="python-nautilus"
            INSTALL_CMD="sudo pacman -S --noconfirm $PKG"
        else
            log_error "Unsupported Linux distribution. Please install Nautilus Python bindings manually."
            return 1
        fi

        if [ "$AUTO_YES" = true ]; then
            response="Y"
        else
            echo -n -e "${YELLOW}${BOLD}Would you like the installer to run '$INSTALL_CMD'? [Y/n]: ${RESET}"
            read -r response
            response=${response:-Y}
        fi

        if [[ "$response" =~ ^[Yy]$ ]]; then
            log_info "Executing installation command..."
            if eval "$INSTALL_CMD"; then
                log_success "Successfully installed Nautilus Python bindings!"
            else
                log_error "Failed to install package. Please install it manually and re-run."
                return 1
            fi
        else
            log_error "Dependency check failed. Nautilus Python bindings are required."
            return 1
        fi
    fi

    # 2. Cleanup workspace cache
    log_info "Step 2/4: Cleaning up Python bytecode cache files..."
    clean_pycache "."

    # 3. Create directories and copy extension files
    log_info "Step 3/4: Installing files to user extensions directory..."
    mkdir -p "$EXT_DIR"
    mkdir -p "$TARGET_PKG_DIR"

    # Make sure we clean target before copy
    clean_pycache "$TARGET_PKG_DIR"

    cp nautilus-antigravity.py "$TARGET_FILE"
    chmod +x "$TARGET_FILE"

    cp NautilusAntigravity/__init__.py "$TARGET_PKG_DIR/__init__.py"
    cp NautilusAntigravity/types.py "$TARGET_PKG_DIR/types.py"
    cp NautilusAntigravity/program_list.py "$TARGET_PKG_DIR/program_list.py"

    log_success "Copied extension files successfully."

    # 4. Restart Nautilus
    log_info "Step 4/4: Restarting Nautilus file manager..."
    nautilus -q || true
    log_success "Nautilus restart requested."

    echo -e "${BLUE}${BOLD}===================================================${RESET}"
    show_success
    log_success "Installation completed successfully!"
    echo "Right-click on a folder or folder background to open it in Antigravity."
    return 0
}

# Run main and trap errors
if main "$@"; then
    exit 0
else
    echo -e "${RED}${BOLD}===================================================${RESET}"
    show_failure
    log_error "Installation failed."
    exit 1
fi
