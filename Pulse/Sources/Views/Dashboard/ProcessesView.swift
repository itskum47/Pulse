import SwiftUI

struct ProcessesView: View {
    @State private var viewModel = ProcessViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            // Header / Search
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search Apps...", text: $viewModel.searchText)
                    .textFieldStyle(.plain)
                    .font(.subheadline)
                
                Spacer()
                
                Picker("Sort", selection: $viewModel.sortOrder) {
                    ForEach(ProcessViewModel.SortOrder.allCases) { order in
                        Text(order.rawValue).tag(order)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 100)
            }
            .padding(12)
            .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
            
            Divider()
            
            // Process List
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(viewModel.filteredAndSortedProcesses) { process in
                        ProcessRow(process: process, viewModel: viewModel)
                    }
                }
                .padding(12)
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

struct ProcessRow: View {
    let process: AppProcess
    let viewModel: ProcessViewModel
    
    var body: some View {
        GlassCard {
            HStack(spacing: 12) {
                // Icon
                if let nsImage = process.icon {
                    Image(nsImage: nsImage)
                        .resizable()
                        .frame(width: 24, height: 24)
                } else {
                    Image(systemName: "app.dashed")
                        .resizable()
                        .frame(width: 24, height: 24)
                        .foregroundColor(.secondary)
                }
                
                // Details
                VStack(alignment: .leading, spacing: 2) {
                    Text(process.name)
                        .font(.system(size: 13, weight: .medium))
                        .lineLimit(1)
                    Text("PID: \(process.id)")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Metrics
                VStack(alignment: .trailing, spacing: 2) {
                    Text(viewModel.formatMemory(process.memoryBytes))
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    
                    if process.cpuUsage > 0 {
                        Text(String(format: "%.1f%% CPU", process.cpuUsage))
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(process.cpuUsage > 20 ? .orange : .secondary)
                    }
                }
                
                // Actions Menu
                Menu {
                    Button("Reveal in Finder") {
                        viewModel.revealInFinder(process)
                    }
                    Divider()
                    Button("Quit", role: .destructive) {
                        viewModel.quitApp(process)
                    }
                    Button("Force Quit", role: .destructive) {
                        viewModel.forceQuitApp(process)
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
}
