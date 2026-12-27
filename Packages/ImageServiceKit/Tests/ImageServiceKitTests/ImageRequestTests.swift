//
//  ImageRequestTests.swift
//  ImageServiceKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import XCTest
import NetworkKit
@testable import ImageServiceKit

final class ImageRequestTests: XCTestCase {
    
    func testListImagesRequest() {
        let request = ImageRequest.list(page: 1, perPage: 10, clientId: "test_client_id")
        
        XCTAssertEqual(request.path, "/photos")
        XCTAssertEqual(request.method, .get)
        XCTAssertEqual(request.queryParameters?["page"], "1")
        XCTAssertEqual(request.queryParameters?["per_page"], "10")
        XCTAssertNil(request.body)
    }
    
    func testListImagesRequestWithDifferentPage() {
        let request = ImageRequest.list(page: 5, perPage: 20, clientId: "test_client_id")
        
        XCTAssertEqual(request.queryParameters?["page"], "5")
        XCTAssertEqual(request.queryParameters?["per_page"], "20")
    }
    
    func testListImagesRequestWithDefaultPerPage() {
        let request = ImageRequest.list(page: 1, perPage: 10, clientId: "test_client_id")
        
        XCTAssertNotNil(request.queryParameters?["per_page"])
    }
    
    func testImageRequestIncludesClientId() {
        let clientId = "test_client_id"
        let request = ImageRequest.list(page: 1, perPage: 10, clientId: clientId)
        
        XCTAssertEqual(request.queryParameters?["client_id"], clientId)
    }
    
    func testImageRequestUsesGetMethod() {
        let request = ImageRequest.list(page: 1, perPage: 10, clientId: "test_client_id")
        
        XCTAssertEqual(request.method, .get)
    }
    
    func testImageRequestHasCorrectPath() {
        let request = ImageRequest.list(page: 1, perPage: 10, clientId: "test_client_id")
        
        XCTAssertTrue(request.path.contains("photos"))
    }
}
