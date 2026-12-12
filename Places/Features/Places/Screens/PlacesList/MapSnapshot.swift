import CoreImage.CIFilterBuiltins
import MapKit
import UIKit

/// Renders the small grayscale satellite map shown at the top of a place card.
enum MapSnapshot {
    private static let size = CGSize(width: 400,
                                     height: DesignSystem.Size.cardMapHeight)
    // CIContext is thread-safe and expensive to create, so one is shared by every render.
    nonisolated private static let context = CIContext()

    /// Returns `nil` when the map can't be rendered, for example offline; the card then keeps its placeholder.
    static func image(latitude: Double,
                      longitude: Double) async -> UIImage? {
        let options = MKMapSnapshotter.Options()
        options.region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: latitude,
                                                                           longitude: longitude),
                                            span: MKCoordinateSpan(latitudeDelta: 0.6,
                                                                   longitudeDelta: 0.6))
        options.size = size
        options.preferredConfiguration = MKImageryMapConfiguration(elevationStyle: .flat)

        guard let image = try? await MKMapSnapshotter(options: options).start().image else { return nil }
        return await grayscale(image)
    }

    // Core Image work is kept off the main actor so it can't stutter scrolling.
    @concurrent
    private static func grayscale(_ image: UIImage) async -> UIImage {
        let filter = CIFilter.colorControls()
        filter.inputImage = CIImage(image: image)
        filter.saturation = 0
        guard let output = filter.outputImage,
              let cgImage = context.createCGImage(output,
                                                  from: output.extent) else { return image }
        return UIImage(cgImage: cgImage,
                       scale: image.scale,
                       orientation: image.imageOrientation)
    }
}
