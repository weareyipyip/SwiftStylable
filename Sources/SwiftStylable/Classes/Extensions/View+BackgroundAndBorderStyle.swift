//
//  View+BackgroundAndBorderStyle.swift
//  SwiftStylable
//
//  Created by Rens Wijnmalen on 03/12/2026.
//  Copyright © 2026 YipYip. All rights reserved.
//

import SwiftUI

public extension View {

    /// Applies the background color, border color, border width and corner radius of the style with the given name
    /// from `styles.plist`, the way an `STView` does. Properties the style does not define are left out.
    func backgroundAndBorderStyle(_ name: String) -> some View {
        let style = Styles.shared.styleNamed(name)?.backgroundAndBorderStyle
        let shape = RoundedRectangle(cornerRadius: style?.cornerRadius ?? 0)
        let backgroundColor = style?.backgroundColor.map { Color(uiColor: $0) } ?? .clear
        let borderColor = style?.borderColor.map { Color(uiColor: $0) } ?? .clear

        return self
            .background(shape.fill(backgroundColor))
            .overlay(shape.strokeBorder(borderColor, lineWidth: style?.borderWidth ?? 0))
    }

}
