---
title: JetBrains AI
description: How Quota reads JetBrains AI Assistant credits from your IDE settings, fully offline.
sidebar:
  order: 5
---

Plan credits of **JetBrains AI Assistant**, read **entirely from disk**. No network request is made.

## Limits

| Limit           | Plannable |
| --------------- | --------- |
| Monthly credits | Yes       |
| Top-up credits  | Yes       |

## Where Quota reads

`AIAssistantQuotaManager2.xml` in the `options` folder of each IDE, under:

- `~/Library/Application Support/JetBrains/`
- `~/Library/Application Support/Google/` (Android Studio)

Supported IDEs: IntelliJ IDEA (Ultimate and Community), PyCharm, WebStorm, PhpStorm, GoLand, CLion, Rider, RubyMine, DataGrip, DataSpell, RustRover, Android Studio, Aqua and Fleet. If several IDEs have the file, the most recently updated one wins. The account label is the IDE's name and version.

## Troubleshooting

- **Sign in to this provider to see its usage**: Quota found no IDE with AI Assistant data. Open your IDE, sign in to AI Assistant and use it once, then **Reconnect**.
