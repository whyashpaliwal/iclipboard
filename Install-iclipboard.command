#!/bin/bash
clear
echo "===================================================="
echo "          Installing iclipboard to Applications     "
echo "===================================================="

APP_NAME="iclipboard.app"
SOURCE_DIR="$(dirname "$0")"

if [ ! -d "$SOURCE_DIR/$APP_NAME" ]; then
    echo "❌ Error: $APP_NAME not found in this folder."
    exit 1
fi

echo "📦 Copying $APP_NAME to /Applications..."
rm -rf "/Applications/$APP_NAME"
cp -R "$SOURCE_DIR/$APP_NAME" "/Applications/"

echo "🔓 Clearing macOS quarantine attributes..."
xattr -cr "/Applications/$APP_NAME"

echo "🚀 Launching iclipboard..."
open "/Applications/$APP_NAME"

echo "===================================================="
echo "       ✨ Installation Complete & Ready! ✨          "
echo "===================================================="
sleep 2
exit 0
