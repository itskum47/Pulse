# Research Summary: Pulse (macOS System Monitor)

## Stack Recommendation

**SwiftUI + Swift + Combine** is the clear choice for a modern macOS system monitor:
- `MenuBarExtra` (or NSStatusItem hybrid) for menu bar integration
- `@Observable` + Combine for reactive data flow
- `powermetrics` as primary data source for thermal/power metrics (Apple-supported)
- IOKit/SMC as fallback for direct sensor reads (undocumented but proven)
- SQLite (via GRDB.swift) for metrics history, UserDefaults for preferences
- Swift Charts for native gauges and graphs
- Swift Package Manager for all dependencies

**Key insight:** Use `powermetrics` over raw SMC access where possible — it's Apple-supported and won't break across macOS versions.

## Table Stakes Features

These are non-negotiable for a macOS system monitor:
1. CPU, Memory, Disk usage gauges
2. Battery status (%, health, time remaining)
3. Network speed (up/down)
4. Process list with resource usage
5. Menu bar integration with quick-glance stats
6. Dark mode support
7. Native macOS look and feel

## Differentiators

Pulse's competitive moat comes from three unique features:
1. **Heat Contributors** — No competitor estimates per-app thermal impact
2. **"Why Is My Mac Slow?"** — Contextual diagnostics with actionable recommendations (not raw numbers)
3. **Built-in Power Mode** — Eliminates need for separate caffeinate apps

## Critical Watch-Outs

| Risk | Mitigation | Phase |
|------|-----------|-------|
| SMC API breakage | Use powermetrics first, SMC as fallback | Phase 3 |
| Apple Silicon vs Intel | Architecture-branched sensor code | Phase 3 |
| Sandbox limitations | Design per-channel features from day one | Phase 1 |
| App becomes CPU hog | Adaptive polling (1s visible, 5-10s hidden) | All |
| Thermal estimation credibility | Always label as "estimated" + methodology tooltip | Phase 6 |
| SwiftUI perf in data-heavy views | LazyVStack, batched updates, profiling | Phase 4 |

## Architecture Highlights

- **4-layer architecture:** Views → ViewModels → Services → System Access
- **Build order follows dependency chain:** Shell → System APIs → Monitors → UI → Features
- **Dual distribution:** Privileged helper (XPC) enables DMG-only features without breaking App Store sandbox
- **Adaptive polling:** Dashboard visibility controls refresh rate to minimize battery impact

## Recommended Build Order

1. Project scaffolding + menu bar shell
2. System access layer (CPU, memory, disk, battery, thermal wrappers)
3. Monitoring services with Combine publishers
4. Dashboard UI with system health gauges
5. Network monitor
6. Process list + running apps
7. Heat contributors engine + UI
8. "Why Is My Mac Slow?" diagnostics
9. Power mode (caffeinate)
10. Storage layer (SQLite persistence)
11. Polish (animations, transitions, compact/expanded modes)

---
*Synthesized: 2026-06-17*
