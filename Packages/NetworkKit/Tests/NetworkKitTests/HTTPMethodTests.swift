//
//  HTTPMethodTests.swift
//  NetworkKit
//
//  Created by Nosher Khalid on 1/18/26.
//


import XCTest
@testable import NetworkKit

final class HTTPMethodTests: XCTestCase {
    
    func testHTTPMethodRawValues() {
        XCTAssertEqual(HTTPMethod.get.rawValue, "GET")
        XCTAssertEqual(HTTPMethod.post.rawValue, "POST")
        XCTAssertEqual(HTTPMethod.put.rawValue, "PUT")
        XCTAssertEqual(HTTPMethod.delete.rawValue, "DELETE")
    }
    
    func testHTTPMethodIsEquatable() {
        XCTAssertEqual(HTTPMethod.get, HTTPMethod.get)
        XCTAssertNotEqual(HTTPMethod.get, HTTPMethod.post)
    }
}
