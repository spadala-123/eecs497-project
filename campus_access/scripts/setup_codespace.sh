#!/usr/bin/env bash
set -euo pipefail
# Install the official Flutter SDK only. No application repository is copied.
if [ ! -d "$HOME/flutter" ]; then
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$HOME/flutter"
fi
export PATH="$HOME/flutter/bin:$PATH"
if ! grep -q 'flutter/bin' "$HOME/.bashrc"; then
  echo 'export PATH="$HOME/flutter/bin:$PATH"' >> "$HOME/.bashrc"
fi
flutter config --enable-web
flutter pub get
