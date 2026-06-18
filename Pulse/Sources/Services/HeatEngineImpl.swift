import Foundation

final class HeatEngineImpl: HeatEngine {
    
    func calculateHeat(for processes: [AppProcess]) -> [HeatContributor] {
        var contributors: [HeatContributor] = []
        
        for process in processes {
            // Very basic heuristic for Phase 5
            // Real implementation would weight CPU history and memory pressure
            let cpuScore = min(Int(process.cpuUsage), 100)
            let memScore = min(Int(Double(process.memoryBytes) / (1024 * 1024 * 1024) * 10), 100) // 1GB = 10 score
            
            let totalScore = min((cpuScore * 2 + memScore) / 3, 100)
            
            if totalScore > 5 {
                let explanation: String
                let cpuStr = String(format: "%.1f%%", process.cpuUsage)
                let memStr = String(format: "%.1f GB", Double(process.memoryBytes) / 1_073_741_824.0)
                
                if cpuScore > memScore * 2 {
                    explanation = "\(cpuStr) CPU usage with high active threads."
                } else if memScore > cpuScore * 2 {
                    explanation = "Heavy memory footprint (\(memStr)) forcing swap usage."
                } else {
                    explanation = "Sustained resource drain (\(cpuStr) CPU, \(memStr) RAM)."
                }
                
                contributors.append(HeatContributor(process: process, score: totalScore, explanation: explanation))
            }
        }
        
        return contributors.sorted(by: { $0.score > $1.score })
    }
}
