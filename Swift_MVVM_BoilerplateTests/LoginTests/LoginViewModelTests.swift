//
//  LoginViewModelTests.swift
//  Swift_MVVM_BoilerplateTests
//
//  Created by GitHub Copilot on 21/11/2025.
//

import XCTest
import Combine
@testable import Swift_MVVM_Boilerplate

@MainActor
final class LoginViewModelTests: XCTestCase {
    
    private var sut: LoginViewModel!
    private var mockService: MockAuthService!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockService = MockAuthService()
        sut = LoginViewModel(service: mockService)
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        sut = nil
        mockService = nil
        cancellables = nil
        super.tearDown()
    }
    
    // MARK: - Validation Tests
    
    func testIsFormValid_WithValidEmailAndPassword_ReturnsTrue() {
        // Given
        sut.email = "test@example.com"
        sut.password = "password123"
        
        // When
        let isValid = sut.isFormValid
        
        // Then
        XCTAssertTrue(isValid)
    }
    
    func testIsFormValid_WithEmptyEmail_ReturnsFalse() {
        // Given
        sut.email = ""
        sut.password = "password123"
        
        // When
        let isValid = sut.isFormValid
        
        // Then
        XCTAssertFalse(isValid)
    }
    
    func testIsFormValid_WithInvalidEmail_ReturnsFalse() {
        // Given
        sut.email = "invalid-email"
        sut.password = "password123"
        
        // When
        let isValid = sut.isFormValid
        
        // Then
        XCTAssertFalse(isValid)
    }
    
    func testIsFormValid_WithShortPassword_ReturnsFalse() {
        // Given
        sut.email = "test@example.com"
        sut.password = "12345"
        
        // When
        let isValid = sut.isFormValid
        
        // Then
        XCTAssertFalse(isValid)
    }
    
    func testEmailErrorMessage_WithValidEmail_ReturnsNil() {
        // Given
        sut.email = "test@example.com"
        
        // When
        let errorMessage = sut.emailErrorMessage
        
        // Then
        XCTAssertNil(errorMessage)
    }
    
    func testEmailErrorMessage_WithInvalidEmail_ReturnsError() {
        // Given
        sut.email = "invalid"
        
        // When
        let errorMessage = sut.emailErrorMessage
        
        // Then
        XCTAssertEqual(errorMessage, "Invalid email format")
    }
    
    func testPasswordErrorMessage_WithValidPassword_ReturnsNil() {
        // Given
        sut.password = "password123"
        
        // When
        let errorMessage = sut.passwordErrorMessage
        
        // Then
        XCTAssertNil(errorMessage)
    }
    
    func testPasswordErrorMessage_WithShortPassword_ReturnsError() {
        // Given
        sut.password = "12345"
        
        // When
        let errorMessage = sut.passwordErrorMessage
        
        // Then
        XCTAssertEqual(errorMessage, "Password must be at least 6 characters")
    }
    
    // MARK: - Login Success Tests
    
    func testLogin_WithValidCredentials_CallsServiceAndSetsSuccess() async {
        // Given
        let expectedUser = User(id: "123", email: "test@example.com", name: "Test", profileImageURL: nil)
        mockService.loginResult = .success(expectedUser)
        sut.email = "test@example.com"
        sut.password = "password123"
        
        let expectation = XCTestExpectation(description: "Login success")
        sut.$isLoginSuccessful
            .dropFirst()
            .sink { isSuccessful in
                if isSuccessful {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        // When
        await sut.login()
        
        // Then
        await fulfillment(of: [expectation], timeout: 1.0)
        XCTAssertEqual(mockService.loginCallCount, 1)
        XCTAssertEqual(mockService.lastEmail, "test@example.com")
        XCTAssertEqual(mockService.lastPassword, "password123")
        XCTAssertTrue(sut.isLoginSuccessful)
        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }
    
    // MARK: - Login Failure Tests
    
    func testLogin_WithInvalidCredentials_SetsErrorMessage() async {
        // Given
        mockService.loginResult = .failure(AuthError.invalidCredentials)
        sut.email = "test@example.com"
        sut.password = "wrongpassword"
        
        let expectation = XCTestExpectation(description: "Login failure")
        sut.$errorMessage
            .dropFirst()
            .sink { errorMessage in
                if errorMessage != nil {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        // When
        await sut.login()
        
        // Then
        await fulfillment(of: [expectation], timeout: 1.0)
        XCTAssertEqual(mockService.loginCallCount, 1)
        XCTAssertFalse(sut.isLoginSuccessful)
        XCTAssertNotNil(sut.errorMessage)
        XCTAssertEqual(sut.errorMessage, AuthError.invalidCredentials.localizedDescription)
        XCTAssertFalse(sut.isLoading)
    }
    
    func testLogin_WithAccountLocked_SetsErrorMessage() async {
        // Given
        mockService.loginResult = .failure(AuthError.accountLocked)
        sut.email = "test@example.com"
        sut.password = "password123"
        
        // When
        await sut.login()
        
        // Then
        XCTAssertEqual(mockService.loginCallCount, 1)
        XCTAssertFalse(sut.isLoginSuccessful)
        XCTAssertEqual(sut.errorMessage, AuthError.accountLocked.localizedDescription)
    }
    
    // MARK: - Loading State Tests
    
    func testLogin_SetsLoadingStateDuringRequest() async {
        // Given
        let expectedUser = User(id: "123", email: "test@example.com", name: "Test", profileImageURL: nil)
        mockService.loginResult = .success(expectedUser)
        sut.email = "test@example.com"
        sut.password = "password123"
        
        var loadingStates: [Bool] = []
        let expectation = XCTestExpectation(description: "Loading states")
        
        sut.$isLoading
            .sink { isLoading in
                loadingStates.append(isLoading)
                if loadingStates.count >= 2 {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        // When
        await sut.login()
        
        // Then
        await fulfillment(of: [expectation], timeout: 1.0)
        XCTAssertEqual(loadingStates.first, false) // Initial state
        XCTAssertTrue(loadingStates.contains(true)) // Loading state was set to true
        XCTAssertFalse(sut.isLoading) // Final state is false
    }
    
    // MARK: - Clear Error Tests
    
    func testClearError_RemovesErrorMessage() {
        // Given
        sut.email = "test@example.com"
        sut.password = "password123"
        
        // Manually set error message using property
        // Note: Since errorMessage is private(set), we simulate by triggering a failed login
        Task {
            mockService.loginResult = .failure(AuthError.invalidCredentials)
            await sut.login()
            
            // When
            sut.clearError()
            
            // Then
            XCTAssertNil(sut.errorMessage)
        }
    }
    
    // MARK: - Edge Cases
    
    func testLogin_WithNetworkError_SetsErrorMessage() async {
        // Given
        let networkError = NSError(domain: "Network", code: -1009, userInfo: nil)
        mockService.loginResult = .failure(AuthError.network(networkError))
        sut.email = "test@example.com"
        sut.password = "password123"
        
        // When
        await sut.login()
        
        // Then
        XCTAssertNotNil(sut.errorMessage)
        XCTAssertTrue(sut.errorMessage?.contains("Network error") ?? false)
    }
    
    func testIsFormValid_UpdatesWhenEmailChanges() {
        // Given
        sut.password = "password123"
        
        // When - invalid email
        sut.email = "invalid"
        XCTAssertFalse(sut.isFormValid)
        
        // When - valid email
        sut.email = "test@example.com"
        XCTAssertTrue(sut.isFormValid)
    }
    
    func testIsFormValid_UpdatesWhenPasswordChanges() {
        // Given
        sut.email = "test@example.com"
        
        // When - short password
        sut.password = "12345"
        XCTAssertFalse(sut.isFormValid)
        
        // When - valid password
        sut.password = "password123"
        XCTAssertTrue(sut.isFormValid)
    }
}
