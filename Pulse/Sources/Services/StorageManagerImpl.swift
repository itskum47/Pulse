import Foundation
import GRDB

// MARK: - Models

struct SystemMetricRecord: Codable, FetchableRecord, PersistableRecord, Sendable {
    static let databaseTableName = "metrics"
    
    let id: Int64?
    let timestamp: Date
    let cpuPercentage: Double
    let memoryActive: UInt64
    let memoryTotal: UInt64
    let diskUsed: UInt64
    let diskTotal: UInt64
    let batteryPercentage: Double
}

// MARK: - Protocol

protocol StorageManager: Sendable {
    func saveMetric(
        cpu: Double,
        memoryActive: UInt64,
        memoryTotal: UInt64,
        diskUsed: UInt64,
        diskTotal: UInt64,
        battery: Double
    ) async throws
    
    func saveMetrics(_ metrics: [(cpu: Double, memoryActive: UInt64, memoryTotal: UInt64, diskUsed: UInt64, diskTotal: UInt64, battery: Double, timestamp: Date)]) async throws
    
    func fetchRecentMetrics(limit: Int) async throws -> [SystemMetricRecord]
    func cleanupOldMetrics(olderThan: Date) async throws
}

// MARK: - Implementation

actor StorageManagerImpl: StorageManager {
    private let dbPool: DatabasePool
    
    init() throws {
        // Find or create App Support directory
        let fileManager = FileManager.default
        let appSupportURL = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        ).appendingPathComponent("com.pulse.app")
        
        try fileManager.createDirectory(at: appSupportURL, withIntermediateDirectories: true)
        
        let dbURL = appSupportURL.appendingPathComponent("pulse_metrics.sqlite")
        
        self.dbPool = try DatabasePool(path: dbURL.path)
        
        var migrator = DatabaseMigrator()
        migrator.registerMigration("v1") { db in
            try db.create(table: "metrics") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("timestamp", .datetime).notNull()
                t.column("cpuPercentage", .double).notNull()
                t.column("memoryActive", .integer).notNull()
                t.column("memoryTotal", .integer).notNull()
                t.column("diskUsed", .integer).notNull()
                t.column("diskTotal", .integer).notNull()
                t.column("batteryPercentage", .double).notNull()
            }
            try db.create(index: "idx_metrics_timestamp", on: "metrics", columns: ["timestamp"])
        }
        
        try migrator.migrate(self.dbPool)
    }
    
    func saveMetric(
        cpu: Double,
        memoryActive: UInt64,
        memoryTotal: UInt64,
        diskUsed: UInt64,
        diskTotal: UInt64,
        battery: Double
    ) async throws {
        let record = SystemMetricRecord(
            id: nil,
            timestamp: Date(),
            cpuPercentage: cpu,
            memoryActive: memoryActive,
            memoryTotal: memoryTotal,
            diskUsed: diskUsed,
            diskTotal: diskTotal,
            batteryPercentage: battery
        )
        try await dbPool.write { db in
            try record.insert(db)
        }
    }
    
    func saveMetrics(_ metrics: [(cpu: Double, memoryActive: UInt64, memoryTotal: UInt64, diskUsed: UInt64, diskTotal: UInt64, battery: Double, timestamp: Date)]) async throws {
        try await dbPool.write { db in
            for m in metrics {
                let record = SystemMetricRecord(
                    id: nil,
                    timestamp: m.timestamp,
                    cpuPercentage: m.cpu,
                    memoryActive: m.memoryActive,
                    memoryTotal: m.memoryTotal,
                    diskUsed: m.diskUsed,
                    diskTotal: m.diskTotal,
                    batteryPercentage: m.battery
                )
                try record.insert(db)
            }
        }
    }
    
    func fetchRecentMetrics(limit: Int) async throws -> [SystemMetricRecord] {
        try await dbPool.read { db in
            try SystemMetricRecord
                .order(Column("timestamp").desc)
                .limit(limit)
                .fetchAll(db)
        }
    }
    
    func cleanupOldMetrics(olderThan date: Date) async throws {
        _ = try await dbPool.write { db in
            try SystemMetricRecord
                .filter(Column("timestamp") < date)
                .deleteAll(db)
        }
    }
}
