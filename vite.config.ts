import { existsSync, readFileSync, realpathSync, statSync } from "node:fs";
import { extname, join, resolve } from "node:path";
import type { Plugin } from "vite";
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

const MANUS_RESOURCE_ID = "wdp_4677bea56924ba9fd32294a7";
const MANUS_PREVIEW_GENERATION =
  "7c9e2a4b8f10d35e6a1b9c2d4e8f0a3b5c7d9e1f2a4b6c8d0e1f3a5b7c9d1e2f";
const MANUS_BUILD_ID = "7c9e2a4b8f10d35e6a1b9c2d4e8f0a3b";

const ASSET_MIME: Record<string, string> = {
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".webp": "image/webp",
  ".svg": "image/svg+xml",
  ".ttf": "font/ttf",
  ".otf": "font/otf",
  ".woff": "font/woff",
  ".woff2": "font/woff2",
  ".json": "application/json; charset=utf-8",
  ".txt": "text/plain; charset=utf-8",
};

function manusGamePreviewPlugin(): Plugin {
  const statusPayload = JSON.stringify({
    version: 1,
    resourceId: MANUS_RESOURCE_ID,
    phase: "ready",
    generation: MANUS_PREVIEW_GENERATION,
    buildId: MANUS_BUILD_ID,
    buildPhase: "ready",
  });

  const projectRoot = realpathSync(resolve("."));

  return {
    name: "manus-game-preview-bridge",
    configureServer(server) {
      server.middlewares.use((req, res, next) => {
        const rawUrl = req.url || "/";
        const parsed = new URL(rawUrl, "http://127.0.0.1");
        const pathname = parsed.pathname;

        if (
          pathname === "/__manus__/game-status" &&
          (req.method === "GET" || req.method === "HEAD")
        ) {
          res.writeHead(200, {
            "Content-Type": "application/json; charset=utf-8",
            "Cache-Control": "no-store",
            "Access-Control-Allow-Origin": "*",
          });
          res.end(req.method === "HEAD" ? undefined : statusPayload);
          return;
        }

        if (
          pathname === "/__manus__/game-asset" &&
          (req.method === "GET" || req.method === "HEAD")
        ) {
          const headers = {
            "Cache-Control": "no-store",
            "X-Content-Type-Options": "nosniff",
            "Content-Security-Policy": "sandbox; default-src 'none'",
          };
          const rel = parsed.searchParams.get("path") || "";
          if (
            !rel ||
            rel.length > 2048 ||
            rel.includes("\\") ||
            rel.split("/").some((p) => !p || p === "." || p === "..")
          ) {
            res.writeHead(400, headers).end("Invalid asset path");
            return;
          }
          const candidates = [
            join(projectRoot, rel),
            join(projectRoot, "public", rel.replace(/^assets\//, "")),
          ];
          const found = candidates.find((candidate) => {
            if (!existsSync(candidate)) return false;
            try {
              const real = realpathSync(candidate);
              return real.startsWith(projectRoot + "/") && statSync(real).isFile();
            } catch {
              return false;
            }
          });
          if (!found) {
            res.writeHead(404, headers).end("Asset unavailable");
            return;
          }
          const bytes = readFileSync(found);
          res.writeHead(200, {
            ...headers,
            "Content-Type":
              ASSET_MIME[extname(found).toLowerCase()] ||
              "application/octet-stream",
            "Content-Length": bytes.byteLength,
          });
          res.end(req.method === "HEAD" ? undefined : bytes);
          return;
        }

        // If Manus Game Preview navigates to a versioned preview path, serve the Vite app cleanly.
        const versioned = pathname.match(
          /^\/__manus__\/game-preview\/[a-f0-9]{64}\/(.*)$/
        );
        if (versioned) {
          const rest = versioned[1] || "";
          req.url = `/${rest === "index.html" ? "" : rest}${parsed.search}`;
        }

        next();
      });
    },
  };
}

export default defineConfig({
  plugins: [react(), manusGamePreviewPlugin()],
  base: "./",
  server: {
    host: "0.0.0.0",
    port: 3000,
    strictPort: true,
    allowedHosts: true,
  },
  build: {
    outDir: "site",
    emptyOutDir: true,
    sourcemap: false,
    chunkSizeWarningLimit: 900,
  },
});
