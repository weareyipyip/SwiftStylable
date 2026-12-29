//
//  View+TextStyle.swift
//  SwiftStylable
//
//  Created by Rens Wijnmalen on 03/12/2026.
//  Copyright © 2026 YipYip. All rights reserved.
//

import SwiftUI

public extension View {

    /// Applies the style with the given name from `styles.plist` the way an `STLabel` does when its `text` is set:
    /// font, foreground color and uppercasing.
    /// A `substyle` overrides the properties it defines, just like `substyleName` on an `STLabel`.
    /// Properties the styles do not define are left as they are.
    func textStyle(_ name: String, substyle: String? = nil) -> some View {
        self.modifier(StyledTextModifier(styleNames: [substyle, name].compactMap { $0 }, usesStyledTextAttributes: false))
    }

    /// Applies the style with the given name from `styles.plist` the way an `STLabel` does when its `styledText` is set:
    /// the `styledTextAttributes` (font, foreground color, kerning, line spacing and alignment) and uppercasing.
    /// A `substyle` overrides the properties it defines, just like `substyleName` on an `STLabel`.
    /// Properties the styles do not define are left as they are.
    /// On iOS 15 the kerning is only applied when this is called directly on a `Text`.
    func styledTextStyle(_ name: String, substyle: String? = nil) -> some View {
        self.modifier(StyledTextModifier(styleNames: [substyle, name].compactMap { $0 }, usesStyledTextAttributes: true))
    }

}

public extension Text {

    /// The `styledTextStyle(_:substyle:)` of `View`, for a `Text`.
    /// Sets the kerning on the `Text` itself, because `kerning` on any other view requires iOS 16.
    func styledTextStyle(_ name: String, substyle: String? = nil) -> some View {
        let modifier = StyledTextModifier(styleNames: [substyle, name].compactMap { $0 }, usesStyledTextAttributes: true)
        let text = modifier.kerning.map { self.kerning($0) } ?? self
        return text.modifier(modifier)
    }

}

/// Applies the text styles of `textStyle(_:substyle:)` and `styledTextStyle(_:substyle:)`.
private struct StyledTextModifier: ViewModifier {

    /// The names of the styles to apply, the one with the highest priority first.
    let styleNames: [String]
    let usesStyledTextAttributes: Bool

    /// Read so the body is evaluated again, and a dynamic font scaled again, when the text size changes.
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize: DynamicTypeSize

    private var styles: [Style] {
        self.styleNames.compactMap { Styles.shared.styleNamed($0) }
    }

    /// The kerning of the styles, or `nil` when they do not define it.
    var kerning: CGFloat? {
        let kerning = self.firstValue(in: self.styles, textStyle: { _ in nil }, attribute: .kern) as NSNumber?
        return kerning.map { CGFloat($0.doubleValue) }
    }

    func body(content: Content) -> some View {
        let styles = self.styles
        let font = self.firstValue(in: styles, textStyle: { $0.textStyle.dynamicFont }, attribute: .font) as UIFont?
        let color = self.firstValue(in: styles, textStyle: { $0.foregroundStyle.foregroundColor }, attribute: .foregroundColor) as UIColor?
        let paragraphStyle = self.firstValue(in: styles, textStyle: { _ in nil }, attribute: .paragraphStyle) as NSParagraphStyle?
        let isUppercase = styles.lazy.compactMap { $0.textStyle.fullUppercaseText }.first ?? false

        content
            .transformEnvironment(\.font) { value in
                if let font { value = Font(font) }
            }
            .transformEnvironment(\.lineSpacing) { value in
                if let paragraphStyle { value = paragraphStyle.lineSpacing }
            }
            .transformEnvironment(\.multilineTextAlignment) { value in
                if let alignment = paragraphStyle.flatMap({ Self.textAlignment(for: $0.alignment) }) { value = alignment }
            }
            .transformEnvironment(\.textCase) { value in
                if isUppercase { value = .uppercase }
            }
            .ifLet(self.kerning) { view, kerning in
                view.kerningIfAvailable(kerning)
            }
            .ifLet(color) { view, color in
                view.foregroundColor(Color(uiColor: color))
            }
    }

    /// The first value found in the styles. With `usesStyledTextAttributes` it comes from the `styledTextAttributes`,
    /// otherwise from the plain style properties.
    private func firstValue<T>(
        in styles: [Style],
        textStyle: (Style) -> T?,
        attribute: NSAttributedString.Key
    ) -> T? {
        for style in styles {
            let value = self.usesStyledTextAttributes
                ? style.styledTextStyle.styledTextAttributes?[attribute] as? T
                : textStyle(style)
            if let value { return value }
        }
        return nil
    }

    /// `.natural` returns `nil`, so the alignment of the parent view is kept.
    private static func textAlignment(for alignment: NSTextAlignment) -> TextAlignment? {
        switch alignment {
        case .center: return .center
        case .right: return .trailing
        case .left, .justified: return .leading
        default: return nil
        }
    }

}

private extension View {

    /// `kerning` on a view requires iOS 16. On iOS 15 the view is returned unchanged.
    @ViewBuilder
    func kerningIfAvailable(_ kerning: CGFloat) -> some View {
        if #available(iOS 16.0, *) {
            self.kerning(kerning)
        } else {
            self
        }
    }

    /// Applies `transform` only when `value` is not `nil`.
    @ViewBuilder
    func ifLet<Value, Result: View>(_ value: Value?, transform: (Self, Value) -> Result) -> some View {
        if let value {
            transform(self, value)
        } else {
            self
        }
    }

}
