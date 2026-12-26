#!/bin/bash
# JDK 25 ve Maven gerekir; JavaFX, Maven ile iner.
cd "$(dirname "$0")" && mvn -q compile javafx:run
