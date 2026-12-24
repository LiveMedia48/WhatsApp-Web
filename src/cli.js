#!/usr/bin/env node
"use strict";

const { Client, LocalAuth } = require("whatsapp-web.js");
const qrcode = require("qrcode-terminal");
const fs = require("node:fs");
const path = require("node:path");
const os = require("node:os");
const readline = require("node:readline");

const DATA_DIR = process.env.WHATSAPP_SESSION_DIR || path.join(os.homedir(), ".whatsapp-web-terminal");
fs.mkdirSync(DATA_DIR, { recursive: true, mode: 0o700 });
try { fs.chmodSync(DATA_DIR, 0o700); } catch {}

const args = process.argv.slice(2);
const command = args[0] || "connect";

function help() {
  console.log(`
WhatsApp Web Terminal Connector
Usage:
  whatsapp-connect [connect|status|logout|help]

Commands:
  connect   Start WhatsApp Web linking; scan the QR shown below.
  status    Check whether a saved local session exists.
  logout    Remove this computer's saved local session.
  help      Show this help.

Session data stays on this computer in: ${DATA_DIR}
Never share the session folder or QR code with anyone.
`);
}

if (command === "help" || command === "--help" || command === "-h") {
  help();
  process.exit(0);
}

if (command === "status") {
  const authDir = path.join(DATA_DIR, "session-terminal");
  if (fs.existsSync(authDir)) console.log("A local WhatsApp Web session folder exists. Run 'whatsapp-connect connect' to verify/reconnect.");
  else console.log("No saved session found. Run 'whatsapp-connect connect' to link this device.");
  process.exit(0);
}

if (command === "logout") {
  const authDir = path.join(DATA_DIR, "session-terminal");
  if (!fs.existsSync(authDir)) {
    console.log("No saved session to remove.");
    process.exit(0);
  }
  const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
  rl.question("Remove this computer's saved WhatsApp session? [y/N] ", answer => {
    rl.close();
    if (/^y(es)?$/i.test(answer.trim())) {
      fs.rmSync(authDir, { recursive: true, force: true });
      console.log("Local session removed. This does not log out other linked devices.");
    } else console.log("Cancelled.");
  });
  process.exitCode = 0;
} else if (command !== "connect") {
  console.error("Unknown command. Run 'whatsapp-connect help'.");
  process.exit(2);
} else {
  let shuttingDown = false;
  const client = new Client({
    authStrategy: new LocalAuth({ clientId: "terminal", dataPath: DATA_DIR }),
    puppeteer: {
      headless: true,
      args: ["--no-sandbox", "--disable-setuid-sandbox", "--disable-dev-shm-usage"]
    },
    takeoverOnConflict: true,
    takeoverTimeoutMs: 0
  });

  client.on("qr", qr => {
    console.log("\nScan this QR from WhatsApp on your phone:");
    console.log("WhatsApp > Settings (or Menu) > Linked devices > Link a device\n");
    qrcode.generate(qr, { small: true });
    console.log("\nKeep this terminal open while linking. Do not share this QR.\n");
  });
  client.on("authenticated", () => console.log("Authentication received. Completing WhatsApp Web connection..."));
  client.on("ready", () => console.log("CONNECTED: WhatsApp Web is ready. Keep this process running."));
  client.on("auth_failure", message => {
    console.error("Authentication failed:", message);
    console.error("Try 'whatsapp-connect logout' and link again.");
  });
  client.on("disconnected", reason => console.log("Disconnected:", reason));
  client.on("loading_screen", (percent, message) => console.log(`Loading WhatsApp Web: ${percent}% ${message || ""}`));

  async function shutdown() {
    if (shuttingDown) return;
    shuttingDown = true;
    console.log("\nClosing WhatsApp Web client...");
    try { await client.destroy(); } catch {}
    process.exit(0);
  }
  process.on("SIGINT", shutdown);
  process.on("SIGTERM", shutdown);

  client.initialize().catch(error => {
    console.error("\nCould not start WhatsApp Web:", error.message || error);
    console.error("Check internet access and Chromium dependencies, then retry.");
    process.exitCode = 1;
  });
}
