//
//  TokenStore.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import Foundation
import Security

/// Singleton for secure token storage using Keychain
final class TokenStore {
    static let shared = TokenStore()
    
    private let service = "com.swift-mvvm-boilerplate.tokens"
    private let accessTokenKey = "access_token"
    private let refreshTokenKey = "refresh_token"
    
    private init() {}
    
    // MARK: - Access Token
    
    func saveAccessToken(_ token: String) throws {
        try save(token, forKey: accessTokenKey)
    }
    
    func getAccessToken() -> String? {
        return get(forKey: accessTokenKey)
    }
    
    func deleteAccessToken() throws {
        try delete(forKey: accessTokenKey)
    }
    
    // MARK: - Refresh Token
    
    func saveRefreshToken(_ token: String) throws {
        try save(token, forKey: refreshTokenKey)
    }
    
    func getRefreshToken() -> String? {
        return get(forKey: refreshTokenKey)
    }
    
    func deleteRefreshToken() throws {
        try delete(forKey: refreshTokenKey)
    }
    
    // MARK: - Convenience
    
    func deleteAllTokens() throws {
        try deleteAccessToken()
        try deleteRefreshToken()
    }
    
    // MARK: - Private Keychain Methods
    
    private func save(_ value: String, forKey key: String) throws {
        guard let data = value.data(using: .utf8) else {
            throw TokenStoreError.encodingFailed
        }
        
        // Delete existing item first
        try? delete(forKey: key)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        let status = SecItemAdd(query as CFDictionary, nil)
        
        guard status == errSecSuccess else {
            throw TokenStoreError.saveFailed(status: status)
        }
    }
    
    private func get(forKey key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return value
    }
    
    private func delete(forKey key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw TokenStoreError.deleteFailed(status: status)
        }
    }
}

// MARK: - Errors

enum TokenStoreError: Error {
    case encodingFailed
    case saveFailed(status: OSStatus)
    case deleteFailed(status: OSStatus)
}

extension TokenStoreError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .encodingFailed:
            return "Failed to encode token"
        case .saveFailed(let status):
            return "Failed to save token to Keychain. Status: \(status)"
        case .deleteFailed(let status):
            return "Failed to delete token from Keychain. Status: \(status)"
        }
    }
}
