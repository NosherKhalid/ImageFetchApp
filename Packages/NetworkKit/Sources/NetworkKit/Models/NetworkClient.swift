//
//  File.swift
//  NetworkKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation

/// Protocol defining a network client
@available(macOS 12.0, iOS 15.0, watchOS 8.0, tvOS 15.0, visionOS 1.0, *)
public protocol NetworkClient: Actor {
    /// Base URL for all requests
    var baseURL: URL { get }
    
    /// Performs a network request and decodes the response
    /// - Parameter request: The HTTP request to perform
    /// - Returns: The decoded response of type T
    /// - Throws: NetworkError if the request fails
    func request<T: Decodable>(_ request: HTTPRequest) async throws -> T
    
    /// Performs a network request and returns raw data
    /// - Parameter request: The HTTP request to perform
    /// - Returns: The raw response data
    /// - Throws: NetworkError if the request fails
    func requestData(_ request: HTTPRequest) async throws -> Data
}
