// Checks WCAG 2.x contrast of the colour tokens in src/styles/global.css.
// Text needs 4.5:1, UI component boundaries and focus rings need 3:1.
// Decorative borders (--c-line) are exempt by design and are not checked.
import { readFileSync } from "node:fs";

const css = readFileSync(new URL("../src/styles/global.css", import.meta.url), "utf8");

function block(source, open) {
  const start = source.indexOf(open);
  if (start < 0) throw new Error(`missing block: ${open}`);
  let depth = 0;
  for (let i = source.indexOf("{", start); i < source.length; i++) {
    if (source[i] === "{") depth++;
    if (source[i] === "}" && --depth === 0) return source.slice(source.indexOf("{", start) + 1, i);
  }
  throw new Error("unbalanced");
}
const vars = (body) =>
  Object.fromEntries(
    [...body.matchAll(/--c-([\w-]+):\s*(#[0-9a-fA-F]{6})/g)].map((m) => [m[1], m[2]]),
  );

const light = vars(block(css, ":root {"));
const dark = vars(block(block(css, "@media (prefers-color-scheme: dark)"), ":root"));

const lum = (hex) => {
  const c = [1, 3, 5]
    .map((i) => parseInt(hex.slice(i, i + 2), 16) / 255)
    .map((v) => (v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4));
  return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
};
const ratio = (a, b) => {
  const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p);
  return (x + 0.05) / (y + 0.05);
};

const TEXT = 4.5,
  UI = 3;
const pairs = [];
for (const bg of ["bg", "surface", "surface-2"]) {
  for (const fg of ["fg", "muted", "accent", "accent-hover", "ok", "warn", "over"])
    pairs.push([fg, bg, TEXT, "text"]);
  pairs.push(["line-strong", bg, UI, "control border"], ["focus", bg, UI, "focus ring"]);
}
for (const bg of ["hl", "pop", "lime"]) pairs.push(["on-hl", bg, TEXT, "sticker label"]);
for (const bg of ["accent", "accent-hover", "accent-active"])
  pairs.push(["on-accent", bg, TEXT, "button label"]);

let failed = 0;
for (const [name, scheme] of [
  ["light", light],
  ["dark", dark],
]) {
  const merged = { ...light, ...scheme };
  for (const [fg, bg, min, what] of pairs) {
    const r = ratio(merged[fg], merged[bg]);
    const ok = r >= min;
    if (!ok) failed++;
    console.log(
      `${ok ? "pass" : "FAIL"}  ${name.padEnd(5)} ${what.padEnd(14)} ${fg} on ${bg}`.padEnd(58) +
        `${r.toFixed(2)}:1 (min ${min})`,
    );
  }
}
if (failed) {
  console.error(`\n${failed} pair(s) below threshold`);
  process.exit(1);
}
console.log("\nAll pairs pass.");
