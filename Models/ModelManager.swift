// Models/ModelManager.swift
final class ModelManager {
    enum Backend { case coreml(URL), tflite(String) }

    private(set) var model: RecognizerModel

    init(vocabURL: URL, preferred: Backend) throws {
        let vocab = try JSONDecoder().decode([String].self, from: Data(contentsOf: vocabURL))
        switch preferred {
        case .coreml(let url):
            model = try CoreMLModel(modelURL: url, vocab: vocab)
        case .tflite(let path):
            model = try TFLiteModel(modelPath: path, vocab: vocab)
        }
    }

    func replace(with backend: Backend) throws {
        // 允許 runtime 熱替換
    }
}
