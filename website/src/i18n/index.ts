import en from './en.json';

/**
 * Translation dictionaries. To add a language:
 *   1. Create `xx.json` with the same keys as `en.json` (missing keys fall back to English).
 *   2. Add it to `dictionaries` below and to `i18n.locales` in astro.config.mjs.
 *   3. Pages under `src/pages/[lang]/` are generated for every non-default locale.
 */
export const dictionaries = { en } as const;

export type Locale = keyof typeof dictionaries;
export type Dictionary = typeof en;

export const defaultLocale: Locale = 'en';
export const locales = Object.keys(dictionaries) as Locale[];

export const localeNames: Record<Locale, string> = {
  en: 'English',
};

export function isLocale(value: string | undefined): value is Locale {
  return !!value && value in dictionaries;
}

export function getLocale(currentLocale: string | undefined): Locale {
  return isLocale(currentLocale) ? currentLocale : defaultLocale;
}

function lookup(dict: unknown, path: string): unknown {
  return path.split('.').reduce<unknown>((node, key) => {
    if (node && typeof node === 'object' && key in node) {
      return (node as Record<string, unknown>)[key];
    }
    return undefined;
  }, dict);
}

/** Returns the dictionary for a locale, deep-merged over English so missing keys fall back. */
export function useTranslations(locale: Locale): Dictionary {
  if (locale === defaultLocale) return en;
  return deepMerge(en, dictionaries[locale] as Partial<Dictionary>) as Dictionary;
}

/** String lookup by dotted key with `{name}` interpolation. */
export function t(locale: Locale, key: string, vars: Record<string, string | number> = {}): string {
  const value = lookup(dictionaries[locale], key) ?? lookup(en, key);
  if (typeof value !== 'string') {
    throw new Error(`[i18n] Missing string for key "${key}" (${locale})`);
  }
  return value.replace(/\{(\w+)\}/g, (_, name: string) => String(vars[name] ?? `{${name}}`));
}

function deepMerge(base: unknown, override: unknown): unknown {
  if (Array.isArray(base) || typeof base !== 'object' || base === null) {
    return override ?? base;
  }
  const out: Record<string, unknown> = { ...(base as Record<string, unknown>) };
  for (const [k, v] of Object.entries((override ?? {}) as Record<string, unknown>)) {
    out[k] = deepMerge(out[k], v);
  }
  return out;
}

export function localizedPath(locale: Locale, path = '/'): string {
  const base = import.meta.env.BASE_URL.replace(/\/$/, '');
  const prefix = locale === defaultLocale ? '' : `/${locale}`;
  return `${base}${prefix}${path}`;
}
