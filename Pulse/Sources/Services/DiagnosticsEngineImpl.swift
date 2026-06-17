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
        var score: Int = 100
        
        // 1. CPU Checks
        if cpu > 80 {
            issues.append(DiagnosticIssue(
                severity: .critical,
                title: "High CPU Usage",
                description: "Your system is under heavy computational load (\(Int(cpu))%).",
                recommendation: "Check the Heat or Apps tab to close resource-heavy applications."
            ))
            score -= 30
        } else if cpu > 50 {
            issues.append(DiagnosticIssue(
                severity: .warning,
                title: "Elevated CPU Usage",
                description: "System CPU usage is at \(Int(cpu))%.",
                recommendation: "If fans are loud, consider closing background tasks."
            ))
            score -= 10
        }
        
        // 2. Memory Checks
        let memPercentage = memory.percentage * 100
        if memPercentage > 90 {
            issues.append(DiagnosticIssue(
                severity: .critical,
                title: "Memory Pressure High",
                description: "Almost all available RAM is in use (\(Int(memPercentage))%).",
                recommendation: "Restart heavy applications like web browsers or creative tools."
            ))
            score -= 25
        } else if memPercentage > 75 {
            issues.append(DiagnosticIssue(
                severity: .warning,
                title: "Memory Running Low",
                description: "\(Int(memPercentage))% of RAM is currently allocated.",
                recommendation: "Consider closing unused tabs and apps."
            ))
            score -= 10
        }
        
        // 3. Disk Space
        let diskPercentage = disk.percentage * 100
        if diskPercentage > 95 {
            issues.append(DiagnosticIssue(
                severity: .critical,
                title: "Critically Low Disk Space",
                description: "Your primary disk is almost entirely full (\(Int(diskPercentage))%).",
                recommendation: "Empty the trash and delete large files immediately to prevent system instability."
            ))
            score -= 40
        } else if diskPercentage > 85 {
            issues.append(DiagnosticIssue(
                severity: .warning,
                title: "Low Disk Space",
                description: "Your disk is filling up (\(Int(diskPercentage))%).",
                recommendation: "Free up space to ensure smooth system operation and swap file usage."
            ))
            score -= 15
        }
        
        // 4. Battery / Power
        if !battery.isCharging && battery.percentage < 20 {
            issues.append(DiagnosticIssue(
                severity: .warning,
                title: "Low Battery",
                description: "Battery level is at \(battery.percentage)%.",
                recommendation: "Connect to power soon to avoid performance throttling."
            ))
            score -= 5
        }
        
        // 5. Thermal / Heat
        if let topHeat = heatContributors.first, topHeat.score > 50 {
            issues.append(DiagnosticIssue(
                severity: .warning,
                title: "Thermal Impact",
                description: "\(topHeat.process.name) is generating significant heat.",
                recommendation: "Quit \(topHeat.process.name) if you want to cool down your Mac."
            ))
            score -= 15
        }
        
        // Cap score
        score = max(0, min(100, score))
        
        // If system is perfect
        if issues.isEmpty {
            issues.append(DiagnosticIssue(
                severity: .info,
                title: "System Healthy",
                description: "All core metrics are within normal bounds.",
                recommendation: "No action needed."
            ))
        }
        
        // Sort issues by severity
        issues.sort { $0.severity > $1.severity }
        
        return SystemDiagnostic(score: score, issues: issues)
    }
}
