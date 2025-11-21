//
//  RootCoordinator.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import UIKit

/// Root coordinator responsible for managing the app's navigation flow
final class RootCoordinator {
    
    // MARK: - Properties
    
    private let window: UIWindow
    private var navigationController: UINavigationController?
    private var isAuthenticated = false
    
    // MARK: - Initialization
    
    init(window: UIWindow) {
        self.window = window
    }
    
    // MARK: - Public Methods
    
    /// Start the coordinator and set up the initial view controller
    func start() {
        if isAuthenticated {
            showMainScreen()
        } else {
            showLoginScreen()
        }
    }
    
    // MARK: - Private Methods
    
    private func showLoginScreen() {
        let viewModel = DIContainer.shared.makeLoginViewModel()
        let loginVC = LoginViewController(viewModel: viewModel)
        
        // Set up callback for successful login
        loginVC.onLoginSuccess = { [weak self] in
            self?.isAuthenticated = true
            self?.showMainScreen()
        }
        
        let navigationController = UINavigationController(rootViewController: loginVC)
        self.navigationController = navigationController
        
        window.rootViewController = navigationController
    }
    
    private func showMainScreen() {
        let homeVC = HomeViewController()
        
        // Set up callback for logout
        homeVC.onLogout = { [weak self] in
            self?.handleLogout()
        }
        
        let navigationController = UINavigationController(rootViewController: homeVC)
        self.navigationController = navigationController
        
        window.rootViewController = navigationController
    }
    
    private func handleLogout() {
        isAuthenticated = false
        showLoginScreen()
    }
}
