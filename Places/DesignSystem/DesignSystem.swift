import UIKit

enum DesignSystem {

    /// Brand palette from the BUUT web design system (`--buut-ds-primitive-color-*`).
    /// The website is dark-only; light variants reuse the same primitives with readable contrast.
    enum Colors {
        // A step darker than the lightest neutral, so white cards stand out without a border.
        static let background = dynamic(light: Palette.neutral100,
                                        dark: Palette.darkPurple)
        static let secondaryBackground = dynamic(light: Palette.white,
                                                 dark: Palette.neutral900)
        static let primaryText = dynamic(light: Palette.darkPurple,
                                         dark: Palette.white)
        static let secondaryText = dynamic(light: Palette.neutral700,
                                           dark: Palette.neutral400)
        // One step lighter than the card in dark mode, so it stays visible on it.
        static let separator = dynamic(light: Palette.neutral200,
                                       dark: Palette.neutral800)
        // Green is unreadable on light backgrounds, so light mode uses the brand purple.
        static let accent = dynamic(light: Palette.purple,
                                    dark: Palette.green)
        static let onAccent = dynamic(light: Palette.white,
                                      dark: Palette.darkPurple)
        static let error = UIColor(hex: Palette.red)

        // The map pin is BUUT purple with a white ring in both modes, so it stands out on green land and blue water.
        static let mapPin = UIColor(hex: Palette.purple)
        static let mapPinRing = UIColor(hex: Palette.white)

        private enum Palette {
            static let darkPurple: UInt32 = 0x1F1F35
            static let white: UInt32 = 0xFFFFFF
            static let green: UInt32 = 0x00FF6F
            static let purple: UInt32 = 0x6D3CFF
            static let red: UInt32 = 0xFF3B73
            static let neutral100: UInt32 = 0xE9E9EB
            static let neutral200: UInt32 = 0xD2D2D7
            static let neutral400: UInt32 = 0xA5A5AE
            static let neutral700: UInt32 = 0x626272
            static let neutral800: UInt32 = 0x484861
            static let neutral900: UInt32 = 0x32324C
        }

        private static func dynamic(light: UInt32,
                                    dark: UInt32) -> UIColor {
            UIColor { traits in
                UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
            }
        }
    }

    enum Spacing {
        static let xSmall: CGFloat = 4
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let xLarge: CGFloat = 24
        static let xxLarge: CGFloat = 32
    }

    enum CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
    }

    enum Size {
        static let smallIcon: CGFloat = 12
        static let mediumIcon: CGFloat = 16
        static let largeIcon: CGFloat = 24
        static let xLargeIcon: CGFloat = 48
        static let cardMapHeight: CGFloat = 96
        static let mapPin: CGFloat = 16
        static let mapPinRing: CGFloat = 2
        static let cardEstimatedHeight: CGFloat = 44
    }

    enum Duration {
        static let fade: TimeInterval = 0.25
    }

    /// Rounded system fonts that scale with Dynamic Type.
    /// Labels using them must set `adjustsFontForContentSizeCategory = true`.
    enum Fonts {
        static let largeTitle = font(.largeTitle,
                                     weight: .bold)
        static let title = font(.title2,
                                weight: .semibold)
        static let headline = font(.headline,
                                   weight: .semibold)
        static let body = font(.body)
        static let subheadline = font(.subheadline)
        /// For numbers that should line up, such as coordinates.
        static let subheadlineMonospacedDigits = font(.subheadline,
                                                      monospacedDigits: true)
        static let footnote = font(.footnote)
        static let caption = font(.caption1)

        private static func font(_ style: UIFont.TextStyle,
                                 weight: UIFont.Weight = .regular,
                                 monospacedDigits: Bool = false) -> UIFont {
            let defaultTraits = UITraitCollection(preferredContentSizeCategory: .large)
            let pointSize = UIFontDescriptor.preferredFontDescriptor(withTextStyle: style,
                                                                     compatibleWith: defaultTraits).pointSize
            let systemFont = UIFont.systemFont(ofSize: pointSize,
                                               weight: weight)
            var descriptor = systemFont.fontDescriptor.withDesign(.rounded) ?? systemFont.fontDescriptor
            if monospacedDigits {
                let monospacedNumbers: [UIFontDescriptor.FeatureKey: Int] = [.type: kNumberSpacingType,
                                                                              .selector: kMonospacedNumbersSelector]
                descriptor = descriptor.addingAttributes([.featureSettings: [monospacedNumbers]])
            }
            let roundedFont = UIFont(descriptor: descriptor,
                                     size: pointSize)
            return UIFontMetrics(forTextStyle: style).scaledFont(for: roundedFont)
        }
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}
