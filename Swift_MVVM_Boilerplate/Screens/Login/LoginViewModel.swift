//
//  LoginViewModel.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import Foundation
import Combine

@MainActor
final class LoginViewModel {
    // MARK: - Published Properties
    
    @Published var email: String = ""
    @Published var password: String = ""
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var isLoginSuccessful = false
    
    // MARK: - Dependencies
    
    private let service: AuthServiceProtocol
    
    // MARK: - Initialization
    
    init(service: AuthServiceProtocol) {
        self.service = service
    }
    
    // MARK: - Computed Properties
    
    var isFormValid: Bool {
        !email.isEmpty && email.isValidEmail && password.count >= 6
    }
    
    var emailErrorMessage: String? {
        guard !email.isEmpty else { return nil }
        return email.isValidEmail ? nil : "Invalid email format"
    }
    
    var passwordErrorMessage: String? {
        guard !password.isEmpty else { return nil }
        return password.count >= 6 ? nil : "Password must be at least 6 characters"
    }
    
    // MARK: - Actions
    
    func login() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            _ = try await service.login(email: email, password: password)
            isLoginSuccessful = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func clearError() {
        errorMessage = nil
    }
}
