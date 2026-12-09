import UIKit

final class OnboardingScheduleViewController: UIViewController {

    @IBOutlet private weak var bedtimePicker: UIDatePicker!
    @IBOutlet private weak var wakePicker: UIDatePicker!
    @IBOutlet private weak var durationLabel: UILabel!
    @IBOutlet private weak var errorLabel: UILabel!
    @IBOutlet private weak var finishButton: UIButton!
    @IBOutlet private weak var loadingIndicator: UIActivityIndicatorView!

    var answers = OnboardingAnswers()
    private let userService = UserService()

    private var schedule: SleepSchedule {
        SleepSchedule(bedtime: bedtimePicker, wake: wakePicker)
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        let suggested = answers.suggestedSchedule
        bedtimePicker.setMinutesFromMidnight(suggested.bedtimeMinutes)
        wakePicker.setMinutesFromMidnight(suggested.wakeMinutes)
        errorLabel.isHidden = true
        updateDuration()
    }

    // MARK: - Actions

    @IBAction private func timeChanged(_ sender: UIDatePicker) {
        updateDuration()
    }

    @IBAction private func finishTapped(_ sender: UIButton) {
        let schedule = schedule
        let request = UpdateMeRequest(
            birthYear: answers.birthYear,
            sleepGoalMinutes: schedule.durationMinutes,
            bedtimeMinutes: schedule.bedtimeMinutes,
            wakeMinutes: schedule.wakeMinutes,
            timezone: TimeZone.current.identifier,
            onboarded: true
        )
        setLoading(true)
        userService.update(request) { [weak self] result in
            guard let self else { return }
            self.setLoading(false)
            switch result {
            case .success:
                self.router?.showMain()
            case .failure(let error):
                self.errorLabel.text = error.message
                self.errorLabel.isHidden = false
            }
        }
    }

    // MARK: - Private

    private func updateDuration() {
        durationLabel.text = schedule.durationText
    }

    private func setLoading(_ isLoading: Bool) {
        finishButton.isEnabled = !isLoading
        errorLabel.isHidden = true
        if isLoading {
            loadingIndicator.startAnimating()
        } else {
            loadingIndicator.stopAnimating()
        }
    }
}
