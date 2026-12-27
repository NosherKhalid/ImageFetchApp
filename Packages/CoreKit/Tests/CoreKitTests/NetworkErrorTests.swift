//
//  NetworkErrorTests.swift
//  CoreKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import XCTest

import XCTest
@testable import CoreKit

final class NetworkErrorTests: XCTestCase {
    
    func testNetworkErrorHasCorrectDescriptions() {
        XCTAssertEqual(
            NetworkError.invalidURL.localizedDescription,
            "The URL provided is invalid"
        )
        
        XCTAssertEqual(
            NetworkError.noData.localizedDescription,
            "No data received from server"
        )
        
        XCTAssertEqual(
            NetworkError.decodingFailed.localizedDescription,
            "Failed to decode response"
        )
    }
    
    func testServerErrorContainsStatusCode() {
        let error = NetworkError.serverError(statusCode: 404)
        XCTAssertEqual(
            error.localizedDescription,
            "Server error with status code: 404"
        )
    }
    
    func testNetworkErrorIsEquatable() {
        XCTAssertEqual(NetworkError.invalidURL, NetworkError.invalidURL)
        XCTAssertEqual(NetworkError.noData, NetworkError.noData)
        XCTAssertNotEqual(NetworkError.invalidURL, NetworkError.noData)
        
        XCTAssertEqual(
            NetworkError.serverError(statusCode: 404),
            NetworkError.serverError(statusCode: 404)
        )
        XCTAssertNotEqual(
            NetworkError.serverError(statusCode: 404),
            NetworkError.serverError(statusCode: 500)
        )
    }
}
