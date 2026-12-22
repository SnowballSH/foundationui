import { execFileSync } from "node:child_process";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const ALLOWED_ROOT = new Set([
  "package.json",
  "README.md",
  "LICENSE",
  "tokens.css",
  "theme.css",
]);

function packedFiles(): string[] {
  const dir = mkdtempSync(join(tmpdir(), "foundationui-pack-"));
  try {
    const tarball = join(dir, "package.tgz");
    execFileSync("bun", ["pm", "pack", "--quiet", "--filename", tarball]);
    return execFileSync("tar", ["-tzf", tarball], { encoding: "utf8" })
      .trim()
      .split("\n")
      .map((path) => path.replace(/^package\//, ""));
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

const files = packedFiles();

const problems: string[] = [];
for (const path of files) {
  const ok = path.startsWith("dist/") || ALLOWED_ROOT.has(path);
  if (!ok) problems.push(`unexpected file in tarball: ${path}`);
  if (path.startsWith("src/") || path.startsWith("apps/")) {
    problems.push(`repository source leaked into tarball: ${path}`);
  }
}
for (const required of [
  "tokens.css",
  "theme.css",
  "dist/react/index.js",
  "dist/svelte/index.js",
]) {
  if (!files.includes(required))
    problems.push(`missing from tarball: ${required}`);
}

for (const p of problems) console.error(`FAIL pack: ${p}`);
if (problems.length === 0)
  console.log(`pack: ${files.length} files, all within the allowlist`);
process.exit(problems.length > 0 ? 1 : 0);
