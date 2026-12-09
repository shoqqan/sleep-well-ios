import UIKit

final class ProfileViewController: UIViewController, AlertPresenting {

    @IBOutlet private weak var initialsLabel: UILabel!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var emailLabel: UILabel!
    @IBOutlet private weak var streakLabel: UILabel!
    @IBOutlet private weak var bestStreakLabel: UILabel!
    @IBOutlet private weak var sleepHoursLabel: UILabel!
    @IBOutlet private weak var coinsLabel: UILabel!
    @IBOutlet private weak var remindersSwitch: UISwitch!
    @IBOutlet private weak var stateView: StateView!

    private let userService = UserService()
    private let reminders = ReminderScheduler()
    private var user: User?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        stateView.onRetry = { [weak self] in
            self?.loadProfile()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        remindersSwitch.isOn = reminders.isEnabled
        loadProfile()
    }

    // MARK: - Actions

    @IBAction private func remindersChanged(_ sender: UISwitch) {
        guard sender.isOn else {
            reminders.disable()
            return
        }
        let bedtime = user?.bedtimeMinutes ?? SleepSchedule.default.bedtimeMinutes
        reminders.enable(bedtimeMinutes: bedtime) { [weak self] granted in
            guard let self, !granted else { return }
            self.remindersSwitch.setOn(false, animated: true)
            self.showError("Allow notifications for SleepWell in Settings.", title: "Notifications are off")
        }
    }

    @IBAction private func logoutTapped(_ sender: UIButton) {
        confirm(
            title: "Log out?",
            message: "Your sky stays saved on the server.",
            confirmTitle: "Log out",
            isDestructive: true
        ) { [weak self] in
            self?.router?.logout()
        }
    }

    // MARK: - Private

    private func loadProfile() {
        if user == nil {
            stateView.render(ViewState<User>.loading)
        }
        userService.fetchMe { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let user):
                self.user = user
                self.show(user)
                self.stateView.render(ViewState.loaded(user))
            case .failure(let error):
                self.stateView.render(ViewState<User>.error(error.message))
            }
        }
    }

    private func show(_ user: User) {
        initialsLabel.text = user.initials
        nameLabel.text = user.name
        emailLabel.text = user.email
        streakLabel.text = String(user.currentStreak)
        bestStreakLabel.text = String(user.bestStreak)
        sleepHoursLabel.text = (user.totalSleepMinutes / 60).formatted()
        coinsLabel.text = user.coins.formatted()
    }
}
