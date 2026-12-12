import UIKit

final class PlacesListViewController: UIViewController {
    private typealias CellRegistration = UICollectionView.CellRegistration<PlacesListCell, PlacesListItemViewData>

    private let viewModel: PlacesListViewModel
    private var items: [PlacesListItemViewData] = []

    private lazy var collectionView = UICollectionView(frame: .zero,
                                                       collectionViewLayout: makeLayout())

    private let cellRegistration = CellRegistration { cell, indexPath, item in
        cell.configure(with: item)
        cell.accessibilityIdentifier = "placesList.cell.\(indexPath.item)"
    }

    init(viewModel: PlacesListViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil,
                   bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = String(localized: "places.list.title")
        view.backgroundColor = DesignSystem.Colors.background
        setUpNavigationBar()
        setUpCollectionView()

        // This screen is the app's root and never goes away, so the task is not stored.
        // Once navigation is added, keep a reference to it and cancel it in `deinit`.
        Task {
            await viewModel.handle(event: .viewLoaded)
        }
    }

    // UIKit tracks the observable state read here and calls this again when it changes.
    override func updateProperties() {
        super.updateProperties()

        switch viewModel.state {
        case .loading:
            show(items: [])
            // UIKit's own loading text is "Loading..." with three periods, which the accessibility audit flags.
            var configuration = UIContentUnavailableConfiguration.loading()
            configuration.text = String(localized: "places.list.loading")
            contentUnavailableConfiguration = configuration
        case .loaded(let items):
            show(items: items)
            contentUnavailableConfiguration = nil
        case .empty:
            show(items: [])
            let configuration: UIContentUnavailableConfiguration = .message(String(localized: "places.list.empty.title"),
                                                                            systemImageName: "mappin.slash",
                                                                            imageColor: DesignSystem.Colors.secondaryText)
            contentUnavailableConfiguration = configuration
        case .error(let message):
            show(items: [])
            let retryAction = UIAction { [viewModel] _ in
                Task {
                    await viewModel.handle(event: .retryTapped)
                }
            }
            let configuration: UIContentUnavailableConfiguration = .message(message,
                                                                            systemImageName: "exclamationmark.triangle",
                                                                            imageColor: DesignSystem.Colors.error,
                                                                            buttonTitle: String(localized: "places.list.error.retry"),
                                                                            buttonAction: retryAction)
            contentUnavailableConfiguration = configuration
        }
    }

    private func setUpNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always

        // Titles use the design system's rounded fonts and colours.
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.largeTitleTextAttributes = [.font: DesignSystem.Fonts.largeTitle,
                                               .foregroundColor: DesignSystem.Colors.primaryText]
        appearance.titleTextAttributes = [.font: DesignSystem.Fonts.headline,
                                          .foregroundColor: DesignSystem.Colors.primaryText]
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
    }

    private func setUpCollectionView() {
        collectionView.dataSource = self
        collectionView.allowsSelection = false
        collectionView.accessibilityIdentifier = "placesList.grid"
        collectionView.backgroundColor = DesignSystem.Colors.background
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func makeLayout() -> UICollectionViewLayout {
        UICollectionViewCompositionalLayout { _, environment in
            // Two columns, or one at accessibility text sizes so long names stay readable.
            let columnCount = environment.traitCollection.preferredContentSizeCategory.isAccessibilityCategory ? 1 : 2
            let halfSpacing = DesignSystem.Spacing.medium / 2

            // Cards in the same row share the tallest card's height.
            let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1 / CGFloat(columnCount)),
                                                  heightDimension: .uniformAcrossSiblings(estimate: DesignSystem.Size.cardEstimatedHeight))
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            // Half the spacing on each side of a card adds up to the full spacing between cards.
            item.contentInsets = NSDirectionalEdgeInsets(top: 0,
                                                         leading: halfSpacing,
                                                         bottom: 0,
                                                         trailing: halfSpacing)

            let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1),
                                                   heightDimension: .estimated(DesignSystem.Size.cardEstimatedHeight))
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize,
                                                           subitems: [item])

            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = DesignSystem.Spacing.medium
            section.contentInsets = NSDirectionalEdgeInsets(top: DesignSystem.Spacing.medium,
                                                            leading: DesignSystem.Spacing.large - halfSpacing,
                                                            bottom: DesignSystem.Spacing.large,
                                                            trailing: DesignSystem.Spacing.large - halfSpacing)
            return section
        }
    }

    private func show(items: [PlacesListItemViewData]) {
        guard items != self.items else { return }
        self.items = items
        collectionView.reloadData()
    }
}

extension PlacesListViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        items.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        collectionView.dequeueConfiguredReusableCell(using: cellRegistration,
                                                     for: indexPath,
                                                     item: items[indexPath.item])
    }
}

#if DEBUG
#Preview("Loaded") {
    PlacesPreviewData.makePlacesList(behavior: .success(PlacesPreviewData.locations))
}

#Preview("Loading") {
    PlacesPreviewData.makePlacesList(behavior: .loading)
}

#Preview("Empty") {
    PlacesPreviewData.makePlacesList(behavior: .success([]))
}

#Preview("Error") {
    PlacesPreviewData.makePlacesList(behavior: .failure(.offline))
}
#endif
