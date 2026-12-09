import Kingfisher
import UIKit

extension UIImageView {
    /// Loads a remote sky object image with caching and a fade.
    func setSkyImage(_ url: URL?) {
        kf.indicatorType = .activity
        kf.setImage(
            with: url,
            placeholder: UIImage(systemName: "sparkles"),
            options: [.transition(.fade(0.2)), .cacheOriginalImage]
        )
    }

    /// Stops a running download, so a reused cell never shows an old image.
    func cancelSkyImage() {
        kf.cancelDownloadTask()
        image = nil
    }
}
