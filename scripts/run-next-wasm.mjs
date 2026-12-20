import { spawn } from "node:child_process";
import { existsSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const projectRoot = path.resolve(__dirname, "..");
const wasmDir = path.join(projectRoot, "node_modules", "@next", "swc-wasm-nodejs");
const nextBin = path.join(projectRoot, "node_modules", "next", "dist", "bin", "next");

const args = process.argv.slice(2);
const command = args[0];

if (!command || !["dev", "build"].includes(command)) {
  console.error("Usage: node scripts/run-next-wasm.mjs <dev|build> [...nextArgs]");
  process.exit(1);
}

if (!existsSync(path.join(wasmDir, "wasm.js"))) {
  console.error(
    `Missing @next/swc-wasm-nodejs at ${wasmDir}.\nRun: npm install --save-optional @next/swc-wasm-nodejs`
  );
  process.exit(1);
}

if (!existsSync(nextBin)) {
  console.error(`Missing Next.js binary at ${nextBin}.\nRun: npm install`);
  process.exit(1);
}

// Webpack is required when running Next.js with WASM SWC bindings (Turbopack requires native bindings).
const nextArgs = args.includes("--webpack") ? args : [...args, "--webpack"];

const child = spawn(process.execPath, [nextBin, ...nextArgs], {
  cwd: projectRoot,
  stdio: "inherit",
  env: {
    ...process.env,
    // Works around Next.js 16.5.3 loadWasmRawBindings() bare-specifier resolution bug
    // without patching node_modules or modifying OS security settings.
    NEXT_TEST_WASM_DIR: wasmDir,
  },
});

child.on("error", (error) => {
  console.error(`Failed to start Next.js (${command}):`, error);
  process.exit(1);
});

child.on("exit", (code, signal) => {
  if (signal) {
    process.kill(process.pid, signal);
    return;
  }
  process.exit(code ?? 1);
});
