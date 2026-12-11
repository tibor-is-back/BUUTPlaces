import UIKit

final class AppCoordinator {
    private let window: UIWindow
    private let dependencies: AppDependencies

    init(window: UIWindow,
         dependencies: AppDependencies) {
        self.window = window
        self.dependencies = dependencies
    }

    func start() {
        let viewModel = PlacesListViewModel(locationsService: dependencies.locationsService,
                                            locale: .autoupdatingCurrent)
        let viewController = PlacesListViewController(viewModel: viewModel)
        window.rootViewController = UINavigationController(rootViewController: viewController)
        window.makeKeyAndVisible()
    }
}
