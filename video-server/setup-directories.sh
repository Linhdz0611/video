#!/bin/bash
# Script to initialize required directories for video-server

echo "==================================="
echo "Video Server - Directory Setup"
echo "==================================="

# Get the webapp directory
WEBAPP_DIR="e:/PBL4_3/video-server/src/main/webapp"

if [ ! -d "$WEBAPP_DIR" ]; then
    echo "ERROR: Webapp directory not found: $WEBAPP_DIR"
    exit 1
fi

echo "Webapp directory: $WEBAPP_DIR"
echo ""

# Create directories
DIRS=(
    "uploads"
    "uploads/originals"
    "uploads/processed"
    "uploads/processed/144p"
    "uploads/processed/360p"
    "uploads/processed/720p"
    "uploads/thumbnails"
)

echo "Creating directories..."
for dir in "${DIRS[@]}"; do
    FULL_PATH="$WEBAPP_DIR/$dir"
    if [ -d "$FULL_PATH" ]; then
        echo "  ✓ Already exists: $dir"
    else
        mkdir -p "$FULL_PATH"
        if [ $? -eq 0 ]; then
            echo "  ✓ Created: $dir"
        else
            echo "  ✗ Failed to create: $dir"
        fi
    fi
done

echo ""
echo "Checking permissions..."
for dir in "${DIRS[@]}"; do
    FULL_PATH="$WEBAPP_DIR/$dir"
    if [ -w "$FULL_PATH" ]; then
        echo "  ✓ Writable: $dir"
    else
        echo "  ✗ Not writable: $dir"
    fi
done

echo ""
echo "==================================="
echo "Setup complete!"
echo "==================================="
