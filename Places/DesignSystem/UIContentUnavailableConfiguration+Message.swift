import UIKit

/// Empty and error screens styled with the design system.
extension UIContentUnavailableConfiguration {
    static func message(_ text: String,
                        systemImageName: String,
                        imageColor: UIColor) -> UIContentUnavailableConfiguration {
        var configuration = UIContentUnavailableConfiguration.empty()
        configuration.image = UIImage(systemName: systemImageName)
        configuration.imageProperties.tintColor = imageColor
        configuration.text = text
        configuration.textProperties.font = DesignSystem.Fonts.headline
        configuration.textProperties.color = DesignSystem.Colors.primaryText
        return configuration
    }

    static func message(_ text: String,
                        systemImageName: String,
                        imageColor: UIColor,
                        buttonTitle: String,
                        buttonAction: UIAction) -> UIContentUnavailableConfiguration {
        var configuration = message(text,
                                    systemImageName: systemImageName,
                                    imageColor: imageColor)
        var button = UIButton.Configuration.filled()
        button.title = buttonTitle
        button.baseBackgroundColor = DesignSystem.Colors.accent
        button.baseForegroundColor = DesignSystem.Colors.onAccent
        button.cornerStyle = .capsule
        configuration.button = button
        configuration.buttonProperties.primaryAction = buttonAction
        return configuration
    }
}
