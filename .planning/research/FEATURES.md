# Features Research: Pulse (macOS System Monitor)

## Feature Categories

### Table Stakes (Users Expect These)

**System Monitoring:**
- CPU usage (total, per-core) — every competitor has this
- Memory usage (used, free, pressure) — fundamental metric
- Disk usage (total, used, available) — essential for diagnostics
- Network speed (up/down, current speed) — expected in any monitor
- Battery status (%, health, time remaining) — laptop users demand this

**Menu Bar Integration:**
- Persistent menu bar icon — the standard for macOS utilities
- Quick-glance stats in menu bar — iStat Menus popularized this
- Click to open dashboard — universal pattern

**Process Management:**
- List running processes with resource usage — Activity Monitor baseline
- Sort by CPU/Memory — expected functionality
- Quit/Force Quit apps — power user expectation

**Visual Design:**
- Dark mode support — macOS standard since Mojave
- Native look and feel — users reject non-native apps
- Responsive, smooth animations — premium feel

**Privacy:**
- All data local — trust is critical for system-level apps
- No telemetry without consent — industry expectation

### Differentiators (Competitive Advantage)

**Heat Contributors (Pulse's Signature):**
- Per-app thermal impact estimation — NO competitor does this
- Heat score ranking — unique visualization
- Natural language explanations — Activity Monitor shows numbers, not insights
- Complexity: HIGH (requires estimation engine)

**"Why Is My Mac Slow?" Diagnostics:**
- System health score — CleanMyMac has basic version, Pulse goes deeper
- Specific issue identification with context — not generic warnings
- Actionable recommendations — bridge from diagnosis to action
- Complexity: MEDIUM

**Power Mode (Caffeinate Integration):**
- Built-in keep-awake — currently requires separate apps (Amphetamine, Lungo)
- Active workload awareness — knows what's running
- Lid-close behavior management — power users need this
- Complexity: LOW-MEDIUM

**Smart Defaults for Actions:**
- Safe vs. destructive action classification — no competitor does this well
- One-click optimization bundles — CleanMyMac does cleaning; Pulse adds performance
- Complexity: MEDIUM

### Anti-Features (Deliberately NOT Building)

| Feature | Reason |
|---------|--------|
| Fan speed control | Hardware risk, liability; leave to Macs Fan Control |
| Overclocking / undervolting | Not possible on Apple Silicon; dangerous on Intel |
| "Antivirus" scanning | Not our domain; creates false sense of security |
| RAM "optimization" (force freeing) | macOS manages memory well; forced purging is snake oil |
| Automatic app killing | Too aggressive; users should always confirm |
| Cloud dashboards | Violates privacy-first positioning |
| Subscription pricing for basic features | Trust erosion; one-time purchase or freemium |

## Feature Dependencies

```
Menu Bar App → Dashboard UI → System Monitoring Services
                            → Process List → Heat Contributors
                            → Diagnostics Engine
                            → Power Mode (independent)
                            → Network Monitor (independent)
```

## Complexity Assessment

| Feature | Complexity | Dependencies |
|---------|-----------|-------------|
| Menu bar + popover | LOW | None |
| System health gauges | MEDIUM | Monitoring services |
| Network monitor | LOW | NWPathMonitor |
| Process list | MEDIUM | sysctl, NSWorkspace |
| Heat contributors | HIGH | Process list, CPU/power data |
| Diagnostics engine | MEDIUM-HIGH | All monitoring services |
| Power mode | LOW | IOPMAssertionCreateWithProperties |
| Quick actions | MEDIUM | Monitoring services, privileged helper |

---
*Researched: 2026-06-17*
