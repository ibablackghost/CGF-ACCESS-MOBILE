#!/bin/bash
set -euo pipefail

# Vercel n'a pas Flutter. On le clone, puis on compile la version web.
if [ ! -x flutter/bin/flutter ]; then
  git clone https://github.com/flutter/flutter.git --depth 1 -b stable flutter
fi

flutter/bin/flutter config --no-analytics --enable-web
flutter/bin/flutter pub get
flutter/bin/flutter build web --release --base-href / --no-web-resources-cdn

test -f build/web/index.html
test -f build/web/main.dart.js
