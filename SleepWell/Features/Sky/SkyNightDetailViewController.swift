import UIKit

/// Full information about one night, pushed from the sky grid.
final class SkyNightDetailViewController: UIViewController {

    @IBOutlet private weak var skyImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var sleepValueLabel: UILabel!
    @IBOutlet private weak var durationValueLabel: UILabel!
    @IBOutlet private weak var stageValueLabel: UILabel!
    @IBOutlet private weak var coinsValueLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var loadingIndicator: UIActivityIndicatorView!

    /// Passed forward by the sky screen.
    var night: SleepSession?

    private let skyService = SkyService()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let night else { return }
        show(night)
        loadDetail(id: night.id)
    }

    // MARK: - Private

    /// Everything the list already knows is shown right away.
    private func show(_ night: SleepSession) {
        title = night.nightDate.map(TimeFormatter.shortNight)
        skyImageView.setSkyImage(night.skyItem?.imageURL)
        titleLabel.text = night.nightDate.map(TimeFormatter.nightTitle)
        let itemName = night.skyItem?.name ?? "Sky"
        subtitleLabel.text = [itemName, night.stage?.title].compactMap { $0 }.joined(separator: " · ")
        sleepValueLabel.text = night.timeRangeText
        durationValueLabel.text = night.durationText
        stageValueLabel.text = night.stage?.title ?? "—"
        coinsValueLabel.text = "+\(night.coinsEarned)"
        descriptionLabel.text = nil
    }

    /// The goal and the sky object's story come from the detail endpoint.
    private func loadDetail(id: String) {
        loadingIndicator.startAnimating()
        skyService.fetchNight(id: id) { [weak self] result in
            guard let self else { return }
            self.loadingIndicator.stopAnimating()
            switch result {
            case .success(let detail):
                let goal = TimeFormatter.duration(minutes: detail.goalMinutes)
                self.durationValueLabel.text = "\(detail.session.durationText) · goal \(goal)"
                self.descriptionLabel.text = detail.skyItemDescription
            case .failure(let error):
                self.descriptionLabel.text = error.message
            }
        }
    }
}
