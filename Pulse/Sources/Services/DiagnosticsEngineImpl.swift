import Foundation

final class DiagnosticsEngineImpl: DiagnosticsEngine {
    
    func runDiagnostics(
        cpu: Double,
        memory: MemoryMetrics,
        disk: DiskMetrics,
        battery: BatteryMetrics,
        heatContributors: [HeatContributor]
    ) -> SystemDiagnostic {
        
        var issues: [DiagnosticIssue] = []
        var score: Double = 100.0
        
        // 1. CPU Checks
        if cpu > 20 {
            score -= min(25.0, (cpu - 20) * 0.4)
        }
        if cpu > 80 {
            let topApps = heatContributors.prefix(2).map { "• \($0.process.name): \(String(format: "%.0f%%", $0.process.cpuUsage)) CPU" }.joined(separator: "\n")
            issues.append(DiagnosticIssue(
                severity: .critical,
                title: "Mac is running hot because:",
                description: topApps.isEmpty ? "System under heavy computational load." : topApps,
                recommendation: "Close resource-heavy applications."
            ))
        } else if cpu > 50 {
            let topApps = heatContributors.prefix(2).map { "• \($0.process.name): \(String(format: "%.0f%%", $0.process.cpuUsage)) CPU" }.joined(separator: "\n")
            issues.append(DiagnosticIssue(
                severity: .warning,
                title: "Mac is slightly warm because:",
                description: topApps.isEmpty ? "System CPU usage is elevated." : topApps,
                recommendation: "Consider closing background tasks."
            ))
        }
        
        // 2. Memory Checks
        let memPercentage = memory.percentage * 100
        if memPercentage > 40 {
            score -= min(25.0, (memPercentage - 40) * 0.4)
        }
        if memPercentage > 90 {
            issues.append(DiagnosticIssue(
                severity: .critical,
                title: "Memory Pressure High",
                description: "Almost all available RAM is in use (\(Int(memPercentage))%).",
                recommendation: "Restart heavy applications like web browsers or creative tools."
            ))
        } else if memPercentage > 75 {
            issues.append(DiagnosticIssue(
                severity: .warning,
                title: "Memory Running Low",
                description: "\(Int(memPercentage))% of RAM is currently allocated.",
                recommendation: "Consider closing unused tabs and apps."
            ))
        }
        
        // 3. Disk Space
        let diskPercentage = disk.percentage * 100
        if diskPercentage > 60 {
            score -= min(20.0, (diskPercentage - 60) * 0.5)
        }
        if diskPercentage > 95 {
            issues.append(DiagnosticIssue(
                severity: .critical,
                title: "Critically Low Disk Space",
                description: "Your primary disk is almost entirely full (\(Int(diskPercentage))%).",
                recommendation: "Empty the trash and delete large files immediately to prevent system instability."
            ))
        } else if diskPercentage > 85 {
            issues.append(DiagnosticIssue(
                severity: .warning,
                title: "Low Disk Space",
                description: "Your disk is filling up (\(Int(diskPercentage))%).",
                recommendation: "Free up space to ensure smooth system operation and swap file usage."
            ))
        }
        
        // 4. Battery / Power
        if !battery.isCharging {
            let batt = Double(battery.percentage)
            if batt < 50 {
                score -= min(15.0, (50 - batt) * 0.3)
            }
        }
        if !battery.isCharging && battery.percentage < 20 {
            issues.append(DiagnosticIssue(
                severity: .warning,
                title: "Low Battery",
                description: "Battery level is at \(battery.percentage)%.",
                recommendation: "Connect to power soon to avoid performance throttling."
            ))
        }
        
        // 5. Thermal / Heat
        if let topHeat = heatContributors.first, topHeat.score > 30 {
            score -= min(15.0, (Double(topHeat.score) - 30) * 0.3)
        }
        if let topHeat = heatContributors.first, topHeat.score > 50 {
            issues.append(DiagnosticIssue(
                severity: .warning,
                title: "Thermal Impact",
                description: "\(topHeat.process.name) is generating significant heat.",
                recommendation: "Quit \(topHeat.process.name) if you want to cool down your Mac."
            ))
        }
        
        // Cap score
        let finalScore = Int(round(max(0, min(100, score))))
        
        // If system is perfect
        if issues.isEmpty {
            issues.append(DiagnosticIssue(
                severity: .info,
                title: "System Running Cool",
                description: "All core metrics are within normal bounds.",
                recommendation: "No action needed."
            ))
        }
        
        // Sort issues by severity
        issues.sort { $0.severity > $1.severity }
        
        return SystemDiagnostic(score: finalScore, issues: issues)
    }
}
