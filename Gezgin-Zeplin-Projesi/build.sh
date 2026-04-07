#!/bin/bash
echo "Building Gezgin Zeplin Project..."

# Create output directory if it doesn't exist
mkdir -p out

# Set JavaFX path (adjust this path according to your system)
JAVAFX_PATH="/usr/share/openjfx/lib"

# Check if JavaFX is available
if [ ! -d "$JAVAFX_PATH" ]; then
    echo "JavaFX not found at $JAVAFX_PATH"
    echo "Please install JavaFX or adjust the JAVAFX_PATH variable"
    exit 1
fi

echo "Compiling Java files..."
javac --module-path "$JAVAFX_PATH" --add-modules javafx.controls,javafx.fxml -d out -cp src src/module-info.java src/node/*.java src/gui/*.java

if [ $? -eq 0 ]; then
    echo "Build successful!"
    echo "Run the application with: ./run.sh"
else
    echo "Build failed!"
    exit 1
fi
