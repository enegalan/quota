import type { Locale } from "../locales.ts";
import { en, type Messages } from "./en.ts";

/** Every locale must have exactly the shape of `en`, or the type check fails. */
export const MESSAGES: Record<Locale, Messages> = { en };

export type { Messages, ProviderMessages } from "./en.ts";
