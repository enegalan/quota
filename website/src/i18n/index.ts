/**
 * The i18n entry point for pages and components.
 *
 *   const { t, tr, rich, link } = useI18n(Astro);
 *   <h1>{t("home.problem.heading")}</h1>
 *   <p set:html={tr("downloadButton.detail", { macos })} />
 */
import { latestVersion } from "../lib/changelog.ts";
import { href } from "../lib/site.ts";
import {
  formatDate,
  formatDateWithWeekday,
  interpolate,
  pluralForm,
  rich as richText,
  type Path,
  type PluralPath,
  type Vars,
} from "./core.ts";
import { DEFAULT_LOCALE, isLocale, type Locale } from "./locales.ts";
import { MESSAGES, type Messages } from "./messages/index.ts";

export { DEFAULT_LOCALE, LOCALES, isLocale, type Locale } from "./locales.ts";
export { formatDate } from "./core.ts";
export type { Messages } from "./messages/index.ts";

/** Site path for a locale: the default locale has no prefix, the others get `/<locale>`. */
export function localePath(locale: Locale, path = "/"): string {
  const clean = path.startsWith("/") ? path : `/${path}`;
  return locale === DEFAULT_LOCALE ? clean : `/${locale}${clean}`;
}

function lookup(messages: Messages, key: string): string {
  let node: unknown = messages;
  for (const part of key.split(".")) {
    node = (node as Record<string, unknown> | undefined)?.[part];
  }
  if (typeof node !== "string") throw new Error(`Missing message "${key}"`);
  return node;
}

export function localeOf(astro: { currentLocale?: string }): Locale {
  return isLocale(astro.currentLocale) ? astro.currentLocale : DEFAULT_LOCALE;
}

export function createI18n(locale: Locale) {
  const m = MESSAGES[locale];
  const version = latestVersion().version;
  /** URL of a site path in this locale, with the site base applied. */
  const link = (path = "/") => href(localePath(locale, path));
  const options = { link };
  const withSite = (vars: Vars = {}) => ({ version, ...vars });

  /** A plain string. Use `tr` when the sentence carries markup. */
  const t = (key: Path<Messages>, vars?: Vars) => interpolate(lookup(m, key), withSite(vars));
  /** The `.one` / `.other` form of a plural pair, chosen by `count`. */
  const tp = (key: PluralPath<Path<Messages>>, count: number, vars: Vars = {}) =>
    interpolate(lookup(m, `${key}.${pluralForm(locale, count)}`), withSite({ count, ...vars }));
  /** A sentence with inline markup, as HTML for `set:html`. */
  const tr = (key: Path<Messages>, vars?: Vars, codeClass?: string) =>
    richText(interpolate(lookup(m, key), withSite(vars)), { ...options, codeClass });
  /** Fill `{version}` (and any other vars) in a string taken from `m`, not via `t`. */
  const fill = (text: string, vars?: Vars) => interpolate(text, withSite(vars));
  /** Inline markup for a string that did not come from `t`, such as an array item. */
  const rich = (text: string, codeClass?: string) =>
    richText(fill(text), { ...options, codeClass });

  return {
    locale,
    m,
    version,
    t,
    tp,
    tr,
    fill,
    rich,
    link,
    date: formatDate,
    dateWithWeekday: (iso: string) => formatDateWithWeekday(locale, iso),
    /** `December 2026`, from the locale's own month names. */
    month: (iso: string) =>
      new Intl.DateTimeFormat(locale, { month: "long", year: "numeric", timeZone: "UTC" }).format(
        new Date(`${iso}T00:00:00Z`),
      ),
    /** Weekday names in the locale, Monday first, to match the calendar. */
    weekdays: (style: "short" | "long") =>
      [5, 6, 7, 8, 9, 10, 11].map((day) =>
        new Intl.DateTimeFormat(locale, { weekday: style, timeZone: "UTC" }).format(
          new Date(Date.UTC(2026, 0, day)),
        ),
      ),
  };
}

/** For `.astro` files: `const i18n = useI18n(Astro)`. */
export function useI18n(astro: { currentLocale?: string }) {
  return createI18n(localeOf(astro));
}

export type I18n = ReturnType<typeof createI18n>;
