#!/bin/bash

echo "🚀 Building Nano Clock for all platforms..."
echo "=============================================="

# Create releases directory
mkdir -p releases
rm -rf releases/*

# Function to build for a specific target
build_target() {
    local target=$1
    local platform_name=$2
    local extension=$3
    
    echo "🔨 Building for $platform_name ($target)..."
    
    # Build the project
    if cargo build --release --target $target; then
        # Create platform-specific directory
        local release_dir="releases/nano-clock-$platform_name"
        mkdir -p "$release_dir"
        
        # Copy the binary
        local binary_name="nano-clock$extension"
        if [ -f "target/$target/release/$binary_name" ]; then
            cp "target/$target/release/$binary_name" "$release_dir/"
            echo "✅ Built successfully: $release_dir/$binary_name"
        else
            echo "❌ Binary not found for $target"
            return 1
        fi
        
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
        else
            tar -czf "nano-clock-$platform_name.tar.gz" "nano-clock-$platform_name/"
        fi
        cd ..
        
        echo "📦 Created release: releases/nano-clock-$platform_name.tar.gz"
    else
        echo "❌ Build failed for $target"
        return 1
    fi
}

# Build for all platforms
echo ""
echo "📱 Building for Apple Silicon (M1/M2)..."
build_target "aarch64-apple-darwin" "macos-arm64" ""

echo ""
echo "🍎 Building for Intel Mac..."
build_target "x86_64-apple-darwin" "macos-x86_64" ""

echo ""
echo "🐧 Building for Linux x86_64..."
build_target "x86_64-unknown-linux-gnu" "linux-x86_64" ""

echo ""
echo "🐧 Building for Linux ARM64..."
build_target "aarch64-unknown-linux-gnu" "linux-arm64" ""

echo ""
echo "🪟 Building for Windows x86_64..."
build_target "x86_64-pc-windows-gnu" "windows-x86_64" ".exe"

echo ""
echo "🎯 Build Summary:"
echo "=================="
ls -la releases/*.tar.gz releases/*.zip 2>/dev/null | while read line; do
    echo "📦 $line"
done

echo ""
echo "✅ All builds completed!"
echo "📁 Releases are in the 'releases' directory"
echo ""
echo "Next steps:"
echo "1. Test the binaries on each platform"
echo "2. Create GitHub releases with these files"
echo "3. Update the main README with download links"
