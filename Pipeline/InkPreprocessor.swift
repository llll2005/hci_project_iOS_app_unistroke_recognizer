// Pipeline/InkPreprocessor.swift
import CoreGraphics

final class InkPreprocessor: Preprocessor {
    private let targetSize: CGSize
    private let mode: Mode
    enum Mode { case sequence, raster }

    init(targetSize: CGSize = .init(width: 128, height: 128), mode: Mode = .sequence) {
        self.targetSize = targetSize; self.mode = mode
    }

    func process(sample: Sample) throws -> ModelInput {
        switch mode {
        case .sequence:
            // 1) 重採樣(等距 arc length) 2) 平移至零均值 3) 等比縮放到 [-1,1]
            // 4) 加入 penup flag 與 Δt
            let seq = Self.makeSequence(sample: sample)
            return ModelInput(sequence: seq, image: nil)
        case .raster:
            let image = Self.rasterize(sample: sample, size: targetSize)
            return ModelInput(sequence: nil, image: image)
        }
    }

    private static func makeSequence(sample: Sample) -> [[Float]] {
        var rows: [[Float]] = []
        for (sIdx, s) in sample.strokes.enumerated() {
            for i in 0..<s.points.count {
                let p = s.points[i]
                let dt: Double = (i == 0) ? 0 : max(0, p.t - s.points[i-1].t)
                rows.append([
                    Float(p.x), Float(p.y),
                    Float(dt), Float(p.pressure),
                    Float(sIdx) // 可做「筆劃 id」特徵或 penup 標記另行計算
                ])
            }
            // 也可在筆劃切換插入 penup row
        }
        // TODO: 中心化/縮放/歸一化處理…
        return rows
    }

    private static func rasterize(sample: Sample, size: CGSize) -> CGImage? {
        let format = UIGraphicsImageRendererFormat.default()
        format.opaque = false
        let img = UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIColor.black.setStroke()
            let path = UIBezierPath()
            path.lineWidth = 2
            for s in sample.strokes {
                guard let first = s.points.first else { continue }
                path.move(to: CGPoint(x: first.x, y: first.y))
                for p in s.points.dropFirst() {
                    path.addLine(to: CGPoint(x: p.x, y: p.y))
                }
            }
            path.stroke()
        }
        return img.cgImage
    }
}
