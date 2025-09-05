const fs = require("fs");
const path = require("path");
const os = require("os");
const args = require("minimist")(process.argv.slice(2));

const { username, email, name, title, phone, signatureName } = args;

if (!username || !email || !signatureName) {
  console.error("❌ Missing required fields.\n");
  console.error("Usage:");
  console.error('node deploy.js --username omkar --email "omkar@company.com" --name "Omkar Jaiswal" --title "Software Developer" --phone "12345" --signatureName Developer');
  process.exit(1);
}

const USERS_ROOT = os.platform() === "win32" ? "C:\\Users" : "/Users";
let signatureDir;

if (os.platform() === "win32") {
  signatureDir = path.join(
    USERS_ROOT,
    username,
    "AppData",
    "Roaming",
    "Microsoft",
    "Signatures",
    signatureName
  );
} else {
  signatureDir = path.join(
    USERS_ROOT,
    username,
    "Library",
    "Group Containers",
    "UBF8T346G9.Office",
    "Outlook",
    "Outlook 15 Profiles",
    "Main Profile",
    "Data",
    "Signatures",
    signatureName
  );
}

// Ensure folder exists
fs.mkdirSync(signatureDir, { recursive: true });

// Load templates
const templatesDir = path.join(__dirname, "templates");
if (!fs.existsSync(templatesDir)) {
  console.error("❌ No templates directory found.");
  process.exit(1);
}

const record = { email, name, title, phone };

fs.readdirSync(templatesDir).forEach(file => {
  const ext = path.extname(file).replace(".", "");
  const templateStr = fs.readFileSync(path.join(templatesDir, file), "utf8");

  // Replace placeholders like {{email}}, {{name}}
  const filled = templateStr.replace(/{{\s*([^}]+)\s*}}/g, (_, key) => record[key] || "");

  fs.writeFileSync(path.join(signatureDir, `signature.${ext}`), filled, "utf8");
});

console.log(`✅ Signature '${signatureName}' deployed for ${username} (${email})`);
