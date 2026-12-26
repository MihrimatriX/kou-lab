#!/bin/bash
# JDK 17+ ve Maven gerekir.
cd "$(dirname "$0")" && mvn -q clean compile exec:java
