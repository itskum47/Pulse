# Requirements: Pulse

**Defined:** 2026-06-17
**Core Value:** Users can instantly understand why their Mac is hot or slow, and take action to fix it — without interpreting raw system metrics.

## v1 Requirements

Requirements for initial release. Each maps to roadmap phases.

### App Shell

- [ ] **SHELL-01**: User sees Pulse icon in macOS menu bar upon app launch
- [ ] **SHELL-02**: User can optionally display live CPU%, Temperature, and RAM% in the menu bar text
- [ ] **SHELL-03**: User can click menu bar icon to open the Pulse popover dashboard
- [ ] **SHELL-04**: Dashboard closes when user clicks outside of it

- [ ] **SHELL-06**: Dashboard supports compact mode (380×650) and expanded mode (500×850)
- [ ] **SHELL-07**: App continues monitoring in background when dashboard is closed
- [ ] **SHELL-08**: App does not appear in macOS Dock (agent app / LSUIElement)
- [ ] **SHELL-09**: App supports both dark mode and light mode
- [ ] **SHELL-10**: Dashboard uses glassmorphism design (dark translucent glass effect)

### System Health

- [ ] **HLTH-01**: User sees CPU usage % displayed as an animated circular gauge
- [ ] **HLTH-02**: User sees memory usage displayed as an animated circular gauge
- [ ] **HLTH-03**: User sees disk usage displayed as a progress bar
- [ ] **HLTH-04**: User sees current system temperature
- [ ] **HLTH-05**: User sees battery % with battery health indicator
- [ ] **HLTH-06**: User sees remaining battery time estimate
- [ ] **HLTH-07**: User sees system uptime
- [ ] **HLTH-08**: All gauges update live every second when dashboard is visible

### Network Monitor

- [ ] **NET-01**: User sees current download speed
- [ ] **NET-02**: User sees current upload speed
- [ ] **NET-03**: User sees current network interface name

### Heat Contributors

- [ ] **HEAT-01**: User sees running applications ranked by estimated heat score (0-100)
- [ ] **HEAT-02**: User sees CPU% and memory usage for each heat contributor
- [ ] **HEAT-03**: User sees heat level indicators (🔥 Low / 🔥🔥 Medium / 🔥🔥🔥 High)
- [ ] **HEAT-04**: User sees natural language explanation of why each app is a heat contributor
- [ ] **HEAT-05**: Heat contributors list updates automatically

### Running Applications

- [ ] **APPS-01**: User sees a list of running applications with app icon, name, CPU%, and memory usage
- [ ] **APPS-02**: User can sort running applications by CPU usage
- [ ] **APPS-03**: User can sort running applications by memory usage
- [ ] **APPS-04**: User can search/filter running applications by name
- [ ] **APPS-05**: User can quit an application (with confirmation dialog)
- [ ] **APPS-06**: User can reveal an application in Finder
- [ ] **APPS-07**: User can open Activity Monitor from the running apps view

### Diagnostics

- [ ] **DIAG-01**: User sees a system health score (0-100)
- [ ] **DIAG-02**: User sees CPU pressure analysis with specific details
- [ ] **DIAG-03**: User sees memory pressure analysis with specific details
- [ ] **DIAG-04**: User sees swap usage detection and warnings
- [ ] **DIAG-05**: User sees disk utilization warnings when usage is high
- [ ] **DIAG-06**: User sees which applications are consuming the most resources
- [ ] **DIAG-07**: User sees actionable recommendations based on detected issues
- [ ] **DIAG-08**: Diagnostic messages are context-specific (not generic)
- [ ] **DIAG-09**: User sees "Why Is My Mac Hot?" analysis identifying thermal contributors
- [ ] **DIAG-10**: "Why Is My Mac Hot?" provides specific suggested actions to reduce thermal load

### Power Mode

- [ ] **PWR-01**: User can enable Keep Awake mode to prevent system and idle sleep
- [ ] **PWR-02**: User can enable Screen Sleep mode (display sleeps, processes continue)
- [ ] **PWR-03**: User can toggle Power Mode on/off with one click
- [ ] **PWR-04**: User sees active workload indicators (Docker containers, SSH sessions, VPN, build processes, terminal)
- [ ] **PWR-05**: Power Mode shows current status and recommended setting

### Storage & Preferences

- [ ] **STORE-01**: App stores 24 hours of rolling metrics history (CPU, memory, disk, temp, battery, network) in SQLite
- [ ] **STORE-02**: App stores user preferences in UserDefaults (window position, layout, Power Mode settings)
- [ ] **STORE-03**: All data remains local — zero cloud, no telemetry without explicit opt-in

### Observability

- [ ] **OBS-01**: User can see Pulse's own CPU and memory usage when developer/debug mode is enabled

### Architecture

- [ ] **ARCH-01**: App uses Swift Concurrency (Actors, async/await, AsyncSequence) as primary concurrency model
- [ ] **ARCH-02**: App uses @Observable for reactive ViewModel layer
- [ ] **ARCH-03**: Privileged actions are separated into dedicated services for dual-distribution support
- [ ] **ARCH-04**: App includes FeatureFlags.swift for modular feature toggling
- [ ] **ARCH-05**: App targets < 2% CPU and < 50MB RAM when idle (adaptive polling: 1s visible, 5-10s hidden)
- [ ] **ARCH-06**: System monitoring uses host_statistics64, vm_statistics64, sysctl, NSWorkspace, IOPSCopyPowerSourcesInfo, NWPathMonitor as primary data sources

## v2 Requirements

Deferred to future release. Tracked but not in current roadmap.

### Quick Actions (v1.1)

- **QA-01**: User can trigger Boost action (clear caches, refresh resources)
- **QA-02**: User can trigger Cool Laptop action (identify heat producers, suggest optimizations)
- **QA-03**: User can trigger Clean System action (remove temp files, clear logs, show estimated recovery)
- **QA-04**: User can trigger Network Tools (flush DNS, renew DHCP, restart interface)

### Smart Diagnostics (v2)

- **SMART-01**: App provides AI-powered contextual diagnostics ("Chrome is using 35% CPU due to 42 tabs")
- **SMART-02**: App detects tab counts, container counts, and other app-specific context

### Developer Mode (v2)

- **DEV-01**: User can enable Developer Mode to see Docker containers, SSH sessions, VPN status, Git activity
- **DEV-02**: User can see Kubernetes context information

### Deferred from v1

- **SHELL-05**: User can pin dashboard as a floating window (not core to "why is my Mac hot/slow")
- **STORE-04**: User can configure metrics retention up to 7 days (24h default is sufficient for MVP)

### Advanced Features (v2+)

- **ADV-01**: Predictive thermal analysis
- **ADV-02**: Battery degradation forecasting
- **ADV-03**: Performance anomaly detection
- **ADV-04**: Battery Contributors engine (which apps drain battery most)
- **ADV-05**: Historical trend analysis and graphs
- **ADV-06**: Force Quit action (behind power-user setting)

## Out of Scope

| Feature | Reason |
|---------|--------|
| Fan speed control | Hardware risk and liability; leave to Macs Fan Control |
| Overclocking/undervolting | Not possible on Apple Silicon; dangerous on Intel |
| RAM "optimization" (force freeing) | macOS manages memory well; forced purging is snake oil |
| Automatic app killing without confirmation | Too aggressive; safety risk |
| Cloud dashboards / telemetry | Violates privacy-first positioning |
| iOS/iPad companion app | macOS-only for v1 |
| Estimated °C per-app temperature contribution | Speculative; focus on trustworthy heat score rankings instead |
| `powermetrics` as core dependency | Requires elevated privileges, brittle CLI parsing; use as optional advanced source only |
| Combine-heavy architecture | Prefer Swift Concurrency (Actors, async/await); Combine only for system API publishers |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| SHELL-01 | Phase 1 | Pending |
| SHELL-02 | Phase 1 | Pending |
| SHELL-03 | Phase 1 | Pending |
| SHELL-04 | Phase 1 | Pending |
| SHELL-06 | Phase 9 | Pending |
| SHELL-07 | Phase 1 | Pending |
| SHELL-08 | Phase 1 | Pending |
| SHELL-09 | Phase 1 | Pending |
| SHELL-10 | Phase 9 | Pending |
| HLTH-01 | Phase 2 | Pending |
| HLTH-02 | Phase 2 | Pending |
| HLTH-03 | Phase 2 | Pending |
| HLTH-04 | Phase 2 | Pending |
| HLTH-05 | Phase 2 | Pending |
| HLTH-06 | Phase 2 | Pending |
| HLTH-07 | Phase 2 | Pending |
| HLTH-08 | Phase 2 | Pending |
| NET-01 | Phase 3 | Pending |
| NET-02 | Phase 3 | Pending |
| NET-03 | Phase 3 | Pending |
| HEAT-01 | Phase 5 | Pending |
| HEAT-02 | Phase 5 | Pending |
| HEAT-03 | Phase 5 | Pending |
| HEAT-04 | Phase 5 | Pending |
| HEAT-05 | Phase 5 | Pending |
| APPS-01 | Phase 4 | Pending |
| APPS-02 | Phase 4 | Pending |
| APPS-03 | Phase 4 | Pending |
| APPS-04 | Phase 4 | Pending |
| APPS-05 | Phase 4 | Pending |
| APPS-06 | Phase 4 | Pending |
| APPS-07 | Phase 4 | Pending |
| DIAG-01 | Phase 6 | Pending |
| DIAG-02 | Phase 6 | Pending |
| DIAG-03 | Phase 6 | Pending |
| DIAG-04 | Phase 6 | Pending |
| DIAG-05 | Phase 6 | Pending |
| DIAG-06 | Phase 6 | Pending |
| DIAG-07 | Phase 6 | Pending |
| DIAG-08 | Phase 6 | Pending |
| DIAG-09 | Phase 6 | Pending |
| DIAG-10 | Phase 6 | Pending |
| PWR-01 | Phase 7 | Pending |
| PWR-02 | Phase 7 | Pending |
| PWR-03 | Phase 7 | Pending |
| PWR-04 | Phase 7 | Pending |
| PWR-05 | Phase 7 | Pending |
| STORE-01 | Phase 8 | Pending |
| STORE-02 | Phase 8 | Pending |
| STORE-03 | Phase 8 | Pending |
| OBS-01 | Phase 9 | Pending |
| ARCH-01 | Phase 1 | Pending |
| ARCH-02 | Phase 2 | Pending |
| ARCH-03 | Phase 1 | Pending |
| ARCH-04 | Phase 1 | Pending |
| ARCH-05 | Phase 9 | Pending |
| ARCH-06 | Phase 2 | Pending |

**Coverage:**
- v1 requirements: 43 total
- Mapped to phases: 43
- Unmapped: 0 ✓

---
*Requirements defined: 2026-06-17*
*Last updated: 2026-06-17 after initial definition*
