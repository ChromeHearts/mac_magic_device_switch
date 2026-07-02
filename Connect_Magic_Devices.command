#!/bin/bash
# Connect_Magic_Devices.command
#
# Double-click this file from Finder or your Desktop to manually connect
# your Magic Keyboard and Trackpad via Bluetooth.

# Ensure the window stays open on exit so you can see the result
trap 'echo ""; echo "Press any key to close this terminal..."; read -n 1 -s' EXIT

ENV_FILE="$HOME/.magic_devices.env"

# Source environment variables if defined
[ -f "$ENV_FILE" ] && source "$ENV_FILE"

# Resolve blueutil binary path
if [ -x "/opt/homebrew/bin/blueutil" ]; then
    BLUEUTIL="/opt/homebrew/bin/blueutil"
elif [ -x "/usr/local/bin/blueutil" ]; then
    BLUEUTIL="/usr/local/bin/blueutil"
else
    BLUEUTIL="blueutil"
fi

echo "=== Manually Connecting Magic Devices ==="
echo ""

# Check if blueutil exists
if ! command -v "$BLUEUTIL" &> /dev/null; then
    echo "ERROR: blueutil is not installed. Please run setup.sh first."
    exit 1
fi

# Ensure Bluetooth is powered on
echo "Enabling Bluetooth..."
$BLUEUTIL --power 1
sleep 1

connect_device() {
    local addr="$1"
    local name="$2"
    local attempt=1
    local max_attempts=3

    if [ -z "$addr" ]; then
        echo "⚠️  WARNING: MAC Address for $name is not set."
        echo "   Run setup.sh to configure or check $ENV_FILE"
        return 1
    fi

    # Standardize MAC format
    addr=$(echo "$addr" | tr '-' ':')

    # Check if already connected
    if [ "$($BLUEUTIL --is-connected "$addr")" = "1" ]; then
        echo "✅ $name ($addr) is already connected."
        return 0
    fi

    while [ $attempt -le $max_attempts ]; do
        echo "Pairing/connecting to $name ($addr) [Attempt $attempt/$max_attempts]..."
        
        # 1. Clear any mismatched local pairing record
        $BLUEUTIL --unpair "$addr" &>/dev/null
        
        # 2. Trigger wireless pairing request
        $BLUEUTIL --pair "$addr" 2>/dev/null
        sleep 2

        if [ "$($BLUEUTIL --is-connected "$addr")" = "1" ]; then
            echo "✅ $name ($addr) connected successfully!"
            return 0
        fi
        attempt=$((attempt + 1))
    done

    echo "❌ FAILED to connect $name ($addr) after $max_attempts attempts."
    return 1
}

# Run connection logic
connect_device "$MAGIC_KEYBOARD_ADDR" "Magic Keyboard"
connect_device "$MAGIC_TRACKPAD_ADDR" "Magic Trackpad"

echo ""
echo "=== Done ==="
