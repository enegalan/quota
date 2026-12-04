import { PROVIDERS, type Provider } from "../data/providers.ts";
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
  return {
    ...provider,
    kind: words.kind,
    summary: words.summary,
    measures: words.measures,
    connects: words.connects,
    caveats: words.caveats,
    requests: provider.requests.map((request, index) => ({
      url: request.url,
      purpose: words.requests[index] ?? "",
    })),
  };
}

export function localizedProviders(locale: Locale): LocalizedProvider[] {
  return PROVIDERS.map((provider) => localizeProvider(locale, provider));
}
