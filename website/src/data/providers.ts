// Mirrors Integrations/*/Sources/*Constants.swift, PROVIDERS.md and CHANGELOG 1.5.0.
// Keep in sync when an integration is added or its status changes.

export type ProviderStatus = 'official' | 'unofficial' | 'experimental';

export interface Provider {
  id: string;
  name: string;
  logo: string;
  status: ProviderStatus;
  /** Fully local: reads usage from files on disk, no network call to the provider. */
  local?: boolean;
  limits: string[];
  source: string;
  /** Dark monochrome logo: inverted so it reads on the dark site. */
  invert?: boolean;
  /** Brand-ish glow color used for hover effects only. */
  glow: string;
}

export const providers: Provider[] = [
  {
    id: 'claude',
    name: 'Claude Code',
    logo: 'providers/claude.png',
    status: 'official',
    limits: ['5-hour session', 'Weekly', 'Weekly Opus', 'Weekly Sonnet', 'Extra usage'],
    source: 'Claude Code or the Claude desktop app',
    glow: '#E39A7A',
  },
  {
    id: 'codex',
    name: 'OpenAI Codex CLI',
    logo: 'providers/codex.png',
    status: 'official',
    limits: ['5-hour session', 'Weekly'],
    source: 'Your Codex CLI sign-in (ChatGPT plan)',
    glow: '#9FB4FF',
  },
  {
    id: 'copilot',
    name: 'GitHub Copilot',
    logo: 'providers/copilot.png',
    invert: true,
    status: 'official',
    limits: ['Premium requests', 'Chat', 'Completions'],
    source: 'Your Copilot CLI or GitHub CLI sign-in',
    glow: '#B57BE0',
  },
  {
    id: 'cursor',
    name: 'Cursor',
    logo: 'providers/cursor.png',
    invert: true,
    status: 'unofficial',
    limits: ['Included models', 'Other models'],
    source: 'Your Cursor app session',
    glow: '#D9D9E3',
  },
  {
    id: 'jetbrains',
    name: 'JetBrains AI',
    logo: 'providers/jetbrains.png',
    status: 'official',
    local: true,
    limits: ['Monthly credits', 'Top-up credits'],
    source: 'Local IDE settings (IntelliJ, PyCharm, WebStorm, GoLand, Rider…)',
    glow: '#FF5CA8',
  },
  {
    id: 'antigravity',
    name: 'Antigravity',
    logo: 'providers/antigravity.png',
    status: 'official',
    limits: ['AI credits', 'Plan usage'],
    source: 'Your Antigravity sign-in',
    glow: '#4AA3DF',
  },
  {
    id: 'windsurf',
    name: 'Windsurf',
    logo: 'providers/windsurf.png',
    invert: true,
    status: 'unofficial',
    local: true,
    limits: ['Daily', 'Weekly', 'Prompt credits'],
    source: 'The plan Windsurf caches locally',
    glow: '#5EE6C8',
  },
  {
    id: 'gemini',
    name: 'Gemini CLI',
    logo: 'providers/gemini.png',
    status: 'experimental',
    limits: ['Monthly'],
    source: 'Your Gemini CLI sign-in. Usage shows when a meter is available',
    glow: '#7AA7FF',
  },
];
