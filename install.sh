#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/LiveMedia48/WhatsApp-Web.git"
INSTALL_DIR="${HOME}/.local/share/whatsapp-web-terminal"
BIN_DIR="${HOME}/.local/bin"

have_sudo() { command -v sudo >/dev/null 2>&1; }
as_root() {
  if [ "$(id -u)" -eq 0 ]; then "$@"
  elif have_sudo; then sudo "$@"
  else echo "Install prerequisites as root: $*" >&2; exit 1
  fi
}
install_prerequisites() {
  if command -v git >/dev/null 2>&1 && command -v node >/dev/null 2>&1 && command -v npm >/dev/null 2>&1; then return; fi
  echo "Installing Git and Node.js prerequisites..."
  if command -v apt-get >/dev/null 2>&1; then
    as_root apt-get update
    as_root apt-get install -y git nodejs npm
  elif command -v dnf >/dev/null 2>&1; then
    as_root dnf install -y git nodejs npm
  elif command -v pacman >/dev/null 2>&1; then
    as_root pacman -Sy --needed --noconfirm git nodejs npm
  elif command -v zypper >/dev/null 2>&1; then
    as_root zypper --non-interactive install git nodejs npm
  elif command -v apk >/dev/null 2>&1; then
    as_root apk add git nodejs npm
  elif command -v pkg >/dev/null 2>&1; then
    pkg install -y git nodejs-lts
  else
    echo "Unsupported package manager. Install Git and Node.js 18+ with npm, then rerun." >&2
    exit 1
  fi
}
install_prerequisites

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
echo "Starting WhatsApp Web. Scan the QR shown in this terminal."
exec "$BIN_DIR/whatsapp-connect" connect
