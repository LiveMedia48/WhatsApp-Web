#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/LiveMedia48/WhatsApp-Web.git"
INSTALL_DIR="${HOME}/.local/share/whatsapp-web-terminal"
BIN_DIR="${HOME}/.local/bin"

need() { command -v "$1" >/dev/null 2>&1 || { echo "Missing required command: $1"; exit 1; }; }
need git
need node
need npm

NODE_MAJOR="$(node -p 'Number(process.versions.node.split(".")[0])')"
if [ "$NODE_MAJOR" -lt 18 ]; then
  echo "Node.js 18 or newer is required. Current: $(node --version)"
  exit 1
fi

mkdir -p "$INSTALL_DIR" "$BIN_DIR"
if [ -d "$INSTALL_DIR/.git" ]; then
  git -C "$INSTALL_DIR" pull --ff-only
else
  git clone "$REPO_URL" "$INSTALL_DIR"
fi

cd "$INSTALL_DIR"
npm install --omit=dev
mkdir -p "$BIN_DIR"
cat > "$BIN_DIR/whatsapp-connect" <<EOF
#!/usr/bin/env bash
exec node "$INSTALL_DIR/src/cli.js" "\$@"
EOF
chmod +x "$BIN_DIR/whatsapp-connect"

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "Add this to your shell profile: export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac

echo
echo "Installation complete."
echo "Run: $BIN_DIR/whatsapp-connect connect"
if ! command -v whatsapp-connect >/dev/null 2>&1; then
  echo "If command is not found, open a new terminal or add $BIN_DIR to PATH."
fi
