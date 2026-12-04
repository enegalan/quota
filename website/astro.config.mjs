// @ts-check
import { defineConfig } from "astro/config";
import react from "@astrojs/react";
import sitemap from "@astrojs/sitemap";
import tailwindcss from "@tailwindcss/vite";

// GitHub Pages project site: https://enegalan.github.io/quota/
// A custom domain is still pending. When one exists, change `site`, drop `base`
// and add public/CNAME (see README.md in this folder).
// Cloudflare builds at the domain root: its build command sets BASE_PATH=/
// (see wrangler.jsonc at the repository root). SITE_URL sets the public origin.
export default defineConfig({
  site: process.env.SITE_URL || "https://enegalan.github.io",
  base: process.env.BASE_PATH || "/quota",
  output: "static",
  trailingSlash: "always",
  // Astro 7 defaults to "jsx", which drops the space between text and inline elements.
  compressHTML: true,
  build: { format: "directory" },
  // Words live in src/i18n. The default locale has no URL prefix: /quota/, not /quota/en/.
  i18n: { locales: ["en"], defaultLocale: "en", routing: { prefixDefaultLocale: false } },
  integrations: [react(), sitemap()],
  vite: { plugins: [tailwindcss()] },
});
