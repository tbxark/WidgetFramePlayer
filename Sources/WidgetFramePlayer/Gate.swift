import CoreText
import SwiftUI

enum GateFont {
    static let postScriptName = "Custom-Regular"
    private static let resourceName = "Custom-Regular"
    private static let resourceExtension = "otf"

    private static let registration: Void = {
        guard let url = Bundle.module.url(
            forResource: resourceName,
            withExtension: resourceExtension
        ) else { return }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }()

    static func registerIfNeeded() {
        _ = registration
    }
}

/// The font combines the last two digits into a filled square on even seconds
/// and an empty square on odd seconds. Every gate uses the same absolute epoch.
struct Gate: View {
    let start: Date
    let side: CGFloat

    var body: some View {
        Text(start, style: .timer)
            .font(.custom(GateFont.postScriptName, fixedSize: side))
            .environment(\.locale, Locale(identifier: "en_US"))
            .lineLimit(1)
            .multilineTextAlignment(.trailing)
            .frame(width: side * 10, height: side, alignment: .trailing)
            .frame(width: side, height: side, alignment: .trailing)
            .clipped()
    }
}
