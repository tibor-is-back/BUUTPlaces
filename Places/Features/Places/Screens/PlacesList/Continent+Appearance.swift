import UIKit

extension Continent {
    /// A template outline of the continent, tinted with `tintColor` by the image view.
    var image: UIImage? {
        UIImage(named: imageName)?.withRenderingMode(.alwaysTemplate)
    }

    var tintColor: UIColor {
        switch self {
        case .europe: DesignSystem.Colors.continentEurope
        case .asia: DesignSystem.Colors.continentAsia
        case .africa: DesignSystem.Colors.continentAfrica
        case .northAmerica: DesignSystem.Colors.continentNorthAmerica
        case .southAmerica: DesignSystem.Colors.continentSouthAmerica
        case .allContinents: DesignSystem.Colors.continentOther
        }
    }

    // File names of the PNGs in Resources/Continents.
    private var imageName: String {
        switch self {
        case .europe: "continent-europe"
        case .asia: "continent-asia"
        case .africa: "continent-africa"
        case .northAmerica: "continent-north-america"
        case .southAmerica: "continent-south-america"
        case .allContinents: "all-continents"
        }
    }
}
