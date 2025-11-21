//
//  AuthService.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import Foundation

/// AuthService handles authentication logic: validation + API calls + DTO mapping + token storage
final class AuthService: AuthServiceProtocol {
    
    func login(email: String, password: String) async throws -> User {
        // 1. Validation
        guard !email.isEmpty else {
            throw AuthError.emptyEmail
        }
        guard email.isValidEmail else {
            throw AuthError.invalidEmail
        }
        guard !password.isEmpty else {
            throw AuthError.emptyPassword
        }
        guard password.count >= 6 else {
            throw AuthError.passwordTooShort
        }
        
        // 2. API Call
        let request = LoginRequestDTO(email: email, password: password)
        let endpoint = Endpoint(
            path: "/auth/login",
            method: .post,
            body: request
        )
        
        do {
            let response: LoginResponseDTO = try await APIClient.shared.request(endpoint)
            
            // 3. Store Tokens
            try TokenStore.shared.saveAccessToken(response.accessToken)
            try TokenStore.shared.saveRefreshToken(response.refreshToken)
            
            // 4. DTO → Model Mapping
            let user = User(
                id: response.userId,
                email: response.email,
                name: response.name,
                profileImageURL: URL(string: response.profileImageUrl ?? "")
            )
            
            return user
            
        } catch let error as NetworkError {
            // Map network errors to auth errors
            switch error {
            case .httpError(let statusCode):
                if statusCode == 401 {
                    throw AuthError.invalidCredentials
                } else if statusCode == 423 {
                    throw AuthError.accountLocked
                } else {
                    throw AuthError.network(error)
                }
            default:
                throw AuthError.network(error)
            }
        } catch {
            throw AuthError.unknown(error)
        }
    }
    
    func logout() async throws {
        try TokenStore.shared.deleteAllTokens()
    }
}
