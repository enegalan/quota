---
name: Quota
description: A loud, playful neo-brutalist site for a menu bar app that answers one question.
colors:
  cream: "#FFF4D6"
  paper: "#FFFFFF"
  butter: "#FFEBB5"
  ink: "#14110F"
  umber: "#4A4036"
  electric-blue: "#2A44F5"
  electric-blue-hover: "#1E34D0"
  electric-blue-active: "#1627A8"
  highlighter: "#FFD21F"
  bubblegum: "#FF5FA2"
  lime: "#7CFF6B"
  focus-magenta: "#E0007A"
  ok-green: "#0B6B2E"
  warn-umber: "#8A4B00"
  over-red: "#C4001F"
  night-violet: "#15111F"
  night-panel: "#211A33"
  night-inset: "#2C2344"
  night-cream: "#FFF4D6"
  night-periwinkle: "#8FA2FF"
typography:
  display:
    fontFamily: "Bricolage Grotesque Variable, ui-sans-serif, system-ui, sans-serif"
    fontSize: "4.5rem"
    fontWeight: 800
    lineHeight: 1.02
    letterSpacing: "-0.03em"
  headline:
    fontFamily: "Bricolage Grotesque Variable, ui-sans-serif, system-ui, sans-serif"
    fontSize: "2.25rem"
    fontWeight: 800
    lineHeight: 1.05
    letterSpacing: "-0.03em"
  figure:
    fontFamily: "Bricolage Grotesque Variable, ui-sans-serif, system-ui, sans-serif"
    fontSize: "3.75rem"
    fontWeight: 800
    lineHeight: 1
    letterSpacing: "-0.03em"
  body:
    fontFamily: "Bricolage Grotesque Variable, ui-sans-serif, system-ui, sans-serif"
    fontSize: "1rem"
    fontWeight: 400
    lineHeight: 1.6
  label:
    fontFamily: "Bricolage Grotesque Variable, ui-sans-serif, system-ui, sans-serif"
    fontSize: "0.75rem"
    fontWeight: 800
    letterSpacing: "0.025em"
  code:
    fontFamily: "JetBrains Mono Variable, ui-monospace, Menlo, monospace"
    fontSize: "0.85em"
    fontWeight: 400
rounded:
  md: "6px"
  lg: "8px"
  xl: "12px"
spacing:
  xs: "8px"
  sm: "12px"
  md: "20px"
  lg: "28px"
  xl: "48px"
components:
  button-primary:
    backgroundColor: "{colors.electric-blue}"
    textColor: "{colors.paper}"
    rounded: "{rounded.xl}"
    padding: "10px 20px"
    height: "44px"
  button-secondary:
    backgroundColor: "{colors.highlighter}"
    textColor: "{colors.ink}"
    rounded: "{rounded.xl}"
    padding: "10px 20px"
    height: "44px"
  card:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink}"
    rounded: "{rounded.xl}"
    padding: "24px"
  card-emphasis:
    backgroundColor: "{colors.highlighter}"
    textColor: "{colors.ink}"
    rounded: "{rounded.xl}"
    padding: "28px"
  sticker:
    backgroundColor: "{colors.bubblegum}"
    textColor: "{colors.ink}"
    rounded: "{rounded.lg}"
    padding: "4px 12px"
  status-badge:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ok-green}"
    rounded: "{rounded.md}"
    padding: "2px 10px"
---

# Design System: Quota

## Overview

**Creative North Star: "The Arcade Scoreboard"**

Quota's site is loud on purpose. Flat saturated colour, thick ink outlines, hard offset shadows and one oversized headline turn a spreadsheet chore into something with a pulse. The product is still a small instrument that answers one question, so the figure stays the star; the style around it just refuses to be polite.

The mood is bold, playful and a little cheeky, never anxious. Humour comes from stickers, tilted labels, a highlighter on the key word and buttons that physically press in. It never comes from scare tactics: Quota helps people pace themselves, so the site does not countdown, nag or imply they are running out.

Light is warm cream with ink outlines. Dark is deep violet with cream outlines and pink shadows. They are designed as a pair, not as a skin.

**Key Characteristics:**

- 2px ink outlines on every container and control.
- Hard offset shadows (no blur) as the only depth, 6px on cards and 4px on buttons.
- Flat fills: cream page, white cards, highlighter yellow for emphasis, bubblegum pink for stickers, electric blue for the action.
- One huge display headline with a tilted highlighter word.
- Pressed-button feedback: lift on hover, sink on press.
- Status and data never rely on colour alone.

## Colors

Saturated flat colour on warm neutrals, with ink doing the structural work.

### Primary

- **Electric Blue** (#2A44F5): The action. Primary button fill, links, the live bar. White text on it is 6.5:1.
- **Night Periwinkle** (#8FA2FF): Dark-theme action, with Night Violet text.

### Secondary

- **Highlighter** (#FFD21F): Emphasis. The marker behind the key word, the secondary button, the Quota comparison card, the footer, link hover. Always carries Ink text.
- **Bubblegum** (#FF5FA2): Stickers and step numbers, and the shadow colour in dark mode.
- **Lime** (#7CFF6B): Small positive tags such as "In the menu bar".

### Neutral

- **Cream** (#FFF4D6) / **Night Violet** (#15111F): Page.
- **Paper** (#FFFFFF) / **Night Panel** (#211A33): Cards and fields.
- **Butter** (#FFEBB5) / **Night Inset** (#2C2344): Recessed areas and code chips.
- **Ink** (#14110F) / **Night Cream** (#FFF4D6): Text, outlines and light-theme shadows.
- **Umber** (#4A4036) / #CFC6E3: Secondary text.

### Status

- **Ok Green** (#0B6B2E), **Warn Umber** (#8A4B00), **Over Red** (#C4001F) in light; mint, yellow and rose in dark. Each pairs with a word and a glyph.
- **Focus Magenta** (#E0007A) light, Highlighter dark: the 3px focus ring.

### Named Rules

**The Flat Fill Rule.** Colour is flat. No gradients, glows or translucency anywhere.

**The Two Signals Rule.** Colour never carries meaning alone. Status pills have a word and a glyph; over-plan bars are red with a diagonal hatch and a triangle.

**The Ink Rule.** Every container and control has a 2px outline in Ink (Night Cream in dark), and every pair is checked by `scripts/check-contrast.mjs`.

## Typography

**Display and body font:** Bricolage Grotesque Variable, self-hosted via Fontsource. **Mono:** JetBrains Mono Variable, for code and file names only.

**Character:** Chunky, slightly quirky grotesque at weight 800 for headings and every semibold label, with regular weight for reading. The wonky letterforms are the personality; no second display face is needed.

### Hierarchy

- **Display** (800, 3rem to 4.5rem, 1.02, -0.03em): The home headline only, with one word on a tilted highlighter.
- **Headline** (800, 1.875rem to 2.25rem): Section headings.
- **Figure** (800, 3.75rem, tabular): The planned-today number in the popover.
- **Body** (400, 1rem, 1.6): Prose, capped at 48rem on reading pages.
- **Label** (800, 0.75rem, uppercase): Stickers and footer headings.

### Named Rules

**The No Kicker Rule.** No small label sits above a page heading. Stickers label cards and footer groups, never titles.

**The Tabular Rule.** Percentages, dates and versions use tabular figures.

## Layout

Single column, max 72rem, 20px padding on phones and 32px from 640px. Sections are separated by 48 to 64px of space. Reading pages cap at 48rem. The hero sets the headline and the product view side by side from 1024px, and stacks on phones with the download button first. Card grids are 1 column, 2 from 640px and 4 from 1024px. Touch targets are 44px or more. The sticky header is a flat 64px bar with a 2px bottom outline.

## Elevation & Depth

Hard offset shadows only, never blurred. Cards sit on a 6px 6px shadow, buttons on 4px 4px, stickers on 3px 3px. Shadow colour is Ink in light and Bubblegum in dark. Interactive cards and buttons lift 2px on hover (shadow grows to 6px or 8px) and sink 4px on press (shadow goes to zero). Nothing else has depth.

### Named Rules

**The Hard Shadow Rule.** A shadow has an offset and zero blur. A soft shadow or glow is a bug.

## Shapes

12px corners on cards, buttons, fields and the menu panel; 8px on stickers and the highlighter marker; 6px on badges, code chips and the progress bar. No pills, no circles. Borders are always 2px; table row dividers are 1px.

## Components

### Buttons

- **Primary:** Electric Blue fill, white text, 2px Ink outline, 4px hard shadow, 12px radius, 44px minimum height, weight 800.
- **Secondary:** Highlighter fill with Ink text, same outline and shadow.
- **Hover / Active:** lift by 2px with a 6px shadow, then sink 4px with no shadow (120ms ease-out). Disabled under reduced motion.

### Cards

White (or Night Panel) with a 2px outline and a 6px hard shadow. The one emphasised card per view uses Highlighter fill. Linked cards lift on hover.

### Stickers

Tilted -2 degrees, Highlighter or Bubblegum fill, Ink text, 2px outline. One sticker, "Example figures", pops in on load (the page's single authored motion).

### Status Badge

Rounded 6px, 2px outline, paper fill, status-coloured text with a word and a glyph.

### Navigation

Flat sticky bar. Links are 14px weight 800; hover paints a Highlighter background, and the current page gets a 4px Bubblegum underline. On phones the menu is a native `details` behind a Highlighter button, with a hard-shadowed panel.

### Product illustrations

Menu bar strip, popover, calendar and history chart are drawn in the same language and labelled as illustrations with example figures until real screenshots exist.

## Do's and Don'ts

### Do:

- **Do** use flat fills, 2px outlines and hard offset shadows everywhere.
- **Do** let the headline and the figure be enormous.
- **Do** keep humour in stickers, the marker word and press feedback.
- **Do** pair every colour signal with a word, glyph or pattern, and check each token pair with `scripts/check-contrast.mjs` in both themes.
- **Do** keep 44px targets, the 3px focus ring and `prefers-reduced-motion` handling.
- **Do** label illustrations as illustrations.

### Don't:

- **Don't** use blurred shadows, gradients, glows or neon "AI" effects.
- **Don't** use urgency or countdown styling: no timers, scarcity cues or alarm banners. Red marks "over plan" in a chart and nothing else.
- **Don't** open with a stock-illustration SaaS hero.
- **Don't** build cluttered analytics dashboards.
- **Don't** put a kicker label above a page heading.
- **Don't** use raw hex in components or `dark:` prefixes; consume tokens.
