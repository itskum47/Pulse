import SwiftUI

private let red = Color(red: 1.0, green: 0.23, blue: 0.23)

struct DashboardView: View {
    @State private var viewModel = DashboardViewModel()
    @State private var sidebarSelection: SidebarItem = .overview

    var body: some View {
        HStack(spacing: 0) {
            // ─── Left Sidebar ─────────────────────────────────────────────
            SidebarView(selection: $sidebarSelection, systemUptime: viewModel.systemUptime)

            // ─── Right: Top Bar + Content ─────────────────────────────────
            VStack(spacing: 0) {

                // Top Status Bar (always visible)
                TopBarView(
                    cpuUsage:      viewModel.cpuUsage,
                    memoryUsage:   viewModel.memoryUsage,
                    temperature:   viewModel.temperature,
                    downloadSpeed: viewModel.downloadSpeed,
                    uploadSpeed:   viewModel.uploadSpeed
                )

                Divider().background(Color.white.opacity(0.06))

                // ─── Tab Content ──────────────────────────────────────────
                ScrollView(showsIndicators: false) {
                    Group {
                        switch sidebarSelection {
                        case .overview:
                            OverviewTab(viewModel: viewModel)
                        case .heatContributors:
                            HeatContributorsTab(viewModel: viewModel)
                        case .runningApps:
                            RunningAppsTab(viewModel: viewModel)
                        case .diagnostics:
                            DiagnosticsTab(viewModel: viewModel)
                        case .powerMode:
                            PowerModeTab(viewModel: viewModel)
                        case .network:
                            NetworkTab(viewModel: viewModel)
                        case .battery:
                            BatteryTab(viewModel: viewModel)
                        case .settings:
                            SettingsTab(viewModel: viewModel)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .animation(.easeInOut(duration: 0.18), value: sidebarSelection)
                }
            }
            .background(Color(red: 11/255, green: 13/255, blue: 17/255))
        }
        .frame(width: 820, height: 620)
        .preferredColorScheme(.dark)
        .task {
            await viewModel.startMonitoring()
        }
    }
}

// ─── TOP BAR ──────────────────────────────────────────────────────────────────

struct TopBarView: View {
    let cpuUsage:      Double
    let memoryUsage:   Double
    let temperature:   Double
    let downloadSpeed: UInt64
    let uploadSpeed:   UInt64

    var body: some View {
        HStack(spacing: 0) {
            Spacer()

            TopStat(icon: "cpu",           label: "CPU",  value: String(format: "%.1f%%",   cpuUsage))
            Divider().frame(height: 20).opacity(0.15).padding(.horizontal, 4)
            TopStat(icon: "memorychip",    label: "RAM",  value: String(format: "%.1f%%",   memoryUsage * 100))
            Divider().frame(height: 20).opacity(0.15).padding(.horizontal, 4)
            TopStat(icon: "thermometer",   label: "TEMP", value: String(format: "%.0f°C",   temperature))
            Divider().frame(height: 20).opacity(0.15).padding(.horizontal, 4)
            TopStat(icon: "arrow.down",    label: nil,    value: formatSpeed(downloadSpeed))
            TopStat(icon: "arrow.up",      label: nil,    value: formatSpeed(uploadSpeed))

            Spacer()
        }
        .frame(height: 52)
        .fixedSize(horizontal: false, vertical: true)
        .background(Color.white.opacity(0.02))
    }
}

private struct TopStat: View {
    let icon:  String
    let label: String?
    let value: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 13)).foregroundStyle(red)
            if let label {
                VStack(alignment: .leading, spacing: 0) {
                    Text(value).font(.system(size: 13, weight: .bold)).foregroundStyle(.primary).lineLimit(1)
                    Text(label).font(.system(size: 10)).foregroundStyle(.secondary).lineLimit(1)
                }
            } else {
                Text(value).font(.system(size: 13, weight: .medium)).foregroundStyle(.primary).lineLimit(1)
            }
        }
        .padding(.horizontal, 10)
        .fixedSize()
    }
}

// ─── OVERVIEW TAB ─────────────────────────────────────────────────────────────

struct OverviewTab: View {
    let viewModel: DashboardViewModel

    var body: some View {
        VStack(spacing: 12) {

            // ROW 1: Health | Heat
            HStack(alignment: .top, spacing: 12) {
                SystemHealthCard(healthScore: viewModel.healthScore)
                    .frame(minWidth: 260, maxWidth: .infinity)
                HeatContributorsCardLive(
                    heatContributors: viewModel.heatContributors,
                    runningApps:      viewModel.runningApps
                )
                .frame(minWidth: 260, maxWidth: .infinity)
            }

            // ROW 2: Metrics | Impact
            HStack(alignment: .top, spacing: 12) {
                SystemMetricsCard(
                    cpuUsage:        viewModel.cpuUsage,
                    memoryUsage:     viewModel.memoryUsage,
                    memoryText:      viewModel.memoryText,
                    diskUsage:       viewModel.diskUsage,
                    diskText:        viewModel.diskText,
                    temperature:     viewModel.temperature,
                    temperatureText: viewModel.temperatureText,
                    cpuHistory:      viewModel.cpuHistory,
                    memoryHistory:   viewModel.memoryHistory,
                    diskHistory:     Array(repeating: 40.0, count: 20),
                    tempHistory:     viewModel.cpuHistory
                )
                .frame(minWidth: 240, maxWidth: .infinity)
                SystemImpactCard(topProcesses: viewModel.runningApps.prefix(5).map {
                    (name: $0.name, cpu: $0.cpuUsage, memoryMB: Double($0.memoryBytes) / 1_048_576)
                })
                .frame(minWidth: 320, maxWidth: .infinity)
            }

            // ROW 3: Battery | Network | Power Mode
            HStack(alignment: .top, spacing: 12) {
                BatteryCardLive(
                    percentage:  viewModel.batteryPercentage,
                    statusLabel: viewModel.batteryStatusLabel,
                    remaining:   viewModel.batteryRemaining,
                    health:      viewModel.batteryHealth
                )
                .frame(minWidth: 160, maxWidth: .infinity)
                NetworkCardLive(
                    downloadSpeed: viewModel.downloadSpeed,
                    uploadSpeed:   viewModel.uploadSpeed,
                    history:       viewModel.networkHistory
                )
                .frame(minWidth: 160, maxWidth: .infinity)
                PowerModeCard(viewModel: viewModel)
                    .frame(minWidth: 180, maxWidth: .infinity)
            }

            // ROW 4: Quick Actions
            QuickActionsCard(viewModel: viewModel)
        }
        .padding(12)
    }
}

// ─── HEAT CONTRIBUTORS TAB ───────────────────────────────────────────────────

struct HeatContributorsTab: View {
    let viewModel: DashboardViewModel

    var body: some View {
        VStack(spacing: 12) {
            GlassCard {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 8) {
                        Image(systemName: "flame.fill").foregroundStyle(red)
                        Text("Heat Contributors")
                            .font(.system(size: 14, weight: .semibold))
                        Spacer()
                        Circle().fill(Color.green).frame(width: 7, height: 7)
                        Text("System Running Cool")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.green)
                    }

                    if viewModel.heatContributors.isEmpty {
                        HStack {
                            Spacer()
                            VStack(spacing: 10) {
                                Image(systemName: "thermometer.snowflake")
                                    .font(.system(size: 36))
                                    .foregroundStyle(red.opacity(0.5))
                                Text("No heat contributors detected")
                                    .font(.system(size: 13))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 30)
                            Spacer()
                        }
                    } else {
                        VStack(spacing: 0) {
                            // Header
                            HStack {
                                Text("Process").font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary)
                                Spacer()
                                Text("Heat Score").font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary).frame(width: 80, alignment: .trailing)
                                Text("CPU%").font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary).frame(width: 60, alignment: .trailing)
                            }
                            .padding(.bottom, 8)

                            Divider().opacity(0.1)

                            ForEach(viewModel.heatContributors) { contributor in
                                HStack {
                                    Image(systemName: "app.fill").foregroundStyle(red).font(.system(size: 12))
                                    Text(contributor.process.name).font(.system(size: 13)).lineLimit(1)
                                    Spacer()
                                    // Heat score bar
                                    GeometryReader { geo in
                                        ZStack(alignment: .leading) {
                                            RoundedRectangle(cornerRadius: 2).fill(Color.white.opacity(0.08)).frame(height: 4)
                                            RoundedRectangle(cornerRadius: 2).fill(red).frame(width: geo.size.width * CGFloat(contributor.score) / 100, height: 4)
                                        }
                                    }
                                    .frame(width: 60, height: 4)
                                    Text("\(contributor.score)").font(.system(size: 11, weight: .medium)).foregroundStyle(red).frame(width: 30, alignment: .trailing)
                                    Text(String(format: "%.1f%%", contributor.process.cpuUsage)).font(.system(size: 12)).frame(width: 55, alignment: .trailing)
                                }
                                .padding(.vertical, 8)
                                Divider().opacity(0.06)
                            }
                        }
                    }
                }
            }

            // Top Background Processes
            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Top Background Processes")
                        .font(.system(size: 13, weight: .semibold))

                    ForEach(viewModel.runningApps.prefix(8)) { app in
                        HStack {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 6))
                                .foregroundStyle(red.opacity(0.6))
                            Text(app.name).font(.system(size: 12)).lineLimit(1)
                            Spacer()
                            Text(String(format: "%.1f%% CPU", app.cpuUsage))
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                            Text(String(format: "%.0f MB", Double(app.memoryBytes) / 1_048_576))
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                                .frame(width: 55, alignment: .trailing)
                        }
                    }
                }
            }
        }
        .padding(12)
    }
}

// ─── RUNNING APPS TAB ─────────────────────────────────────────────────────────

struct RunningAppsTab: View {
    let viewModel: DashboardViewModel

    var body: some View {
        VStack(spacing: 12) {
            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Image(systemName: "macwindow").foregroundStyle(red)
                        Text("Running Applications")
                            .font(.system(size: 14, weight: .semibold))
                        Spacer()
                        Text("\(viewModel.runningApps.count) processes")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }

                    // Column headers
                    HStack {
                        Text("Name").font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary)
                        Spacer()
                        Text("CPU %").font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary).frame(width: 60, alignment: .trailing)
                        Text("Memory").font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary).frame(width: 70, alignment: .trailing)
                        Text("").frame(width: 30)
                    }
                    .padding(.bottom, 4)

                    Divider().opacity(0.1)

                    ForEach(viewModel.runningApps.prefix(20)) { app in
                        HStack {
                            Image(systemName: "app.fill")
                                .font(.system(size: 11))
                                .foregroundStyle(app.cpuUsage > 5 ? red : red.opacity(0.4))
                            Text(app.name)
                                .font(.system(size: 12))
                                .lineLimit(1)
                            Spacer()
                            Text(String(format: "%.1f%%", app.cpuUsage))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(app.cpuUsage > 5 ? red : .secondary)
                                .frame(width: 60, alignment: .trailing)
                            Text(String(format: "%.0f MB", Double(app.memoryBytes) / 1_048_576))
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                                .frame(width: 70, alignment: .trailing)
                            Button(action: {}) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 14))
                                    .foregroundStyle(.secondary.opacity(0.5))
                            }
                            .buttonStyle(.plain)
                            .frame(width: 30)
                        }
                        .padding(.vertical, 5)
                        Divider().opacity(0.06)
                    }
                }
            }
        }
        .padding(12)
    }
}

// ─── DIAGNOSTICS TAB ─────────────────────────────────────────────────────────

struct DiagnosticsTab: View {
    let viewModel: DashboardViewModel

    var body: some View {
        VStack(spacing: 12) {
            // Health Overview
            GlassCard {
                HStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("System Diagnostics")
                            .font(.system(size: 14, weight: .semibold))
                        HStack(alignment: .firstTextBaseline, spacing: 2) {
                            Text("\(viewModel.healthScore)")
                                .font(.system(size: 42, weight: .bold, design: .rounded))
                                .foregroundStyle(red)
                            Text("/100").font(.system(size: 18)).foregroundStyle(.secondary)
                        }
                        Text(viewModel.healthStateText)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.green)
                    }
                    Spacer()
                    // Circular gauge
                    ZStack {
                        Circle().stroke(Color.white.opacity(0.1), lineWidth: 10).frame(width: 80, height: 80)
                        Circle()
                            .trim(from: 0, to: CGFloat(viewModel.healthScore) / 100)
                            .stroke(red, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .frame(width: 80, height: 80)
                            .shadow(color: red.opacity(0.5), radius: 8)
                        Image(systemName: "heart.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(red)
                    }
                }
            }

            // Metric breakdown
            GlassCard {
                VStack(alignment: .leading, spacing: 14) {
                    Text("System Metrics")
                        .font(.system(size: 13, weight: .semibold))
                    DiagRow(label: "CPU Load",    value: String(format: "%.1f%%",  viewModel.cpuUsage),    good: viewModel.cpuUsage < 70)
                    DiagRow(label: "Memory",      value: String(format: "%.1f%%",  viewModel.memoryUsage), good: viewModel.memoryUsage < 80)
                    DiagRow(label: "Disk Usage",  value: viewModel.diskText,                                good: viewModel.diskUsage < 0.85)
                    DiagRow(label: "Temperature", value: viewModel.temperatureText,                         good: viewModel.temperature < 75)
                    DiagRow(label: "Battery",     value: "\(Int(viewModel.batteryPercentage))%",            good: viewModel.batteryPercentage > 20)
                }
            }

            if let diagnostic = viewModel.diagnostic {
                GlassCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Findings")
                            .font(.system(size: 13, weight: .semibold))
                        ForEach(diagnostic.issues) { issue in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundStyle(red)
                                    .font(.system(size: 12))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(issue.title)
                                        .font(.system(size: 12, weight: .medium))
                                    Text(issue.description)
                                        .font(.system(size: 11))
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        if diagnostic.issues.isEmpty {
                            HStack(spacing: 6) {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                                Text("No issues found").font(.system(size: 12)).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .padding(12)
    }
}

private struct DiagRow: View {
    let label: String
    let value: String
    let good:  Bool

    var body: some View {
        HStack {
            Circle()
                .fill(good ? Color.green : red)
                .frame(width: 7, height: 7)
            Text(label).font(.system(size: 12))
            Spacer()
            Text(value).font(.system(size: 12, weight: .semibold)).foregroundStyle(good ? .primary : red)
        }
    }
}

// ─── POWER MODE TAB ──────────────────────────────────────────────────────────

struct PowerModeTab: View {
    let viewModel: DashboardViewModel

    var body: some View {
        VStack(spacing: 12) {
            GlassCard {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 8) {
                        Image(systemName: "bolt.fill").foregroundStyle(red)
                        Text("Power Mode Controls")
                            .font(.system(size: 14, weight: .semibold))
                    }

                    VStack(spacing: 0) {
                        PowerToggleRow(title: "Keep Awake", subtitle: "Prevent system sleep", icon: "cup.and.saucer.fill",
                                       isOn: viewModel.keepAwake) { viewModel.togglePowerMode(.keepAwake) }
                        Divider().opacity(0.08)
                        PowerToggleRow(title: "Display Awake", subtitle: "Prevent screen sleep", icon: "display",
                                       isOn: viewModel.screenSleep) { viewModel.togglePowerMode(.screenSleep) }
                        Divider().opacity(0.08)
                        PowerToggleRow(title: "Lid Closed", subtitle: "Run with lid closed", icon: "macbook.and.iphone",
                                       isOn: viewModel.lidClosedRun) { viewModel.togglePowerMode(.lidClosedRun) }
                        Divider().opacity(0.08)
                        PowerToggleRow(title: "Prevent Sleep", subtitle: "Force system awake", icon: "moon.fill",
                                       isOn: viewModel.preventSleep) { viewModel.togglePowerMode(.preventSleep) }
                    }
                }
            }
        }
        .padding(12)
    }
}

private struct PowerToggleRow: View {
    let title:    String
    let subtitle: String
    let icon:     String
    let isOn:     Bool
    let action:   () -> Void

    var body: some View {
        HStack {
            Image(systemName: icon).font(.system(size: 16)).frame(width: 24).foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 13, weight: .medium))
                Text(subtitle).font(.system(size: 11)).foregroundStyle(.secondary)
            }
            Spacer()
            Button(action: action) {
                Text(isOn ? "ON" : "OFF")
                    .font(.system(size: 11, weight: .bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(isOn ? red : Color.white.opacity(0.08))
                    .clipShape(Capsule())
                    .foregroundStyle(isOn ? .white : .secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 10)
    }
}

// ─── NETWORK TAB ─────────────────────────────────────────────────────────────

struct NetworkTab: View {
    let viewModel: DashboardViewModel

    var body: some View {
        VStack(spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                // Download card
                GlassCard {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.down.circle.fill").foregroundStyle(red)
                            Text("Download").font(.system(size: 13, weight: .semibold))
                        }
                        Text(formatSpeed(viewModel.downloadSpeed))
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(red)
                        SparklineView(data: viewModel.cpuHistory.isEmpty ? [0,0] : viewModel.cpuHistory, color: red)
                            .frame(height: 40)
                    }
                }
                // Upload card
                GlassCard {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.up.circle.fill").foregroundStyle(red.opacity(0.7))
                            Text("Upload").font(.system(size: 13, weight: .semibold))
                        }
                        Text(formatSpeed(viewModel.uploadSpeed))
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)
                        SparklineView(data: viewModel.cpuHistory.isEmpty ? [0,0] : viewModel.cpuHistory, color: red.opacity(0.5))
                            .frame(height: 40)
                    }
                }
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Network Status")
                        .font(.system(size: 13, weight: .semibold))
                    HStack {
                        Circle().fill(viewModel.isNetworkOffline ? Color.red : Color.green).frame(width: 8, height: 8)
                        Text(viewModel.isNetworkOffline ? "Offline" : "Connected")
                            .font(.system(size: 13))
                        Spacer()
                        Text(viewModel.isDownloadsRunning ? "Active Downloads" : "Idle")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(12)
    }
}

// ─── BATTERY TAB ─────────────────────────────────────────────────────────────

struct BatteryTab: View {
    let viewModel: DashboardViewModel

    var body: some View {
        VStack(spacing: 12) {
            GlassCard {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 8) {
                        Image(systemName: "battery.75").foregroundStyle(red)
                        Text("Battery").font(.system(size: 14, weight: .semibold))
                    }

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(Int(viewModel.batteryPercentage))%")
                            .font(.system(size: 52, weight: .bold, design: .rounded))
                            .foregroundStyle(red)
                    }

                    // Progress
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4).fill(Color.white.opacity(0.08)).frame(height: 8)
                            RoundedRectangle(cornerRadius: 4).fill(red)
                                .frame(width: geo.size.width * CGFloat(viewModel.batteryPercentage / 100), height: 8)
                                .shadow(color: red.opacity(0.5), radius: 4)
                        }
                    }
                    .frame(height: 8)

                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(viewModel.batteryStatusLabel)
                                .font(.system(size: 11)).foregroundStyle(.secondary)
                            Text(viewModel.batteryRemaining)
                                .font(.system(size: 13, weight: .semibold))
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("Health").font(.system(size: 11)).foregroundStyle(.secondary)
                            HStack(spacing: 4) {
                                Image(systemName: "heart.fill").font(.system(size: 11)).foregroundStyle(.green)
                                Text(viewModel.batteryHealth).font(.system(size: 13, weight: .semibold))
                            }
                        }
                    }
                }
            }
        }
        .padding(12)
    }
}

// ─── SETTINGS TAB ────────────────────────────────────────────────────────────

struct SettingsTab: View {
    let viewModel: DashboardViewModel

    var body: some View {
        VStack(spacing: 12) {
            GlassCard {
                VStack(alignment: .leading, spacing: 14) {
                    Text("System Settings")
                        .font(.system(size: 14, weight: .semibold))

                    SettingsRow(icon: "gearshape", title: "System Preferences", action: { viewModel.openSettings() })
                    Divider().opacity(0.08)
                    SettingsRow(icon: "display", title: "Activity Monitor", action: { viewModel.moreTools() })
                    Divider().opacity(0.08)
                    SettingsRow(icon: "trash", title: "Clean System Caches", action: { viewModel.cleanSystem() })
                    Divider().opacity(0.08)
                    SettingsRow(icon: "memorychip", title: "Boost Memory", action: { viewModel.boostMemory() })
                }
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 10) {
                    Text("About Pulse")
                        .font(.system(size: 13, weight: .semibold))
                    HStack { Text("Version").foregroundStyle(.secondary); Spacer(); Text("1.0.0") }
                        .font(.system(size: 12))
                    HStack { Text("Build").foregroundStyle(.secondary); Spacer(); Text("Release") }
                        .font(.system(size: 12))
                }
            }
        }
        .padding(12)
    }
}

private struct SettingsRow: View {
    let icon:   String
    let title:  String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon).font(.system(size: 14)).frame(width: 20).foregroundStyle(red)
                Text(title).font(.system(size: 13))
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 11)).foregroundStyle(.secondary)
            }
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
    }
}

// ─── PLACEHOLDER TAB ─────────────────────────────────────────────────────────

struct PlaceholderTab: View {
    let title:    String
    let icon:     String
    let subtitle: String

    var body: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 60)
            Image(systemName: icon)
                .font(.system(size: 44))
                .foregroundStyle(red.opacity(0.5))
            Text(title)
                .font(.system(size: 18, weight: .semibold))
            Text(subtitle)
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
    }
}

// ─── LIVE BATTERY CARD (Overview) ────────────────────────────────────────────

struct BatteryCardLive: View {
    let percentage:  Double
    let statusLabel: String
    let remaining:   String
    let health:      String

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "battery.75").foregroundStyle(red).font(.system(size: 12))
                    Text("Battery").font(.system(size: 12, weight: .semibold))
                }
                Text("\(Int(percentage))%")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(red)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2).fill(Color.white.opacity(0.08)).frame(height: 5)
                        RoundedRectangle(cornerRadius: 2).fill(red)
                            .frame(width: geo.size.width * CGFloat(percentage / 100), height: 5)
                    }
                }
                .frame(height: 5)
                HStack {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(statusLabel).font(.system(size: 9)).foregroundStyle(.secondary)
                        Text(remaining).font(.system(size: 11, weight: .medium))
                    }
                    Spacer()
                    HStack(spacing: 3) {
                        Image(systemName: "heart.fill").font(.system(size: 9)).foregroundStyle(.green)
                        Text(health).font(.system(size: 10)).foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

// ─── LIVE NETWORK CARD (Overview) ────────────────────────────────────────────

struct NetworkCardLive: View {
    let downloadSpeed: UInt64
    let uploadSpeed:   UInt64
    let history:       [Double]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "wifi").foregroundStyle(red).font(.system(size: 12))
                    Text("Network").font(.system(size: 12, weight: .semibold))
                }
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Download").font(.system(size: 9)).foregroundStyle(.secondary)
                        HStack(spacing: 3) {
                            Image(systemName: "arrow.down").font(.system(size: 9)).foregroundStyle(red)
                            Text(formatSpeed(downloadSpeed)).font(.system(size: 12, weight: .semibold))
                        }
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Upload").font(.system(size: 9)).foregroundStyle(.secondary)
                        HStack(spacing: 3) {
                            Image(systemName: "arrow.up").font(.system(size: 9)).foregroundStyle(red)
                            Text(formatSpeed(uploadSpeed)).font(.system(size: 12, weight: .semibold))
                        }
                    }
                }
                SparklineView(data: history.isEmpty ? [0, 0] : history, color: red)
                    .frame(height: 28)
            }
        }
    }
}

// ─── LIVE HEAT CONTRIBUTORS CARD (Overview) ──────────────────────────────────

struct HeatContributorsCardLive: View {
    let heatContributors: [HeatContributor]
    let runningApps:      [AppProcess]

    var topApps: [AppProcess] { Array(runningApps.prefix(3)) }

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill").foregroundStyle(red)
                    Text("Heat Contributors").font(.system(size: 13, weight: .semibold))
                    Spacer()
                    Button(action: {}) {
                        Text("Analyze")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(red)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .overlay(RoundedRectangle(cornerRadius: 5).stroke(red.opacity(0.4), lineWidth: 0.7))
                    }
                    .buttonStyle(.plain)
                }

                HStack(spacing: 5) {
                    Image(systemName: "checkmark.circle").font(.system(size: 11)).foregroundStyle(red)
                    Text("System Running Cool")
                        .font(.system(size: 11, weight: .medium)).foregroundStyle(red)
                }

                Text("Top Background Processes:")
                    .font(.system(size: 10)).foregroundStyle(.secondary)

                VStack(spacing: 7) {
                    ForEach(topApps) { app in
                        HStack {
                            Image(systemName: "plus.square.fill").font(.system(size: 10)).foregroundStyle(red.opacity(0.5))
                            Text(app.name).font(.system(size: 11)).lineLimit(1)
                            Spacer()
                            Text(String(format: "%.1f%% CPU", app.cpuUsage))
                                .font(.system(size: 10, weight: .medium)).foregroundStyle(.secondary)
                        }
                    }
                    if topApps.isEmpty {
                        Text("No active processes").font(.system(size: 11)).foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

func formatSpeed(_ bytesPerSec: UInt64) -> String {
    let f = ByteCountFormatter()
    f.allowedUnits = [.useBytes, .useKB, .useMB, .useGB]
    f.countStyle = .memory
    return f.string(fromByteCount: Int64(bytesPerSec)) + "/s"
}
