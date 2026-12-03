/**
 * Pure i18n helpers: no Astro, no `import.meta.env`, so Node can test them.
 */
import type { Locale } from "./locales.ts";

/** Paths of every string leaf in a messages object, as `a.b.c`. Arrays are not paths. */
export type Path<T, Prefix extends string = ""> = {
  [K in keyof T & string]: T[K] extends string
    ? `${Prefix}${K}`
    : T[K] extends readonly unknown[]
      ? never
      : T[K] extends object
        ? Path<T[K], `${Prefix}${K}.`>
        : never;
}[keyof T & string];

/** Keys that hold a `{ one, other }` pair. */
export type PluralPath<P extends string> = P extends `${infer Base}.one` ? Base : never;

export type Vars = Record<string, string | number>;

/** Replaces `{name}` with the matching variable. A missing variable is a bug, so it throws. */
export function interpolate(template: string, vars: Vars = {}): string {
  return template.replace(/\{(\w+)\}/g, (_, name: string) => {
    const value = vars[name];
    if (value === undefined) throw new Error(`Missing variable "${name}" in "${template}"`);
    return String(value);
  });
}

const escapeHtml = (text: string) =>
  text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

export interface RichOptions {
  /** Turns an internal path such as `/download/` into a URL for the current locale. */
  link?: (path: string) => string;
  codeClass?: string;
}

/**
 * Inline markup for translated sentences, so a translator sees one whole sentence
 * instead of fragments around tags:
 *
 * - `**bold**`, `` `code` ``, `==marker==`
 * - `[label](/internal/path/)` or `[label](https://external)`
 *
 * Everything else is escaped, so the result is safe for `set:html`.
 */
export function rich(source: string, options: RichOptions = {}): string {
  const { link = (path: string) => path, codeClass } = options;
  return escapeHtml(source)
    .replace(/`([^`]+)`/g, (_, code: string) =>
      codeClass ? `<code class="${codeClass}">${code}</code>` : `<code>${code}</code>`,
    )
    .replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>")
    .replace(/==([^=]+)==/g, '<mark class="marker">$1</mark>')
    .replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, (_, label: string, target: string) =>
      target.startsWith("/")
        ? `<a class="link" href="${link(target)}">${label}</a>`
        : `<a class="link" href="${target}" target="_blank" rel="noopener noreferrer">${label}</a>`,
    );
}

/** Picks the `one` or `other` form with the locale's own plural rules. */
export function pluralForm(locale: Locale, count: number): "one" | "other" {
  return new Intl.PluralRules(locale).select(count) === "one" ? "one" : "other";
}

const ISO = /^(\d{4})-(\d{2})-(\d{2})$/;

/** `2026-12-03` to `03/12/2026`. The same numeric format in every locale. */
export function formatDate(iso: string): string {
  const match = ISO.exec(iso);
  if (!match) throw new Error(`Not an ISO date: ${iso}`);
  return `${match[3]}/${match[2]}/${match[1]}`;
}

/** `Thu 03/12/2026`: weekday name in the locale, numeric date as everywhere else. */
export function formatDateWithWeekday(locale: Locale, iso: string): string {
  const weekday = new Intl.DateTimeFormat(locale, { weekday: "short", timeZone: "UTC" }).format(
    new Date(`${iso}T00:00:00Z`),
  );
  return `${weekday} ${formatDate(iso)}`;
}
