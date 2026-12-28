---
name: "Kasir Risol — Mobile POS Design System"
description: "High-contrast, one-handed mobile Android POS design system in Indonesian for fast queue service."
---

## Overview

**Kasir Risol** is a fast, one-handed mobile Android point-of-sale system built for a street-side and counter risol seller serving a busy queue. Every surface prioritizes instant legibility in bright outdoor or stall lighting, large thumb-friendly touch targets, and zero decorative clutter.

The visual language is **High-Contrast Utilitarian Minimalism**: crisp white cards (`#FFFFFF`) resting on a cool neutral canvas (`#F8F9FA`), anchored by an energetic warm orange accent (`#EA580C`) for primary actions and active selections. Functional feedback is immediate and unmistakable—emerald green (`#047857`) for valid change and completed payments, and crimson red (`#DC2626`) for insufficient cash.

## Colors

The palette uses a high-contrast light theme engineered for rapid scanning and outdoor readability.

- **Accent (`#EA580C`) & Primary (`#C2410C`):** Warm culinary orange used for primary CTAs, active navigation, and selected item highlights. `primary` provides >= 4.5:1 contrast with white text at smaller label sizes, while `accent` (`#EA580C`) is used for large bold actions, borders, and active indicators.
- **Surfaces:** `#F8F9FA` (`surface`) forms the app background, paired with pure `#FFFFFF` (`surface-card`) for interactive menu tiles, summary cards, and bottom sheets.
- **Status Colors:** `#047857` (`success`) communicates sufficient payment and cash change ("Kembalian"); `#DC2626` (`error`) communicates insufficient cash ("Uang Kurang") and disabled/destructive states.

```yaml
colors:
  accent: "#EA580C"
  accent-container: "#FFF7ED"
  on-accent-container: "#9A3412"
  primary: "#C2410C"
  on-primary: "#FFFFFF"
  primary-container: "#FFEDD5"
  on-primary-container: "#7C2D12"
  surface: "#F8F9FA"
  surface-card: "#FFFFFF"
  surface-container: "#F1F5F9"
  surface-container-high: "#E2E8F0"
  on-surface: "#0F172A"
  on-surface-variant: "#475569"
  outline: "#94A3B8"
  outline-variant: "#E2E8F0"
  success: "#047857"
  on-success: "#FFFFFF"
  success-container: "#ECFDF5"
  on-success-container: "#065F46"
  error: "#DC2626"
  on-error: "#FFFFFF"
  error-container: "#FEF2F2"
  on-error-container: "#991B1B"
```

## Typography

**Plus Jakarta Sans** is used across all roles for its geometric clarity, open counters, and crisp `tabular-nums` alignment on Indonesian Rupiah (`Rp`) prices and totals.

```yaml
typography:
  display-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 36px
    fontWeight: 800
    lineHeight: 44px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 30px
    fontWeight: 800
    lineHeight: 36px
    letterSpacing: -0.5px
  headline-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 26px
    letterSpacing: -0.2px
  title-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 18px
    fontWeight: 700
    lineHeight: 24px
    letterSpacing: 0px
  title-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 15px
    fontWeight: 700
    lineHeight: 20px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 15px
    fontWeight: 500
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 15px
    fontWeight: 700
    lineHeight: 20px
    letterSpacing: 0px
  label-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 14px
    letterSpacing: 0.2px
```

## Layout & Spacing

Designed specifically for **390px mobile Android** viewports and one-handed thumb reach. Primary actions ("Bayar", "Simpan Transaksi", bottom navigation) sit in the lower third of the screen. A strict 4px/8px grid governs all gaps and touch targets (minimum `48px` height for all interactive controls).

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 20px
  page-margin: 16px
```

## Elevation & Depth

Hierarchy relies on crisp tonal contrast (`#FFFFFF` cards on `#F8F9FA` canvas) and clean `1px` structural borders (`outline-variant`) rather than heavy drop shadows. Sticky bottom bars and bottom sheets use a subtle upward border and light shadow to separate from scrolling content without blur or glassmorphism.

## Shapes

Generous, friendly Android-native corner radii make cards and buttons feel tactile and easy to tap.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 14px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Interactions feel instantaneous so the cashier never waits on an animation while a customer is waiting.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 200ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Language:** 100% Indonesian, concise, direct, and natural for Indonesian UMKM / street-food vendors.
- **Tone:** Practical, clear, and action-oriented ("Bayar", "Simpan Transaksi", "Uang Pas", "Uang Kurang Rp ...").
- **Numbers & Currency:** Always use Indonesian dot-separated Rupiah formatting (`Rp 3.500`, `Rp 14.000`, `Rp 250.000`) with `tabular-nums`.
- **Dates & Time:** Indonesian format (`Senin, 28 Des 2026`, `14:32`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Toggle** → `@components/toggle.html` — `toggle-standard`, `toggle-label`, `toggle-description`
