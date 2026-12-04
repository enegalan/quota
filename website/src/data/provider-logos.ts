/**
 * Logos of the integrations that ship in the app, copied from `Integrations/<id>/logo.png`
 * to `public/providers/`. The key is the provider slug in `providers.ts`.
 */
export const PROVIDER_LOGOS: Record<string, { label: string; file: string }> = {
  "claude-code": { label: "Claude Code", file: "claude.png" },
  cursor: { label: "Cursor", file: "cursor.png" },
  codex: { label: "Codex", file: "codex.png" },
  copilot: { label: "GitHub Copilot", file: "copilot.png" },
  "gemini-cli": { label: "Gemini CLI", file: "gemini.png" },
  windsurf: { label: "Windsurf", file: "windsurf.png" },
  antigravity: { label: "Antigravity", file: "antigravity.png" },
  jetbrains: { label: "JetBrains AI", file: "jetbrains.png" },
};
