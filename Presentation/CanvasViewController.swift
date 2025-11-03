// Presentation/CanvasViewController.swift
import UIKit
import PencilKit

final class CanvasViewController: UIViewController, PKCanvasViewDelegate {
    private let canvasView = PKCanvasView()
    var onFinishSample: ((Sample) -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        canvasView.tool = PKInkingTool(.pen, color: .label, width: 2)
        canvasView.delegate = self
        canvasView.drawingPolicy = .anyInput
        view = canvasView

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Recognize", style: .done, target: self, action: #selector(runRecognition)
        )
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Clear", style: .plain, target: self, action: #selector(clearCanvas)
        )
    }

    @objc private func clearCanvas() { canvasView.drawing = PKDrawing() }

    @objc private func runRecognition() {
        let strokes = canvasView.drawing.strokes.map { pk in
            let points = pk.path.flatMap { element -> [Stroke.Point] in
                switch element {
                case .line(let from, let to):
                    return [from, to].map { p in
                        Stroke.Point(x: Double(p.location.x),
                                     y: Double(p.location.y),
                                     t: Double(p.timeOffset),
                                     pressure: Double(p.force ?? 1.0))
                    }
                default: return []
                }
            }
            return Stroke(points: points)
        }
        let sample = Sample(id: UUID().uuidString, strokes: strokes, createdAt: Date())
        onFinishSample?(sample)
    }
}
