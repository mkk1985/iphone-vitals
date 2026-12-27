enum Metrics {
    static func charge(_ level: Double) -> Double? {
        (0...1).contains(level) ? level : nil
    }

    static func storage(free: Int?, total: Int?) -> (free: Int, total: Int)? {
        guard let free, let total, total > 0, (0...total).contains(free) else { return nil }
        return (free, total)
    }

    static func gibibytes(_ bytes: UInt64) -> Double {
        Double(bytes) / 1_073_741_824
    }
}
