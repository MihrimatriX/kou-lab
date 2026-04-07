#!/bin/bash
echo "Running Gezgin Zeplin Application..."

# Set JavaFX path (adjust this path according to your system)
JAVAFX_PATH="/usr/share/openjfx/lib"

java --module-path "$JAVAFX_PATH" --add-modules javafx.controls,javafx.fxml -cp out gui.MainObject
