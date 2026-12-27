//
//  File.swift
//  CoreKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation

/// Common network errors used across the application
public enum NetworkError: Error, Equatable {
    case invalidURL
    case noData
    case decodingFailed
    case serverError(statusCode: Int)
    case unknown(Error)
    
    public var localizedDescription: String {
        switch self {
        case .invalidURL:
            return "The URL provided is invalid"
        case .noData:
            return "No data received from server"
        case .decodingFailed:
            return "Failed to decode response"
        case .serverError(let statusCode):
            return "Server error with status code: \(statusCode)"
        case .unknown(let error):
            return "An unknown error occurred: \(error.localizedDescription)"
        }
    }
    
    public static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL),
             (.noData, .noData),
             (.decodingFailed, .decodingFailed):
            return true
        case (.serverError(let lhsCode), .serverError(let rhsCode)):
            return lhsCode == rhsCode
        case (.unknown, .unknown):
            // Unknown errors are not comparable
            return false
        default:
            return false
        }
    }
}

