// Models/CoreMLModel.swift
import CoreML
import Vision

final class CoreMLModel: RecognizerModel {
    let name: String
    let vocab: [String]
    private let model: MLModel

    init(modelURL: URL, vocab: [String], name: String = "CoreML") throws {
        self.model = try MLModel(contentsOf: modelURL)
        self.vocab = vocab
        self.name = name
    }

    func predict(_ input: ModelInput) throws -> ModelOutput {
        var features: [String: MLFeatureValue] = [:]

        if let seq = input.sequence {
            // 序列路線：shape [T, D] → MLMultiArray
            let T = seq.count, D = (seq.first?.count ?? 0)
            let arr = try MLMultiArray(shape: [NSNumber(value: T), NSNumber(value: D)], dataType: .float32)
            var idx = 0
            for t in 0..<T {
                for d in 0..<D {
                    arr[idx] = NSNumber(value: seq[t][d])
                    idx += 1
                }
            }
            features["input_seq"] = MLFeatureValue(multiArray: arr)
        }

        if let img = input.image {
            let ci = CIImage(cgImage: img)
            features["input_image"] = MLFeatureValue(ciImage: ci)
        }

        let inputProv = try MLDictionaryFeatureProvider(dictionary: features)
        let out = try model.prediction(from: inputProv)

        // 取出 logits (multiArray) 與 attentions (optional)
        guard let logitsMA = out.featureValue(for: "logits")?.multiArrayValue else {
            throw NSError(domain: "CoreMLModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "No logits"])
        }
        // 假設 logits shape: [T, V]
        let T = logitsMA.shape[0].intValue
        let V = logitsMA.shape[1].intValue
        var logits: [[Float]] = Array(repeating: Array(repeating: 0, count: V), count: T)
        var p = 0
        for t in 0..<T { for v in 0..<V { logits[t][v] = logitsMA[p].floatValue; p+=1 } }

        var attentions: [[[Float]]]? = nil
        if let attMA = out.featureValue(for: "attentions")?.multiArrayValue {
            // shape 例如 [T, S]（S = 筆劃數）或 [L, T, S]
            // 這裡略為簡化，實作時解析成三維陣列
            attentions = []
        }

        return ModelOutput(logits: logits, attentions: attentions)
    }
}
