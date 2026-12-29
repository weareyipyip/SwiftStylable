//
//  ButtonStyle+Styles.swift
//  SwiftStylable
//
//  Created by Rens Wijnmalen on 08/12/2026.
//  Copyright © 2026 YipYip. All rights reserved.
//

import SwiftUI

/// A button styled with a style from `styles.plist`, the way an `STButton` is: font, uppercasing, foreground,
/// background and border colors for the normal, highlighted and disabled state, border width and corner radius.
///
/// The label is tinted with the foreground color, so a template image in the label follows the state as well.
/// Use it with `.buttonStyle(.styled("styleName"))`. By default the button fills the width it is offered and is at
/// least 48 points high; pass a `minHeight` for another minimum height, a `height` for a fixed height and
/// `fillsWidth: false` to make the button as wide as its label.
public struct StyledButtonStyle: ButtonStyle {

    // ----------------------------------------------------
    // MARK: - Stored properties
    // ----------------------------------------------------

    let styleName: String

    /// The fixed height of the button. Without one, the button is at least `minHeight` high.
    var height: CGFloat?

    /// The minimum height of the button, used when there is no fixed `height`.
    var minHeight: CGFloat = 48

    /// Whether the button fills the width it is offered, or is as wide as its label.
    var fillsWidth: Bool = true

    // ----------------------------------------------------
    // MARK: - Body
    // ----------------------------------------------------

    public func makeBody(configuration: Configuration) -> some View {
        StyledButton(
            styleName: self.styleName,
            height: self.height,
            minHeight: self.minHeight,
            fillsWidth: self.fillsWidth,
            configuration: configuration
        )
    }

}

public extension ButtonStyle where Self == StyledButtonStyle {

    /// A button styled with the style with the given name from `styles.plist`. See `StyledButtonStyle`.
    ///
    /// - Parameters:
    ///   - name: The name of the style in `styles.plist`.
    ///   - height: The fixed height of the button. Without one, the button is at least `minHeight` high.
    ///   - minHeight: The minimum height of the button, used when there is no fixed `height`.
    ///   - fillsWidth: Whether the button fills the width it is offered, or is as wide as its label.
    static func styled(
        _ name: String,
        height: CGFloat? = nil,
        minHeight: CGFloat = 48,
        fillsWidth: Bool = true
    ) -> StyledButtonStyle {
        StyledButtonStyle(styleName: name, height: height, minHeight: minHeight, fillsWidth: fillsWidth)
    }

}

/// The body of a `StyledButtonStyle`. A separate view, so it can read whether the button is enabled.
private struct StyledButton: View {

    // ----------------------------------------------------
    // MARK: - Stored properties
    // ----------------------------------------------------

    let styleName: String
    let height: CGFloat?
    let minHeight: CGFloat
    let fillsWidth: Bool
    let configuration: ButtonStyleConfiguration

    @Environment(\.isEnabled) private var isEnabled: Bool

    // ----------------------------------------------------
    // MARK: - Body
    // ----------------------------------------------------

    var body: some View {
        let style = Styles.shared.styleNamed(self.styleName)
        let backgroundAndBorderStyle = style?.backgroundAndBorderStyle
        // Circular corners, like the UIKit buttons.
        let shape = RoundedRectangle(cornerRadius: backgroundAndBorderStyle?.cornerRadius ?? 0, style: .circular)

        self.configuration.label
            // Applied before `textStyle`, so the color of the state wins over the color of the style.
            // Without a color in the style this is `nil`, so the label keeps the default color.
            .foregroundColor(self.color(
                normal: style?.foregroundStyle.foregroundColor,
                highlighted: style?.foregroundStyle.highlightedForegroundColor,
                disabled: style?.foregroundStyle.disabledForegroundColor
            ))
            .textStyle(self.styleName)
            .frame(
                maxWidth: self.fillsWidth ? .infinity : nil,
                minHeight: self.height ?? self.minHeight,
                maxHeight: self.height
            )
            .background(shape.fill(self.color(
                normal: backgroundAndBorderStyle?.backgroundColor,
                highlighted: backgroundAndBorderStyle?.highlightedBackgroundColor,
                disabled: backgroundAndBorderStyle?.disabledBackgroundColor
            ) ?? .clear))
            .overlay(shape.strokeBorder(
                self.color(
                    normal: backgroundAndBorderStyle?.borderColor,
                    highlighted: backgroundAndBorderStyle?.highlightedBorderColor,
                    disabled: backgroundAndBorderStyle?.disabledBorderColor
                ) ?? .clear,
                lineWidth: backgroundAndBorderStyle?.borderWidth ?? 0
            ))
            .contentShape(shape)
    }

    // ----------------------------------------------------
    // MARK: - Private methods
    // ----------------------------------------------------

    /// The color for the current state of the button. A state without its own color uses the normal color.
    /// Returns `nil` when the style does not define a color.
    private func color(normal: UIColor?, highlighted: UIColor?, disabled: UIColor?) -> Color? {
        let color: UIColor?
        if !self.isEnabled {
            color = disabled ?? normal
        } else if self.configuration.isPressed {
            color = highlighted ?? normal
        } else {
            color = normal
        }
        return color.map { Color(uiColor: $0) }
    }

}
