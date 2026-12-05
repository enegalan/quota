import { PROVIDERS, type Provider } from "../data/providers.ts";
import { latestVersion } from "../lib/changelog.ts";
import { interpolate } from "./core.ts";
import type { Locale } from "./locales.ts";
import { MESSAGES } from "./messages/index.ts";

/** A provider with its words in one locale, ready for a page. */
export interface LocalizedProvider extends Provider {
  kind: string;
  summary: string;
  measures: { name: string; note?: string }[];
  connects: string[];
  caveats: string[];
  requests: { url: string; purpose: string }[];
}

export function localizeProvider(locale: Locale, provider: Provider): LocalizedProvider {
  const words =
    MESSAGES[locale].providers.items[provider.slug as keyof typeof MESSAGES.en.providers.items];
  const vars = { version: latestVersion().version };
  return {
    ...provider,
    kind: words.kind,
    summary: interpolate(words.summary, vars),
    measures: words.measures,
    connects: words.connects.map((line) => interpolate(line, vars)),
    caveats: words.caveats.map((line) => interpolate(line, vars)),
    requests: provider.requests.map((request, index) => ({
      url: request.url,
      purpose: words.requests[index] ?? "",
    })),
  };
}

export function localizedProviders(locale: Locale): LocalizedProvider[] {
  return PROVIDERS.map((provider) => localizeProvider(locale, provider));
}
