# Nano Clock v1.0.0 Release Notes

## 🎉 What's New

Nano Clock is a lightweight, always-on-top digital clock application built with Rust and egui. This release introduces a modern GUI interface with advanced positioning features.

## ✨ Features

### Core Functionality
- **Digital Clock Display**: Real-time clock showing HH:MM:SS format
- **Always On Top**: Window stays visible above other applications
- **Transparent Background**: Clean, modern appearance
- **Borderless Design**: No window decorations for a sleek look

### Advanced Positioning
- **Drag & Drop**: Click and drag to move the clock anywhere on screen
- **Snap to Corners**: Quick positioning with corner snap buttons
  - ↖️ Top-Left
  - ↗️ Top-Right  
  - ↙️ Bottom-Left
  - ↘️ Bottom-Right
- **Auto-sizing**: Window automatically adjusts to content size

### Customization
- **5 Color Schemes**: Choose from different color combinations
  - Classic (White on Black)
  - Green (Green on Black)
  - Blue (Blue on Black)
  - Red (Red on Black)
  - Yellow (Yellow on Black)
- **Easy Controls**: Simple interface for changing colors and positioning

### User Experience
- **Close Button**: Easy-to-find [x] button in top-right corner
- **Responsive Design**: Smooth animations and intuitive controls
- **Cross-platform**: Available for macOS (Intel & Apple Silicon)

## 🚀 Installation

### macOS (Apple Silicon M1/M2)
```bash
# Download and extract
curl -L -o nano-clock-macos-arm64.tar.gz "https://github.com/abdshomad/nano-clock/releases/download/v1.0.0/nano-clock-macos-arm64.tar.gz"
tar -xzf nano-clock-macos-arm64.tar.gz
cd nano-clock-macos-arm64

# Run the application
./nano-clock
```

### macOS (Intel)
```bash
# Download and extract
curl -L -o nano-clock-macos-x86_64.tar.gz "https://github.com/abdshomad/nano-clock/releases/download/v1.0.0/nano-clock-macos-x86_64.tar.gz"
tar -xzf nano-clock-macos-x86_64.tar.gz
cd nano-clock-macos-x86_64

# Run the application
./nano-clock
```

## 🔧 System Requirements

- **macOS**: 10.15 (Catalina) or later
- **Permissions**: May require accessibility permissions for "Always on Top" feature
- **Dependencies**: None - completely self-contained

## 🎮 Controls

### Mouse Controls
- **Left Click + Drag**: Move the clock window
- **Click Corner Buttons**: Snap to screen corners
- **Click [x] Button**: Close the application

### Keyboard Controls
- **Spacebar**: Cycle through color schemes
- **Escape**: Close the application

## 🐛 Known Issues

- Linux and Windows builds are not yet available due to cross-compilation toolchain requirements
- Drag and drop functionality may require accessibility permissions on macOS

## 🔮 Future Plans

- Linux and Windows support
- Additional color schemes
- Customizable fonts and sizes
- System tray integration
- Multiple timezone support

## 📝 Technical Details

- **Language**: Rust
- **GUI Framework**: egui (eframe)
- **Time Library**: chrono
- **Build System**: Cargo
- **License**: MIT

## 🤝 Contributing

Contributions are welcome! Please feel free to submit issues, feature requests, or pull requests.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

---

**Download**: [GitHub Releases](https://github.com/abdshomad/nano-clock/releases/tag/v1.0.0)
**Source Code**: [GitHub Repository](https://github.com/abdshomad/nano-clock)
**Issues**: [GitHub Issues](https://github.com/abdshomad/nano-clock/issues)
