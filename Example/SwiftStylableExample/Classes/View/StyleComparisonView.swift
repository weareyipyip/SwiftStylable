//
//  StyleComparisonView.swift
//  SwiftStylableExample
//
//  Copyright © 2026 YipYip. All rights reserved.
//

import SwiftUI
import UIKit
import SwiftStylable

/// Shows the same styles from `styles.plist` in UIKit and in SwiftUI, with a switch between the two.
/// Both versions have the same position on the page, so a difference is visible when switching.
struct StyleComparisonView: View {

    enum Framework: String, CaseIterable, Identifiable {
        case uiKit = "UIKit"
        case swiftUI = "SwiftUI"

        var id: Self { self }
    }

    // ----------------------------------------------------
    // MARK: - Stored properties
    // ----------------------------------------------------

    @State private var framework: Framework = .uiKit
    @State private var buttonsEnabled = true

    private let horizontalMargin: CGFloat = Styles.shared.dimensionNamed("defaultViewHorizontalMargin") ?? 20
    private let verticalMargin: CGFloat = 16
    private let sectionSpacing: CGFloat = 32
    private let rowSpacing: CGFloat = 16
    private let areaHeight: CGFloat = 72
    private let colorHeight: CGFloat = 32
    private let defaultButtonHeight: CGFloat = 48
    private let smallButtonHeight: CGFloat = 44

    private let shortText = "The quick brown fox"
    private let longText = "The quick brown fox jumps over the lazy dog, and then does it again to fill a few lines."

    // ----------------------------------------------------
    // MARK: - Body
    // ----------------------------------------------------

    var body: some View {
        VStack(spacing: 0) {
            Picker("Framework", selection: self.$framework) {
                ForEach(Framework.allCases) { framework in
                    Text(framework.rawValue).tag(framework)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, self.horizontalMargin)
            .padding(.vertical, self.verticalMargin)

            ScrollView {
                VStack(alignment: .leading, spacing: self.sectionSpacing) {
                    self.textSection
                    self.styledTextSection
                    self.colorSection
                    self.backgroundAndBorderSection
                    self.buttonSection
                }
                .padding(.horizontal, self.horizontalMargin)
                .padding(.bottom, self.sectionSpacing)
            }
        }
        .background(Color.styled("contentAreaBackgroundColor", fallback: .white).ignoresSafeArea())
        .navigationTitle("UIKit and SwiftUI")
        .navigationBarTitleDisplayMode(.inline)
    }

    // ----------------------------------------------------
    // MARK: - Sections
    // ----------------------------------------------------

    private var textSection: some View {
        self.section("Text") {
            self.textRow("header1Text", text: self.shortText)
            self.textRow("contentText", text: self.longText)
            self.textRow("contentText", substyle: "emphasisSubstyle", text: self.shortText)
            self.textRow("uppercaseText", text: self.shortText)
            self.textRow("dynamicBodyText", text: self.longText)
        }
    }

    private var styledTextSection: some View {
        self.section("Styled text") {
            self.styledTextRow("spacedCenteredText", text: self.longText)
            self.styledTextRow("spacedCenteredText", substyle: "emphasisSubstyle", text: self.longText)
        }
    }

    private var colorSection: some View {
        self.section("Colors") {
            self.colorRow("emphasisColor")
            self.colorRow("secondaryActionForegroundColor")
            self.colorRow("unknownColor", description: "unknownColor (gray fallback)")
        }
    }

    private var backgroundAndBorderSection: some View {
        self.section("Background and border") {
            self.areaRow("emphasizedArea")
            self.areaRow("borderedArea")
        }
    }

    private var buttonSection: some View {
        self.section("Buttons") {
            Toggle(isOn: self.$buttonsEnabled) {
                Text("Buttons enabled")
                    .textStyle("contentText")
            }
            self.buttonRow("statefulButton")
            self.buttonRow("roundedButton", height: self.smallButtonHeight)
        }
    }

    // ----------------------------------------------------
    // MARK: - Rows
    // ----------------------------------------------------

    /// An `STLabel` with its `text` set, or a `Text` with `textStyle`.
    private func textRow(_ styleName: String, substyle: String? = nil, text: String) -> some View {
        self.row(self.rowTitle(styleName, substyle: substyle)) {
            UIKitView(
                makeView: { Self.makeLabel(styleName: styleName, substyle: substyle) },
                updateView: { $0.text = text }
            )
        } swiftUI: {
            Text(text)
                .textStyle(styleName, substyle: substyle)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// An `STLabel` with its `styledText` set, or a `Text` with `styledTextStyle`.
    private func styledTextRow(_ styleName: String, substyle: String? = nil, text: String) -> some View {
        self.row(self.rowTitle(styleName, substyle: substyle)) {
            UIKitView(
                makeView: { Self.makeLabel(styleName: styleName, substyle: substyle) },
                updateView: { $0.styledText = text }
            )
        } swiftUI: {
            Text(text)
                .styledTextStyle(styleName, substyle: substyle)
                .frame(maxWidth: .infinity)
        }
    }

    /// A color from `Styles`, or from `Color.styled`.
    private func colorRow(_ name: String, description: String? = nil) -> some View {
        self.row(description ?? name) {
            UIKitView(height: self.colorHeight, makeView: { () -> UIView in
                let view = UIView()
                view.backgroundColor = Styles.shared.colorNamed(name) ?? .gray
                return view
            })
        } swiftUI: {
            Color.styled(name, fallback: Color(uiColor: .gray))
                .frame(height: self.colorHeight)
        }
    }

    /// An `STView`, or a view with `backgroundAndBorderStyle`.
    private func areaRow(_ styleName: String) -> some View {
        self.row(styleName) {
            UIKitView(height: self.areaHeight, makeView: { () -> STView in
                let view = STView(frame: .zero)
                view.styleName = styleName
                return view
            })
        } swiftUI: {
            Color.clear
                .frame(height: self.areaHeight)
                .backgroundAndBorderStyle(styleName)
        }
    }

    /// An `STButton`, or a `Button` with the `styled` button style. Without a `height`, the SwiftUI button uses its
    /// default minimum height.
    private func buttonRow(_ styleName: String, height: CGFloat? = nil) -> some View {
        self.row(styleName) {
            UIKitView(
                height: height ?? self.defaultButtonHeight,
                makeView: { Self.makeButton(styleName: styleName) },
                updateView: { $0.isEnabled = self.buttonsEnabled }
            )
        } swiftUI: {
            Button("Press me") {}
                .buttonStyle(.styled(styleName, height: height))
                .disabled(!self.buttonsEnabled)
        }
    }

    // ----------------------------------------------------
    // MARK: - Private methods
    // ----------------------------------------------------

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: self.rowSpacing) {
            Text(title)
                .textStyle("header1Text")
            content()
        }
    }

    /// A title with the UIKit or the SwiftUI version below it, depending on the switch.
    private func row<UIKitContent: View, SwiftUIContent: View>(
        _ title: String,
        @ViewBuilder uiKit: () -> UIKitContent,
        @ViewBuilder swiftUI: () -> SwiftUIContent
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .textStyle("itemLabelText")
            switch self.framework {
            case .uiKit:
                uiKit()
            case .swiftUI:
                swiftUI()
            }
        }
    }

    private func rowTitle(_ styleName: String, substyle: String?) -> String {
        guard let substyle else { return styleName }
        return "\(styleName) + \(substyle)"
    }

    private static func makeLabel(styleName: String, substyle: String?) -> STLabel {
        let label = STLabel(frame: .zero)
        label.numberOfLines = 0
        label.adjustsFontForContentSizeCategory = true
        label.styleName = styleName
        label.substyleName = substyle
        return label
    }

    private static func makeButton(styleName: String) -> STButton {
        let button = STButton(frame: .zero)
        button.styleName = styleName
        button.setTitle("Press me", for: .normal)
        return button
    }

}

/// Places a UIKit view in SwiftUI. It fills the available width and is `height` high, or as high as its content.
private struct UIKitView<ViewType: UIView>: UIViewRepresentable {

    var height: CGFloat?
    let makeView: () -> ViewType
    var updateView: (ViewType) -> Void = { _ in }

    func makeUIView(context: Context) -> ViewType {
        self.makeView()
    }

    func updateUIView(_ uiView: ViewType, context: Context) {
        self.updateView(uiView)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: ViewType, context: Context) -> CGSize? {
        guard let width = proposal.width, width.isFinite else { return nil }
        let height = self.height
            ?? uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude)).height
        return CGSize(width: width, height: height)
    }

}
