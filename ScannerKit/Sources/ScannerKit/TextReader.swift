import CoreImage
import Vision

/// A line of text read on a page, normalized to the upright page, origin at the top left.
public struct TextLine: Equatable, Sendable, Codable {
    public var text: String
    /// The corners of the line as it runs: the top left is where the text starts, also when it leans or runs up the page.
    public var corners: Quad
    /// Recognition confidence, from 0 to 1.
    public var confidence: Float

    /// The box around the line.
    public var frame: CGRect {
        let x = corners.corners.map(\.x), y = corners.corners.map(\.y)
        return CGRect(x: x.min()!, y: y.min()!, width: x.max()! - x.min()!, height: y.max()! - y.min()!)
    }

    public init(text: String, corners: Quad, confidence: Float = 1) {
        self.text = text
        self.corners = corners
        self.confidence = confidence
    }

    /// A level line that fills `frame`.
    public init(text: String, frame: CGRect, confidence: Float = 1) {
        let corners = Quad(topLeft: CGPoint(x: frame.minX, y: frame.minY), topRight: CGPoint(x: frame.maxX, y: frame.minY), bottomRight: CGPoint(x: frame.maxX, y: frame.maxY), bottomLeft: CGPoint(x: frame.minX, y: frame.maxY))
        self.init(text: text, corners: corners, confidence: confidence)
    }
}

extension RecognizeTextRequest {
    /// The accurate recognizer, reading text of any size: the default skips text smaller than 1/32 of the image and measures lines coarsely.
    /// The revision is pinned, as the confidence thresholds of DocumentDetector were tuned on it.
    static func page() -> Self {
        var request = RecognizeTextRequest(.revision3)
        request.recognitionLevel = .accurate
        request.minimumTextHeightFraction = 0
        return request
    }
}

/// Reads the lines of text of an upright page, to suggest a file name and to make the PDF searchable.
public struct TextReader: Sendable {
    private let longSide: CGFloat = 1600

    public init() {}

    public func lines(in page: CIImage) async throws -> [TextLine] {
        let image = page.atOrigin.scaled(by: page.scale(toLongSide: longSide))
        var request = RecognizeTextRequest.page()
        request.automaticallyDetectsLanguage = true
        let observations = try await request.perform(on: image)
        return observations.compactMap { observation in
            guard let candidate = observation.topCandidates(1).first else { return nil }
            let corners = Quad(lowerLeftOriginTopLeft: observation.topLeft.cgPoint, topRight: observation.topRight.cgPoint, bottomRight: observation.bottomRight.cgPoint, bottomLeft: observation.bottomLeft.cgPoint)
            return TextLine(text: candidate.string, corners: corners, confidence: candidate.confidence)
        }
    }
}
