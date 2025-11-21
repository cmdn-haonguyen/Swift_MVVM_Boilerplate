//
//  MockAuthService.swift
//  Swift_MVVM_BoilerplateTests
//
//  Created by GitHub Copilot on 21/11/2025.
//

import Foundation
@testable import Swift_MVVM_Boilerplate

final class MockAuthService: AuthServiceProtocol {
    var loginCallCount = 0
    var logoutCallCount = 0
    var loginResult: Result<User, Error>?
    var logoutResult: Result<Void, Error>?
    var lastEmail: String?
    var lastPassword: String?
    
    func login(email: String, password: String) async throws -> User {
        loginCallCount += 1
        lastEmail = email
        lastPassword = password
        
        guard let result = loginResult else {
            throw AuthError.unknown(NSError(domain: "MockAuthService", code: 0))
        }
        
        switch result {
        case .success(let user):
            return user
        case .failure(let error):
            throw error
        }
    }
    
    func logout() async throws {
        logoutCallCount += 1
        
        if let result = logoutResult {
            switch result {
            case .success:
                return
            case .failure(let error):
                throw error
            }
        }
    }
}
