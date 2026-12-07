// File: tools/check_clean.mjs | Version: 0.1.0 | Updated: 2026-12-07
// Repo hygiene gate: (1) every tracked source/data/script file has a version header in
// its first 3 lines, (2) no secret-looking strings. Own terms can be added to
// tools/banned-terms.txt (one per line, case-insensitive; the list may stay empty).
import { execSync } from "node:child_process";
import { readFileSync, existsSync } from "node:fs";

const files = execSync("git ls-files", { encoding: "utf8" }).split("\n").filter(Boolean);
const needsHeader = /^(src|tests|data|tools)\/.*\.(ads|adb|sh|mjs|txt|list)$|^run-tests\.sh$/;
const headerSkip = new Set(["tools/banned-terms.txt"]);
const secrets = [/gh[pousr]_[A-Za-z0-9]{20,}/, /-----BEGIN [A-Z ]*PRIVATE KEY-----/, /AKIA[0-9A-Z]{16}/];
const banned = existsSync("tools/banned-terms.txt")
  ? readFileSync("tools/banned-terms.txt", "utf8").split("\n").map((s) => s.trim().toLowerCase()).filter((s) => s && !s.startsWith("#"))
  : [];
let bad = 0;
for (const f of files) {
  if (f === "docs/DESIGN.md") continue; // provided design source, read-only
  const text = readFileSync(f, "utf8");
  if (needsHeader.test(f) && !headerSkip.has(f) && !/Version: \d+\.\d+\.\d+/.test(text.split("\n").slice(0, 3).join("\n"))) {
    console.error(`${f}:1: missing version header`); bad++;
  }
  text.split("\n").forEach((line, i) => {
    for (const re of secrets) if (re.test(line)) { console.error(`${f}:${i + 1}: secret-looking string`); bad++; }
    for (const t of banned) if (line.toLowerCase().includes(t)) { console.error(`${f}:${i + 1}: banned term`); bad++; }
  });
}
if (bad) { console.error(`check_clean: ${bad} problem(s)`); process.exit(1); }
console.log(`check_clean ok (${files.length} files)`);
