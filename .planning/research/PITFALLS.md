# Pitfalls Research: Pulse (macOS System Monitor)

## Critical Pitfalls

### 1. SMC/IOKit API Breakage Across macOS Versions
**Risk Level:** 🔴 HIGH
**Warning Signs:** App shows 0°C temperature, crashes on macOS update
**Prevention:**
- Use `powermetrics` as primary data source (Apple-supported)
- Fall back to SMC keys only when powermetrics unavailable
- Abstract all sensor access behind protocols for easy swapping
- Test on every macOS beta
**Phase Impact:** Phase 3 (System Access Layer)

### 2. Apple Silicon vs Intel Sensor Differences
**Risk Level:** 🔴 HIGH
**Warning Signs:** Missing sensors, wrong labels, different SMC keys
**Prevention:**
- Branch sensor reading code by architecture (`#if arch(arm64)`)
- Different SMC key mappings for Apple Silicon vs Intel
- Test on both architectures (or handle gracefully with "unavailable" states)
- Use `ProcessInfo.processInfo.machineModel` to detect specific chips
**Phase Impact:** Phase 3 (System Access Layer)

### 3. App Sandbox Blocks System Access
**Risk Level:** 🔴 HIGH
**Warning Signs:** Silent failures, empty process list, no temperature data
**Prevention:**
- Design feature sets per distribution channel from day one
- App Store version: Use allowed APIs only (host_statistics, vm_statistics, NSWorkspace)
- DMG version: Full access with notarization
- Never assume sandbox = full access; test in sandbox early
- Use Console.app to catch sandbox violation logs
**Phase Impact:** Phase 1 (Project Setup — entitlements)

### 4. Monitor Becoming the Problem (CPU/Battery Drain)
**Risk Level:** 🟡 MEDIUM-HIGH
**Warning Signs:** Pulse appears in its own "heat contributors" list, battery drain complaints
**Prevention:**
- Profile with Instruments from day one
- Use adaptive polling: 1s when dashboard is visible, 5-10s when hidden
- Batch system calls (one sysctl sweep, not per-metric)
- Avoid redundant SwiftUI view invalidations
- Target: < 2% CPU, < 50MB RAM when idle
- Use `TimelineView` or `Timer` efficiently, not tight polling loops
**Phase Impact:** All phases (ongoing concern)

### 5. Thermal Estimation Credibility
**Risk Level:** 🟡 MEDIUM
**Warning Signs:** Users complaining estimates are "wrong" or "misleading"
**Prevention:**
- Always label as "estimated" — never claim exact measurements
- Use clear methodology: CPU time × TDP factor = estimated thermal contribution
- Provide tooltip explaining methodology
- Rank relative to other processes (comparative is more useful than absolute)
- Validate against `powermetrics` thermal pressure readings
**Phase Impact:** Phase 6 (Heat Engine)

### 6. SwiftUI Performance in Data-Heavy Views
**Risk Level:** 🟡 MEDIUM
**Warning Signs:** Janky scrolling, high CPU during UI updates, layout thrashing
**Prevention:**
- Use `LazyVStack` for process lists
- Minimize `@Observable` property changes (batch updates)
- Profile with SwiftUI Performance Instrument (Xcode 16+)
- Keep view bodies simple; extract heavy computation to ViewModels
- Use `EquatableView` or manual equality checks for expensive views
**Phase Impact:** Phase 4 (Dashboard UI)

### 7. Network Speed Measurement Inaccuracy
**Risk Level:** 🟢 LOW-MEDIUM
**Warning Signs:** Speed shows 0 or wildly fluctuating values
**Prevention:**
- Use `nettop` or read `/proc/net/dev` equivalent via `getifaddrs()`
- Calculate delta bytes over time interval (not instantaneous)
- Filter out loopback and inactive interfaces
- Use `NWPathMonitor` for interface status, manual byte counting for speed
**Phase Impact:** Phase 5 (Network Monitor)

### 8. Force Quit / Process Killing Gone Wrong
**Risk Level:** 🟡 MEDIUM
**Warning Signs:** User kills system process, data loss from unsaved work
**Prevention:**
- Never allow killing system processes (loginwindow, kernel_task, etc.)
- Maintain blocklist of critical processes
- Always show confirmation dialog with app name and warning
- Distinguish between "Quit" (SIGTERM, graceful) and "Force Quit" (SIGKILL)
- Show "unsaved changes" warning when possible (check via Accessibility API)
**Phase Impact:** Phase 4 (Process List actions)

### 9. Battery API Limitations
**Risk Level:** 🟢 LOW
**Warning Signs:** Battery health shows "unknown", remaining time is wildly inaccurate
**Prevention:**
- Use `IOPSCopyPowerSourcesInfo` for battery data
- Handle desktop Macs gracefully (no battery)
- "Remaining time" is Apple's estimate — don't try to calculate your own
- Battery health may not be available on older hardware
**Phase Impact:** Phase 3 (System Access Layer)

### 10. Caffeinate Assertion Leaks
**Risk Level:** 🟢 LOW-MEDIUM
**Warning Signs:** Mac never sleeps even after Pulse is quit, battery drains overnight
**Prevention:**
- Store assertion IDs and release on app termination
- Implement `applicationWillTerminate` cleanup
- Use `IOPMAssertionCreateWithProperties` (not deprecated `IOPMAssertionCreate`)
- Show clear status indicator when assertions are active
- Auto-timeout option for assertions (e.g., "Keep awake for 2 hours")
**Phase Impact:** Phase 7 (Power Mode)

## Common Mistakes in macOS System Monitors

1. **Polling too frequently** — 100ms loops destroy battery life
2. **Not handling permissions** — TCC popups confuse users
3. **Ignoring Retina displays** — Icons/charts look blurry at 1x
4. **Hardcoding sensor paths** — Break on new hardware
5. **No graceful degradation** — Crash instead of showing "unavailable"
6. **Mixing AppKit and SwiftUI carelessly** — Lifecycle issues, memory leaks

---
*Researched: 2026-06-17*
