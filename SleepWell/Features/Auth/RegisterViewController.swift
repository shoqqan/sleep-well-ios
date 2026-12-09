import UIKit

final class RegisterViewController: AuthFormViewController {

    private static let minimumPasswordLength = 8

    @IBOutlet private weak var nameField: UITextField!
    @IBOutlet private weak var emailField: UITextField!
    @IBOutlet private weak var passwordField: UITextField!
    @IBOutlet private weak var signUpButton: UIButton!
    @IBOutlet private weak var loadingIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var messageLabel: UILabel!

    // MARK: - AuthFormViewController

    override var formFields: [UITextField] { [nameField, emailField, passwordField] }
    override var submitButton: UIButton? { signUpButton }
    override var activityIndicator: UIActivityIndicatorView? { loadingIndicator }
    override var errorLabel: UILabel? { messageLabel }

    override func submitForm() {
        let name = trimmedText(nameField)
        let email = trimmedText(emailField)
        let password = passwordField.text ?? ""

        if let problem = validate(name: name, email: email, password: password) {
            showError(problem)
            return
        }
        submit { [authService] completion in
            authService.register(name: name, email: email, password: password, completion: completion)
        }
    }

    // MARK: - Actions

    @IBAction private func signUpTapped(_ sender: UIButton) {
        submitForm()
    }

    // MARK: - Private

    /// Returns a message for the first problem, or nil if the form is valid.
    private func validate(name: String, email: String, password: String) -> String? {
        if name.isEmpty { return "Tell us your name." }
        if !email.contains("@") || !email.contains(".") { return "Enter a valid email." }
        if password.count < Self.minimumPasswordLength {
            return "Password must be at least \(Self.minimumPasswordLength) characters."
        }
        return nil
    }
}
