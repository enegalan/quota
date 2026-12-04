/**
 * Locales the site is built for. Adding one is a three-step job, see README.md:
 * add it here, add `messages/<locale>.ts`, and register it in `messages/index.ts`.
 */
export const LOCALES = ["en"] as const;
export type Locale = (typeof LOCALES)[number];

export const DEFAULT_LOCALE: Locale = "en";

export function isLocale(value: string | undefined): value is Locale {
  return LOCALES.some((locale) => locale === value);
}
