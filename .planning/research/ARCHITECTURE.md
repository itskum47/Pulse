# Architecture Research: Pulse (macOS System Monitor)

## System Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Pulse Application                     │
├─────────────────────────────────────────────────────────┤
│                                                          │
│  ┌──────────────┐    ┌──────────────────────────────┐   │
│  │  Menu Bar     │    │      Dashboard (SwiftUI)      │   │
│  │  Controller   │───▶│                               │   │
│  │ (NSStatusItem)│    │  ┌─────────┐ ┌────────────┐  │   │
│  └──────────────┘    │  │ Gauges  │ │ Heat Table │  │   │
│                       │  └─────────┘ └────────────┘  │   │
│                       │  ┌─────────┐ ┌────────────┐  │   │
│                       │  │ Network │ │ Process    │  │   │
│                       │  │ Graph   │ │ List       │  │   │
│                       │  └─────────┘ └────────────┘  │   │
│                       │  ┌─────────┐ ┌────────────┐  │   │
│                       │  │ Diag-   │ │ Power      │  │   │
│                       │  │ nostics │ │ Mode       │  │   │
│                       │  └─────────┘ └────────────┘  │   │
│                       └──────────────────────────────┘   │
│                                                          │
│  ┌──────────────────────────────────────────────────┐   │
│  │              View Models (@Observable)             │   │
│  │                                                    │   │
│  │  SystemHealthVM  │  NetworkVM  │  ProcessVM       │   │
│  │  HeatVM          │  DiagVM    │  PowerVM         │   │
│  └──────────────────────────────────────────────────┘   │
│                           │                              │
│  ┌──────────────────────────────────────────────────┐   │
│  │            Service Layer (Combine + async)        │   │
│  │                                                    │   │
│  │  CPUMonitor     │  MemoryMonitor  │  DiskMonitor  │   │
│  │  ThermalMonitor │  BatteryMonitor │  NetworkMon   │   │
│  │  ProcessMonitor │  HeatEngine     │  DiagEngine   │   │
│  │  PowerManager   │  MetricsStore   │               │   │
│  └──────────────────────────────────────────────────┘   │
│                           │                              │
│  ┌──────────────────────────────────────────────────┐   │
│  │          System Access Layer                       │   │
│  │                                                    │   │
│  │  host_statistics64  │  vm_statistics64             │   │
│  │  sysctl             │  IOKit (SMC)                 │   │
│  │  IOPSCopyPower...   │  NWPathMonitor              │   │
│  │  NSWorkspace        │  Process (powermetrics)      │   │
│  │  IOPMAssertion...   │  statvfs                     │   │
│  └──────────────────────────────────────────────────┘   │
│                           │                              │
│  ┌──────────────────────────────────────────────────┐   │
│  │          Storage Layer                             │   │
│  │                                                    │   │
│  │  SQLite (GRDB)      │  UserDefaults               │   │
│  │  (metrics history)  │  (preferences)               │   │
│  └──────────────────────────────────────────────────┘   │
│                                                          │
├─────────────────────────────────────────────────────────┤
│  ┌──────────────────────────────────────────────────┐   │
│  │  Privileged Helper (XPC Service) — DMG only       │   │
│  │                                                    │   │
│  │  Force Quit  │  Cache Cleaning  │  Deep Diagnostics│   │
│  └──────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

## Component Boundaries

### 1. Presentation Layer (SwiftUI)
- **Menu Bar Controller** — NSStatusItem with configurable display (icon-only, CPU%, Temp, RAM%)
- **Dashboard View** — Popover containing all feature views
- **Feature Views** — Gauges, charts, tables, action buttons
- **Responsibilities:** Rendering only. No system calls. All data from ViewModels.

### 2. ViewModel Layer (@Observable)
- One ViewModel per feature area
- Subscribe to monitoring services via Combine publishers
- Transform raw data into display-ready models
- **Responsibilities:** Data transformation, user action handling, UI state.

### 3. Service Layer (Core Business Logic)
- **MonitoringServices** — Independent monitors for each metric type
  - Each publishes via Combine `CurrentValueSubject`
  - Configurable polling intervals (1s for UI, 5s for storage)
  - Background thread execution via Swift Concurrency
- **HeatEngine** — Aggregates process CPU, power, and thermal data into heat scores
- **DiagnosticsEngine** — Analyzes all metrics against thresholds to generate health score
- **PowerManager** — Manages IOPMAssertion for sleep prevention
- **MetricsStore** — Writes to SQLite, manages retention/cleanup
- **Responsibilities:** All system interaction, data collection, analysis.

### 4. System Access Layer (Platform Bridge)
- Thin wrappers around C/Mach/IOKit APIs
- Handles unsafe pointer management, error handling
- **Responsibilities:** Raw system calls, type conversion to Swift types.

### 5. Storage Layer
- **SQLite** — Time-series metrics (CPU, memory, disk, temp, battery, network)
  - Schema: `metrics(timestamp, type, value, metadata)`
  - WAL mode for concurrent read/write
  - Automatic cleanup of data older than retention window
- **UserDefaults** — App preferences, window state, Power Mode settings

### 6. Privileged Helper (DMG only)
- XPC service for operations requiring elevated permissions
- Force quit apps, deep cache cleaning, system log access
- Communicates with main app via XPC protocol

## Data Flow

```
System APIs → Monitors (background threads)
           → Combine Publishers
           → ViewModels (@Observable, main thread)
           → SwiftUI Views (automatic re-render)

Monitors → MetricsStore (SQLite, every 5s)

User Action → ViewModel → Service (execute) → System
```

## Build Order (Dependencies)

1. **Project scaffolding** — Xcode project, targets, SPM packages
2. **Menu bar app shell** — NSStatusItem, popover, basic window
3. **System access layer** — CPU, memory, disk, battery, thermal wrappers
4. **Monitoring services** — Background polling with Combine publishers
5. **System health UI** — Gauges, progress bars with live data
6. **Process monitoring** — Process list with sorting, actions
7. **Network monitoring** — Speed tracking, interface display
8. **Heat engine** — Thermal estimation algorithm + UI
9. **Diagnostics engine** — Health scoring + recommendations
10. **Power mode** — Caffeinate integration + status
11. **Storage** — SQLite metrics persistence, history graphs
12. **Polish** — Animations, transitions, dark/light mode, compact/expanded

---
*Researched: 2026-06-17*
