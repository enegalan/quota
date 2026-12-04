/**
 * Short labels and icon filenames under `public/providers/` for the marquee,
 * home stack and providers index.
 */
export const PROVIDER_LOGOS: Record<string, { label: string; icon: string }> = {
  "claude-code": { label: "Claude", icon: "claude.svg" },
  cursor: { label: "Cursor", icon: "cursor.svg" },
  codex: { label: "Codex", icon: "openai.svg" },
  copilot: { label: "Copilot", icon: "githubcopilot.svg" },
  "gemini-cli": { label: "Gemini", icon: "googlegemini.svg" },
  windsurf: { label: "Windsurf", icon: "windsurf.svg" },
  antigravity: { label: "Antigravity", icon: "antigravity.svg" },
  jetbrains: { label: "JetBrains AI", icon: "jetbrains.svg" },
};

export function providerLogo(slug: string, fallbackName: string) {
  return PROVIDER_LOGOS[slug] ?? { label: fallbackName, icon: "" };
}
