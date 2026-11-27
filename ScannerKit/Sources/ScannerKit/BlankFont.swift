import CoreGraphics
import CoreText
import Foundation

/// The font of the invisible text of a PDF: the advance widths of Arimo, which are those of Helvetica, and no outlines,
/// so the text lies over the printed words and the PDF embeds a few hundred bytes instead of the shapes of letters nobody sees.
/// Built by `tools/blank-font.py`.
public enum BlankFont {
    /// The license of Arimo, which the font is made from.
    public static var license: String {
        resource("Arimo-OFL", "txt").map { String(decoding: $0, as: UTF8.self) } ?? ""
    }

    static func make(size: CGFloat) -> CTFont? {
        guard let data = resource("RoneographBlank", "ttf"), let provider = CGDataProvider(data: data as CFData), let font = CGFont(provider) else { return nil }
        return CTFontCreateWithGraphicsFont(font, size, nil, nil)
    }

    private static func resource(_ name: String, _ type: String) -> Data? {
        Bundle.module.url(forResource: name, withExtension: type).flatMap { try? Data(contentsOf: $0) }
    }
}
