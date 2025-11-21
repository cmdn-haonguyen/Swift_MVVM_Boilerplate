//
//  AnyEncodable.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import Foundation

/// Helper to encode any Encodable type
struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void
    
    init(_ wrapped: Encodable) {
        _encode = wrapped.encode
    }
    
    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}
