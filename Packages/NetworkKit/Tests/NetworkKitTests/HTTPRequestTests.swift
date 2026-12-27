//
//  HTTPRequestTests.swift
//  NetworkKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import XCTest
import CoreKit
@testable import NetworkKit

final class HTTPRequestTests: XCTestCase {
    
    // Test request that conforms to HTTPRequest
    struct TestRequest: HTTPRequest {
        let path: String
        let method: HTTPMethod
        let headers: [String: String]?
        let queryParameters: [String: String]?
        let body: Data?
        
        init(
            path: String,
            method: HTTPMethod = .get,
            headers: [String: String]? = nil,
            queryParameters: [String: String]? = nil,
            body: Data? = nil
        ) {
            self.path = path
            self.method = method
            self.headers = headers
            self.queryParameters = queryParameters
            self.body = body
        }
    }
    
    func testHTTPRequestWithPath() {
        let request = TestRequest(path: "/photos")
        
        XCTAssertEqual(request.path, "/photos")
        XCTAssertEqual(request.method, .get)
        XCTAssertNil(request.headers)
        XCTAssertNil(request.queryParameters)
        XCTAssertNil(request.body)
    }
    
    func testHTTPRequestWithAllProperties() {
        let bodyData = "test".data(using: .utf8)
        let request = TestRequest(
            path: "/photos",
            method: .post,
            headers: ["Authorization": "Bearer token"],
            queryParameters: ["page": "1"],
            body: bodyData
        )
        
        XCTAssertEqual(request.path, "/photos")
        XCTAssertEqual(request.method, .post)
        XCTAssertEqual(request.headers?["Authorization"], "Bearer token")
        XCTAssertEqual(request.queryParameters?["page"], "1")
        XCTAssertEqual(request.body, bodyData)
    }
    
    func testHTTPRequestWithMultipleHeaders() {
        let request = TestRequest(
            path: "/photos",
            headers: [
                "Content-Type": "application/json",
                "Authorization": "Bearer token"
            ]
        )
        
        XCTAssertEqual(request.headers?.count, 2)
        XCTAssertEqual(request.headers?["Content-Type"], "application/json")
    }
    
    func testHTTPRequestWithMultipleQueryParameters() {
        let request = TestRequest(
            path: "/photos",
            queryParameters: [
                "page": "1",
                "per_page": "10",
                "order_by": "latest"
            ]
        )
        
        XCTAssertEqual(request.queryParameters?.count, 3)
        XCTAssertEqual(request.queryParameters?["per_page"], "10")
    }
}

