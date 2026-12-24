#!/bin/bash
set -euo pipefail

# Même version que le poste de développement. Le canal stable actuel
# (3.44+) refuse lucide_icons 0.257.0, qui étend IconData.
FLUTTER_VERSION=3.41.4

if [ ! -x flutter/bin/flutter ]; then
  git clone https://github.com/flutter/flutter.git --depth 1 -b "$FLUTTER_VERSION" flutter
fi

flutter/bin/flutter config --no-analytics --enable-web
flutter/bin/flutter pub get
flutter/bin/flutter build web --release --base-href / --no-web-resources-cdn

test -f build/web/index.html
test -f build/web/main.dart.js
