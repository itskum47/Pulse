# Phase 2: System Health - Context

**Gathered:** 2026-06-17
**Status:** Ready for planning

<domain>
## Phase Boundary

Live animated gauges showing CPU, memory, disk, temperature, battery, and uptime.
</domain>

<decisions>
## Implementation Decisions

### Polling & Lifecycle
- Polling interval when visible: 1.0s
- Polling interval when hidden: 5.0s (background monitoring)
- Background monitoring concurrency model: Swift concurrency (Task.sleep)

### Visual Representation of Metrics
- Metric Visualization: Circular gauge with percentage in center
- Battery Display: Icon + Percentage + Time Remaining text
- High Usage Indicators: Color shift (Green -> Yellow -> Red)

### Temperature Handling
- Default Unit: Celsius (standard for hardware)
- Data Source: IOKit / SMC (if accessible), fallback to placeholder
- Temperature state display: Degree text + color coding (Green < 60C, Yellow < 80C, Red > 80C)
</decisions>

<code_context>
## Existing Code Insights
- Phase 1 scaffolding established
- DesignSystem.swift provides color tokens
</code_context>

<specifics>
## Specific Ideas
No specific requirements — open to standard approaches
</specifics>

<deferred>
## Deferred Ideas
None
</deferred>
