//
//  Color+Styles.swift
//  SwiftStylable
//
//  Created by Rens Wijnmalen on 03/12/2026.
//  Copyright © 2026 YipYip. All rights reserved.
//

import SwiftUI

public extension Color {

    /// Returns the color with the given name from `styles.plist`,
    /// or `fallback` when no color with that name is defined.
    static func styled(_ name: String, fallback: Color) -> Color {
        guard let color = Styles.shared.colorNamed(name) else { return fallback }
        return Color(uiColor: color)
    }

}
