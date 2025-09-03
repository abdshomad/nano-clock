#!/bin/bash

echo "Starting Nano Clock..."
echo "Building and running the borderless nano clock application..."

# Build the project
cargo build --release

# Check if build was successful
if [ $? -eq 0 ]; then
    echo "Build successful! Starting nano clock..."
    echo "Features:"
    echo "- Borderless window (100×600 px)"
    echo "- Always on top"
    echo "- Transparent background"
    echo "- 5 color schemes"
    echo "- Compact controls"
    echo ""
    echo "Note: On macOS, you may need to grant accessibility permissions"
    echo "for the always-on-top functionality to work properly."
    echo ""
    
    # Run the clock
    ./target/release/nano-clock
else
    echo "Build failed! Please check for errors."
    exit 1
fi
