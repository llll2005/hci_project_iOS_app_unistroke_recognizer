// Pipeline/Decoders/BeamSearchDecoder.swift
final class BeamSearchDecoder: Postprocessor {
    private let vocab: [String]
    private let eosID: Int
    private let maxLen: Int

    init(vocab: [String], eosID: Int, maxLen: Int = 200) {
        self.vocab = vocab; self.eosID = eosID; self.maxLen = maxLen
    }

    func decode(output: ModelOutput, topK: Int) -> [Candidate] {
        // 這裡給出簡化版（實作時以 logits 做 beam search），
        // 並以 attentions 決定 token→stroke 對應（取每個 token 的最大注意力對應之筆劃索引）。
        // 為了 skeleton，先返回空殼結構。
        return []
    }
}
