//
//  DIContainer.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import Foundation

/// Dependency Injection Container for creating ViewModels
/// Services are created directly as they use singleton dependencies (APIClient.shared, TokenStore.shared)
final class DIContainer {
    static let shared = DIContainer()
    
    private init() {}
    
    // MARK: - ViewModel Factories
    
    // Feature-specific ViewModel factories will be added via extensions
    // Example:
    //
    // func makeLoginViewModel() -> LoginViewModel {
    //     let service = AuthService()
    //     return LoginViewModel(service: service)
    // }
    //
    // func makeHomeViewModel() -> HomeViewModel {
    //     let service = UserService()
    //     return HomeViewModel(service: service)
    // }
}
