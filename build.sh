#!/bin/bash

# Script de build para Parallels Clone

echo "Compilando Parallels Clone..."

# Verificar que estamos en macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "Error: Este script solo funciona en macOS"
    exit 1
fi

# Abrir el proyecto en Xcode
if [ -d "ParallelsClone" ]; then
    echo "Abriendo proyecto en Xcode..."
    open ParallelsClone/ParallelsClone.xcodeproj
else
    echo "Error: No se encuentra la carpeta ParallelsClone"
    echo "Ejecuta primero: ./setup_macos_project.sh"
    exit 1
fi

echo "Listo. Compila y ejecuta desde Xcode."