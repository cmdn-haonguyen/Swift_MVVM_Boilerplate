//
//  Endpoint.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import Foundation

struct Endpoint {
    let path: String
    let method: HTTPMethod
    var headers: [String: String] = [:]
    var queryParameters: [String: String] = [:]
    var body: Encodable?
    
    enum HTTPMethod: String {
        case get = "GET"
        case post = "POST"
        case put = "PUT"
        case delete = "DELETE"
        case patch = "PATCH"
    }
}
