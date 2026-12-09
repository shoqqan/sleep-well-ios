import UIKit

/// One night in the sky grid: its sky object, the day and how long the user slept.
final class SkyNightCell: UICollectionViewCell {

    static let reuseIdentifier = "SkyNightCell"

    @IBOutlet private weak var skyImageView: UIImageView!
    @IBOutlet private weak var dayLabel: UILabel!
    @IBOutlet private weak var durationLabel: UILabel!
    @IBOutlet private weak var stageLabel: UILabel!

    override func prepareForReuse() {
        super.prepareForReuse()
        skyImageView.cancelSkyImage()
    }

    func configure(with night: SleepSession) {
        dayLabel.text = night.nightDate.map(TimeFormatter.shortNight) ?? "—"
        durationLabel.text = night.durationText
        stageLabel.text = night.stage?.title
        let isBright = night.stage == .bright
        stageLabel.textColor = isBright ? UIColor(resource: .green400) : UIColor(resource: .gray400)
        skyImageView.alpha = isBright ? 1 : 0.45
        skyImageView.setSkyImage(night.skyItem?.imageURL)
    }
}
