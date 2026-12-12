import UIKit

final class PlacesListCell: UICollectionViewCell {
    private let mapImageView = UIImageView()
    private let pinHaloView = UIView()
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
            guard !Task.isCancelled else { return }
            self?.mapImageView.image = image
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        snapshotTask?.cancel()
        snapshotTask = nil
        mapImageView.image = nil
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
        // Shown until the map image arrives, and kept if it can't be loaded.
        mapImageView.backgroundColor = DesignSystem.Colors.separator
        mapImageView.contentMode = .scaleAspectFill
        mapImageView.clipsToBounds = true
        mapImageView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(mapImageView)

        // A solid dot in a faint halo marks the place in the middle of the map.
        pinHaloView.backgroundColor = DesignSystem.Colors.mapPin.withAlphaComponent(DesignSystem.Opacity.mapPinHalo)
        pinHaloView.layer.cornerRadius = DesignSystem.Size.mapPinHalo / 2
        pinView.backgroundColor = DesignSystem.Colors.mapPin
        pinView.layer.cornerRadius = DesignSystem.Size.mapPin / 2
        for (view, diameter) in [(pinHaloView, DesignSystem.Size.mapPinHalo), (pinView, DesignSystem.Size.mapPin)] {
            view.translatesAutoresizingMaskIntoConstraints = false
            mapImageView.addSubview(view)
            NSLayoutConstraint.activate([
                view.centerXAnchor.constraint(equalTo: mapImageView.centerXAnchor),
                view.centerYAnchor.constraint(equalTo: mapImageView.centerYAnchor),
                view.widthAnchor.constraint(equalToConstant: diameter),
                view.heightAnchor.constraint(equalToConstant: diameter)
            ])
        }

        NSLayoutConstraint.activate([
            mapImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            mapImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            mapImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            mapImageView.heightAnchor.constraint(equalToConstant: DesignSystem.Size.cardMapHeight)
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
