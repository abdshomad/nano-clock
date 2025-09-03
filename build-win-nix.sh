#!/bin/bash

set -e  # Exit on any error

echo "🐧🪟 Building Nano Clock for Windows and Linux"
echo "================================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Check if we're on macOS
if [[ "$(uname -s)" != "Darwin" ]]; then
    print_error "This script is designed for macOS. Please run on macOS or modify for your system."
    exit 1
fi

# Check if Homebrew is installed
if ! command -v brew >/dev/null 2>&1; then
    print_error "Homebrew not found. Please install Homebrew first: https://brew.sh/"
    exit 1
fi

# Install required toolchains
install_toolchains() {
    print_status "Installing cross-compilation toolchains..."
    
    # Install MinGW-w64 for Windows builds
    if ! command -v x86_64-w64-mingw32-gcc >/dev/null 2>&1; then
        print_status "Installing MinGW-w64 for Windows builds..."
        brew install mingw-w64
    else
        print_success "MinGW-w64 already installed"
    fi
    
    # Install musl-cross for Linux builds
    if ! command -v x86_64-linux-musl-gcc >/dev/null 2>&1; then
        print_status "Installing musl-cross for Linux builds..."
        brew install FiloSottile/musl-cross/musl-cross
    else
        print_success "musl-cross already installed"
    fi
}

# Build for Windows
build_windows() {
    print_status "Building for Windows x86_64..."
    
    # Set environment variables for Windows cross-compilation
    export CC_x86_64_pc_windows_gnu=x86_64-w64-mingw32-gcc
    export AR_x86_64_pc_windows_gnu=x86_64-w64-mingw32-ar
    export CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER=x86_64-w64-mingw32-gcc
    
    if cargo build --release --target x86_64-pc-windows-gnu; then
        print_success "Windows build completed successfully!"
        return 0
    else
        print_error "Windows build failed"
        return 1
    fi
}

# Build for Linux
build_linux() {
    print_status "Building for Linux x86_64..."
    
    # Set environment variables for Linux cross-compilation
    export CC_x86_64_unknown_linux_gnu=x86_64-linux-musl-gcc
    export AR_x86_64_unknown_linux_gnu=x86_64-linux-musl-ar
    export CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_LINKER=x86_64-linux-musl-gcc
    
    if cargo build --release --target x86_64-unknown-linux-gnu; then
        print_success "Linux build completed successfully!"
        return 0
    else
        print_error "Linux build failed"
        return 1
    fi
}

# Create release packages
create_releases() {
    print_status "Creating release packages..."
    
    mkdir -p releases
    
    # Windows release
    if [ -f "target/x86_64-pc-windows-gnu/release/nano-clock.exe" ]; then
        local win_dir="releases/nano-clock-windows-x86_64"
        mkdir -p "$win_dir"
        cp "target/x86_64-pc-windows-gnu/release/nano-clock.exe" "$win_dir/"
        cp README.md "$win_dir/"
        
        cd releases
        zip -r "nano-clock-windows-x86_64.zip" "nano-clock-windows-x86_64/"
        cd ..
        print_success "Created Windows release: nano-clock-windows-x86_64.zip"
    fi
    
    # Linux release
    if [ -f "target/x86_64-unknown-linux-gnu/release/nano-clock" ]; then
        local linux_dir="releases/nano-clock-linux-x86_64"
        mkdir -p "$linux_dir"
        cp "target/x86_64-unknown-linux-gnu/release/nano-clock" "$linux_dir/"
        cp README.md "$linux_dir/"
        
        cd releases
        tar -czf "nano-clock-linux-x86_64.tar.gz" "nano-clock-linux-x86_64/"
        cd ..
        print_success "Created Linux release: nano-clock-linux-x86_64.tar.gz"
    fi
}

# Main execution
main() {
    print_status "Starting Windows and Linux build process..."
    
    # Install toolchains
    install_toolchains
    
    echo ""
    print_status "Building targets..."
    
    local success_count=0
    local total_count=0
    
    # Build Windows
    if build_windows; then
        ((success_count++))
    fi
    ((total_count++))
    
    # Build Linux
    if build_linux; then
        ((success_count++))
    fi
    ((total_count++))
    
    echo ""
    echo "🎯 Build Summary:"
    echo "=================="
    echo "✅ Successful builds: $success_count/$total_count"
    
    if [ $success_count -gt 0 ]; then
        echo ""
        create_releases
        print_success "Build process completed! Check the releases/ directory."
    else
        print_error "No builds were successful. Check the error messages above."
    fi
}

# Run the main function
main "$@"
