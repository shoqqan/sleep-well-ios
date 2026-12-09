import UIKit

final class BirthYearViewController: UIViewController {

    private static let showSleepGoalSegue = "showSleepGoal"

    @IBOutlet private weak var yearPicker: UIPickerView!

    private var answers = OnboardingAnswers()
    private let years: [Int] = {
        let current = Calendar.current.component(.year, from: Date())
        return Array((current - 90)...(current - 10)).reversed()
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        if let index = years.firstIndex(of: answers.birthYear) {
            yearPicker.selectRow(index, inComponent: 0, animated: false)
        }
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == Self.showSleepGoalSegue,
           let destination = segue.destination as? SleepGoalViewController {
            destination.answers = answers
        }
    }
}

// MARK: - UIPickerViewDataSource

extension BirthYearViewController: UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        years.count
    }
}

// MARK: - UIPickerViewDelegate

extension BirthYearViewController: UIPickerViewDelegate {
    func pickerView(
        _ pickerView: UIPickerView,
        attributedTitleForRow row: Int,
        forComponent component: Int
    ) -> NSAttributedString? {
        NSAttributedString(string: String(years[row]), attributes: [.foregroundColor: UIColor.white])
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        answers.birthYear = years[row]
    }
}
