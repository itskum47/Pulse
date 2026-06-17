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
                if cpuScore > memScore * 2 {
                    explanation = "High CPU utilization"
                } else if memScore > cpuScore * 2 {
                    explanation = "Heavy memory footprint"
                } else {
                    explanation = "Consistent background resource usage"
                }
                
                contributors.append(HeatContributor(process: process, score: totalScore, explanation: explanation))
            }
        }
        
        return contributors.sorted(by: { $0.score > $1.score })
    }
}
