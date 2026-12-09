import UIKit

/// Modal shown after waking up: what the night earned.
final class RewardViewController: UIViewController {

    @IBOutlet private weak var iconView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var coinsLabel: UILabel!
    @IBOutlet private weak var streakLabel: UILabel!

    /// Passed forward by the tracker.
    var response: FinishSleepResponse?
    /// Lets the tracker refresh once the sheet is gone.
    var onClose: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        isModalInPresentation = true
        guard let response else { return }
        render(response)
    }

    @IBAction private func claimTapped(_ sender: UIButton) {
        dismiss(animated: true) { [onClose] in
            onClose?()
        }
    }

    // MARK: - Private

    private func render(_ response: FinishSleepResponse) {
        let duration = response.session.durationText
        switch response.reward.stage {
        case .bright:
            iconView.image = UIImage(resource: .sun)
            titleLabel.text = "Good morning!"
            messageLabel.text = "You slept \(duration) and woke up on time. Your sky shines brighter."
        case .dim:
            iconView.image = UIImage(resource: .pillow)
            titleLabel.text = "A little more sleep, please!"
            messageLabel.text = "You slept \(duration). Reach your goal and wake up on time to earn the full reward."
        case .tooEarly:
            iconView.image = UIImage(resource: .pillow)
            titleLabel.text = "Too early to wake up"
            messageLabel.text = "Nights shorter than 3 hours don't count. Try again tonight."
        }
        coinsLabel.text = "+\(response.reward.coins)"
        streakLabel.text = streakText(response.streak)
    }

    private func streakText(_ streak: Streak) -> String {
        guard streak.current > 0 else { return "Streak lost — start a new one tonight" }
        let nights = streak.current == 1 ? "night" : "nights"
        return "\(streak.current) \(nights) in a row · best \(streak.best)"
    }
}
