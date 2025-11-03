// Models/TFLiteModel.swift
import TensorFlowLite

final class TFLiteModel: RecognizerModel {
    let name: String
    let vocab: [String]
    private let interpreter: Interpreter

    init(modelPath: String, vocab: [String], name: String = "TFLite") throws {
        var options = Interpreter.Options()
        options.threadCount = max(1, ProcessInfo.processInfo.processorCount - 1)
        var delegates: [Delegate] = []
        if let metal = MetalDelegate() { delegates.append(metal) }
        interpreter = try Interpreter(modelPath: modelPath, options: options, delegates: delegates)
        try interpreter.allocateTensors()
        self.vocab = vocab
        self.name = name
    }

    func predict(_ input: ModelInput) throws -> ModelOutput {
        if let seq = input.sequence {
            // 假設 TFLite 輸入 0 是 [1, T, D] float32
            let T = seq.count, D = seq.first?.count ?? 0
            var buf = [Float](repeating: 0, count: T * D)
            var k = 0
            for t in 0..<T { for d in 0..<D { buf[k] = seq[t][d]; k += 1 } }
            try interpreter.copy(buf, toInputAt: 0)
        }
        if let img = input.image {
            // 依你的模型前處理做 resize/normalize 後餵入 input 1
        }

        try interpreter.invoke()

        // 取 logits（假設 output 0）
        let out0 = try interpreter.output(at: 0)
        let logits = out0.data.toArray(type: Float.self) // 自行擴充 Data→Array 泛型
        // reshape → [[Float]] 依 output shape
        // attentions（若有第二個輸出）同理讀取

        return ModelOutput(logits: /*reshape*/[], attentions: nil)
    }
}
