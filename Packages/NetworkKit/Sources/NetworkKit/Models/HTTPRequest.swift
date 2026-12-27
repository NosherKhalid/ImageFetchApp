//
//  File.swift
//  NetworkKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation

/// Protocol defining an HTTP request
public protocol HTTPRequest {
    /// The path of the request (e.g., "/photos")
    var path: String { get }
    
    /// The HTTP method (GET, POST, etc.)
    var method: HTTPMethod { get }
    
    /// Optional headers for the request
    var headers: [String: String]? { get }
    
    /// Optional query parameters
    var queryParameters: [String: String]? { get }
    
    /// Optional body data for POST/PUT requests
    var body: Data? { get }
}
