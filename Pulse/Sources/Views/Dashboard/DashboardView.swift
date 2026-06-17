import SwiftUI

/// Main dashboard view displayed in the popover.
/// Container for all feature sections — populated incrementally across phases.
struct DashboardView: View {
    @State private var selectedTab: DashboardTab = .overview
    @State private var healthViewModel = HealthViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // Header
            DashboardHeader()

            // Tab selector
            DashboardTabBar(selectedTab: $selectedTab)

            // Content
            ScrollView {
                VStack(spacing: 16) {
                    switch selectedTab {
                    case .overview:
                        OverviewSection(healthViewModel: healthViewModel)
                    case .processes:
                        if FeatureFlags.runningApplications {
                            ProcessesView()
                        } else {
                            PlaceholderSection(title: "Running Applications", icon: "list.bullet", phase: 4)
                        }
                    case .heat:
                        if FeatureFlags.heatContributors {
                            HeatView()
                        } else {
                            PlaceholderSection(title: "Heat Contributors", icon: "flame.fill", phase: 5)
                        }
                    case .diagnostics:
                        if FeatureFlags.diagnosticsEngine {
                            DiagnosticsView()
                        } else {
                            PlaceholderSection(title: "Diagnostics", icon: "stethoscope", phase: 6)
                        }
                    case .power:
                        if FeatureFlags.powerMode {
                            PowerView()
                        } else {
                            PlaceholderSection(title: "Power Mode", icon: "bolt.fill", phase: 7)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }

            // Footer
            DashboardFooter()
        }
        .frame(width: 380, height: 650)
        .background(.ultraThinMaterial)
        .task {
            await healthViewModel.startMonitoring()
        }
        .onDisappear {
            Task {
                await healthViewModel.stopMonitoring()
            }
        }
    }
}

// MARK: - Tab Model

enum DashboardTab: String, CaseIterable {
    case overview = "Overview"
    case processes = "Apps"
    case heat = "Heat"
    case diagnostics = "Diagnostics"
    case power = "Power"

    var icon: String {
        switch self {
        case .overview: "gauge.with.dots.needle.33percent"
        case .processes: "list.bullet"
        case .heat: "flame.fill"
        case .diagnostics: "stethoscope"
        case .power: "bolt.fill"
        }
    }
}

// MARK: - Header

struct DashboardHeader: View {
    var body: some View {
        HStack {
            Image(systemName: "bolt.fill")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.cyan)

            Text("Pulse")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)

            Spacer()

            Button(action: {}) {
                Image(systemName: "gear")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}

// MARK: - Tab Bar

struct DashboardTabBar: View {
    @Binding var selectedTab: DashboardTab

    var body: some View {
        HStack(spacing: 2) {
            ForEach(DashboardTab.allCases, id: \.self) { tab in
                Button(action: { selectedTab = tab }) {
                    VStack(spacing: 3) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 12))
                        Text(tab.rawValue)
                            .font(.system(size: 9, weight: .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(
                        selectedTab == tab
                            ? Color.accentColor.opacity(0.15)
                            : Color.clear
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
                .foregroundStyle(selectedTab == tab ? .primary : .secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 4)
    }
}

// MARK: - Overview Section (Phase 1 placeholder, Phase 2 fills in)

struct OverviewSection: View {
    var healthViewModel: HealthViewModel

    var body: some View {
        VStack(spacing: 12) {
            // System Health Section (Phase 2)
            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("System Health")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                    
                    HStack(spacing: 24) {
                        CircularGauge(title: "CPU", value: healthViewModel.cpuUsage, color: .green)
                        CircularGauge(title: "Memory", value: healthViewModel.memoryUsage * 100, color: .blue)
                        CircularGauge(title: "Disk", value: healthViewModel.diskUsage * 100, color: .purple)
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            // Network Monitor Section (Phase 3)
            if FeatureFlags.networkMonitor {
                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Network")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                        
                        NetworkSpeedView(
                            uploadText: healthViewModel.uploadSpeedText,
                            downloadText: healthViewModel.downloadSpeedText,
                            isOffline: healthViewModel.isNetworkOffline
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Placeholder Section

struct PlaceholderSection: View {
    let title: String
    let icon: String
    let phase: Int

    var body: some View {
        GlassCard {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundStyle(.secondary)
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                Text("Coming in Phase \(phase)")
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
        }
    }
}

// MARK: - Footer

struct DashboardFooter: View {
    var body: some View {
        HStack {
            Text("Pulse v0.1.0")
                .font(.system(size: 9))
                .foregroundStyle(.tertiary)
            Spacer()
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .font(.system(size: 10))
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
    }
}


