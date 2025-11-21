//
//  LoginResponseDTO.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import Foundation

struct LoginResponseDTO: Decodable {
    let userId: String
    let email: String
    let name: String?
    let profileImageUrl: String?
    let accessToken: String
    let refreshToken: String
    let expiresAt: String
}
