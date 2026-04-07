#!/bin/bash
set -e
cd "$(dirname "$0")"
echo "Smurf Maze (LWJGL native'ler target/natives içine açılır)..."
mvn -q compile exec:java
