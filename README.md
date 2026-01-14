# Waydroid Manager for Debian

A comprehensive bash script to manage Waydroid (Android container runtime) on Debian-based Linux systems. This tool provides an interactive menu-driven interface for installing, initializing, and managing Waydroid.

## 📋 Features

- **Install Waydroid** - Automated installation with all dependencies
- **Initialize Waydroid** - Choose between GAPPS (with Google Play Services) or VANILLA (lightweight)
- **Start/Stop Waydroid** - Easy service management
- **Install Google Play Services** - Add GAPPS to VANILLA installations
- **Troubleshooting** - Fix common issues like network, GPU, and container problems
- **System Information** - View Waydroid and system status
- **Uninstall Waydroid** - Complete removal with data cleanup
- **Quick Start** - All-in-one installation and setup

## 🚀 Quick Start

```bash
chmod +x waydroid-manager.sh
./waydroid-manager.sh
```

## 📋 Requirements

- Debian-based Linux distribution
- Internet connection for initial setup
- `sudo` access (script will not run as root)
- Sufficient disk space (~1.5GB for GAPPS, ~500MB for VANILLA)

## 🔧 Prerequisites

The script automatically installs the following dependencies:

- `curl`
- `wget`
- `python3` and `python3-pip`
- `python3-venv`
- `lxc`
- `libgbinder-dev`
- `libglibutil-dev`
- `android-tools-adb`
- `ca-certificates`

## 📖 Menu Options

### 1. Install Waydroid
Performs a complete installation of Waydroid including:
- System update and upgrade
- Dependency installation
- Waydroid repository configuration
- Waydroid package installation
- Optional initialization after setup

**Usage:** Select option `1` from the main menu

### 2. Initialize Waydroid
Downloads and configures the Android image:
- Choose between GAPPS or VANILLA image types
- Starts waydroid-container service
- Enables systemd integration

**Image Types:**
- **GAPPS**: Includes Google Play Services (~1.5GB download)
- **VANILLA**: Lightweight without Google Apps (~500MB download)

**Usage:** Select option `2` from the main menu

### 3. Start Waydroid
Launches the Waydroid environment:
- Starts the container service
- Initiates waydroid session
- Displays the Android UI on your desktop

**Usage:** Select option `3` from the main menu

### 4. Stop Waydroid
Gracefully stops Waydroid:
- Terminates active sessions
- Stops the container service

**Usage:** Select option `4` from the main menu

### 5. Install Google Play Services
Adds Google Play Services to VANILLA installations:
- Downloads and mounts GAPPS
- Restarts container to apply changes

**Note:** Only for VANILLA image type

**Usage:** Select option `5` from the main menu

### 6. Fix Common Issues
Troubleshooting utilities for:
- **Network problems** - Restart container service
- **GPU/Graphics issues** - Switch to software renderer (SwiftShader)
- **Container startup failures** - Reload and restart systemd service
- **Reset all settings** - Complete factory reset

**Warning:** The reset option will delete all Waydroid data!

**Usage:** Select option `6` from the main menu

### 7. System Information
Displays system and Waydroid status:
- Waydroid installation status and version
- Container running status
- Distribution and kernel information
- GPU information
- Important directory paths

**Usage:** Select option `7` from the main menu

### 8. Uninstall Waydroid
Complete removal of Waydroid:
- Removes Waydroid package and dependencies
- Deletes all Android data and configurations
- Removes repository configuration
- Cleans up system packages

**Warning:** This action is irreversible!

**Usage:** Select option `8` from the main menu

### 9. Quick Start
All-in-one setup option:
- Installs Waydroid (if not already installed)
- Initializes with GAPPS image
- Starts Waydroid service
- Launches the UI

**Usage:** Select option `9` from the main menu

### 0. Exit
Closes the script safely.

**Usage:** Select option `0` from the main menu

## 🔌 Common Commands

After installation, you can use these direct commands:

```bash
# Start Waydroid session
waydroid session start

# Display full UI
waydroid show-full-ui

# Stop Waydroid session
waydroid session stop

# Get Waydroid version
waydroid --version

# Set properties (e.g., renderer)
waydroid prop set persist.waydroid.renderer swiftshader

# Container management
sudo systemctl start waydroid-container
sudo systemctl stop waydroid-container
sudo systemctl status waydroid-container
```

## 📁 Important Directories

| Directory | Purpose |
|-----------|---------|
| `/var/lib/waydroid` | Waydroid data and images |
| `/etc/waydroid` | Configuration files |
| `~/.local/share/waydroid` | User-specific data |
| `~/.waydroid` | User configuration |

## 🐛 Troubleshooting

### Network doesn't work
```bash
sudo systemctl restart waydroid-container
```

### GPU/Graphics issues
The script can switch to software rendering:
```
Select option 6 (Fix Common Issues) → 2 (GPU/Graphics issues)
```

### Container won't start
```bash
sudo systemctl daemon-reload
sudo systemctl restart waydroid-container
```

### Complete reset
```
Select option 6 (Fix Common Issues) → 4 (Reset all settings)
Then reinitialize with option 2
```

## 🎨 Color Codes

The script uses colored output for better readability:
- 🟢 **Green**: Success messages
- 🔴 **Red**: Errors and warnings
- 🟡 **Yellow**: Information and prompts
- 🔵 **Blue**: Section headers

## ⚙️ System Requirements

- **Minimum RAM**: 2GB (4GB recommended)
- **Disk Space**: 2GB for GAPPS, 1GB for VANILLA
- **CPU**: Dual-core or better
- **Kernel**: 5.10 or later recommended
- **Virtualization**: KVM support preferred

## 📝 Notes

- The script checks for internet connectivity before downloading
- Always backup your data before using the reset option
- Some features may require additional system configuration
- GPU acceleration works best with compatible drivers
- The script will prompt for confirmation on destructive operations

## 🔗 Resources

- **Official Waydroid**: https://waydro.id
- **GitHub**: https://github.com/waydroid/waydroid
- **Documentation**: https://docs.waydro.id

## 📄 License

This script is provided as-is for use with Waydroid on Debian systems.

## 👥 Author

Waydroid Installer

**Version**: 1.2

---

**Last Updated**: January 2026

For issues and support, visit the [Waydroid documentation](https://docs.waydro.id) or the official [Waydroid GitHub repository](https://github.com/waydroid/waydroid).
