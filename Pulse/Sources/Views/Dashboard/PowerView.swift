import SwiftUI

struct PowerView: View {
    @State private var viewModel = PowerViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 4) {
                Text("Power Mode")
                    .font(.headline)
                Text("Prevent your Mac from sleeping")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
            
            Divider()
            
            VStack(spacing: 20) {
                // System Sleep Toggle
                GlassCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Prevent System Sleep")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Keeps the CPU running even if the lid is closed or idle.")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: Binding(
                            get: { viewModel.isPreventingSystemSleep },
                            set: { _ in viewModel.toggleSystemSleep() }
                        ))
                        .toggleStyle(.switch)
                    }
                }
                
                // Display Sleep Toggle
                GlassCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Prevent Display Sleep")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Keeps the screen on and prevents the screensaver.")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: Binding(
                            get: { viewModel.isPreventingDisplaySleep },
                            set: { _ in viewModel.toggleDisplaySleep() }
                        ))
                        .toggleStyle(.switch)
                    }
                }
                
                Spacer()
            }
            .padding()
        }
        .task {
            await viewModel.updateState()
        }
    }
}
