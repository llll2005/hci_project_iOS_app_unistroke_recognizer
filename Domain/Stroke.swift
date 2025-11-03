public struct Stroke: Codable {
    public struct Point: Codable {
        public let x: Double
        public let y: Double
        public let t: Double
        public let pressure: Double
    }
    public let points: [Point]
}
