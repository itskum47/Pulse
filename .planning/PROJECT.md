# Pulse

## What This Is

Pulse is a premium macOS menu bar application that provides intelligent system monitoring, thermal analysis, and performance diagnostics. It helps users understand what's consuming resources, what's generating heat, why their Mac feels slow, and how to improve performance — all from a sleek popover dashboard accessible from the menu bar. Unlike Activity Monitor, Pulse focuses on actionable insights rather than raw metrics.

## Core Value

Users can instantly understand *why* their Mac is hot or slow, and take action to fix it — without needing to interpret raw system metrics.

## Requirements

### Validated

<!-- Shipped and confirmed valuable. -->

(None yet — ship to validate)

### Active

<!-- Current scope. Building toward these. -->

**Menu Bar & Dashboard:**
- [ ] Menu bar icon with optional live stats (CPU %, Temp, RAM %)
- [ ] Popover dashboard opens near menu bar icon on click
- [ ] Compact mode (380×650) and expanded mode (500×850)
- [ ] Click-outside-to-close behavior
- [ ] Optional pin-as-floating-window setting
- [ ] Background monitoring when dashboard is closed
- [ ] Dark mode and light mode support
- [ ] Glassmorphism design (translucent glass effect)

**System Health Gauges:**
- [ ] CPU usage % with animated circular gauge
- [ ] Memory usage with animated circular gauge
- [ ] Disk usage with progress bar
- [ ] Temperature display
- [ ] Battery % with health indicator
- [ ] Remaining battery time estimate
- [ ] System uptime display
- [ ] Live updates every second

**Network Monitor:**
- [ ] Download speed display
- [ ] Upload speed display
- [ ] Network activity graph
- [ ] Current network interface display

**Heat Contributors (Signature Feature):**
- [ ] Rank running processes by estimated thermal contribution
- [ ] Display heat score (0-100) per application
- [ ] Display estimated temperature impact (°C) — clearly labeled as estimate
- [ ] Show CPU %, memory usage per heat contributor
- [ ] Heat indicators (🔥 Low / 🔥🔥 Medium / 🔥🔥🔥 High)
- [ ] Natural language explanations ("Chrome is responsible for ~38% of thermal load")
- [ ] Tooltip explaining estimation methodology

**Running Applications:**
- [ ] List running apps with icons, name, RAM, CPU
- [ ] Quit App action
- [ ] Force Quit App action (with confirmation)
- [ ] Reveal in Finder action
- [ ] Open Activity Monitor action

**"Why Is My Mac Slow?" Diagnostics:**
- [ ] Analyze CPU pressure, memory pressure, swap, disk, startup items, thermal throttling
- [ ] Generate system health score (0-100)
- [ ] List detected issues with specific details
- [ ] Provide actionable recommendations
- [ ] Context-specific messages (not generic)

**Power Mode (Caffeinate):**
- [ ] Keep Awake — prevent system sleep and idle sleep
- [ ] Screen Sleep — allow screen to sleep, maintain processes
- [ ] Lid Closed Run — maintain workloads where supported, show hardware limitation warnings
- [ ] Status indicators for agents, Docker, SSH, downloads

**Data Storage:**
- [ ] SQLite for 24-hour rolling metrics history (CPU, memory, disk, temp, battery, network)
- [ ] UserDefaults for application preferences, window positions, layout settings
- [ ] Configurable retention up to 7 days
- [ ] All data local-only, zero cloud, no telemetry without opt-in

### Out of Scope

<!-- Explicit boundaries. Includes reasoning to prevent re-adding. -->

- Quick Actions (Boost, Cool, Clean, Network Tools) — deferred to v1.1 fast follow
- Smart Diagnostics AI engine — deferred to v2
- Predictive thermal analysis — deferred to v2+
- Battery degradation forecasting — deferred to v2+
- Docker/Kubernetes/GitHub Actions monitoring — deferred to Phase 2 roadmap
- Cloud analytics / telemetry — privacy-first, no cloud
- iOS/iPad companion app — macOS-only for v1

## Context

**Platform:** macOS (Apple Silicon primary, Intel supported)
**Design Inspiration:** macOS Tahoe, Arc Browser, Linear, Raycast, Notion Calendar
**Distribution:** Dual — App Store (sandboxed, monitoring-focused) + Direct DMG (notarized, full system access)
**Architecture Constraint:** Privileged actions separated into dedicated services for dual-distribution flexibility

**Key UX Decisions:**
- Menu bar app with popover (not a standard window app)
- Glassmorphism with dark translucent glass as the primary aesthetic
- Smooth animations and micro-interactions throughout
- 1-second refresh rate for live metrics
- Minimal CPU and battery overhead (< 2% CPU target)

**Privacy Stance:**
- All data stays on device
- No cloud storage, no analytics collection without explicit opt-in
- No telemetry by default

## Constraints

- **Platform:** macOS 14+ (Sonoma) — leverages latest SwiftUI and system APIs
- **Tech Stack:** SwiftUI + Swift + Combine — native Apple frameworks only
- **Performance:** < 2% CPU overhead, < 50 MB RAM when idle
- **Battery:** Must be energy-efficient; use efficient polling intervals
- **System APIs:** IOKit, Process APIs (sysctl), NWPathMonitor, NSWorkspace
- **Charts:** Swift Charts (native)
- **Storage:** SQLite (metrics) + UserDefaults (preferences)
- **Distribution:** Must support both App Store sandbox and direct distribution entitlements

## Key Decisions

<!-- Decisions that constrain future work. Add throughout project lifecycle. -->

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Menu bar app with popover | Matches user mental model of system utilities (iStat Menus, Bartender) | — Pending |
| Estimated thermal values (not exact) | IOKit doesn't provide per-process thermal data; estimates from CPU/power are honest UX | — Pending |
| Smart defaults for actions | Safe actions execute immediately, destructive require confirmation — balances power and safety | — Pending |
| Dual distribution | Maximizes reach (App Store) while enabling full power (DMG) | — Pending |
| SQLite for metrics + UserDefaults for prefs | 24h rolling history needs structured storage; prefs are simple key-value | — Pending |
| Zero cloud by default | Privacy-first positioning differentiates from competitors | — Pending |
| SwiftUI-only UI | Modern, declarative, future-proof; no UIKit/AppKit legacy baggage | — Pending |

---
*Last updated: 2026-06-17 after initialization*
