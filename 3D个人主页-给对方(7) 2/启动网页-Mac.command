#!/bin/bash
# 3D Portfolio - local preview for macOS
# Double-click this file. If macOS says "cannot be executed", run in Terminal:
#   chmod +x "启动网页-Mac.command" && ./"启动网页-Mac.command"

cd "$(dirname "$0")" || exit 1
PORT=8080

if command -v python3 >/dev/null 2>&1; then
  ( sleep 1; open "http://localhost:$PORT/" ) &
  echo "Serving on http://localhost:$PORT/  (press Ctrl+C to stop)"
  exec python3 -m http.server "$PORT" --directory dist
elif command -v ruby >/dev/null 2>&1; then
  ( sleep 1; open "http://localhost:$PORT/" ) &
  echo "Serving on http://localhost:$PORT/  (press Ctrl+C to stop)"
  exec ruby -run -e httpd dist -p "$PORT"
else
  echo "python3 / ruby not found."
  echo "Please install Python 3 (https://www.python.org/downloads/) and try again."
  read -r -p "Press Enter to close..."
fi
