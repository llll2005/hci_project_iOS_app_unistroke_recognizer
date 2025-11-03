// Domain/Protocols/Postprocessor.swift
public protocol Postprocessor {
    func decode(output: ModelOutput, topK: Int) -> [Candidate]
}
