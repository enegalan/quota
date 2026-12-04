// Verifies the production build in dist/: internal links and assets resolve under /quota/,
// every page has one H1, a canonical URL and Open Graph tags, and the sitemap lists every page.
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { join, relative } from "node:path";

const DIST = new URL("../dist/", import.meta.url).pathname;
const BASE = (process.env.BASE_PATH ?? "/quota").replace(/\/+$/, "");
const ORIGIN = process.env.SITE_URL || "https://enegalan.github.io";

const walk = (dir) =>
  readdirSync(dir).flatMap((name) => {
    const full = join(dir, name);
    return statSync(full).isDirectory() ? walk(full) : [full];
  });

const pages = walk(DIST).filter((f) => f.endsWith(".html"));
const problems = [];
const externals = new Set();

const resolves = (path) => {
  const clean = path.split("#")[0].split("?")[0];
  if (!clean.startsWith(BASE + "/") && clean !== BASE) return false;
  const local = join(DIST, clean.slice(BASE.length));
  if (existsSync(local) && statSync(local).isFile()) return true;
  return existsSync(join(local, "index.html"));
};

for (const file of pages) {
  const html = readFileSync(file, "utf8");
  const rel = "/" + relative(DIST, file);
  const is404 = rel === "/404.html";

  for (const [, url] of html.matchAll(/\b(?:href|src)="([^"]+)"/g)) {
    if (/^(https?:)?\/\//.test(url)) externals.add(url);
    else if (url.startsWith("#") || url.startsWith("mailto:") || url.startsWith("data:")) continue;
    else if (!resolves(url)) problems.push(`${rel}: broken internal reference ${url}`);
  }
  for (const [, url] of html.matchAll(/\bhref="(#[^"]+)"/g)) {
    const id = url.slice(1);
    if (!html.includes(`id="${id}"`)) problems.push(`${rel}: missing anchor target ${url}`);
  }

  const h1 = (html.match(/<h1[\s>]/g) ?? []).length;
  if (h1 !== 1) problems.push(`${rel}: ${h1} <h1> elements`);
  if (!/<html lang="en"/.test(html)) problems.push(`${rel}: missing html lang`);
  const canonical = /<link rel="canonical" href="([^"]+)"/.exec(html)?.[1];
  if (!canonical?.startsWith(`${ORIGIN}${BASE}/`))
    problems.push(`${rel}: bad canonical ${canonical}`);
  for (const tag of ["og:title", "og:description", "og:url", "og:image"]) {
    if (!html.includes(`property="${tag}"`)) problems.push(`${rel}: missing ${tag}`);
  }
  const title = /<title>([^<]*)<\/title>/.exec(html)?.[1] ?? "";
  const desc = /<meta name="description" content="([^"]*)"/.exec(html)?.[1] ?? "";
  if (!is404 && (desc.length < 120 || desc.length > 160))
    problems.push(`${rel}: description is ${desc.length} chars`);
  if (title.length > 70) problems.push(`${rel}: title is ${title.length} chars (${title})`);
}

const sitemap = readFileSync(join(DIST, "sitemap-0.xml"), "utf8");
const listed = new Set([...sitemap.matchAll(/<loc>([^<]+)<\/loc>/g)].map((m) => m[1]));
for (const file of pages) {
  const rel = "/" + relative(DIST, file);
  if (rel === "/404.html") continue;
  const url = `${ORIGIN}${BASE}${rel.replace(/index\.html$/, "")}`;
  if (!listed.has(url)) problems.push(`sitemap is missing ${url}`);
}
if (listed.has(`${ORIGIN}${BASE}/404.html`)) problems.push("sitemap lists the 404 page");

const robots = readFileSync(join(DIST, "robots.txt"), "utf8");
if (!robots.includes(`Sitemap: ${ORIGIN}${BASE}/sitemap-index.xml`))
  problems.push("robots.txt does not reference the sitemap");
for (const asset of ["og-image.png", "favicon.png", "apple-touch-icon.png", "app-icon.png"]) {
  if (!existsSync(join(DIST, asset))) problems.push(`missing asset ${asset}`);
}

console.log(`${pages.length} pages, ${listed.size} sitemap entries`);
console.log("External links:\n  " + [...externals].sort().join("\n  "));
if (problems.length) {
  console.error("\nPROBLEMS:\n" + problems.join("\n"));
  process.exit(1);
}
console.log("\nbuild checks passed");
