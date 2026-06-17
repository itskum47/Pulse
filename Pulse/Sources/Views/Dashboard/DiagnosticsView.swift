import SwiftUI

struct DiagnosticsView: View {
    @State private var viewModel = DiagnosticsViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 4) {
                Text("System Diagnostics")
                    .font(.headline)
                Text("Health score and actionable recommendations")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
            
            Divider()
            
            if let diagnostic = viewModel.diagnostic {
                ScrollView {
                    VStack(spacing: 16) {
                        // Score Gauge
                        ZStack {
                            Circle()
                                .stroke(Color.secondary.opacity(0.2), lineWidth: 8)
                            
                            Circle()
                                .trim(from: 0, to: CGFloat(diagnostic.score) / 100.0)
                                .stroke(scoreColor(for: diagnostic.score), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            
                            VStack(spacing: 2) {
                                Text("\(diagnostic.score)")
                                    .font(.system(size: 32, weight: .bold, design: .rounded))
                                    .foregroundColor(scoreColor(for: diagnostic.score))
                                Text("Health Score")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .frame(width: 120, height: 120)
                        .padding(.vertical, 16)
                        
                        // Issues List
                        VStack(spacing: 12) {
                            ForEach(diagnostic.issues) { issue in
                                IssueRow(issue: issue)
                            }
                        }
                    }
                    .padding()
                }
            } else {
                VStack {
                    ProgressView("Running Diagnostics...")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task {
            await viewModel.startMonitoring()
        }
        .onDisappear {
            Task {
                await viewModel.stopMonitoring()
            }
        }
    }
    
    private func scoreColor(for score: Int) -> Color {
        switch score {
        case 0..<50: return .red
        case 50..<80: return .orange
        default: return .green
        }
    }
}

struct IssueRow: View {
    let issue: DiagnosticIssue
    
    var body: some View {
        GlassCard {
            HStack(alignment: .top, spacing: 12) {
                // Icon
                Image(systemName: iconName)
                    .font(.system(size: 20))
                    .foregroundColor(iconColor)
                    .padding(.top, 2)
                
                // Content
                VStack(alignment: .leading, spacing: 6) {
                    Text(issue.title)
                        .font(.system(size: 14, weight: .semibold))
                    
                    Text(issue.description)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    if !issue.recommendation.isEmpty && issue.severity != .info {
                        HStack(alignment: .top, spacing: 4) {
                            Image(systemName: "lightbulb.fill")
                                .foregroundColor(.yellow)
                            Text(issue.recommendation)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.primary)
                        }
                        .padding(.top, 4)
                    }
                }
            }
        }
    }
    
    private var iconName: String {
        switch issue.severity {
        case .critical: return "xmark.octagon.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .info: return "checkmark.circle.fill"
        }
    }
    
    private var iconColor: Color {
        switch issue.severity {
        case .critical: return .red
        case .warning: return .orange
        case .info: return .green
        }
    }
}
