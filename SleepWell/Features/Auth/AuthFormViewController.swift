import UIKit

/// Shared behaviour of the login and sign-up forms:
/// loading state, error text and what happens after a successful request.
/// Subclasses only collect their fields and call `submit`.
class AuthFormViewController: UIViewController, UITextFieldDelegate {

    let authService = AuthService()

    // MARK: - Hooks for subclasses

    /// Fields in tab order; Return on the last one submits the form.
    var formFields: [UITextField] { [] }
    var submitButton: UIButton? { nil }
    var activityIndicator: UIActivityIndicatorView? { nil }
    var errorLabel: UILabel? { nil }

    /// Called by Return on the last field and by the submit button.
    func submitForm() {}

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        formFields.forEach { $0.delegate = self }
        showError(nil)
    }

    // MARK: - Shared logic

    func trimmedText(_ field: UITextField) -> String {
        (field.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func showError(_ message: String?) {
        errorLabel?.text = message
        errorLabel?.isHidden = message == nil
    }

    /// Runs an auth request with the form locked, then routes on success.
    func submit(_ request: (@escaping (Result<User, APIError>) -> Void) -> Void) {
        view.endEditing(true)
        setLoading(true)
        showError(nil)
        request { [weak self] result in
            guard let self else { return }
            self.setLoading(false)
            switch result {
            case .success(let user):
                self.router?.route(for: user)
            case .failure(let error):
                self.showError(error.message)
            }
        }
    }

    // MARK: - UITextFieldDelegate

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        guard let index = formFields.firstIndex(of: textField) else { return true }
        if index + 1 < formFields.count {
            formFields[index + 1].becomeFirstResponder()
        } else {
            submitForm()
        }
        return true
    }

    // MARK: - Private

    private func setLoading(_ isLoading: Bool) {
        submitButton?.isEnabled = !isLoading
        formFields.forEach { $0.isEnabled = !isLoading }
        if isLoading {
            activityIndicator?.startAnimating()
        } else {
            activityIndicator?.stopAnimating()
        }
    }
}
