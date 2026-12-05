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
    tagline: "How much of your AI quota can you use today?",
    description:
      "Quota is a macOS menu bar app that turns your AI subscription usage into a daily allowance, so you reach the renewal date without running out.",
    minimumMacOS: "macOS 14",
    ogImageAlt:
      "Quota, a macOS menu bar app that shows how much of your AI subscription you can use today.",
  },

  layout: {
    breadcrumb: "Breadcrumb",
    titleWithSite: "{title} - {site}",
  },

  nav: {
    main: "Main",
    menu: "Menu",
    home: "Home",
    howItWorks: "How it works",
    providers: "Providers",
    privacy: "Privacy",
    changelog: "Changelog",
    github: "GitHub",
    download: "Download",
    downloadPage: "Download page",
  },

  footer: {
    blurb: "A native macOS menu bar app that turns AI subscription usage into a daily allowance.",
    currentVersion: "Current version {version}",
    product: "Product",
    project: "Project",
    repository: "GitHub repository",
    contributing: "Contributing guide",
    reportIssue: "Report an issue",
  },

  downloadButton: {
    label: "Download Quota {version}",
    forArch: "ZIP for {arch}",
    appleSilicon: "Apple Silicon",
    intel: "Intel",
    docs: "Read the docs",
    newTab: "(opens in a new tab)",
    otherBuilds: "Other downloads",
    zip: "ZIP download",
    allReleases: "All releases",
    detail:
      "Needs {macos}+. Apple Silicon and Intel.",
    which: "Which file do I need?",
  },

  status: {
    available: "Available",
    experimental: "Limited",
    next: "Next",
    candidate: "Candidate",
    planned: "Planned",
    research: "Research",
  },

  notFound: {
    title: "Page not found",
    description: "This page does not exist. Go back to the Quota home page or download the app.",
    code: "Error 404",
    heading: "That page is not here",
    lead: "The link may be old or mistyped. These will get you back on track.",
    home: "Go to the home page",
    download: "Download Quota",
    browse: "Or [browse the repository]({url}).",
  },

  home: {
    title: "Quota - AI usage pacing in your Mac menu bar",
    description:
      "Quota is a macOS menu bar app that turns your AI subscription usage into a daily allowance, so you never run out before renewal. No account needed.",
    heading: "How much of your AI quota can you use ==today?==",
    noAccount: "No account. Your usage data stays on your Mac.",
    howPrivacyWorks: "How privacy works",
    exampleSticker: "Example figures",
    problem: {
      heading: "Your provider shows what you spent. Quota plans what is left.",
      dashboardLabel: "A provider dashboard",
      dashboardValue: "{percent}% used",
      dashboardText: "A total for the cycle. It leaves the arithmetic to you.",
      quotaLabel: "Quota",
      quotaValue: "{percent}% today",
      quotaText:
        "What you can use today to reach the renewal date, given what you have used and the days left.",
    },
    plan: {
      heading: "The whole period, day by day",
      lead: "A calendar shows the plan for every day and a chart compares what you used with it. Both are in the app.",
    },
    steps: {
      heading: "Three steps",
      items: [
        {
          title: "Connect your AI subscriptions",
          text: "Pick the services you use. Quota finds the sign-in those tools already keep on your Mac and shows their limits right away.",
        },
        {
          title: "Quota calculates your daily allowance",
          text: "It reads how much you have used and spreads what is left over the days until the next cycle.",
        },
        {
          title: "Check the menu bar",
          text: "Today's allowance and the days left are there at a glance. Quota recalculates whenever a provider reports new usage.",
        },
      ],
      more: "See how Quota calculates the daily allowance",
    },
    features: {
      heading: "What you get",
      items: [
        {
          title: "Daily allowance in the menu bar",
          text: "See how much you can use today for each subscription, without opening the app.",
        },
        {
          title: "Automatic pacing",
          text: "Quota works out what you can spend each remaining day and recalculates by itself when usage changes.",
        },
        {
          title: "Several subscriptions at once",
          text: "Manage every provider from one window, each quota with its own renewal cycle and policy.",
        },
        {
          title: "Usage calendar",
          text: "A month view with the plan for every day, so you see how your allowance is spread.",
        },
        {
          title: "Custom policies",
          text: "Weight each day of the week, or set your own rules per subscription. Use more on weekdays and less at weekends.",
        },
        {
          title: "Hands-off updates",
          text: "Quota reads the usage each provider reports and keeps the plan current. You do nothing.",
        },
        {
          title: "Usage history",
          text: "A daily chart of measured usage against the plan, with the days over plan marked. New in {version}.",
        },
        {
          title: "macOS notifications",
          text: "Optional alerts when a limit is reached, a provider needs action, or the day's allowance is nearly spent. New in {version}.",
        },
      ],
    },
    marquee: { label: "Integrations that ship in Quota" },
    connectOnly: {
      heading: "Connect a tool and see its limits. No quota to set up.",
      lead: "As soon as a tool is connected, Quota shows every limit that provider reports: the 5-hour session, weekly, monthly or whatever it offers. You do not have to enter a quota or a renewal date for that.",
      onlyTitle: "Just connected",
      onlyText: "Usage bars and reset times for each limit the provider reports.",
      planTitle: "With a quota added",
      planText: "Optional. Add a renewal date and Quota also works out your daily allowance and plans the days until renewal.",
      limitsLabel: "Limits shown for {name}",
    },
    privacy: {
      heading: "Private by design",
      items: [
        {
          title: "No account, no cloud",
          text: "No backend and no sync. Quota keeps its data in Application Support on your Mac.",
        },
        {
          title: "No telemetry",
          text: "No analytics and no crash reporting in the app. Requests go only to your providers and to GitHub, once a day, to check for updates. You can turn the update check off.",
        },
        {
          title: "Read-only sign-ins",
          text: "Quota reads the sign-in your tools already keep and never writes it back. It is not put in preferences, logs or the diagnostic dump.",
        },
        {
          title: "Nothing to paste",
          text: "No API keys to enter. If a tool is signed in on your Mac, Quota can look for its sign-in there.",
        },
      ],
    },
    faq: {
      heading: "Questions and limits",
      items: [
        {
          question: "Which Macs does Quota run on?",
          answer:
            "Only macOS. Quota needs {macos} or later, and there are separate builds for Apple Silicon and Intel.",
        },
        {
          question: "Why does macOS ask me to confirm the first launch?",
          answer:
            "Quota is not notarised, so macOS blocks the first launch. Open System Settings, go to Privacy & Security and choose Open Anyway. This happens once.",
        },
        {
          question: "Why is Quota not sandboxed?",
          answer:
            "It reads the local state of provider apps and makes network requests for you, which the macOS sandbox would block. Install it only from the official releases.",
        },
        {
          question: "Does Quota need an account or an API key?",
          answer:
            "No. It reads the sign-in your tools already keep on your Mac. A tool that is not signed in shows as disconnected.",
        },
        {
          question: "Which limits can Quota plan?",
          answer:
            "Limits whose window lasts at least a week can become quotas. Shorter windows, such as a 5-hour session, stay in the menu bar as limits.",
        },
        {
          question: "Can an integration stop working?",
          answer:
            "Yes. Several providers have no documented public usage API, so the source can change without notice. The integration then stops reporting until Quota is updated.",
        },
      ],
    },
    open: {
      heading: "Open to contributions",
      text: "Need a provider that is missing? Each integration is a small plugin. Read the code, build it from source, or write your own.",
      repository: "View the repository",
      guide: "Contributing guide",
    },
    cta: {
      heading: "Know what you can use today",
    },
  },

  howItWorks: {
    title: "How Quota calculates your daily AI allowance",
    heading: "How Quota works out your daily allowance",
    description:
      "Quota spreads the usage you have left over the days until renewal. See the arithmetic, the weekday weights and a worked example you can try yourself.",
    lead: "What's left ÷ days left = today's budget.",
    flow: {
      heading: "From your tools to your menu bar",
      label: "Four stages: connect, read, plan, show",
      items: [
        {
          title: "Connect",
          text: "Quota finds the sign-in each tool already keeps on your Mac.",
        },
        {
          title: "Read",
          text: "On each refresh it asks the provider for your usage, or reads local files, depending on the tool.",
        },
        {
          title: "Plan",
          text: "It divides what is left over the days until renewal, using your policy.",
        },
        {
          title: "Show",
          text: "Today's allowance and the days left appear in the menu bar and the popover.",
        },
      ],
      privacy:
        "What each integration reads and requests: [privacy details](/privacy/) and [providers](/providers/).",
    },
    leftover: {
      heading: "The leftover",
      example: "Example: {used}% used → Quota plans with the other {left}%.",
      used: "Used",
      left: "Left",
    },
    example: {
      heading: "Pick a shape",
      lead: "Same leftover. Different weekday weights.",
      today: "Today {percent}%",
      caption: "Three weekday-weight shapes for the same leftover",
      shapes: {
        even: { name: "Even", blurb: "Same every day." },
        weekdays: { name: "Weekdays", blurb: "Weekends off." },
        weekdaysDouble: { name: "Weekdays ×2", blurb: "Weekdays twice weekends." },
      },
    },
    tryIt: {
      heading: "Try it",
      text: "The calculator below runs the same rules for the even, weekdays-only and custom-weight policies.",
    },
    which: "Which services Quota reads: [see the provider list](/providers/).",
  },

  calculator: {
    used: "Used before today (% of the plan)",
    policy: "Policy",
    policyEven: "Every day the same",
    policyWeekdays: "Weekdays only",
    policyCustom: "Custom weights per weekday",
    today: "Today",
    useToday: "Use today's date",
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
    popover: {
      title: "Usage overview",
      count: "2 integrations",
      session: "5-hour session",
      weekly: "Weekly",
      used: "{percent}% used",
      today: "Today",
      todayLine: "{used}% / {planned}% today",
      todayLeft: "{percent}% remaining today",
      resets: "Resets {date}.",
      menuBar: "Today {today}% – 5h {session}% – 1w {weekly}%",
      menuBarNoQuota: "5h {session}% – 1w {weekly}%",
      updated: "Updated 2 minutes ago.",
      open: "Open",
      refresh: "Refresh",
      quit: "Quit",
      claudeSession: "Resets {date} at 6:30 PM.",
      claudeWeekly: "Resets {date} at 9:00 AM.",
      codexSession: "Resets {date} at 8:15 PM.",
      codexWeekly: "Resets {date} at 11:40 AM.",
    },
    popoverLabel:
      "Example of the Quota popover with invented figures: Claude and Codex, each with a 5-hour session and a weekly limit shown as usage bars plus today's planned allowance, the menu bar item above it, and Open, Refresh and Quit buttons.",
    menuBarLabel: "A macOS menu bar showing Quota with {percent}% planned for today",
    inMenuBar: "In the menu bar",
    planUsed: "{percent}% of the plan used",
    today: "Today",
    planned: "planned",
    barLabel: "{used}% used of {planned}% planned today",
    used: "used",
    remaining: "remaining",
    daysRemaining: "{days} days remaining · Resets {date}",
    updated: "Updated 2 minutes ago",
    otherQuotas: "Other quotas",
    calendar: {
      daily: "Daily plan",
      caption:
        "{month}: each day shows the planned share of the quota and how much was used",
    },
    history: {
      title: "Usage history",
      subtitle: "Percent of plan, per day",
      label:
        "Bar chart of daily usage from {from} to {to} against each day's plan. {over} of {total} days were over plan.",
      within: "Within plan",
      over: "Over plan",
      plan: "That day's plan",
    },
  },

  providers: {
    indexTitle: "Supported AI providers",
    indexDescription:
      "See which AI coding tools Quota reads: Claude Code, Cursor, Codex, Copilot, Gemini CLI, Windsurf, Antigravity and JetBrains AI, and what each one measures.",
    indexLead:
      "Quota works with AI coding tools: editors, IDE assistants and command-line tools.",
    today: {
      measures: "Measures:",
      legend:
        "**Available** means Quota reads real usage from the provider. **Limited** means the integration has no usage source of its own yet.",
    },
    notYet: {
      heading: "Not available yet",
      text: "These have no page, because there is nothing to connect yet. **Next** is under investigation now. A **candidate** must pass a discovery spike before it is scheduled. **Research** depends on a public API or local source that is not known to work.",
      caption: "Providers that are not in the app yet",
      provider: "Provider",
      status: "Status",
      paces: "What Quota would pace",
      generated:
        "This table is generated from [PROVIDERS.md]({catalogueUrl}) in the repository. Missing a tool? [Open an issue]({issuesUrl}).",
    },
    page: {
      title: "{name} usage in your Mac menu bar",
      description:
        "See how much of your {name} allowance you can use each day. What Quota measures for {name}, how it connects and what it requests.",
      website: "{name} website",
      measures: "What Quota measures",
      measuresNote:
        "For each limit that lasts at least a week, Quota can create a quota: it takes the renewal date the provider reports and spreads what is left over the remaining days. [See how the calculation works.](/how-it-works/)",
      connects: "How it connects",
      connectsLead:
        "Quota does not ask for your password. It looks for a sign-in that is already on your Mac.",
      requests: "What Quota requests",
      requestsNone:
        "Nothing. This integration reads files on your Mac and makes no network request.",
      requestsLead: "On each refresh, Quota makes these requests with your sign-in, from your Mac:",
      thingsToKnow: "Things to know",
      undocumented:
        "The source is not a documented public API. {name}'s maker can change or remove it without notice, and the integration would then stop reporting until Quota is updated.",
      checked: "Checked against Quota {version} and the integration's source code.",
      others: "Other providers",
      askAnother: "Ask for another",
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
        requests: ["Reads the same meters Codex's /status command shows."],
        caveats: [],
      },
      copilot: {
        kind: "IDE assistant",
        summary: "Premium usage, chat, completions and plan limits from GitHub Copilot.",
        measures: [{ name: "Premium requests" }, { name: "Chat" }, { name: "Completions" }],
        connects: [
          "Quota looks for a token in the COPILOT_GITHUB_TOKEN, GH_TOKEN, GITHUB_TOKEN or COPILOT_TOKEN environment variables, then in Copilot CLI's own store, then asks the GitHub CLI (gh auth token).",
        ],
        requests: ["Live Copilot entitlement and usage.", "Names the signed-in account."],
        caveats: [],
      },
      "gemini-cli": {
        kind: "Command-line tool",
        summary:
          "Included in Quota {version} as an unofficial integration. There is no documented public usage meter for it yet, so Quota can only report usage that a local snapshot provides.",
        measures: [{ name: "Monthly", note: "Only when a local usage snapshot exists." }],
        connects: [
          "Quota reads the sign-in the Gemini CLI saves in ~/.gemini/oauth_creds.json to identify the account.",
        ],
        requests: [],
        caveats: [
          "The plugin makes no network request. It reads ~/.gemini/quota_usage_snapshot.json when other tooling has left one there, and otherwise has nothing to report.",
          "There is no public usage meter for Quota to read yet.",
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
          "This integration is unofficial. It depends on the format of Windsurf's local state, which Windsurf can change.",
          "The plugin makes no network request of its own.",
        ],
      },
      antigravity: {
        kind: "Code editor",
        summary: "Antigravity platform AI credits and quota.",
        measures: [{ name: "AI credits" }, { name: "Plan usage" }],
        connects: [
          "Quota reads Antigravity's auth.json from ~/.config/antigravity, ~/.antigravity or Application Support.",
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
    title: "Quota privacy and security",
    description:
      "Quota has no account and no backend. See where credentials are read from, what stays on your Mac and the requests Quota makes on your behalf.",
    lead: "No Quota login. No Quota cloud. Usage stays on this Mac.",
    credentials: {
      heading: "Credentials",
      items: [
        "Integrations read the sign-in that a provider's own tool already keeps, such as the macOS Keychain item Claude Code writes. They read it again on every refresh instead of keeping a copy, and they never write it back.",
        "A credential that Quota itself stores goes in the macOS Keychain. Quota does not put credentials in preferences files, in logs or in the diagnostic dump.",
        "Quota → Copy Diagnostic Dump prints identifiers and counts for support. It never opens the Keychain and never asks an integration for a secret.",
      ],
    },
    onYourMac: {
      heading: "What stays on your Mac",
      text: "Quota keeps its data as JSON files in the `Quota` folder inside `~/Library/Application Support`: your quotas, the readings and daily history, the plans, your preferences and which notifications it has already shown. There is no cloud storage. Notifications are delivered by macOS on your Mac.",
    },
    requests: {
      heading: "Requests Quota makes",
      lead: "The app has two kinds of network request. Both come from your Mac, directly to the service.",
      toProviders: "To each provider, for your own usage",
      caption: "Requests each integration makes",
      integration: "Integration",
      requests: "Requests",
      onWire: "On the wire",
      onWireLead: "These integrations call a provider endpoint from your Mac.",
      onDisk: "On disk only",
      onDiskLead: "No network call. Quota only reads files already on this Mac.",
      none: "None. These read files on your Mac.",
      undocumented:
        "Several of these endpoints are not documented public APIs, so a provider can change them. That affects whether an integration works, not what Quota sends.",
      toGithub: "To GitHub, to check for new versions",
      github:
        "Quota asks `api.github.com` for the latest release of the Quota repository, at most once a day. This is on by default and can be turned off in Settings. The request carries no usage data.",
    },
    sandbox: {
      heading: "Why Quota is not sandboxed",
      text: "The app needs to read the local state of provider apps and make network requests for you, which the App Sandbox would block. Its only entitlement is the one that turns the sandbox off. Because of that, only install Quota from the official releases and check the checksum on the [download page](/download/).",
    },
    faq: {
      heading: "Questions",
      items: [
        {
          question: "Does Quota need an account?",
          answer: "No. Quota has no sign-up and no server of its own.",
        },
        {
          question: "Does Quota send my usage anywhere?",
          answer:
            "No. Your usage stays on your Mac. Quota only makes the requests listed on this page: to each provider for your own usage, and to GitHub to check for new versions.",
        },
        {
          question: "Does Quota collect analytics?",
          answer:
            "The app's code contains two kinds of network request: the provider requests and the update check. There is no analytics or crash reporting in them.",
        },
        {
          question: "Why is Quota not sandboxed?",
          answer:
            "It has to read the local state of provider apps and make network requests on your behalf. The entitlement set is kept to the minimum, and the only one declared turns the App Sandbox off.",
        },
      ],
    },
    checked:
      "Checked against Quota {version}. Something looks wrong? [Open an issue]({issuesUrl}).",
  },

  download: {
    title: "Download Quota for Mac",
    description:
      "Download Quota {version} for macOS 14 or later. Choose the arm64 build for Apple Silicon or x86_64 for Intel, then install in three steps.",
    lead: "Quota {version} for macOS 14 or later, on Apple Silicon and Intel. Choose the file that matches your Mac.",
    choose: {
      heading: "Choose your file",
      help: "Not sure which Mac you have? Open the Apple menu and choose About This Mac. A chip named Apple M1 or later means Apple Silicon. A processor named Intel means Intel.",
      appleSilicon: { name: "Apple Silicon", chips: "M1, M2, M3, M4 and later" },
      intel: { name: "Intel", chips: "Macs with an Intel processor" },
      recommended: "Recommended",
      button: "Download {arch}",
      checksum: "SHA-256 checksum",
      pointsTo:
        "These links point to version {version} (released {date}). For any other version, open the [latest release on GitHub]({latestUrl}) or the [list of all releases]({releasesUrl}).",
      pointsToUndated:
        "These links point to version {version}. For any other version, open the [latest release on GitHub]({latestUrl}) or the [list of all releases]({releasesUrl}).",
    },
    install: {
      eyebrow: "Setup",
      heading: "Install in three steps",
      items: [
        {
          title: "Drop it in Applications",
          text: "Unzip the download and move `Quota.app` to `/Applications`.",
        },
        {
          title: "Allow the first open",
          text: "If macOS blocks it, open **System Settings > Privacy & Security**, click **Open Anyway** next to Quota and confirm.",
        },
        {
          title: "Connect a provider",
          text: "Add an AI subscription and its renewal date. Today's allowance shows up in the menu bar.",
        },
      ],
    },
    verify: {
      eyebrow: "Integrity",
      heading: "Check the download",
      terminal: "Terminal",
      text: "Each file has a checksum published next to it on the release. To check it, put both files in the same folder and run this in Terminal. It should print `OK`.",
    },
    faq: {
      heading: "Questions",
      items: [
        {
          question: "Why does macOS say it cannot verify Quota?",
          answer:
            "Quota is not notarised by Apple, so macOS blocks the first launch. Open System Settings, go to Privacy & Security, scroll down, click Open Anyway next to Quota and confirm.",
        },
        {
          question: "How do I update Quota?",
          answer:
            "Quota checks GitHub about once a day for a newer release, and you can turn that off in Settings. When there is one, download it from the release page and replace Quota.app in Applications.",
        },
        {
          question: "How do I uninstall Quota?",
          answer:
            "Quit Quota and drag Quota.app from Applications to the Trash. Its data is in the Quota folder inside ~/Library/Application Support, which you can delete too.",
        },
      ],
    },
  },

  changelog: {
    title: "Quota changelog",
    description:
      "Every Quota release with its date and what changed, from new features to fixes. Generated from the CHANGELOG.md in the Quota repository.",
    lead: "What changed in each version of Quota, newest first.",
    generated:
      "Generated from [CHANGELOG.md]({changelogUrl}) each time the site is built. Releases themselves are on [GitHub]({releasesUrl}).",
    jump: "Jump to a version",
    unreleased: "Unreleased",
    unreleasedNote: "Changes merged but not yet published in a release.",
    nothingPending: "Nothing pending right now.",
  },
};

export type Messages = typeof en;
