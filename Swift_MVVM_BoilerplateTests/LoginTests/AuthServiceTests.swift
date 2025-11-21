//
//  AuthServiceTests.swift
//  Swift_MVVM_BoilerplateTests
//
//  Created by GitHub Copilot on 21/11/2025.
//

import XCTest
@testable import Swift_MVVM_Boilerplate

final class AuthServiceTests: XCTestCase {
    
    private var sut: AuthService!
    
    override func setUp() {
        super.setUp()
        sut = AuthService()
        // Clear tokens before each test
        try? TokenStore.shared.deleteAllTokens()
    }
    
    override func tearDown() {
        sut = nil
        // Clean up tokens after each test
        try? TokenStore.shared.deleteAllTokens()
        super.tearDown()
    }
    
    // MARK: - Validation Tests
    
    func testLogin_WithEmptyEmail_ThrowsEmptyEmailError() async {
        // Given
        let email = ""
        let password = "password123"
        
        // When/Then
        do {
            _ = try await sut.login(email: email, password: password)
            XCTFail("Expected AuthError.emptyEmail to be thrown")
        } catch let error as AuthError {
            XCTAssertEqual(error, AuthError.emptyEmail)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
    
    func testLogin_WithInvalidEmail_ThrowsInvalidEmailError() async {
        // Given
        let email = "invalid-email"
        let password = "password123"
        
        // When/Then
        do {
            _ = try await sut.login(email: email, password: password)
            XCTFail("Expected AuthError.invalidEmail to be thrown")
        } catch let error as AuthError {
            XCTAssertEqual(error, AuthError.invalidEmail)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
    
    func testLogin_WithEmptyPassword_ThrowsEmptyPasswordError() async {
        // Given
        let email = "test@example.com"
        let password = ""
        
        // When/Then
        do {
            _ = try await sut.login(email: email, password: password)
            XCTFail("Expected AuthError.emptyPassword to be thrown")
        } catch let error as AuthError {
            XCTAssertEqual(error, AuthError.emptyPassword)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
    
    func testLogin_WithShortPassword_ThrowsPasswordTooShortError() async {
        // Given
        let email = "test@example.com"
        let password = "12345" // Less than 6 characters
        
        // When/Then
        do {
            _ = try await sut.login(email: email, password: password)
            XCTFail("Expected AuthError.passwordTooShort to be thrown")
        } catch let error as AuthError {
            XCTAssertEqual(error, AuthError.passwordTooShort)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
    
    // MARK: - String Validation Extension Tests
    
    func testEmailValidation_WithValidEmail_ReturnsTrue() {
        // Given
        let validEmails = [
            "test@example.com",
            "user.name@example.co.uk",
            "user+tag@example.com",
            "test123@test-domain.com"
        ]
        
        // When/Then
        for email in validEmails {
            XCTAssertTrue(email.isValidEmail, "\(email) should be valid")
        }
    }
    
    func testEmailValidation_WithInvalidEmail_ReturnsFalse() {
        // Given
        let invalidEmails = [
            "invalid",
            "@example.com",
            "test@",
            "test @example.com",
            "test@example",
            ""
        ]
        
        // When/Then
        for email in invalidEmails {
            XCTAssertFalse(email.isValidEmail, "\(email) should be invalid")
        }
    }
    
    // MARK: - Error Description Tests
    
    func testAuthError_EmptyEmail_HasCorrectDescription() {
        // Given
        let error = AuthError.emptyEmail
        
        // When
        let description = error.localizedDescription
        
        // Then
        XCTAssertEqual(description, "Email cannot be empty")
    }
    
    func testAuthError_InvalidEmail_HasCorrectDescription() {
        // Given
        let error = AuthError.invalidEmail
        
        // When
        let description = error.localizedDescription
        
        // Then
        XCTAssertEqual(description, "Please enter a valid email address")
    }
    
    func testAuthError_EmptyPassword_HasCorrectDescription() {
        // Given
        let error = AuthError.emptyPassword
        
        // When
        let description = error.localizedDescription
        
        // Then
        XCTAssertEqual(description, "Password cannot be empty")
    }
    
    func testAuthError_PasswordTooShort_HasCorrectDescription() {
        // Given
        let error = AuthError.passwordTooShort
        
        // When
        let description = error.localizedDescription
        
        // Then
        XCTAssertEqual(description, "Password must be at least 6 characters")
    }
    
    func testAuthError_InvalidCredentials_HasCorrectDescription() {
        // Given
        let error = AuthError.invalidCredentials
        
        // When
        let description = error.localizedDescription
        
        // Then
        XCTAssertEqual(description, "Invalid email or password")
    }
    
    func testAuthError_AccountLocked_HasCorrectDescription() {
        // Given
        let error = AuthError.accountLocked
        
        // When
        let description = error.localizedDescription
        
        // Then
        XCTAssertEqual(description, "Your account has been locked. Please contact support.")
    }
    
    // MARK: - Logout Tests
    
    func testLogout_ClearsTokens() async throws {
        // Given - Set some tokens first
        try TokenStore.shared.saveAccessToken("test_access_token")
        try TokenStore.shared.saveRefreshToken("test_refresh_token")
        
        // Verify tokens are saved
        XCTAssertNotNil(TokenStore.shared.getAccessToken())
        XCTAssertNotNil(TokenStore.shared.getRefreshToken())
        
        // When
        try await sut.logout()
        
        // Then
        XCTAssertNil(TokenStore.shared.getAccessToken())
        XCTAssertNil(TokenStore.shared.getRefreshToken())
    }
    
    // MARK: - User Model Tests
    
    func testUserModel_Equality() {
        // Given
        let user1 = User(id: "123", email: "test@example.com", name: "Test", profileImageURL: nil)
        let user2 = User(id: "123", email: "test@example.com", name: "Test", profileImageURL: nil)
        let user3 = User(id: "456", email: "other@example.com", name: "Other", profileImageURL: nil)
        
        // Then
        XCTAssertEqual(user1, user2)
        XCTAssertNotEqual(user1, user3)
    }
    
    func testUserModel_WithProfileImageURL() {
        // Given
        let urlString = "https://example.com/profile.jpg"
        let url = URL(string: urlString)
        
        // When
        let user = User(id: "123", email: "test@example.com", name: "Test", profileImageURL: url)
        
        // Then
        XCTAssertEqual(user.profileImageURL?.absoluteString, urlString)
    }
    
    // MARK: - DTO Tests
    
    func testLoginRequestDTO_Encoding() throws {
        // Given
        let dto = LoginRequestDTO(email: "test@example.com", password: "password123")
        let encoder = JSONEncoder()
        
        // When
        let data = try encoder.encode(dto)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        
        // Then
        XCTAssertEqual(json?["email"] as? String, "test@example.com")
        XCTAssertEqual(json?["password"] as? String, "password123")
    }
    
    func testLoginResponseDTO_Decoding() throws {
        // Given
        let json = """
        {
            "userId": "123",
            "email": "test@example.com",
            "name": "Test User",
            "profileImageUrl": "https://example.com/profile.jpg",
            "accessToken": "access_token_value",
            "refreshToken": "refresh_token_value",
            "expiresAt": "2025-12-31T23:59:59Z"
        }
        """
        let data = json.data(using: .utf8)!
        let decoder = JSONDecoder()
        
        // When
        let dto = try decoder.decode(LoginResponseDTO.self, from: data)
        
        // Then
        XCTAssertEqual(dto.userId, "123")
        XCTAssertEqual(dto.email, "test@example.com")
        XCTAssertEqual(dto.name, "Test User")
        XCTAssertEqual(dto.profileImageUrl, "https://example.com/profile.jpg")
        XCTAssertEqual(dto.accessToken, "access_token_value")
        XCTAssertEqual(dto.refreshToken, "refresh_token_value")
        XCTAssertEqual(dto.expiresAt, "2025-12-31T23:59:59Z")
    }
    
    func testLoginResponseDTO_DecodingWithOptionalFields() throws {
        // Given
        let json = """
        {
            "userId": "123",
            "email": "test@example.com",
            "accessToken": "access_token_value",
            "refreshToken": "refresh_token_value",
            "expiresAt": "2025-12-31T23:59:59Z"
        }
        """
        let data = json.data(using: .utf8)!
        let decoder = JSONDecoder()
        
        // When
        let dto = try decoder.decode(LoginResponseDTO.self, from: data)
        
        // Then
        XCTAssertEqual(dto.userId, "123")
        XCTAssertEqual(dto.email, "test@example.com")
        XCTAssertNil(dto.name)
        XCTAssertNil(dto.profileImageUrl)
    }
    
    // MARK: - Integration-like Tests (Note: These would fail without real API)
    
    func testLogin_ValidationOccursBeforeAPICall() async {
        // This test verifies that validation happens before any network call
        // Given invalid credentials that would fail validation
        let invalidEmail = "not-an-email"
        let password = "password123"
        
        // When/Then - Should fail on validation, not network
        do {
            _ = try await sut.login(email: invalidEmail, password: password)
            XCTFail("Expected validation error")
        } catch let error as AuthError {
            // Should be a validation error, not a network error
            XCTAssertEqual(error, AuthError.invalidEmail)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}
