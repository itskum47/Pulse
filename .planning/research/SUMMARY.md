# Research Summary: Pulse (macOS System Monitor)

## Stack Recommendation

**SwiftUI + Swift Concurrency + @Observable** — Combine only where needed:
- `MenuBarExtra` (or NSStatusItem hybrid) for menu bar integration
- `@Observable` + Actors + async/await for reactive data flow
- Combine only where system APIs naturally expose publishers
- SQLite (via GRDB.swift) for metrics history, UserDefaults for preferences
- Swift Charts for native gauges and graphs
- Swift Package Manager for all dependencies

**Primary data sources (App Store safe):**
- `host_statistics64` — CPU usage
- `vm_statistics64` — Memory pressure, page stats
- `sysctl` — Process info, system stats
- `ProcessInfo` / `NSWorkspace` — Running applications
- `IOPSCopyPowerSourcesInfo` — Battery level, health
- `NWPathMonitor` — Network interface status

**Advanced sources (DMG / optional):**
- `powermetrics` — Thermal pressure, per-core power (requires privileges)
- IOKit/SMC — Direct sensor reads (undocumented, can break across versions)

**Key insight:** Build on App Store-safe APIs first. Treat powermetrics and IOKit/SMC as optional advanced sources, not core dependencies.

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

Pulse's competitive moat comes from four unique features:
1. **Heat Contributors** — No competitor estimates per-app thermal impact with heat scores
2. **"Why Is My Mac Slow?"** — Contextual diagnostics with actionable recommendations (not raw numbers)
3. **"Why Is My Mac Hot?"** — The marketing headline. Identifies thermal contributors and suggests specific actions
4. **Built-in Power Mode** — Eliminates need for separate caffeinate apps

## Future Engines (Architecture Placeholders)

Prepare architecture for these — same pattern as Heat Contributors:
- **Battery Contributors** — Which apps drain battery most (reuses heat engine pattern)
- **Developer Mode** — Docker containers, SSH sessions, VPN status, Git activity, Kubernetes context (hidden behind settings)

## Critical Watch-Outs

| Risk | Mitigation | Phase |
|------|-----------|-------|
| Sandbox limitations | Design per-channel features from day one; use App Store-safe APIs as primary | Phase 1 |
| Apple Silicon vs Intel | Architecture-branched sensor code | Phase 2 |
| App becomes CPU hog | Adaptive polling (1s visible, 5-10s hidden) | All |
| Thermal estimation credibility | Use heat scores (0-100) not °C; label as "estimated" | Phase 7 |
| SwiftUI perf in data-heavy views | LazyVStack, batched updates, profiling | Phase 4 |
| SMC API breakage | Optional advanced source, not dependency; graceful fallback | Phase 2 |

## Architecture Highlights

- **4-layer architecture:** Views → ViewModels (Observable) → Services (Actors) → System Access
- **Concurrency model:** Actors + async/await + Task, not Combine pipelines
- **Build order follows dependency chain:** Shell → System APIs → Monitors → UI → Features
- **Dual distribution:** Privileged helper (XPC) enables DMG-only features without breaking App Store sandbox
- **Adaptive polling:** Dashboard visibility controls refresh rate to minimize battery impact
- **Feature flags:** FeatureFlags.swift for modular toggling of engines

## Recommended Build Order

1. Project scaffolding + menu bar shell
2. System access layer (CPU, memory, disk, battery, thermal wrappers)
3. Monitoring services with Actors + async/await
4. Dashboard UI with system health gauges
5. Network monitor
6. Process list + running apps
7. Heat contributors engine + UI
8. "Why Is My Mac Slow?" + "Why Is My Mac Hot?" diagnostics
9. Power mode (caffeinate)
10. Storage layer (SQLite persistence)
11. Polish (animations, transitions, compact/expanded modes)

---
*Synthesized: 2026-06-17 — Updated with architecture corrections*
