import UIKit

final class PlacesListViewController: UIViewController {
    private let viewModel: PlacesListViewModel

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

        Task {
            await viewModel.handle(event: .appeared)
        }
    }

    // UIKit tracks the observable state read here and calls this again when it changes.
    override func updateProperties() {
        super.updateProperties()

        switch viewModel.state {
        case .loading:
            contentUnavailableConfiguration = UIContentUnavailableConfiguration.loading()
        case .loaded:
            contentUnavailableConfiguration = nil
            // List rendering is added in the next step.
        case .empty:
            var configuration = UIContentUnavailableConfiguration.empty()
            configuration.image = UIImage(systemName: "mappin.slash")
            configuration.text = String(localized: "places.list.empty.title")
            contentUnavailableConfiguration = configuration
        case .error(let message):
            var configuration = UIContentUnavailableConfiguration.empty()
            configuration.image = UIImage(systemName: "exclamationmark.triangle")
            configuration.text = message
            configuration.button = .filled()
            configuration.button.title = String(localized: "places.list.error.retry")
            configuration.buttonProperties.primaryAction = UIAction { [viewModel] _ in
                Task {
                    await viewModel.handle(event: .retryTapped)
                }
            }
            contentUnavailableConfiguration = configuration
        }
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
