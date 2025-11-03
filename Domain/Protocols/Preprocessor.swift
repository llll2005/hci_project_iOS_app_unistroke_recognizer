
public protocol Preprocessor {
    func process(sample: Sample) throws -> ModelInput
}
