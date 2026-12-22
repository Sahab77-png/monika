#!/bin/bash
set -e

echo "=== Installing Flutter SDK ==="

if ! command -v git &> /dev/null; then
    sudo apt-get update -qq
    sudo apt-get install -y -qq git
fi

if [ ! -d "/home/vscode/flutter" ]; then
    git clone https://github.com/flutter/flutter.git -b stable --depth 1 /home/vscode/flutter
else
    echo "Flutter already installed, skipping clone."
fi

export PATH="$PATH:/home/vscode/flutter/bin"

if ! grep -q "flutter/bin" /home/vscode/.bashrc; then
    echo 'export PATH="$PATH:/home/vscode/flutter/bin"' >> /home/vscode/.bashrc
fi

flutter --version
flutter config --no-analytics || true
flutter config --enable-web

echo "=== Running flutter doctor (warnings are OK) ==="
flutter doctor || true

echo "=== Setup complete ==="
