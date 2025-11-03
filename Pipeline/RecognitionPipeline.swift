// Pipeline/RecognitionPipeline.swift
final class RecognitionPipeline {
    private let pre: Preprocessor
    private let model: RecognizerModel
    private let post: Postprocessor

    init(pre: Preprocessor, model: RecognizerModel, post: Postprocessor) {
        self.pre = pre; self.model = model; self.post = post
    }

    func run(sample: Sample, topK: Int) throws -> [Candidate] {
        let input = try pre.process(sample: sample)
        let output = try model.predict(input)
        return post.decode(output: output, topK: topK)
    }
}
