#!/usr/bin/env bash
set -euo pipefail

PREFIX="${PREFIX:-$HOME/.local}"
BINDIR="$PREFIX/bin"
mkdir -p "$BINDIR"

cp bin/chatgpt-agent "$BINDIR/chatgpt-agent"
cp bin/agent-compress "$BINDIR/agent-compress"
cp bin/agent-reset-context "$BINDIR/agent-reset-context"
cp bin/agent-scout "$BINDIR/agent-scout"
cp bin/agent-pipeline "$BINDIR/agent-pipeline"
chmod +x "$BINDIR/chatgpt-agent" "$BINDIR/agent-compress" "$BINDIR/agent-reset-context" "$BINDIR/agent-scout" "$BINDIR/agent-pipeline"

echo "Installed to $BINDIR"
echo
if ! printf '%s' "$PATH" | grep -q "$BINDIR"; then
  echo "Add this to your shell profile:"
  echo "  export PATH=\"$BINDIR:\$PATH\""
fi

echo "Try: chatgpt-agent version"
