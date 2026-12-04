/**
 * The structural facts of the provider catalogue: slug, vendor, status and the exact
 * endpoints each integration calls. The words around them (summaries, what each one
 * measures, caveats) are translatable and live in `src/i18n/messages/`.
 *
 * Every fact here was checked against `Integrations/<id>/Sources/*Constants.swift`
 * and against the Quota 1.5.0 bundle (`Contents/Resources/Providers/<id>.tar.gz`).
 * `src/lib/catalogue.ts` cross-checks the list against PROVIDERS.md at build time.
 */

/**
 * - `available`: reads real usage from the provider.
 * - `experimental`: ships in the app, but has no usage source of its own yet.
 */
export type ProviderStatus = "available" | "experimental";

export interface Provider {
  /** URL slug and the `Integrations/<id>` folder. Also the key of its messages. */
  slug: string;
  name: string;
  vendorSite: string;
  status: ProviderStatus;
  /** The row name in PROVIDERS.md, when it differs from `name`. */
  providersMdName?: string;
  /** Requests Quota makes on your behalf, or none. Their purposes are in the messages, in order. */
  requests: { url: string }[];
  /** The provider’s own endpoint is not documented, so it can change without notice. */
  undocumentedSource: boolean;
}

export const PROVIDERS: readonly Provider[] = [
  {
    slug: "claude-code",
    name: "Claude Code",
    vendorSite: "https://claude.com/code",
    status: "available",
    requests: [{ url: "api.anthropic.com/api/oauth/usage" }],
    undocumentedSource: true,
  },
  {
    slug: "cursor",
    name: "Cursor",
    vendorSite: "https://cursor.com",
    status: "available",
    requests: [
      { url: "cursor.com/api/dashboard/get-current-period-usage" },
      { url: "cursor.com/api/usage-summary" },
    ],
    undocumentedSource: true,
  },
  {
    slug: "codex",
    name: "OpenAI Codex CLI",
    vendorSite: "https://openai.com/codex",
    status: "available",
    requests: [{ url: "chatgpt.com/backend-api/wham/usage" }],
    undocumentedSource: true,
  },
  {
    slug: "copilot",
    name: "GitHub Copilot",
    vendorSite: "https://github.com/features/copilot",
    status: "available",
    providersMdName: "GitHub Copilot",
    requests: [{ url: "api.github.com/copilot_internal/user" }, { url: "api.github.com/user" }],
    undocumentedSource: true,
  },
  {
    slug: "gemini-cli",
    name: "Gemini CLI",
    vendorSite: "https://gemini.google.com",
    status: "experimental",
    requests: [],
    undocumentedSource: false,
  },
  {
    slug: "windsurf",
    name: "Windsurf",
    vendorSite: "https://windsurf.com",
    status: "available",
    requests: [],
    undocumentedSource: false,
  },
  {
    slug: "antigravity",
    name: "Antigravity",
    vendorSite: "https://antigravity.google",
    status: "available",
    requests: [{ url: "antigravity.google/api/usage" }, { url: "antigravity.google/api/user" }],
    undocumentedSource: true,
  },
  {
    slug: "jetbrains",
    name: "JetBrains AI",
    vendorSite: "https://www.jetbrains.com/ai/",
    status: "available",
    providersMdName: "JetBrains AI Assistant",
    requests: [],
    undocumentedSource: false,
  },
];
