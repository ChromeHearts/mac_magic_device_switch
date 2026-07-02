#!/bin/bash
# setup.sh — Setup script for Magic Keyboard & Trackpad manual connection
#
# This script will:
# 1. Install blueutil via Homebrew (if not already installed)
# 2. Check for MAGIC_KEYBOARD_ADDR and MAGIC_TRACKPAD_ADDR env vars
# 3. Create or update ~/.magic_devices.env with the MAC addresses
# 4. Make Connect_Magic_Devices.command executable
# 5. Create a desktop shortcut (Connect_Magic_Devices.command) for manual connection

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANUAL_SRC="${SCRIPT_DIR}/Connect_Magic_Devices.command"
ENV_FILE="$HOME/.magic_devices.env"
DESKTOP_DEST="$HOME/Desktop/Connect_Magic_Devices.command"


echo "=== Setting up Magic Device Manual Connector ==="

# 1. Verify macOS
if [ "$(uname)" != "Darwin" ]; then
    echo "ERROR: This script is only for macOS (OS X)."
    exit 1
fi

# 2. Check Homebrew
if ! command -v brew &> /dev/null; then
    echo "ERROR: Homebrew is not installed. Please install it first from https://brew.sh/"
    exit 1
fi

# 3. Install dependency (blueutil)
echo "Checking dependencies..."
if ! command -v blueutil &> /dev/null; then
    echo "Installing blueutil via Homebrew..."
    brew install blueutil
else
    echo "✓ blueutil is already installed"
fi

# Make manual script executable
chmod +x "$MANUAL_SRC"


# 4. Prompt for MAC addresses if not set in the environment or existing env file
# First source existing env file if it exists to see if they're already set there
[ -f "$ENV_FILE" ] && source "$ENV_FILE"

# Standardize values (remove hyphens, convert to colons/uppercase)
format_mac() {
    echo "$1" | tr '-' ':' | tr '[:lower:]' '[:upper:]'
}

KB_ADDR=$(format_mac "$MAGIC_KEYBOARD_ADDR")
TP_ADDR=$(format_mac "$MAGIC_TRACKPAD_ADDR")

if [ -z "$KB_ADDR" ] || [ -z "$TP_ADDR" ]; then
    echo ""
    echo "Please provide the Bluetooth MAC addresses for your devices."
    echo "You can find these by running: blueutil --paired"
    echo ""
    
    if [ -z "$KB_ADDR" ]; then
        read -p "Enter Magic Keyboard MAC Address: " input_kb
        KB_ADDR=$(format_mac "$input_kb")
    fi
    
    if [ -z "$TP_ADDR" ]; then
        read -p "Enter Magic Trackpad MAC Address: " input_tp
        TP_ADDR=$(format_mac "$input_tp")
    fi
fi

# Write env variables to ~/.magic_devices.env for persistent config
if [ -n "$KB_ADDR" ] || [ -n "$TP_ADDR" ]; then
    echo "Writing environment variables to ${ENV_FILE}..."
    cat > "$ENV_FILE" << EOF
# Environment variables for Magic Devices auto-connector
export MAGIC_KEYBOARD_ADDR="${KB_ADDR}"
export MAGIC_TRACKPAD_ADDR="${TP_ADDR}"
EOF
    chmod 600 "$ENV_FILE"
    echo "✓ Environment file created successfully."
fi

# 5. Configure Manual Desktop Shortcut
if [ -f "$MANUAL_SRC" ]; then
    echo "Creating desktop shortcut..."
    cp "$MANUAL_SRC" "$DESKTOP_DEST"
    chmod +x "$DESKTOP_DEST"
    echo "✓ Clickable shortcut created on your Desktop: ${DESKTOP_DEST}"
fi

echo ""
echo "=== Setup Complete! ==="
echo "Connection script is located at: ${MANUAL_SRC}"
echo "Variables saved in: ${ENV_FILE}"
echo "Desktop shortcut created at: ${DESKTOP_DEST}"

echo ""
echo "Please remember to:"
echo "1. Run this setup script on BOTH Macs."
echo "2. Make sure both devices have been plugged in via cable to each Mac once before."
echo "3. Double-click 'Connect_Magic_Devices.command' on your Desktop to connect manually."
echo "   (Make sure to wake the device by clicking/tapping keys immediately before clicking the shortcut!)"
echo ""
