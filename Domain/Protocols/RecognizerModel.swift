// Domain/Protocols/RecognizerModel.swift
public struct ModelInput {
    // 兩種路線擇一或同時支援
    public let sequence: [[Float]]? // [T, D]，如 (x,y,Δt,pressure,penup)
    public let image: CGImage?      // 若採 raster-based CNN
}

public struct ModelOutput {
    public let logits: [[Float]]        // [time, vocab]
    public let attentions: [[[Float]]]? // [layers?][time][strokes] 可選
}

public protocol RecognizerModel {
    var name: String { get }
    var vocab: [String] { get } // 與 tokens/vocab.json 一致
    func predict(_ input: ModelInput) throws -> ModelOutput
}
