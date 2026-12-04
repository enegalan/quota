import { readFileSync } from "node:fs";
import { PROVIDERS } from "../data/providers.ts";
import { repoFile } from "./changelog.ts";

export interface CatalogueRow {
  name: string;
  website: string;
  status: string;
  paces: string;
  group: string;
}

/** Parses the Markdown tables of PROVIDERS.md. Pure, so it can be tested. */
export function parseProvidersMd(markdown: string): CatalogueRow[] {
  const rows: CatalogueRow[] = [];
  let group = "";
  for (const line of markdown.split(/\r?\n/)) {
    const heading = /^## (.+)$/.exec(line);
    if (heading) group = heading[1]!.trim();
    if (!line.startsWith("|")) continue;
    const cells = line
      .split("|")
      .slice(1, -1)
      .map((c) => c.trim());
    if (cells.length !== 4 || cells[0] === "Provider" || /^-+$/.test(cells[0]!)) continue;
    rows.push({ name: cells[0]!, website: cells[1]!, status: cells[2]!, paces: cells[3]!, group });
  }
  return rows;
}

export function loadCatalogue(): CatalogueRow[] {
  const rows = parseProvidersMd(readFileSync(repoFile("PROVIDERS.md"), "utf8"));
  assertConsistent(rows);
  return rows;
}

/**
 * Fails the build when PROVIDERS.md and the provider data disagree, except for the
 * one disagreement that is documented: Gemini CLI (Candidate there, shipped in 1.5.0).
 */
export function assertConsistent(rows: CatalogueRow[]): void {
  const problems: string[] = [];
  for (const provider of PROVIDERS) {
    const key = provider.providersMdName ?? provider.name;
    const row = rows.find((r) => r.name === key);
    if (!row) {
      problems.push(`${key} is in providers.ts but not in PROVIDERS.md`);
      continue;
    }
    const documentedException = provider.slug === "gemini-cli" && row.status === "Candidate";
    if (provider.status === "available" && row.status !== "Implemented") {
      problems.push(`${key} is available on the site but "${row.status}" in PROVIDERS.md`);
    }
    if (provider.status === "experimental" && !documentedException) {
      problems.push(`${key} is experimental on the site; PROVIDERS.md says "${row.status}"`);
    }
  }
  const known = new Set(PROVIDERS.map((p) => p.providersMdName ?? p.name));
  for (const row of rows) {
    if (row.status === "Implemented" && !known.has(row.name)) {
      problems.push(`${row.name} is Implemented in PROVIDERS.md but has no entry in providers.ts`);
    }
  }
  if (problems.length > 0) {
    throw new Error(`Provider data is out of sync with PROVIDERS.md:\n- ${problems.join("\n- ")}`);
  }
}
