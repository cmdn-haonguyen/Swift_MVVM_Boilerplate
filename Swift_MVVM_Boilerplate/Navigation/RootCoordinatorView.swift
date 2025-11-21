//
//  RootCoordinatorView.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import SwiftUI

struct RootCoordinatorView: View {
    @State private var isAuthenticated = false
    
    var body: some View {
        Group {
            if isAuthenticated {
                Text("Home Screen")
                    .font(.largeTitle)
                    .foregroundColor(.blue)
            } else {
                LoginViewControllerRepresentable()
            }
        }
    }
}

// MARK: - UIKit Bridge

struct LoginViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UINavigationController {
        let viewModel = DIContainer.shared.makeLoginViewModel()
        let loginVC = LoginViewController(viewModel: viewModel)
        let navigationController = UINavigationController(rootViewController: loginVC)
        return navigationController
    }
    
    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
        // No updates needed
    }
}

#Preview {
    RootCoordinatorView()
}
