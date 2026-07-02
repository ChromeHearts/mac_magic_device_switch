# Mac Magic Device Switch 

A simple utility to switch one Apple Magic Keyboard and Magic Trackpad between different Macs wirelessly without using USB/Lightning cables or typing PIN codes.

## How it Works
Apple Magic peripherals only store one active pairing record. When you connect them to Mac B, they forget Mac A's connection. 

This utility works by:
1. **Unpairing** the device on the active Mac (clearing the old/mismatched pairing key).
2. **Re-pairing** wirelessly. Because Apple Magic Keyboards and Trackpads support silent Secure Simple Pairing (SSP), they pair and connect **wirelessly and silently without requesting a PIN**.

---

## Installation & Setup (Run on BOTH Macs)

1. **One-time Pairing:** Plug the Magic Keyboard and Trackpad into the Mac via cable once so the Mac registers their details, then unplug them.
2. **Install blueutil:** Install the command line Bluetooth utility:
   ```bash
   brew install blueutil
   ```
3. **Find MAC Addresses:** Run the following command in Terminal to locate your devices' MAC addresses:
   ```bash
   blueutil --paired
   ```
   Note down the addresses for your **Magic Keyboard** and **Magic Trackpad**.
4. **Run Setup:**
   Run the setup script inside this folder:
   ```bash
   ./setup.sh
   ```
   *The script will read/prompt you for the MAC addresses, save them to `~/.magic_devices.env` for persistence, and place the **`Connect_Magic_Devices.command`** shortcut directly on your **Desktop**.*

---

## How to Switch Devices Wirelessly

1. Put the other Mac to sleep (or turn off its Bluetooth).  If you can't do that, you can also power cycle your magic devices when the script is trying to connect.
2. **Wake the devices:** Click the trackpad and tap a key on the keyboard a few times so they start searching/blinking.
3. **Double-click** the **`Connect_Magic_Devices.command`** icon on your Desktop.
4. A terminal window will open, wirelessly unpair and re-pair both devices, and connect them. You can press any key to close the window when finished.
