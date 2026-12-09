import UIKit

/// Tells the presenting screen which schedule the user picked.
protocol SleepScheduleViewControllerDelegate: AnyObject {
    func sleepScheduleViewController(
        _ controller: SleepScheduleViewController,
        didSave schedule: SleepSchedule
    )
}

/// Modal sheet with two time pickers. Sends the result back through its delegate.
final class SleepScheduleViewController: UIViewController {

    @IBOutlet private weak var bedtimePicker: UIDatePicker!
    @IBOutlet private weak var wakePicker: UIDatePicker!
    @IBOutlet private weak var durationLabel: UILabel!

    weak var delegate: SleepScheduleViewControllerDelegate?
    /// The current schedule, passed forward by the presenter.
    var schedule: SleepSchedule = .default

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        sheetPresentationController?.detents = [.medium(), .large()]
        sheetPresentationController?.prefersGrabberVisible = true
        bedtimePicker.setMinutesFromMidnight(schedule.bedtimeMinutes)
        wakePicker.setMinutesFromMidnight(schedule.wakeMinutes)
        updateDuration()
    }

    // MARK: - Actions

    @IBAction private func timeChanged(_ sender: UIDatePicker) {
        updateDuration()
    }

    @IBAction private func saveTapped(_ sender: UIButton) {
        delegate?.sleepScheduleViewController(self, didSave: currentSchedule)
        dismiss(animated: true)
    }

    @IBAction private func cancelTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }

    // MARK: - Private

    private var currentSchedule: SleepSchedule {
        SleepSchedule(bedtime: bedtimePicker, wake: wakePicker)
    }

    private func updateDuration() {
        durationLabel.text = currentSchedule.durationText
    }
}
