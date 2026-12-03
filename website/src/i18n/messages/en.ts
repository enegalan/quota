/**
 * Every sentence the site shows, in English. This file is the reference locale:
 * other locales must have exactly the same shape (`messages/index.ts` enforces it).
 *
 * Inline markup is documented in `../core.ts` (`rich`). Placeholders look like `{name}`.
 * Strings that end in `.one` / `.other` are plural pairs.
 */

export interface ProviderMessages {
  kind: string;
  summary: string;
  measures: { name: string; note?: string }[];
  connects: string[];
  /** One purpose per request in `providers.ts`, in the same order. */
  requests: string[];
  caveats: string[];
}

export const en = {
  site: {
    tagline: "A daily budget for your AI subscriptions, in the Mac menu bar.",
    description:
      "Quota watches the AI plans you already pay for—Claude, Cursor, Copilot and more—and tells you how much you can use today so the month lasts.",
    minimumMacOS: "macOS 14",
    ogImageAlt:
      "Quota wordmark with an example of today’s AI budget on macOS.",
  },

  /** Decisions the maintainer has not made yet. The site must not imply an answer. */
  pending: {
    price: "Pricing is not confirmed, so the site does not call Quota free or paid.",
    analytics: "This site ships without analytics and without cookies.",
    notarisation: "Quota is not notarised, so macOS asks you to confirm the first launch.",
  },

  layout: {
    skipToContent: "Skip to content",
    breadcrumb: "Breadcrumb",
    titleWithSite: "{title} - {site}",
  },

  nav: {
    main: "Primary",
    menu: "Open menu",
    home: "Home",
    howItWorks: "How it works",
    providers: "AI tools",
    privacy: "Privacy",
    changelog: "Release notes",
    github: "Source code",
    download: "Get Quota",
  },

  footer: {
    blurb: "Daily budgets for the AI subscriptions you already pay for.",
    currentVersion: "Version {version}",
    product: "Product",
    project: "Project",
    goodToKnow: "Also",
    repository: "Repository",
    contributing: "Contribute",
    reportIssue: "File an issue",
    disclaimer:
      "Quota is independent. It is not affiliated with, or endorsed by, Anthropic, Cursor, OpenAI, GitHub, Google, Windsurf or JetBrains. Names appear only to name the AI tools Quota can read.",
  },

  downloadButton: {
    label: "Get Quota {version}",
    detail: "Needs {macos}+. Apple Silicon and Intel.",
  },


  status: {
    available: "Available",
    experimental: "Experimental",
    next: "Next",
    candidate: "Candidate",
    planned: "Planned",
    research: "Research",
  },

  notFound: {
    title: "Missing page",
    description: "Nothing lives at this address. Return home or grab the Mac build of Quota.",
    code: "404",
    heading: "No page at this path",
    lead: "The URL may be stale or mistyped. Pick a way back.",
    home: "Home",
    download: "Get Quota",
    browse: "Or [open the repository]({url}).",
  },

  home: {
    title: "Quota - a daily budget for your AI subscriptions",
    description:
      "Quota shows how much of each AI plan you can use today, so Claude, Cursor, Copilot and the rest last until renewal. Lives in the Mac menu bar. No Quota account.",
    heading: "A daily budget for your AI subscriptions.",
    privacyLine: "No sign-up. Your usage data stays on this Mac.",
    privacyLink: "Privacy",
    glimpse: {
      label: "In the menu bar",
      lead:
        "This is the number Quota puts next to the clock: how much of your AI plan is set aside for today. The bar underneath is what you have already used of that daily budget.",
      caption: "Example numbers for the site—not a live reading from your Mac.",
    },
    contrast: {
      heading: "Provider dashboards look backward. Quota looks at today.",
      beforeLabel: "What you usually see",
      beforeValue: "{percent}% used this month",
      beforeText: "Useful history. It does not say how much you can use today.",
      afterLabel: "What Quota shows",
      afterValue: "{percent}% for today",
      afterText: "Your daily budget, so the rest of the billing period still has room.",
    },
    path: {
      heading: "How it works",
      items: [
        {
          title: "Add the AI subscriptions you already pay for",
          text: "Claude, Cursor, Copilot, Codex and the rest. Quota reuses the login those apps already keep on your Mac.",
        },
        {
          title: "Quota spreads what is left across the days until renewal",
          text: "It reads how much of each plan you have used, then sets a budget for today and for the days still ahead.",
        },
        {
          title: "Check the menu bar",
          text: "Today’s budget stays next to the clock. When usage changes, the plan updates on its own.",
        },
      ],
      more: "See the math in detail",
    },
    window: {
      heading: "The whole month, not only today",
      lead: "A calendar shows the plan day by day. A history chart compares what you used with what that morning allowed.",
    },
    capabilities: {
      heading: "What you get",
      items: [
        {
          title: "Today’s budget in the menu bar",
          text: "One glance instead of opening every provider dashboard.",
        },
        {
          title: "Updates itself",
          text: "When an AI tool reports new usage, Quota rebuilds the remaining days.",
        },
        {
          title: "Several subscriptions, one place",
          text: "Each plan keeps its own cycle and rules, listed together.",
        },
        {
          title: "Month calendar",
          text: "See how the budget is spread across the billing period.",
        },
        {
          title: "Weekday rules",
          text: "Spend more on workdays, less on weekends, or set your own weights.",
        },
        {
          title: "No extra accounts",
          text: "Quota talks to the same sources your AI apps already use.",
        },
        {
          title: "History",
          text: "Daily use against that day’s budget. Added in 1.5.0.",
        },
        {
          title: "Optional alerts",
          text: "macOS notifications when a limit hits or the day is almost spent. Added in 1.5.0.",
        },
      ],
    },
    stack: {
      heading: "AI tools",
      lead: "Quota reads the plans you already pay for.",
      all: "Details for each tool",
    },


    local: {
      heading: "Private by design",
      items: [
        {
          title: "No Quota account",
          text: "There is no Quota cloud and nothing to sign in to.",
        },
        {
          title: "Usage stays on your Mac",
          text: "Network traffic goes only to the AI providers themselves, and to GitHub for app updates.",
        },
        {
          title: "Secrets stay put",
          text: "Credentials are not written into preferences, logs or diagnostics.",
        },
        {
          title: "Open integrations",
          text: "Each AI provider is a small package in the public repository.",
        },
      ],
      more: "Full privacy page",
    },
    limits: {
      heading: "What Quota is not",
      macOnly: "**macOS only.** Needs {macos} or newer.",
      notSandboxed:
        "**Not from the App Store sandbox.** Quota must read local AI-app state and call provider APIs for you.",
      firstLaunch: "**First launch asks for trust.** {notarisation}",
    },
    contribute: {
      heading: "Missing an AI tool?",
      text: "Integrations are plugins. Clone the repo, build, or add the one you need.",
      repository: "Open the repo",
      guide: "How to contribute",
    },
    close: {
      heading: "Put today’s AI budget next to the clock.",
    },
  },

  howItWorks: {
    title: "How it works",
    heading: "How it works",
    description:
      "Quota takes what’s left in each AI plan, splits it across the days until renewal, and shows today’s budget in the Mac menu bar.",
    lead: "What’s left ÷ days left = today’s budget.",
    steps: {
      heading: "The loop",
      items: [
        {
          title: "Read usage",
          text: "How much of each plan is already used.",
        },
        {
          title: "Split the rest",
          text: "Spread what’s left until renewal. Even days, weekdays only, or your own weights.",
        },
        {
          title: "Show today",
          text: "Today’s share in the menu bar. It holds for the day; later days update when usage changes.",
        },
      ],
    },
    leftover: {
      heading: "The leftover",
      text: "Example: 40% used → Quota plans with the other 60%.",
      used: "Used",
      left: "Left",
    },
    policies: {
      heading: "Pick a shape",
      text: "Same leftover. Different weekday weights.",
      today: "Today {percent}%",
      even: { name: "Even", note: "Same every day." },
      weekdays: { name: "Weekdays", note: "Weekends off." },
      double: { name: "Weekdays ×2", note: "Weekdays twice weekends." },
    },
    tryIt: {
      heading: "Try it",
      text: "Same rules as the app.",
    },
    which: "Providers: [full list](/providers/).",
  },



  calculator: {
    used: "Used before today (% of the plan)",
    policy: "Policy",
    policyEven: "Every day the same",
    policyWeekdays: "Weekdays only",
    policyCustom: "Custom weights per weekday",
    today: "Today",
    useToday: "Use today’s date",
    renewal: "Renews on (last day of the period)",
    datePicker: {
      choose: "Choose a date",
      previousMonth: "Previous month",
      nextMonth: "Next month",
    },
    weights: "Weight of each weekday (0 skips the day)",
    prompt: "Enter a usage between 0 and 100.",
    nothingToPlan:
      "No day is left to plan, so Quota keeps the remaining {remaining} unplanned. Check that the renewal date is not before today and that at least one day has a weight above 0.",
    plannedFor: "Planned for {date}",
    left: {
      one: "{remaining} left across {count} day, to the end of {end}.",
      other: "{remaining} left across {count} days, to the end of {end}.",
    },
    nextDays: "Next days",
  },

  product: {
    menuBar: "Menu bar",
    menuBarLabel: "Menu bar sample showing Quota with {percent}% budgeted for today",
    inMenuBar: "Pinned in the menu bar",
    planUsed: "{percent}% of the plan already used",
    today: "Your budget for today",
    planned: "of your AI plan",
    barLabel: "{used}% used of {planned}% budgeted for today",
    used: "Used today",
    remaining: "Left for today",
    daysRemaining: "{days} days left · Renews {date}",
    updated: "Example · two minutes ago",
    otherQuotas: "Other plans",
    calendar: {
      daily: "Daily budget",
      caption: "{month}: used % on past days, budgeted % on days ahead",
      legendUsed: "Used",
      legendPlanned: "Budgeted",
    },
    history: {
      title: "Recent days",
      subtitle: "What you used versus that day’s budget",
      label:
        "Bars of daily use from {from} to {to} against each day’s budget. {over} of {total} days went over.",
      within: "Used",
      plan: "Day’s budget",
    },
  },

  providers: {
    indexTitle: "AI tools",
    indexDescription:
      "Claude, Cursor, Codex, Copilot, Gemini, Windsurf, Antigravity and JetBrains AI—what Quota reads and how it connects.",
    indexLead: "Open a tool for meters, sign-in and network calls.",
    today: {
      heading: "In the app",
      text: "Bundled with Quota {version}.",
      measures: "Meters",
      legend:
        "**Available** reads live usage. **Experimental** ships, but has no usage source yet.",
    },
    notYet: {
      heading: "Not yet",
      text: "Tracked in the catalogue. No page until there is something to connect.",
      caption: "Tools still outside the app",
      provider: "Tool",
      status: "State",
      paces: "Would pace",
      generated:
        "From [PROVIDERS.md]({catalogueUrl}). Missing one? [Open an issue]({issuesUrl}).",
    },

    page: {
      title: "{name} paced in the Mac menu bar",
      description:
        "Daily room left in your {name} plan. What Quota measures, how it finds a sign-in and which requests it makes.",
      website: "{name} site",
      measures: "Meters Quota tracks",
      measuresNote:
        "Any limit that lasts at least a week can become a quota: Quota takes the provider’s renewal date and spreads what remains. [How the split works.](/how-it-works/)",
      connects: "Where the sign-in comes from",
      connectsLead:
        "Quota never asks for a password. It looks for a session the tool already left on the Mac.",
      requests: "Network calls",
      requestsNone: "None. This plugin only reads local files.",
      requestsLead: "Each refresh, from your Mac, with the existing sign-in:",
      thingsToKnow: "Caveats",
      undocumented:
        "Not a documented public API. {name} can change or drop it, and reporting pauses until Quota catches up.",
      checked: "Verified against Quota {version} and the plugin source.",
      others: "More tools",
      askAnother: "Request one",
    },
    items: {
      "claude-code": {
        kind: "Command-line tool",
        summary:
          "The usage your Claude subscription reports, through Claude Code or the Claude app.",
        measures: [
          {
            name: "5-hour session",
            note: "Shown in the menu bar. Too short to plan, so it is not a quota.",
          },
          { name: "Weekly" },
          { name: "Weekly Opus" },
          { name: "Weekly Sonnet" },
        ],
        connects: [
          "Sign in to Claude Code. Quota reads that sign-in from the macOS Keychain item Claude Code writes, or from ~/.claude/.credentials.json.",
          "No Claude Code? Signing in to the Claude desktop app is enough (added in 1.4.14).",
        ],
        requests: ["Reads the limits Claude Code itself shows."],
        caveats: [
          "Only limits whose window lasts at least a week can become quotas. The 5-hour session stays a menu bar limit.",
        ],
      },
      cursor: {
        kind: "Code editor",
        summary: "The plan usage that the Cursor dashboard reports.",
        measures: [{ name: "Included Models" }, { name: "Other Models" }],
        connects: [
          "Sign in to Cursor. Quota reads the session Cursor keeps in its own local state, then the Keychain, then known auth files.",
        ],
        requests: ["Current billing period usage.", "Usage summary for the same account."],
        caveats: [
          "This integration is unofficial. Cursor has changed or removed dashboard endpoints without notice before.",
        ],
      },
      codex: {
        kind: "Command-line tool",
        summary: "Codex plan usage and limits from your ChatGPT subscription.",
        measures: [
          {
            name: "5-hour session",
            note: "Shown in the menu bar. Too short to plan, so it is not a quota.",
          },
          { name: "Weekly" },
        ],
        connects: [
          "Sign in to Codex with ChatGPT. Quota reads that sign-in from the Keychain item Codex writes, or from auth.json in your Codex home folder.",
        ],
        requests: ["Reads the same meters Codex’s /status command shows."],
        caveats: [],
      },
      copilot: {
        kind: "IDE assistant",
        summary: "Premium usage, chat, completions and plan limits from GitHub Copilot.",
        measures: [{ name: "Premium requests" }, { name: "Chat" }, { name: "Completions" }],
        connects: [
          "Quota looks for a token in the COPILOT_GITHUB_TOKEN, GH_TOKEN, GITHUB_TOKEN or COPILOT_TOKEN environment variables, then in Copilot CLI’s own store, then asks the GitHub CLI (gh auth token).",
        ],
        requests: ["Live Copilot entitlement and usage.", "Names the signed-in account."],
        caveats: [],
      },
      "gemini-cli": {
        kind: "Command-line tool",
        summary:
          "Included in Quota 1.5.0 as an unofficial integration. There is no documented public usage meter for it yet, so Quota can only report usage that a local snapshot provides.",
        measures: [{ name: "Monthly", note: "Only when a local usage snapshot exists." }],
        connects: [
          "Quota reads the sign-in the Gemini CLI saves in ~/.gemini/oauth_creds.json to identify the account.",
        ],
        requests: [],
        caveats: [
          "The plugin makes no network request. It reads ~/.gemini/quota_usage_snapshot.json when other tooling has left one there, and otherwise has nothing to report.",
          "Usage is reported when a meter is available, or from test fixtures while the public meter is incomplete.",
        ],
      },
      windsurf: {
        kind: "Code editor",
        summary: "Credits and limits from the plan Windsurf caches locally in its editor state.",
        measures: [{ name: "Daily" }, { name: "Weekly" }, { name: "Prompt credits" }],
        connects: [
          "Sign in to Windsurf. Quota reads the plan the editor stores in its own state database.",
        ],
        requests: [],
        caveats: [
          "This integration is unofficial. It depends on the format of Windsurf’s local state, which Windsurf can change.",
          "The plugin makes no network request of its own.",
        ],
      },
      antigravity: {
        kind: "Code editor",
        summary: "Antigravity platform AI credits and quota.",
        measures: [{ name: "AI credits" }, { name: "Plan usage" }],
        connects: [
          "Quota reads Antigravity’s auth.json from ~/.config/antigravity, ~/.antigravity or Application Support.",
        ],
        requests: ["Usage and quota.", "Names the signed-in account."],
        caveats: ["The endpoint was discovered rather than published, so it may change."],
      },
      jetbrains: {
        kind: "IDE assistant",
        summary: "Plan credits per IDE and month from JetBrains AI Assistant.",
        measures: [{ name: "Monthly credits" }, { name: "Top-up credits" }],
        connects: [
          "Nothing to sign in to. Quota reads the quota file that each JetBrains IDE or Android Studio writes in its own settings folder.",
        ],
        requests: [],
        caveats: ["The plugin makes no network request. It only reads files on your Mac."],
      },
    } satisfies Record<string, ProviderMessages>,
  },

  privacy: {
    title: "Privacy",
    heading: "Privacy",
    description:
      "No Quota account, no Quota servers. Where sign-ins are read, what stays on disk, and every network call from your Mac.",
    lead: "No Quota login. No Quota cloud. Usage stays on this Mac.",
    rules: {
      heading: "The rules",
      items: [
        {
          title: "No Quota account",
          text: "Nothing to sign up for. No Quota backend.",
        },
        {
          title: "Reuse existing sign-ins",
          text: "Quota reads the session each AI tool already keeps. It does not keep a copy, and it never writes it back.",
        },
        {
          title: "Secrets stay local",
          text: "Anything Quota stores goes in the macOS Keychain—not preferences, logs or diagnostics.",
        },
        {
          title: "Diagnostics stay boring",
          text: "Copy Diagnostic Dump prints ids and counts. It never opens the Keychain or asks for a secret.",
        },
      ],
    },
    onYourMac: {
      heading: "On disk",
      text: "JSON under `~/Library/Application Support/Quota`: quotas, readings, history, plans, preferences, notification state. No cloud copy. Notifications stay on-device via macOS.",
    },
    requests: {
      heading: "Network",
      lead: "Two kinds of request. Both leave from your Mac, straight to the service.",
      toProviders: "Providers — your own usage",
      caption: "Requests each integration makes",
      none: "Local files only",
      undocumented:
        "Some endpoints are undocumented. A provider can change them; that breaks the read, not what Quota sends.",
      toGithub: "GitHub — update check",
      github:
        "At most once a day, Quota asks `api.github.com` for the latest release. Off in Settings. No usage data on the wire.",
    },
    checked: "Checked against Quota {version}. Wrong? [Open an issue]({issuesUrl}).",
  },



  download: {
    title: "Get Quota",
    heading: "Get Quota",
    description: "Download Quota {version} for macOS. Apple Silicon (`arm64`) or Intel (`x86_64`).",
    lead: "Version {version}. Needs {macos}+.",
    price: "{price}",
    choose: {
      heading: "Download",
      help: "Apple menu → About This Mac. Apple M1 or later → Apple Silicon. Intel → Intel.",
      appleSilicon: { name: "Apple Silicon", chips: "M1 · M2 · M3 · M4+" },
      intel: { name: "Intel", chips: "Intel processors" },
      button: "Download {arch}",
      checksum: "SHA-256",
      pointsTo: "v{version}, released {date}. Older builds: [releases]({releasesUrl}).",
      pointsToUndated: "v{version}. Older builds: [releases]({releasesUrl}).",
    },
    install: {
      heading: "Install",
      items: [
        "Unzip and move `Quota.app` to `/Applications`.",
        "Open it. If macOS blocks it: **System Settings → Privacy & Security → Open Anyway**.",
        "Connect an AI plan. Today’s budget shows in the menu bar.",
      ],
      once: "{notarisation} Once.",
    },
    verify: {
      heading: "Verify",
      text: "Put the zip and `.sha256` in the same folder, then:",
    },
    update: {
      heading: "Updates",
      text: "Quota checks GitHub about once a day (off in Settings). Replace `Quota.app` when a newer build is out.",
    },
    curious: "Want the math first? [How it works](/how-it-works/).",
  },


  changelog: {
    title: "Release notes",
    heading: "Release notes",
    description: "What changed in each Quota release, newest first.",
    lead: "Newest first. From the repository changelog.",
    generated: "From [CHANGELOG.md]({changelogUrl}). Builds on [GitHub]({releasesUrl}).",
    jump: "Versions",
    unreleased: "Unreleased",
    unreleasedNote: "Merged, not shipped yet.",
    nothingPending: "Nothing pending.",
  },
};


export type Messages = typeof en;
