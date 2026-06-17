import SwiftUI

struct HeatView: View {
    @State private var viewModel = HeatViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 4) {
                Text("Thermal Impact")
                    .font(.headline)
                Text("Apps contributing most to system heat")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
            
            Divider()
            
            if viewModel.contributors.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "thermometer.snowflake")
                        .font(.system(size: 32))
                        .foregroundColor(.cyan)
                    Text("System is cool")
                        .font(.headline)
                    Text("No significant heat contributors")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.contributors) { contributor in
                            HeatContributorRow(contributor: contributor, viewModel: viewModel)
                        }
                    }
                    .padding()
                }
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
}

struct HeatContributorRow: View {
    let contributor: HeatContributor
    let viewModel: HeatViewModel
    
    var body: some View {
        GlassCard {
            HStack(spacing: 16) {
                // Score Ring
                ZStack {
                    Circle()
                        .stroke(Color.secondary.opacity(0.2), lineWidth: 4)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(contributor.score) / 100.0)
                        .stroke(scoreColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    
                    Text("\(contributor.score)")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(scoreColor)
                }
                .frame(width: 40, height: 40)
                
                // Details
                VStack(alignment: .leading, spacing: 4) {
                    Text(contributor.process.name)
                        .font(.system(size: 14, weight: .semibold))
                    
                    Text(contributor.explanation)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Action Menu
                Menu {
                    Button("Quit App", role: .destructive) {
                        viewModel.quitApp(contributor.process)
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                }
                .menuStyle(.borderlessButton)
                .frame(width: 20)
            }
        }
    }
    
    private var scoreColor: Color {
        switch contributor.score {
        case 0..<30: return .green
        case 30..<70: return .orange
        default: return .red
        }
    }
}
