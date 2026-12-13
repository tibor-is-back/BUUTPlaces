import MapKit
import UIKit

enum MapSnapshot {
    private static let size = CGSize(width: 400,
                                     height: DesignSystem.Size.cardMapHeight)

    static func image(latitude: Double,
                      longitude: Double) async -> UIImage? {
        let options = MKMapSnapshotter.Options()
        options.region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: latitude,
                                                                           longitude: longitude),
                                            span: MKCoordinateSpan(latitudeDelta: 0.6,
                                                                   longitudeDelta: 0.6))
        options.size = size
        options.preferredConfiguration = MKImageryMapConfiguration(elevationStyle: .flat)

        return try? await MKMapSnapshotter(options: options).start().image
    }
}
