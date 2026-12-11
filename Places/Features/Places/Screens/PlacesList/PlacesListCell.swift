import UIKit

final class PlacesListCell: UICollectionViewCell {
    private let iconContainer = UIView()
    private let iconView = UIImageView()
    private let nameLabel = UILabel()
    private let coordinatesLabel = UILabel()
    private lazy var stackView = UIStackView(arrangedSubviews: [iconContainer, nameLabel, coordinatesLabel])

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUpViews()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    func configure(with item: PlacesListItemViewData) {
        let tintColor = item.continent.tintColor
        iconView.image = item.continent.image
        iconView.tintColor = tintColor
        iconContainer.backgroundColor = tintColor.withAlphaComponent(DesignSystem.Opacity.iconBackground)

        nameLabel.text = item.name
        coordinatesLabel.text = item.coordinates
        accessibilityLabel = item.name
        accessibilityValue = String(format: String(localized: "places.list.item.accessibilityValue"),
                                    item.coordinates)
    }

    private func setUpViews() {
        contentView.backgroundColor = DesignSystem.Colors.secondaryBackground
        contentView.layer.cornerRadius = DesignSystem.CornerRadius.large
        contentView.layer.cornerCurve = .continuous

        setUpIcon()
        configure(label: nameLabel,
                  font: DesignSystem.Fonts.headline,
                  color: DesignSystem.Colors.primaryText)
        configure(label: coordinatesLabel,
                  font: DesignSystem.Fonts.subheadline,
                  color: DesignSystem.Colors.secondaryText)

        stackView.axis = .vertical
        stackView.alignment = .leading
        stackView.spacing = DesignSystem.Spacing.xSmall
        stackView.setCustomSpacing(DesignSystem.Spacing.medium,
                                   after: iconContainer)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)

        // The bottom is flexible so cards in the same row can share the tallest card's height.
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor,
                                           constant: DesignSystem.Spacing.large),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor,
                                               constant: DesignSystem.Spacing.large),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor,
                                                constant: -DesignSystem.Spacing.large),
            stackView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor,
                                              constant: -DesignSystem.Spacing.large)
        ])

        isAccessibilityElement = true
    }

    private func setUpIcon() {
        iconContainer.layer.cornerRadius = DesignSystem.CornerRadius.medium
        iconContainer.layer.cornerCurve = .continuous
        iconContainer.translatesAutoresizingMaskIntoConstraints = false

        // The card's text already says everything VoiceOver needs; the icon is decoration.
        iconView.isAccessibilityElement = false
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconContainer.addSubview(iconView)

        NSLayoutConstraint.activate([
            iconContainer.widthAnchor.constraint(equalToConstant: DesignSystem.Size.iconContainer),
            iconContainer.heightAnchor.constraint(equalToConstant: DesignSystem.Size.iconContainer),
            iconView.topAnchor.constraint(equalTo: iconContainer.topAnchor,
                                          constant: DesignSystem.Spacing.small),
            iconView.leadingAnchor.constraint(equalTo: iconContainer.leadingAnchor,
                                              constant: DesignSystem.Spacing.small),
            iconView.trailingAnchor.constraint(equalTo: iconContainer.trailingAnchor,
                                               constant: -DesignSystem.Spacing.small),
            iconView.bottomAnchor.constraint(equalTo: iconContainer.bottomAnchor,
                                             constant: -DesignSystem.Spacing.small)
        ])
    }

    private func configure(label: UILabel,
                           font: UIFont,
                           color: UIColor) {
        label.font = font
        label.textColor = color
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
    }
}
