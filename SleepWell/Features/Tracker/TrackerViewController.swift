import UIKit

/// Home tab: the sleep dial, "Go to sleep" / "Wake up" and today's numbers.
final class TrackerViewController: UIViewController, AlertPresenting {

    private enum SleepState {
        case awake
        case sleeping(SleepSession)
    }

    private enum Segue {
        static let schedule = "showSchedule"
        static let reward = "showReward"
    }

    @IBOutlet private weak var communityLabel: UILabel!
    @IBOutlet private weak var coinsLabel: UILabel!
    @IBOutlet private weak var streakLabel: UILabel!
    @IBOutlet private weak var dialView: SleepDialView!
    @IBOutlet private weak var skyItemImageView: UIImageView!
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var elapsedLabel: UILabel!
    @IBOutlet private weak var bedtimeLabel: UILabel!
    @IBOutlet private weak var wakeLabel: UILabel!
    @IBOutlet private weak var mainButton: PrimaryButton!
    @IBOutlet private weak var stateView: StateView!

    private let userService = UserService()
    private let sleepService = SleepService()
    private let communityService = CommunityService()

    private var user: User?
    private var sleepState: SleepState = .awake
    private var refreshTimer: Timer?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        stateView.onRetry = { [weak self] in
            self?.loadData()
        }
        loadData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        startTimer()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
        refreshTimer?.invalidate()
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        switch segue.identifier {
        case Segue.schedule:
            guard let destination = segue.destination as? SleepScheduleViewController else { return }
            destination.schedule = user?.schedule ?? .default
            destination.delegate = self
        case Segue.reward:
            guard let destination = segue.destination as? RewardViewController else { return }
            destination.response = sender as? FinishSleepResponse
            destination.onClose = { [weak self] in
                self?.loadData()
            }
        default:
            break
        }
    }

    // MARK: - Actions

    @IBAction private func mainButtonTapped(_ sender: UIButton) {
        switch sleepState {
        case .awake:
            startSleep()
        case .sleeping(let session):
            confirmWakeUp(session)
        }
    }

    // MARK: - Loading

    /// Loads the profile, the running session and community stats in parallel.
    private func loadData() {
        stateView.show(.loading)
        let group = DispatchGroup()
        var userResult: Result<User, APIError>?
        var sleepResult: Result<SleepSession?, APIError>?

        group.enter()
        userService.fetchMe { result in
            userResult = result
            group.leave()
        }
        group.enter()
        sleepService.current { result in
            sleepResult = result
            group.leave()
        }
        group.enter()
        communityService.fetchStats { [weak self] result in
            self?.renderCommunity(try? result.get())
            group.leave()
        }

        group.notify(queue: .main) { [weak self] in
            guard let self else { return }
            switch (userResult, sleepResult) {
            case (.success(let user), .success(let session)):
                self.user = user
                self.sleepState = session.map(SleepState.sleeping) ?? .awake
                self.stateView.show(.hidden)
                self.render()
            case (.failure(let error), _), (_, .failure(let error)):
                self.stateView.show(.error(error.message))
            default:
                break
            }
        }
    }

    // MARK: - Sleep flow

    private func startSleep() {
        mainButton.isEnabled = false
        sleepService.start { [weak self] result in
            guard let self else { return }
            self.mainButton.isEnabled = true
            switch result {
            case .success(let session):
                self.sleepState = .sleeping(session)
                self.render()
            case .failure(let error):
                self.showError(error.message)
            }
        }
    }

    /// The design warns before ending a night that is too short to count.
    private func confirmWakeUp(_ session: SleepSession) {
        let sleptMinutes = Int(Date().timeIntervalSince(session.startedAt) / 60)
        guard sleptMinutes < SleepService.minimumSleepMinutes else {
            finishSleep(session)
            return
        }
        confirm(
            title: "Too early to wake up!",
            message: "You've slept only \(TimeFormatter.duration(minutes: sleptMinutes)). "
                + "Nights shorter than 3 hours don't earn coins.",
            confirmTitle: "Wake up anyway",
            cancelTitle: "Keep sleeping",
            isDestructive: true
        ) { [weak self] in
            self?.finishSleep(session)
        }
    }

    private func finishSleep(_ session: SleepSession) {
        mainButton.isEnabled = false
        sleepService.finish(sessionID: session.id) { [weak self] result in
            guard let self else { return }
            self.mainButton.isEnabled = true
            switch result {
            case .success(let response):
                self.sleepState = .awake
                self.render()
                self.performSegue(withIdentifier: Segue.reward, sender: response)
            case .failure(let error):
                self.showError(error.message)
            }
        }
    }

    // MARK: - Rendering

    private func render() {
        guard let user else { return }
        coinsLabel.text = user.coins.formatted()
        streakLabel.text = String(user.currentStreak)
        bedtimeLabel.text = TimeFormatter.clock(minutesFromMidnight: user.bedtimeMinutes)
        wakeLabel.text = TimeFormatter.clock(minutesFromMidnight: user.wakeMinutes)
        dialView.schedule = user.schedule
        skyItemImageView.setSkyImage(user.activeSkyItem?.imageURL)

        switch sleepState {
        case .awake:
            dialView.isSleeping = false
            statusLabel.text = user.activeSkyItem?.name ?? "Ready for tonight"
            elapsedLabel.text = "Goal: \(TimeFormatter.duration(minutes: user.sleepGoalMinutes))"
            mainButton.style = .purple
            mainButton.setTitle("Go to sleep")
        case .sleeping(let session):
            dialView.isSleeping = true
            statusLabel.text = "Sleeping…"
            elapsedLabel.text = "\(session.durationText) of sleep"
            mainButton.style = .orange
            mainButton.setTitle("Wake up")
        }
    }

    private func renderCommunity(_ stats: CommunityStats?) {
        communityLabel.text = stats.map { $0.totalSleepHours.formatted() } ?? "—"
    }

    /// Keeps the elapsed time and the "now" dot fresh while the screen is visible.
    private func startTimer() {
        refreshTimer?.invalidate()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.render()
            self?.dialView.setNeedsLayout()
        }
    }
}

// MARK: - SleepScheduleViewControllerDelegate

extension TrackerViewController: SleepScheduleViewControllerDelegate {
    func sleepScheduleViewController(
        _ controller: SleepScheduleViewController,
        didSave schedule: SleepSchedule
    ) {
        userService.updateSchedule(schedule) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let user):
                self.user = user
                self.render()
                ReminderScheduler().reschedule(bedtimeMinutes: user.bedtimeMinutes)
            case .failure(let error):
                self.showError(error.message)
            }
        }
    }
}
