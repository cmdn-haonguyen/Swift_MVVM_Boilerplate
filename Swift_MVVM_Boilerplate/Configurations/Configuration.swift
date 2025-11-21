//
//  Configuration.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import Foundation

enum Configuration {
    enum Environment: String {
        case development = "DEV"
        case staging = "STG"
        case production = "PROD"
    }
    
    static var current: Environment {
        #if DEV
        return .development
        #elseif STG
        return .staging
        #else
        return .production
        #endif
    }
    
    static var apiBaseURL: String {
        switch current {
        case .development:
            return "https://api-dev.example.com"
        case .staging:
            return "https://api-staging.example.com"
        case .production:
            return "https://api.example.com"
        }
    }
    
    static var isDebug: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
    
    static var appVersion: String {
        return Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }
    
    static var buildNumber: String {
        return Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
}
