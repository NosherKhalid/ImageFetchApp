//
//  File.swift
//  NetworkKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation

/// HTTP methods supported by the network client
public enum HTTPMethod: String, Equatable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}
