import UIKit

final class SleepGoalViewController: UIViewController {

    private static let showScheduleSegue = "showSchedule"

    /// One button per `OnboardingAnswers.UsualSleep` case; the tag is the case's raw value.
    @IBOutlet private var optionButtons: [UIButton]!
    @IBOutlet private weak var continueButton: UIButton!

    var answers = OnboardingAnswers()
    private var selected: OnboardingAnswers.UsualSleep?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        optionButtons.forEach { button in
            button.setTitle(OnboardingAnswers.UsualSleep(rawValue: button.tag)?.title, for: .normal)
        }
        updateSelection()
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == Self.showScheduleSegue,
           let destination = segue.destination as? OnboardingScheduleViewController {
            destination.answers = answers
        }
    }

    // MARK: - Actions

    @IBAction private func optionTapped(_ sender: UIButton) {
        guard let option = OnboardingAnswers.UsualSleep(rawValue: sender.tag) else { return }
        selected = option
        answers.usualSleep = option
        updateSelection()
    }

    // MARK: - Private

    private func updateSelection() {
        continueButton.isEnabled = selected != nil
        for button in optionButtons {
            let isSelected = button.tag == selected?.rawValue
            var config = button.configuration ?? .tinted()
            config.baseBackgroundColor = isSelected ? UIColor(resource: .purple500) : .white
            config.baseForegroundColor = .white
            config.background.backgroundColor = isSelected
                ? UIColor(resource: .purple500)
                : UIColor(resource: .cardBackground)
            button.configuration = config
        }
    }
}
