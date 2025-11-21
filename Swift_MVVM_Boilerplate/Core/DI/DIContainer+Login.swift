//
//  DIContainer+Login.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import Foundation

extension DIContainer {
    nonisolated func makeLoginViewModel() -> LoginViewModel {
        let service = AuthService()
        return MainActor.assumeIsolated {
            LoginViewModel(service: service)
        }
    }
}
