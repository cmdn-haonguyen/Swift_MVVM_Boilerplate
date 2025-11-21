//
//  User.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import Foundation

struct User: Identifiable, Equatable {
    let id: String
    let email: String
    let name: String?
    let profileImageURL: URL?
}
