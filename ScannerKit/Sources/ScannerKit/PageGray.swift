import CoreGraphics
import Foundation

/// The gray of the pages of a PDF: the tone curve of Core Graphics' own gray profile, which is the sRGB curve, in a profile a fifth of its size,
/// as every PDF embeds the profile of its gray pages and every gray JPEG its own. Built by `tools/gray-profile.py`.
enum PageGray {
    /// One object for every page and document: the PDF embeds a profile for each color space object it is given.
    static let colorSpace: CGColorSpace = Bundle.module.url(forResource: "Gray", withExtension: "icc")
        .flatMap { try? Data(contentsOf: $0) }
        .flatMap { CGColorSpace(iccData: $0 as CFData) } ?? generic

    /// What the pixels are rendered in, so they are the same whichever profile the PDF names.
    static let generic = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
}
