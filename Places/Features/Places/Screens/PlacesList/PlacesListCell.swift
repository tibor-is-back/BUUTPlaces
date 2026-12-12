import UIKit

final class PlacesListCell: UICollectionViewCell {
    private let mapImageView = UIImageView()
    private let mapPlaceholderView = UIImageView(image: UIImage(systemName: "map"))
    private let pinView = UIView()
    private let nameLabel = UILabel()
    private let coordinatesLabel = UILabel()
    private lazy var textStackView = UIStackView(arrangedSubviews: [nameLabel, coordinatesLabel])

    private var snapshotTask: Task<Void, Never>?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUpViews()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    func configure(with item: PlacesListItemViewData) {
        nameLabel.text = item.name
        coordinatesLabel.text = item.coordinates
        accessibilityLabel = item.name
        accessibilityValue = item.coordinatesAccessibilityValue

        snapshotTask?.cancel()
        snapshotTask = Task { [weak self] in
            let image = await MapSnapshot.image(latitude: item.latitude,
                                                longitude: item.longitude)
            // A reused cell may already show another place.
            guard !Task.isCancelled, let image else { return }
            self?.showMap(image)
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        snapshotTask?.cancel()
        snapshotTask = nil
        mapImageView.image = nil
        setMapVisible(false)
    }

    private func showMap(_ image: UIImage) {
        UIView.transition(with: mapImageView,
                          duration: DesignSystem.Duration.fade,
                          options: .transitionCrossDissolve) {
            self.mapImageView.image = image
            self.setMapVisible(true)
        }
    }

    // Until the map arrives, and if it can't be loaded, the card shows a faint map symbol instead of the pin.
    private func setMapVisible(_ isVisible: Bool) {
        mapPlaceholderView.isHidden = isVisible
        pinView.isHidden = !isVisible
    }

    private func setUpViews() {
        contentView.backgroundColor = DesignSystem.Colors.secondaryBackground
        contentView.layer.cornerRadius = DesignSystem.CornerRadius.large
        contentView.layer.cornerCurve = .continuous
        contentView.clipsToBounds = true

        setUpMap()
        configure(label: nameLabel,
                  font: DesignSystem.Fonts.headline,
                  color: DesignSystem.Colors.primaryText)
        configure(label: coordinatesLabel,
                  font: DesignSystem.Fonts.subheadlineMonospacedDigits,
                  color: DesignSystem.Colors.secondaryText)

        textStackView.axis = .vertical
        textStackView.alignment = .leading
        textStackView.spacing = DesignSystem.Spacing.xSmall
        textStackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(textStackView)

        // The bottom is flexible so cards in the same row can share the tallest card's height.
        NSLayoutConstraint.activate([
            textStackView.topAnchor.constraint(equalTo: mapImageView.bottomAnchor,
                                               constant: DesignSystem.Spacing.medium),
            textStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor,
                                                   constant: DesignSystem.Spacing.large),
            textStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor,
                                                    constant: -DesignSystem.Spacing.large),
            textStackView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor,
                                                  constant: -DesignSystem.Spacing.large)
        ])

        // The card's text already says everything VoiceOver needs; the map is decoration.
        isAccessibilityElement = true
    }

    private func setUpMap() {
        mapImageView.backgroundColor = DesignSystem.Colors.separator
        mapImageView.contentMode = .scaleAspectFill
        mapImageView.clipsToBounds = true
        mapImageView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(mapImageView)

        mapPlaceholderView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: DesignSystem.Size.largeIcon)
        mapPlaceholderView.tintColor = DesignSystem.Colors.secondaryText
        mapPlaceholderView.translatesAutoresizingMaskIntoConstraints = false
        mapImageView.addSubview(mapPlaceholderView)
        NSLayoutConstraint.activate([
            mapPlaceholderView.centerXAnchor.constraint(equalTo: mapImageView.centerXAnchor),
            mapPlaceholderView.centerYAnchor.constraint(equalTo: mapImageView.centerYAnchor)
        ])

        // A purple dot with a white ring marks the place in the middle of the map.
        // Both colours are the same in light and dark mode, so the layer colour never needs updating.
        pinView.backgroundColor = DesignSystem.Colors.mapPin
        pinView.layer.cornerRadius = DesignSystem.Size.mapPin / 2
        pinView.layer.borderColor = DesignSystem.Colors.mapPinRing.cgColor
        pinView.layer.borderWidth = DesignSystem.Size.mapPinRing
        pinView.translatesAutoresizingMaskIntoConstraints = false
        mapImageView.addSubview(pinView)
        NSLayoutConstraint.activate([
            pinView.centerXAnchor.constraint(equalTo: mapImageView.centerXAnchor),
            pinView.centerYAnchor.constraint(equalTo: mapImageView.centerYAnchor),
            pinView.widthAnchor.constraint(equalToConstant: DesignSystem.Size.mapPin),
            pinView.heightAnchor.constraint(equalToConstant: DesignSystem.Size.mapPin)
        ])

        NSLayoutConstraint.activate([
            mapImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            mapImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            mapImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            mapImageView.heightAnchor.constraint(equalToConstant: DesignSystem.Size.cardMapHeight)
        ])
        setMapVisible(false)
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
