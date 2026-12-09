import UIKit

final class LoginViewController: AuthFormViewController {

    @IBOutlet private weak var emailField: UITextField!
    @IBOutlet private weak var passwordField: UITextField!
    @IBOutlet private weak var loginButton: UIButton!
    @IBOutlet private weak var loadingIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var messageLabel: UILabel!

    // MARK: - AuthFormViewController

    override var formFields: [UITextField] { [emailField, passwordField] }
    override var submitButton: UIButton? { loginButton }
    override var activityIndicator: UIActivityIndicatorView? { loadingIndicator }
    override var errorLabel: UILabel? { messageLabel }

    override func submitForm() {
        let email = trimmedText(emailField)
        let password = passwordField.text ?? ""
        guard !email.isEmpty, !password.isEmpty else {
            showError("Enter your email and password.")
            return
        }
        submit { [authService] completion in
            authService.login(email: email, password: password, completion: completion)
        }
    }

    // MARK: - Actions

    @IBAction private func loginTapped(_ sender: UIButton) {
        submitForm()
    }
}
