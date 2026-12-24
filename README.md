# WhatsApp Web Terminal Connector

A terminal launcher for WhatsApp Web device linking. It displays the pairing QR in the terminal and stores the browser authentication session locally so subsequent launches can reuse it.

## One-command install and connect (Linux)

Review the installer before running it. This single command downloads and runs the installer; after installation it immediately starts WhatsApp Web and displays the QR:

```bash
curl -fsSL https://raw.githubusercontent.com/LiveMedia48/WhatsApp-Web/main/install.sh -o install-whatsapp-connect.sh && bash install-whatsapp-connect.sh
```

After the first installation, reconnect at any time with:

```bash
whatsapp-connect connect
```

On your phone open WhatsApp > Settings (or Menu) > Linked devices > Link a device, then scan the QR displayed in the terminal. Keep the terminal process running.

## Commands

- `whatsapp-connect connect` — start or resume the local WhatsApp Web session.
- `whatsapp-connect status` — check whether local session files exist (does not prove the account is currently online).
- `whatsapp-connect logout` — remove this computer's saved session after confirmation.
- `whatsapp-connect help` — show usage.

## Requirements

- A Bash-based Linux terminal and internet access.
- The installer attempts to install Git and Node.js/npm through apt, dnf, pacman, zypper, apk, or Termux `pkg`; it may request administrator permission.
- Node.js 18 or newer is required.
- Puppeteer/Chromium runtime support depends on the distribution. Some minimal Linux installations may need additional system libraries.
- Termux support is experimental and is not guaranteed because Chromium/Puppeteer availability depends on the device and build.

## Security and limitations

- This project uses **whatsapp-web.js**, an unofficial third-party client that automates WhatsApp Web; it is not an official WhatsApp product or WhatsApp Business Platform integration. Use may be restricted by WhatsApp and could result in account limitations. Use at your own risk.
- QR codes and the local session directory are account credentials. Never share screenshots of the QR, session files, or the `~/.whatsapp-web-terminal` directory. Anyone with session data may be able to access the linked account.
- A QR is required for first-time device linking, and may be required again if the session expires or is revoked. No tool can safely bypass WhatsApp's device-linking approval.
- The terminal must remain running to keep this client connected. This utility does not guarantee background reconnection or uninterrupted availability.
- This utility focuses on linking and connection status; it is not a message-sending or bulk-messaging tool.

## Uninstall

```bash
rm -f ~/.local/bin/whatsapp-connect
rm -rf ~/.local/share/whatsapp-web-terminal ~/.whatsapp-web-terminal
```

## License

MIT
