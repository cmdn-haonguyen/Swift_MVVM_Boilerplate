//
//  LoginViewController.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import UIKit
import Combine

final class LoginViewController: UIViewController {
    
    // MARK: - Properties
    
    private let viewModel: LoginViewModel
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - UI Components
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let logoLabel: UILabel = {
        let label = UILabel()
        label.text = "Welcome Back"
        label.font = DesignTokens.Typography.largeTitle
        label.textColor = DesignTokens.Colors.text
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Sign in to continue"
        label.font = DesignTokens.Typography.body
        label.textColor = DesignTokens.Colors.secondaryText
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let emailTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Email"
        textField.font = DesignTokens.Typography.body
        textField.borderStyle = .roundedRect
        textField.keyboardType = .emailAddress
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.returnKeyType = .next
        textField.accessibilityIdentifier = "emailTextField"
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let emailErrorLabel: UILabel = {
        let label = UILabel()
        label.font = DesignTokens.Typography.caption1
        label.textColor = DesignTokens.Colors.error
        label.numberOfLines = 0
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let passwordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Password"
        textField.font = DesignTokens.Typography.body
        textField.borderStyle = .roundedRect
        textField.isSecureTextEntry = true
        textField.returnKeyType = .done
        textField.accessibilityIdentifier = "passwordTextField"
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let passwordErrorLabel: UILabel = {
        let label = UILabel()
        label.font = DesignTokens.Typography.caption1
        label.textColor = DesignTokens.Colors.error
        label.numberOfLines = 0
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let forgotPasswordButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Forgot Password?", for: .normal)
        button.titleLabel?.font = DesignTokens.Typography.subheadline
        button.setTitleColor(DesignTokens.Colors.primary, for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let loginButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Login", for: .normal)
        button.titleLabel?.font = DesignTokens.Typography.headline
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = DesignTokens.Colors.primary
        button.layer.cornerRadius = DesignTokens.CornerRadius.medium
        button.accessibilityIdentifier = "loginButton"
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let errorLabel: UILabel = {
        let label = UILabel()
        label.font = DesignTokens.Typography.subheadline
        label.textColor = DesignTokens.Colors.error
        label.numberOfLines = 0
        label.textAlignment = .center
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = DesignTokens.Colors.primary
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    // MARK: - Initialization
    
    init(viewModel: LoginViewModel = DIContainer.shared.makeLoginViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        setupActions()
        setupKeyboardHandling()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = DesignTokens.Colors.background
        title = "Login"
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubviews(
            logoLabel,
            subtitleLabel,
            emailTextField,
            emailErrorLabel,
            passwordTextField,
            passwordErrorLabel,
            forgotPasswordButton,
            loginButton,
            errorLabel,
            loadingIndicator
        )
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Content View
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Logo
            logoLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: DesignTokens.Spacing.xxl),
            logoLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignTokens.Spacing.md),
            logoLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignTokens.Spacing.md),
            
            // Subtitle
            subtitleLabel.topAnchor.constraint(equalTo: logoLabel.bottomAnchor, constant: DesignTokens.Spacing.sm),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignTokens.Spacing.md),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignTokens.Spacing.md),
            
            // Email TextField
            emailTextField.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: DesignTokens.Spacing.xl),
            emailTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignTokens.Spacing.md),
            emailTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignTokens.Spacing.md),
            emailTextField.heightAnchor.constraint(equalToConstant: 50),
            
            // Email Error Label
            emailErrorLabel.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: DesignTokens.Spacing.xs),
            emailErrorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignTokens.Spacing.md),
            emailErrorLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignTokens.Spacing.md),
            
            // Password TextField
            passwordTextField.topAnchor.constraint(equalTo: emailErrorLabel.bottomAnchor, constant: DesignTokens.Spacing.md),
            passwordTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignTokens.Spacing.md),
            passwordTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignTokens.Spacing.md),
            passwordTextField.heightAnchor.constraint(equalToConstant: 50),
            
            // Password Error Label
            passwordErrorLabel.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: DesignTokens.Spacing.xs),
            passwordErrorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignTokens.Spacing.md),
            passwordErrorLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignTokens.Spacing.md),
            
            // Forgot Password Button
            forgotPasswordButton.topAnchor.constraint(equalTo: passwordErrorLabel.bottomAnchor, constant: DesignTokens.Spacing.sm),
            forgotPasswordButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignTokens.Spacing.md),
            
            // Login Button
            loginButton.topAnchor.constraint(equalTo: forgotPasswordButton.bottomAnchor, constant: DesignTokens.Spacing.lg),
            loginButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignTokens.Spacing.md),
            loginButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignTokens.Spacing.md),
            loginButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Error Label
            errorLabel.topAnchor.constraint(equalTo: loginButton.bottomAnchor, constant: DesignTokens.Spacing.md),
            errorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignTokens.Spacing.md),
            errorLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignTokens.Spacing.md),
            errorLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -DesignTokens.Spacing.md),
            
            // Loading Indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupBindings() {
        // Email binding
        NotificationCenter.default.publisher(for: UITextField.textDidChangeNotification, object: emailTextField)
            .compactMap { ($0.object as? UITextField)?.text }
            .assign(to: \.email, on: viewModel)
            .store(in: &cancellables)
        
        // Password binding
        NotificationCenter.default.publisher(for: UITextField.textDidChangeNotification, object: passwordTextField)
            .compactMap { ($0.object as? UITextField)?.text }
            .assign(to: \.password, on: viewModel)
            .store(in: &cancellables)
        
        // Email error message
        viewModel.$email
            .map { [weak self] _ in self?.viewModel.emailErrorMessage }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] errorMessage in
                self?.emailErrorLabel.text = errorMessage
                self?.emailErrorLabel.isHidden = errorMessage == nil
            }
            .store(in: &cancellables)
        
        // Password error message
        viewModel.$password
            .map { [weak self] _ in self?.viewModel.passwordErrorMessage }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] errorMessage in
                self?.passwordErrorLabel.text = errorMessage
                self?.passwordErrorLabel.isHidden = errorMessage == nil
            }
            .store(in: &cancellables)
        
        // Form validation - enable/disable login button
        Publishers.CombineLatest(viewModel.$email, viewModel.$password)
            .map { [weak self] _, _ in self?.viewModel.isFormValid ?? false }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isValid in
                self?.loginButton.isEnabled = isValid
                self?.loginButton.alpha = isValid ? 1.0 : 0.5
            }
            .store(in: &cancellables)
        
        // Loading state
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading {
                    self?.loadingIndicator.startAnimating()
                    self?.view.isUserInteractionEnabled = false
                } else {
                    self?.loadingIndicator.stopAnimating()
                    self?.view.isUserInteractionEnabled = true
                }
            }
            .store(in: &cancellables)
        
        // Error message
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                if let error = error {
                    self?.errorLabel.text = error
                    self?.errorLabel.isHidden = false
                } else {
                    self?.errorLabel.isHidden = true
                }
            }
            .store(in: &cancellables)
        
        // Login success
        viewModel.$isLoginSuccessful
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isSuccessful in
                if isSuccessful {
                    self?.handleLoginSuccess()
                }
            }
            .store(in: &cancellables)
    }
    
    private func setupActions() {
        loginButton.addTarget(self, action: #selector(loginButtonTapped), for: .touchUpInside)
        forgotPasswordButton.addTarget(self, action: #selector(forgotPasswordTapped), for: .touchUpInside)
        
        emailTextField.delegate = self
        passwordTextField.delegate = self
    }
    
    private func setupKeyboardHandling() {
        NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)
            .sink { [weak self] notification in
                self?.handleKeyboardWillShow(notification)
            }
            .store(in: &cancellables)
        
        NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)
            .sink { [weak self] _ in
                self?.handleKeyboardWillHide()
            }
            .store(in: &cancellables)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    
    @objc private func loginButtonTapped() {
        dismissKeyboard()
        Task {
            await viewModel.login()
        }
    }
    
    @objc private func forgotPasswordTapped() {
        let alert = UIAlertController(
            title: "Forgot Password",
            message: "Password recovery feature coming soon!",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    private func handleLoginSuccess() {
        let alert = UIAlertController(
            title: "Success",
            message: "Login successful!",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            // Navigate to home screen
            // For now, just dismiss or show a message
            self?.dismiss(animated: true)
        })
        present(alert, animated: true)
    }
    
    // MARK: - Keyboard Handling
    
    private func handleKeyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }
        
        let keyboardHeight = keyboardFrame.height
        scrollView.contentInset.bottom = keyboardHeight
        scrollView.verticalScrollIndicatorInsets.bottom = keyboardHeight
    }
    
    private func handleKeyboardWillHide() {
        scrollView.contentInset.bottom = 0
        scrollView.verticalScrollIndicatorInsets.bottom = 0
    }
}

// MARK: - UITextFieldDelegate

extension LoginViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == emailTextField {
            passwordTextField.becomeFirstResponder()
        } else if textField == passwordTextField {
            textField.resignFirstResponder()
            if viewModel.isFormValid {
                loginButtonTapped()
            }
        }
        return true
    }
}
