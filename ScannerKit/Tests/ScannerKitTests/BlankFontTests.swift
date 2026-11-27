import CoreGraphics
import CoreText
@testable import ScannerKit
import Testing

struct BlankFontTests {
    @Test func hasEveryCharacterOfEuropeanText() throws {
        let font = try #require(BlankFont.make(size: 12))
        let characters = Array("Invoice n° 2026-114: Zoë, façade, Straße, Łódź, Ελλάδα, Счёт, 1 234,56 € (£ $ % & @ § «»)".utf16)
        var glyphs = [CGGlyph](repeating: 0, count: characters.count)
        #expect(CTFontGetGlyphsForCharacters(font, characters, &glyphs, characters.count))
    }

    @Test func givesEachLetterTheWidthHelveticaGivesIt() throws {
        let font = try #require(BlankFont.make(size: 12)), helvetica = CTFontCreateWithName("Helvetica" as CFString, 12, nil)
        for character in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,:;-/()éàç" {
            #expect(abs(width(of: character, in: font) - width(of: character, in: helvetica)) < 0.01, "\(character)")
        }
        #expect(width(of: "i", in: font) < width(of: "m", in: font) / 3)
    }

    @Test func measuresWidthsInTheThousandthsAPDFStoresThemIn() throws {
        #expect(CTFontGetUnitsPerEm(try #require(BlankFont.make(size: 12))) == 1000)
    }

    @Test func drawsNothing() throws {
        let font = try #require(BlankFont.make(size: 12))
        for character in "Ag8&é" {
            var unit = Array(String(character).utf16), glyph = CGGlyph(0)
            #expect(CTFontGetGlyphsForCharacters(font, &unit, &glyph, 1))
            #expect(CTFontCreatePathForGlyph(font, glyph, nil).map { $0.isEmpty } ?? true)
        }
    }

    @Test func comesWithTheLicenseOfArimo() {
        #expect(BlankFont.license.contains("The Arimo Project Authors"))
        #expect(BlankFont.license.contains("SIL OPEN FONT LICENSE Version 1.1"))
    }

    private func width(of character: Character, in font: CTFont) -> Double {
        var unit = Array(String(character).utf16), glyph = CGGlyph(0)
        CTFontGetGlyphsForCharacters(font, &unit, &glyph, 1)
        return CTFontGetAdvancesForGlyphs(font, .horizontal, &glyph, nil, 1)
    }
}
