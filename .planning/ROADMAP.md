# Roadmap: Pulse

## Overview

Pulse is built in 9 phases following a strict dependency chain. Each phase delivers runnable software. The first 2 phases produce a working menu bar app with live system stats — everything after builds on that foundation.

## Phases

- [ ] **Phase 1: App Shell** - Menu bar app, popover dashboard, background monitoring, architecture scaffolding
- [ ] **Phase 2: System Health** - CPU, memory, disk, temperature, battery gauges with live updates
- [x] **Phase 3: Network Monitor** - Download/upload speed and interface display
- [x] **Phase 4: Running Applications** - Process list with sorting, filtering, and actions
- [x] **Phase 5: Heat Contributors** - Thermal estimation engine with heat scores and rankings
- [x] **Phase 6: Diagnostics** - "Why Is My Mac Slow?" + "Why Is My Mac Hot?" with health scoring
- [x] **Phase 7: Power Mode** - Caffeinate integration with workload detection
- [x] **Phase 8: Storage** - SQLite metrics history with 24h rolling retention
- [x] **Phase 9: Validation & Polish** - Architecture validation, glassmorphism, performance optimization

## Phase Details

### Phase 1: App Shell
**Goal**: Runnable menu bar app with popover dashboard skeleton and core architecture
**Depends on**: Nothing (first phase)
**Requirements**: SHELL-01, SHELL-02, SHELL-03, SHELL-04, SHELL-06, SHELL-07, SHELL-08, SHELL-09, SHELL-10, ARCH-01, ARCH-03, ARCH-04
**Success Criteria** (what must be TRUE):
  1. User sees Pulse icon in macOS menu bar
  2. Clicking the icon opens a popover dashboard
  3. Dashboard closes when clicking outside
  4. App does not appear in Dock
  5. FeatureFlags.swift exists with toggles for all major features
**Plans**: 3 plans

Plans:
- [ ] 01-01: Xcode project, SPM, targets, entitlements, Info.plist (LSUIElement), folder structure
- [ ] 01-02: Menu bar controller (NSStatusItem + NSPopover) with SwiftUI dashboard shell
- [ ] 01-03: Architecture scaffolding (FeatureFlags, protocols, design system tokens, dark/light mode)

### Phase 2: System Health
**Goal**: Live animated gauges showing CPU, memory, disk, temperature, battery, and uptime
**Depends on**: Phase 1
**Requirements**: HLTH-01, HLTH-02, HLTH-03, HLTH-04, HLTH-05, HLTH-06, HLTH-07, HLTH-08, SHELL-02, ARCH-02, ARCH-05, ARCH-06
**Success Criteria** (what must be TRUE):
  1. User sees CPU % as an animated circular gauge updating every second
  2. User sees memory usage as an animated circular gauge
  3. User sees disk usage, battery %, health, remaining time, temperature, uptime
  4. Pulse uses < 2% CPU when monitoring
  5. Menu bar shows live CPU% and RAM% alongside icon
**Plans**: 3 plans

Plans:
- [ ] 02-01: System access layer (host_statistics64, vm_statistics64, sysctl, statvfs, IOPSCopyPowerSourcesInfo, SMC)
- [ ] 02-02: Actor-based monitoring services with adaptive polling (1s visible, 5-10s hidden)
- [ ] 02-03: System health UI (circular gauges, progress bars, live data binding)

### Phase 3: Network Monitor
**Goal**: Live network speed display with interface detection
**Depends on**: Phase 2
**Requirements**: NET-01, NET-02, NET-03
**Success Criteria** (what must be TRUE):
  1. User sees current download speed formatted correctly
  2. User sees current upload speed
  3. User sees active network interface name
**Plans**: 2 plans

Plans:
- [x] 03-01: Network monitoring service (getifaddrs byte counting + NWPathMonitor)
- [x] 03-02: Network section UI with speed display and interface label

### Phase 4: Running Applications
**Goal**: Sortable, searchable list of running apps with quit/reveal actions
**Depends on**: Phase 2
**Requirements**: APPS-01, APPS-02, APPS-03, APPS-04, APPS-05, APPS-06, APPS-07
**Success Criteria** (what must be TRUE):
  1. User sees running apps with icon, name, CPU%, and memory
  2. User can sort by CPU or memory, search by name
  3. User can quit an app (with confirmation) or reveal in Finder
**Plans**: 3 plans

Plans:
- [x] 04-01: Process monitoring service (sysctl KERN_PROC + NSWorkspace for icons/names)
- [x] 04-02: Running apps list UI with LazyVStack, sorting, and search
- [x] 04-03: App actions (Quit with confirmation, Reveal in Finder, Open Activity Monitor)

### Phase 5: Heat Contributors
**Goal**: Thermal estimation engine ranking apps by heat score with explanations
**Depends on**: Phase 4
**Requirements**: HEAT-01, HEAT-02, HEAT-03, HEAT-04, HEAT-05
**Success Criteria** (what must be TRUE):
  1. User sees apps ranked by heat score (0-100) with 🔥 indicators
  2. Each app shows CPU% and memory usage
  3. Natural language explanations appear for top contributors
**Plans**: 2 plans

Plans:
- [x] 05-01: Heat scoring engine (CPU time × weight + memory pressure → score 0-100)
- [x] 05-02: Heat contributors UI with ranked list, indicators, and explanations

### Phase 6: Diagnostics
**Goal**: "Why Is My Mac Slow?" and "Why Is My Mac Hot?" with health score and actionable recommendations
**Depends on**: Phase 5
**Requirements**: DIAG-01, DIAG-02, DIAG-03, DIAG-04, DIAG-05, DIAG-06, DIAG-07, DIAG-08, DIAG-09, DIAG-10
**Success Criteria** (what must be TRUE):
  1. User sees system health score (0-100)
  2. "Why Is My Mac Slow?" identifies specific pressure points
  3. "Why Is My Mac Hot?" identifies thermal contributors with actions
  4. Recommendations are context-specific and actionable
**Plans**: 3 plans

Plans:
- [x] 06-01: Diagnostics engine (CPU/memory pressure, swap, disk, thermal analysis)
- [x] 06-02: Recommendation generator with context-specific advice
- [x] 06-03: Diagnostics UI (health score gauge, issues list, recommendations panel)

### Phase 7: Power Mode
**Goal**: Built-in caffeinate with Keep Awake, Screen Sleep, and workload detection
**Depends on**: Phase 2
**Requirements**: PWR-01, PWR-02, PWR-03, PWR-04, PWR-05
**Success Criteria** (what must be TRUE):
  1. User can toggle Keep Awake and Screen Sleep modes
  2. Active workloads display (Docker, SSH, VPN, builds)
  3. Power assertions properly release on app quit
**Plans**: 2 plans

Plans:
- [x] 07-01: Caffeinate task manager (system sleep, display sleep prevention)
- [x] 07-02: Power Mode UI (toggle buttons, active status indicator)s, and status

### Phase 8: Storage
**Goal**: SQLite rolling metrics history and UserDefaults preferences persistence
**Depends on**: Phase 2
**Requirements**: STORE-01, STORE-02, STORE-03
**Success Criteria** (what must be TRUE):
  1. Metrics persist in SQLite (24h rolling)
  2. Preferences persist across restarts
  3. No data leaves the device
**Plans**: 2 plans

Plans:
- [x] 08-01: GRDB SQLite schema & repository (metrics history)
- [x] 08-02: Preferences layer (UserDefaults) for user settingstion cleanup

### Phase 9: Validation & Polish
**Goal**: Architecture validation, self-monitoring, glassmorphism, compact/expanded, distribution prep
**Depends on**: Phases 1-8
**Requirements**: OBS-01, SHELL-10, SHELL-06
**Success Criteria** (what must be TRUE):
  1. Pulse's own resource usage is visible in debug mode (OBS-01)
  2. Glassmorphism design applied (translucent glass effect)
  3. Compact and expanded modes work with smooth transitions
  4. App meets < 2% CPU / < 50MB RAM performance targets
  5. App ready for App Store + DMG dual distribution
**Plans**: 3 plans

Plans:
- [x] 09-01: Performance optimization & architecture validation (checking for memory leaks, CPU usage of Pulse itself)
- [x] 09-02: Compact vs Expanded Mode UI polish (glassmorphism validation)
- [x] 09-03: Final packaging prep (Hardened Runtime, Sandbox entitlements) + notarization config)

## Progress

**Execution Order:**
Phases 1 → 2 → 3 + 4 + 7 + 8 (parallel) → 5 → 6 → 9

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. App Shell | 3/3 | Complete | 2026-06-17 |
| 2. System Health | 3/3 | Complete | 2026-06-17 |
| 3. Network Monitor | 2/2 | Complete | 2026-06-17 |
| 4. Running Applications | 3/3 | Complete | 2026-06-17 |
| 5. Heat Contributors | 2/2 | Complete | 2026-06-17 |
| 6. Diagnostics | 3/3 | Complete | 2026-06-17 |
| 7. Power Mode | 2/2 | Complete | 2026-06-17 |
| 8. Storage | 2/2 | Complete | 2026-06-17 |
| 9. Validation & Polish | 3/3 | Complete | 2026-06-17 |
