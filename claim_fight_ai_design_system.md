---
name: "Claim Fight AI — Healthcare Fintech Design System"
description: "Trustworthy, high-clarity light-mode design system for Claim Fight AI, an Indian health insurance claim analysis and appeal management platform in English and Tamil."
---

## Overview

Claim Fight AI is a healthcare-fintech SaaS platform built for Indian policyholders navigating rejected or partially approved health insurance claims. The interface must feel calm, authoritative, and transparent—combining the precision of modern financial dashboards with the clarity of clinical document intelligence.

We use a **Corporate / Modern** visual style anchored in deep midnight navy, crisp white surfaces, warm off-white backgrounds, and restrained teal and amber accents. The UI avoids decorative gradients, playful illustrations, and dark-mode complexity, prioritizing legibility, WCAG AA contrast, and unambiguous source traceability. Every screen communicates clearly that Claim Fight AI provides structured assistance and evidence organization—never legal guarantees or insurer approval predictions.

## Colors

The palette preserves the core Claim Fight AI brand hexes while providing WCAG AA-compliant foreground pairs (`>= 4.5:1`) and tonal containers for status, evidence verification, and policy comparison.

- **Primary Navy (`#17324D`):** Anchors navigation, primary actions, and authoritative headers.
- **Secondary Blue (`#245B80`):** Supports secondary interactive controls and informational highlights.
- **Teal (`#0D9488`) & Deep Teal (`#006A61`):** Signals verified policy clauses, AI document intelligence, and active progress.
- **Mint (`#D9F3EC`):** Soft container background for verified evidence and positive guidance.
- **Semantic Status:** Green (`#19866C`) for complete/verified, Amber (`#D99A32`) for needs attention/manual verification, Red (`#AF2D31` / `#D94C4C`) for rejection/conflict/error, and Blue (`#245B80`) for informational states.

```yaml
colors:
  primary-navy: "#17324D"
  secondary-blue: "#245B80"
  teal-accent: "#0D9488"
  mint: "#D9F3EC"
  on-mint: "#00201D"
  danger-accent: "#D94C4C"
  warning-accent: "#D99A32"
  light:
    primary: "#17324D"
    on-primary: "#FFFFFF"
    primary-container: "#D1E4FF"
    on-primary-container: "#001D36"
    secondary: "#006A61"
    on-secondary: "#FFFFFF"
    secondary-container: "#D9F3EC"
    on-secondary-container: "#00201D"
    tertiary: "#245B80"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#CBE6FF"
    on-tertiary-container: "#001E30"
    background: "#F6F8FA"
    on-background: "#182B3A"
    surface: "#FFFFFF"
    on-surface: "#182B3A"
    surface-container-low: "#F6F8FA"
    surface-container: "#EEF1F8"
    surface-container-high: "#E2E8EF"
    on-surface-variant: "#4F606F"
    outline: "#657786"
    outline-variant: "#E2E8EF"
    success: "#19866C"
    on-success: "#060606"
    success-container: "#D9F3EC"
    on-success-container: "#002118"
    warning: "#D99A32"
    on-warning: "#291800"
    warning-container: "#FFEEDC"
    on-warning-container: "#624000"
    error: "#AF2D31"
    on-error: "#FFFFFF"
    error-container: "#FFEDEB"
    on-error-container: "#68000D"
```

## Typography

Claim Fight AI pairs **Inter** for English UI and financial data with **Noto Sans Tamil** for Tamil localization, and **JetBrains Mono** for claim IDs (`CFA-2026-000123`), policy clause numbers, and reference codes. All numeric figures, currency (`₹2,00,000`), and dates use `tabular-nums` for clean vertical alignment in tables and financial breakdowns.

```yaml
typography:
  display-lg:
    fontFamily: "Inter"
    fontSize: 40px
    fontWeight: 700
    lineHeight: 48px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Inter"
    fontSize: 30px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Inter"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Inter"
    fontSize: 22px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: -0.15px
  headline-sm:
    fontFamily: "Inter"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  title-md:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 21px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 18px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 14px
    letterSpacing: 0.3px
  mono-md:
    fontFamily: "JetBrains Mono"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0px
  tamil-body:
    fontFamily: "Noto Sans Tamil"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
```

## Layout & Spacing

Desktop web uses a persistent left sidebar (`260px` wide), a sticky top bar (`64px` high), and a fluid main content area capped at `1280px` max width with a 12-column grid (`24px` gutters). Tablet (`768px–1023px`) collapses the sidebar into a compact rail or drawer. Mobile (`< 768px`) uses a compact top header, single-column stacked cards, and a fixed bottom navigation bar (`64px` high) with touch-friendly `44px` minimum tap targets.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 40px
  page-margin: 24px
```

## Elevation & Depth

Hierarchy relies on crisp `1px` borders (`#E2E8EF`) and clean tonal separation between the `#F6F8FA` canvas and `#FFFFFF` cards. Heavy drop shadows are avoided. Modals, dropdown menus, and sticky headers may use subtle ambient shadows (`0 4px 16px rgba(23, 50, 77, 0.08)`). Glassmorphism and backdrop blurs are never used.

## Shapes

Corner radii are restrained and structured to reinforce enterprise reliability. Interactive controls and cards use `8px` (`DEFAULT`) or `12px` (`md`), while badges and status pills use `9999px` (`full`). Excessive pill-shaped cards are avoided.

```yaml
rounded:
  sm: 4px
  DEFAULT: 8px
  md: 12px
  lg: 16px
  full: 9999px
```

## Motion & Micro-interaction

Motion is crisp, purposeful, and understated. Interactive state transitions (hover, focus, toggle) complete within `120ms`. Drawers, modals, and panels decelerate smoothly on entry (`220ms`) and accelerate on exit (`150ms`). Decorative loops, bounce effects, and layout-thrashing animations are prohibited.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Calm, empathetic, objective, and plain-spoken. Explain insurance jargon in clear everyday English and Tamil. Never use alarmist language, legal threats, or approval guarantees.
- **Capitalisation:** Sentence case for headings, labels, navigation items, and buttons. Title case only for proper nouns and official document names.
- **Terminology:** Always use *Claim*, *Policy Clause*, *Rejection Reason*, *Supporting Evidence*, *Readiness Score* (explicitly qualified as preparation completeness, never approval probability), and *Appeal Draft*.
- **Action labels:** Verb-first, specific outcomes (e.g., *Upload Policy PDF*, *Run Rejection Analysis*, *Generate Appeal Letter*, *Record Submission*). Never generic *Submit* or *OK*.
- **Uncertainty & Disclaimers:** When information cannot be verified from uploaded documents, state *"Insufficient information to verify"* explicitly. Always label demo records clearly as `DEMO DATA`.
- **Indian Formatting:** Format currency in Indian numbering (`₹2,00,000`) and dates as `DD MMM YYYY` (e.g., `14 Mar 2026`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
