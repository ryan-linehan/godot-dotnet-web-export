#!/bin/bash
set -e

GODOT=/opt/godot/bin/godot
TEMPLATES_SRC=/opt/godot/templates
PROJECT_DIR=/project
OUTPUT_DIR="${OUTPUT_DIR:-/project/build/web}"

# Determine the export template version string from the editor binary
VERSION_STRING=$("$GODOT" --headless --quit --version 2>/dev/null || true)
# Extract version and status (e.g., "4.6.1.stable" from "4.6.1.stable.mono.web_export.<hash>")
TEMPLATE_VERSION=$(echo "$VERSION_STRING" | grep -oP '^\d+\.\d+\.\d+\.[^.]+')

if [ -z "$TEMPLATE_VERSION" ]; then
    echo "Error: Could not determine Godot version from editor binary."
    echo "Raw version output: $VERSION_STRING"
    exit 1
fi

TEMPLATE_DIR="$HOME/.local/share/godot/export_templates/${TEMPLATE_VERSION}.mono"

# Install export templates if not already present
if [ ! -d "$TEMPLATE_DIR" ]; then
    echo "Installing export templates to $TEMPLATE_DIR..."
    mkdir -p "$TEMPLATE_DIR"
    cp "$TEMPLATES_SRC/web_release.zip" "$TEMPLATE_DIR/"
    cp "$TEMPLATES_SRC/web_debug.zip" "$TEMPLATE_DIR/"
fi

# Verify project exists
if [ ! -f "$PROJECT_DIR/project.godot" ]; then
    echo "Error: No project.godot found in $PROJECT_DIR"
    echo "Mount your Godot project with: docker run --rm -v \"\$(pwd):/project\" <image>"
    exit 1
fi

# Restore .NET dependencies
echo "Restoring .NET dependencies..."
dotnet restore "$PROJECT_DIR" || true

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Determine export preset
PRESET="${EXPORT_PRESET:-Web}"

echo "Exporting project with preset '$PRESET'..."
echo "Output directory: $OUTPUT_DIR"

# Run the export
"$GODOT" --headless --quit --export-release "$PRESET" "$OUTPUT_DIR/index.html" 2>&1

echo "Export complete! Files written to $OUTPUT_DIR"
