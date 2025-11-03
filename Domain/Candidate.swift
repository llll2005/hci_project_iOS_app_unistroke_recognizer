public struct Candidate: Codable {
    public let tokens: [Token]
    public let latex: String
    public let score: Float
    /// tokenIndex -> [strokeIndices] (或注意力最大索引)
    public let tokenToStroke: [[Int]]
}
