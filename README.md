# Nano Clock

A sleek, borderless nano clock application written in Rust with a transparent background, always-on-top functionality, and configurable color schemes.

## Features

- **Nano Design**: Compact borderless window with auto-sizing
- **Always On Top**: Clock window stays above all other applications
- **Borderless Window**: No title bar, no borders, no window controls
- **Auto-sizing**: Width and height automatically adjust to text content
- **Close Button**: [x] button on the right side to close the application
- **Transparent Background**: Clean, transparent background that blends with your desktop
- **Configurable Color Schemes**: 5 different color schemes inspired by classic digital displays
- **Real-time Updates**: Updates every 100ms for smooth second counting
- **Compact Controls**: Minimal interface with emoji buttons
- **Smart Layout**: Content is automatically centered and sized appropriately

## Color Schemes

1. **🟢 Classic Green** - Green text on transparent background (default)
2. **🔵 Blue/Cyan** - Cyan text on blue background
3. **🟠 Orange/Red** - Red text on yellow background
4. **⚪ White/Black** - Black text on white background
5. **🟢 Green/Dark** - Light green text on dark green background

## 🚀 Quick Start

### Download Pre-built Binaries (Recommended)

**Latest Release: v1.0.0**

#### macOS (Apple Silicon M1/M2)
```bash
curl -L -o nano-clock-macos-arm64.tar.gz "https://github.com/abdshomad/nano-clock/releases/download/v1.0.0/nano-clock-macos-arm64.tar.gz"
tar -xzf nano-clock-macos-arm64.tar.gz
cd nano-clock-macos-arm64
./nano-clock
```

#### macOS (Intel)
```bash
curl -L -o nano-clock-macos-x86_64.tar.gz "https://github.com/abdshomad/nano-clock/releases/download/v1.0.0/nano-clock-macos-x86_64.tar.gz"
tar -xzf nano-clock-macos-x86_64.tar.gz
cd nano-clock-macos-x86_64
./nano-clock
```

### Build from Source

1. Make sure you have Rust installed on your system
2. Clone or download this project
3. Navigate to the project directory

## Building and Running

```bash
# Build the project
cargo build --release

# Run the clock
cargo run --release

# Or use the convenience script
./run-clock.sh
```

## Controls

- **🟢🔵🟠⚪🟢** - Color scheme selection buttons
- **⚙️** - Show/hide detailed settings panel
- **[x]** - Close button on the right side to exit the application
- **Drag & Drop** - Click and drag anywhere on the clock to move it
- **↖️↗️↙️↘️** - Snap to corner buttons (Top Left, Top Right, Bottom Left, Bottom Right)
- The clock updates automatically every 100ms

## macOS Permissions

For the always-on-top functionality to work properly on macOS, you may need to grant accessibility permissions:

1. Go to **System Preferences** → **Security & Privacy** → **Privacy**
2. Select **Accessibility** from the left sidebar
3. Click the lock icon to make changes
4. Add your terminal application (Terminal.app, iTerm2, etc.) to the list
5. Restart the nano-clock application

## Requirements

- Rust 1.70 or later
- Operating system with GUI support (Windows, macOS, Linux)
- OpenGL support for rendering
- macOS: Accessibility permissions for always-on-top (optional)

## Technical Details

- Built with Rust and the `eframe` (egui) framework for cross-platform GUI
- Uses `chrono` for time handling
- Implements a custom color scheme system with transparent backgrounds
- Borderless window with transparency support
- Fixed size (100×600 pixels) for consistent nano appearance
- Always-on-top functionality for persistent visibility

## Screenshot

The application displays as a sleek, vertical nano clock:
- **Size**: 100×600 pixels
- **Layout**: Time centered vertically, color scheme at bottom
- **Controls**: Compact emoji buttons at the very bottom
- **Style**: Borderless, transparent, always on top
- **Updates**: Smooth real-time updates every 100ms

## 📦 Releases

### Current Release: v1.0.0
- **macOS ARM64**: [Download](https://github.com/abdshomad/nano-clock/releases/download/v1.0.0/nano-clock-macos-arm64.tar.gz) (2.2 MB)
- **macOS Intel**: [Download](https://github.com/abdshomad/nano-clock/releases/download/v1.0.0/nano-clock-macos-x86_64.tar.gz) (2.3 MB)

### Release Notes
- [v1.0.0 Release Notes](RELEASE_NOTES_v1.0.0.md)
- [All Releases](https://github.com/abdshomad/nano-clock/releases)

## 🔮 Development

This is a nano-sized implementation that can be extended with:
- More color schemes
- Different time formats
- Date display
- Alarm functionality
- Custom styling options
- System tray integration
- Position memory
- Multiple clock instances
- Linux and Windows support
