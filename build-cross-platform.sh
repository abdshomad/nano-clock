#!/bin/bash

set -e  # Exit on any error

echo "🚀 Cross-Platform Build Script for Nano Clock"
echo "================================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to install toolchain
install_toolchain() {
    local target=$1
    local toolchain_name=$2
    
    print_status "Installing toolchain for $target..."
    
    if ! command_exists "$toolchain_name"; then
        print_warning "$toolchain_name not found. Attempting to install..."
        
        case "$(uname -s)" in
            Darwin*)  # macOS
                if command_exists "brew"; then
                    case "$target" in
                        *windows*)
                            print_status "Installing MinGW-w64 via Homebrew..."
                            brew install mingw-w64
                            ;;
                        *linux*)
                            print_status "Installing cross-compilation tools via Homebrew..."
                            brew install FiloSottile/musl-cross/musl-cross
                            ;;
                    esac
                else
                    print_error "Homebrew not found. Please install Homebrew first: https://brew.sh/"
                    return 1
                fi
                ;;
            Linux*)   # Linux
                case "$target" in
                    *windows*)
                        print_status "Installing MinGW-w64..."
                        sudo apt-get update && sudo apt-get install -y mingw-w64
                        ;;
                    *linux*)
                        print_status "Installing cross-compilation tools..."
                        sudo apt-get update && sudo apt-get install -y gcc-multilib
                        ;;
                esac
                ;;
            *) 
                print_error "Unsupported operating system: $(uname -s)"
                return 1
                ;;
        esac
    else
        print_success "$toolchain_name already installed"
    fi
}

# Function to build for a specific target
build_target() {
    local target=$1
    local platform_name=$2
    local extension=$3
    local toolchain_name=$4
    
    print_status "Building for $platform_name ($target)..."
    
    # Install toolchain if needed
    if ! install_toolchain "$target" "$toolchain_name"; then
        print_error "Failed to install toolchain for $target"
        return 1
    fi
    
    # Set environment variables for cross-compilation
    case "$target" in
        *windows*)
            export CC_x86_64_pc_windows_gnu=x86_64-w64-mingw32-gcc
            export AR_x86_64_pc_windows_gnu=x86_64-w64-mingw32-ar
            export CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER=x86_64-w64-mingw32-gcc
            ;;
        *linux*)
            export CC_x86_64_unknown_linux_gnu=x86_64-linux-gnu-gcc
            export AR_x86_64_unknown_linux_gnu=x86_64-linux-gnu-ar
            export CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_LINKER=x86_64-linux-gnu-gcc
            ;;
    esac
    
    # Build the project
    if cargo build --release --target "$target"; then
        # Create platform-specific directory
        local release_dir="releases/nano-clock-$platform_name"
        mkdir -p "$release_dir"
        
        # Copy the binary
        local binary_name="nano-clock$extension"
        if [ -f "target/$target/release/$binary_name" ]; then
            cp "target/$target/release/$binary_name" "$release_dir/"
            print_success "Built successfully: $release_dir/$binary_name"
            
            # Copy additional files
            cp README.md "$release_dir/"
            cp run-clock.sh "$release_dir/"
            
            # Create platform-specific README
            cat > "$release_dir/PLATFORM.md" << EOF
# Nano Clock - $platform_name

This release is built for $platform_name.

## Installation
1. Extract the archive
2. Run the binary: \`./nano-clock\`

## Features
- Drag & Drop positioning
- Snap to corners
- Auto-sizing
- Transparent background
- Always on top
- 5 color schemes

## Requirements
- $platform_name compatible system
- No additional dependencies required
EOF
            
            # Create archive
            cd releases
            if [[ "$platform_name" == *"Windows"* ]]; then
                zip -r "nano-clock-$platform_name.zip" "nano-clock-$platform_name/"
                print_success "Created release: releases/nano-clock-$platform_name.zip"
            else
                tar -czf "nano-clock-$platform_name.tar.gz" "nano-clock-$platform_name/"
                print_success "Created release: releases/nano-clock-$platform_name.tar.gz"
            fi
            cd ..
            
            return 0
        else
            print_error "Binary not found for $target"
            return 1
        fi
    else
        print_error "Build failed for $target"
        return 1
    fi
}

# Main build process
main() {
    # Create releases directory
    mkdir -p releases
    rm -rf releases/*
    
    print_status "Starting cross-platform build process..."
    
    # Build for all platforms
    local success_count=0
    local total_count=0
    
    echo ""
    print_status "Building for Linux x86_64..."
    if build_target "x86_64-unknown-linux-gnu" "linux-x86_64" "" "x86_64-linux-gnu-gcc"; then
        ((success_count++))
    fi
    ((total_count++))
    
    echo ""
    print_status "Building for Linux ARM64..."
    if build_target "aarch64-unknown-linux-gnu" "linux-arm64" "" "aarch64-linux-gnu-gcc"; then
        ((success_count++))
    fi
    ((total_count++))
    
    echo ""
    print_status "Building for Windows x86_64..."
    if build_target "x86_64-pc-windows-gnu" "windows-x86_64" ".exe" "x86_64-w64-mingw32-gcc"; then
        ((success_count++))
    fi
    ((total_count++))
    
    echo ""
    print_status "Building for Apple Silicon (M1/M2)..."
    if build_target "aarch64-apple-darwin" "macos-arm64" "" ""; then
        ((success_count++))
    fi
    ((total_count++))
    
    echo ""
    print_status "Building for Intel Mac..."
    if build_target "x86_64-apple-darwin" "macos-x86_64" "" ""; then
        ((success_count++))
    fi
    ((total_count++))
    
    echo ""
    echo "🎯 Build Summary:"
    echo "=================="
    echo "✅ Successful builds: $success_count/$total_count"
    
    # List created releases
    if [ -d "releases" ] && [ "$(ls -A releases)" ]; then
        echo ""
        print_status "Created releases:"
        ls -la releases/*.tar.gz releases/*.zip 2>/dev/null | while read line; do
            echo "📦 $line"
        done
    fi
    
    echo ""
    if [ $success_count -eq $total_count ]; then
        print_success "All builds completed successfully!"
    else
        print_warning "Some builds failed. Check the output above for details."
    fi
    
    echo ""
    print_status "Next steps:"
    echo "1. Test the binaries on each platform"
    echo "2. Create GitHub releases with these files"
    echo "3. Update the main README with download links"
}

# Run the main function
main "$@"
