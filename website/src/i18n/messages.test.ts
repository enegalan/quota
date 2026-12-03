import assert from "node:assert/strict";
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join } from "node:path";
import { test } from "node:test";
import { PROVIDERS } from "../data/providers.ts";
import { LOCALES } from "./locales.ts";
import { MESSAGES } from "./messages/index.ts";

/** Dot paths of every string leaf, with array positions as `[n]`. */
function leaves(node: unknown, prefix = ""): string[] {
  if (typeof node === "string") return [prefix];
  if (Array.isArray(node)) return node.flatMap((item, i) => leaves(item, `${prefix}[${i}]`));
  if (node && typeof node === "object") {
    return Object.entries(node).flatMap(([key, value]) =>
      leaves(value, prefix ? `${prefix}.${key}` : key),
    );
  }
  return [];
}

test("every locale has exactly the strings of the English reference", () => {
  const reference = leaves(MESSAGES.en).sort();
  for (const locale of LOCALES) {
    assert.deepEqual(leaves(MESSAGES[locale]).sort(), reference, `locale ${locale}`);
  }
});

test("no message is empty", () => {
  for (const locale of LOCALES) {
    for (const path of leaves(MESSAGES[locale])) {
      const value = path
        .split(/\.|\[(\d+)\]/)
        .filter(Boolean)
        .reduce<unknown>((node, key) => (node as Record<string, unknown>)[key], MESSAGES[locale]);
      assert.notEqual(String(value).trim(), "", `${locale}: ${path}`);
    }
  }
});

test("every provider has its words, with one purpose per request", () => {
  for (const locale of LOCALES) {
    for (const provider of PROVIDERS) {
      const words = (MESSAGES[locale].providers.items as Record<string, { requests: string[] }>)[
        provider.slug
      ];
      assert.ok(words, `${locale}: ${provider.slug}`);
      assert.equal(words.requests.length, provider.requests.length, `${locale}: ${provider.slug}`);
    }
  }
});

test("no page or component keeps hard-coded English copy outside the messages", () => {
  const files: string[] = [];
  const walk = (dir: string) => {
    for (const name of readdirSync(dir)) {
      const path = join(dir, name);
      if (statSync(path).isDirectory()) {
        if (name !== "i18n" && name !== "fixtures") walk(path);
      } else if (/\.(astro|tsx)$/.test(name)) files.push(path);
    }
  };
  walk(new URL("..", import.meta.url).pathname);
  for (const file of files) {
    const text = readFileSync(file, "utf8").replace(/^---[\s\S]*?^---/m, "");
    const lines = text.split("\n").filter((l) => !/^\s*(\/\/|\*|<!--)/.test(l));
    const hit = lines.find(
      (l) => /^\s+[A-Z][A-Za-z’']*( [A-Za-z’'.?!,]+)+\s*$/.test(l) && !l.includes("="),
    );
    assert.equal(hit, undefined, `${file}: "${hit?.trim()}" looks like hard-coded copy`);
  }
});
