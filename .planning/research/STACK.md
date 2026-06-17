# Stack Research: Pulse (macOS System Monitor)

## Recommended Stack (2025/2026)

### UI Framework
- **SwiftUI** (macOS 14+) — Declarative, native, future-proof
- **MenuBarExtra** with `.window` style for popover dashboard
- **NSStatusItem + NSPopover** hybrid for advanced control (animations, custom positioning)
- Confidence: ★★★★★ (Apple's primary UI direction)

### Architecture Pattern
- **MVVM with Observable** — `@Observable` macro (Swift 5.9+) for reactive state
- **Combine** for system data streams (CPU, memory, network polling)
- **Swift Concurrency** (async/await, Task groups) for background monitoring
- Confidence: ★★★★★

### System Data Access
- **`powermetrics`** — Apple's recommended tool for CPU power, thermal pressure, per-core stats
  - Run via `Process()` (NSTask), parse output
  - Works in both sandboxed (with helper) and non-sandboxed modes
  - Provides P-core/E-core differentiation on Apple Silicon
- **`sysctl`** — CPU count, load averages, process info
- **`host_statistics64`** — Real-time CPU usage (Mach host info)
- **`vm_statistics64`** — Memory pressure, page stats
- **`IOKit` (SMC keys)** — Temperature sensors (TC0E, etc.), fan speeds
  - Private/undocumented API — works but can break across macOS versions
  - Requires non-sandboxed or privileged helper for App Store
- **`NWPathMonitor`** — Network interface status
- **`nettop` / `netstat`** — Network speed (bytes in/out)
- **`IOPSCopyPowerSourcesInfo`** — Battery level, health, charge status
- **`NSWorkspace`** — Running applications, app icons
- **`ProcessInfo`** / `sysctl(KERN_PROC)` — Process list with CPU/memory per PID
- Confidence: ★★★★☆ (proven patterns, SMC keys undocumented)

### Storage
- **SQLite** (via `GRDB.swift` or raw SQLite3) — Rolling metrics history
  - GRDB preferred: Swift-native, type-safe, WAL mode for concurrent reads
  - Lightweight, battle-tested
- **UserDefaults** — App preferences, window state
- Confidence: ★★★★★

### Charts
- **Swift Charts** (native, macOS 13+) — Gauges, line charts, area charts
- Confidence: ★★★★★

### Package Management
- **Swift Package Manager** — No CocoaPods/Carthage needed
- Confidence: ★★★★★

## What NOT to Use

| Technology | Reason |
|-----------|--------|
| Electron/Web tech | Defeats purpose of lightweight native app |
| AppKit-only UI | SwiftUI is more productive and future-proof |
| Core Data | Overkill for simple metrics storage; SQLite is simpler |
| Realm | External dependency, unnecessary complexity |
| CocoaPods | SPM is the modern standard |
| Kernel Extensions (KEXTs) | Deprecated by Apple; use System Extensions instead |
| DriverKit | Overkill for monitoring; use powermetrics/sysctl |

## Reference Projects
- **Stats (exelban/stats)** — Gold standard open-source macOS monitor. Study SMC access patterns.
- **iStat Menus** — Industry standard commercial product. UI/UX inspiration.

---
*Researched: 2026-06-17*
