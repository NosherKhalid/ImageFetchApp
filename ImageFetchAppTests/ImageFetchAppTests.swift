//
//  ImageFetchAppTests.swift
//  ImageFetchAppTests
//
//  Created by Nosher Khalid on 1/11/26.
//


import XCTest
@testable import CoreKit
@testable import NetworkKit
@testable import CacheKit
@testable import ImageServiceKit


final class ImageFetchAppTests: XCTestCase {
    
    // MARK: - CoreKit Tests
    func testCoreKitStringExtensions() {
        // Valid URLs
        XCTAssertTrue("https://api.unsplash.com".isValidURL)
        XCTAssertTrue("http://example.com/path?query=value".isValidURL)
        
        // Invalid URLs
        XCTAssertFalse("not a url".isValidURL)
        XCTAssertFalse("".isValidURL)
    }
    
    func testCoreKitURLExtensions() {
        let url = URL(string: "https://api.unsplash.com/photos")!
        let withParam = url.appendingQueryParameter(name: "page", value: "1")
        
        XCTAssertNotNil(withParam)
        XCTAssertTrue(withParam!.absoluteString.contains("page=1"))
    }
    
    func testNetworkErrorDescriptions() {
        let error = NetworkError.invalidURL
        XCTAssertFalse(error.localizedDescription.isEmpty)
        
        let serverError = NetworkError.serverError(statusCode: 404)
        XCTAssertTrue(serverError.localizedDescription.contains("404"))
    }
    
    // MARK: - NetworkKit Tests
       
       func testNetworkKitHTTPMethod() {
           XCTAssertEqual(HTTPMethod.get.rawValue, "GET")
           XCTAssertEqual(HTTPMethod.post.rawValue, "POST")
       }
       
       func testNetworkClientInitialization() async {
           let baseURL = URL(string: "https://api.unsplash.com")!
           let client = NetworkClientImpl(baseURL: baseURL)
           
           let clientBaseURL = await client.baseURL
           XCTAssertEqual(clientBaseURL, baseURL)
       }
       
       func testNetworkClientBuildsURL() async {
           struct TestRequest: HTTPRequest {
               let path: String = "/photos"
               let method: HTTPMethod = .get
               let headers: [String: String]? = nil
               let queryParameters: [String: String]? = ["page": "1"]
               let body: Data? = nil
           }
           
           let baseURL = URL(string: "https://api.unsplash.com")!
           let client = NetworkClientImpl(baseURL: baseURL)
           let request = TestRequest()
           
           let url = await client.buildURL(from: request)
           
           XCTAssertNotNil(url)
           XCTAssertTrue(url!.absoluteString.contains("photos"))
           XCTAssertTrue(url!.absoluteString.contains("page=1"))
       }
    
    // MARK: - ImageServiceKit Tests
       
       func testUnsplashImageDecoding() throws {
           let json = """
           {
               "id": "test123",
               "urls": {
                   "regular": "https://example.com/regular.jpg",
                   "small": "https://example.com/small.jpg",
                   "thumb": "https://example.com/thumb.jpg"
               },
               "user": {
                   "name": "Test User",
                   "username": "testuser"
               },
               "description": "Test description"
           }
           """.data(using: .utf8)!
           
           let decoder = JSONDecoder()
           let image = try decoder.decode(UnsplashImage.self, from: json)
           
           XCTAssertEqual(image.id, "test123")
           XCTAssertEqual(image.user.name, "Test User")
       }
       
       func testImageServiceIntegration() async throws {
           let baseURL = URL(string: "https://api.unsplash.com")!
           let networkClient = NetworkClientImpl(baseURL: baseURL)
           
           let tempDir = FileManager.default.temporaryDirectory
               .appendingPathComponent(UUID().uuidString)
           let imageCache = try ImageCache(diskCacheDirectory: tempDir)
           
           let service = ImageServiceImpl(
               networkClient: networkClient,
               imageCache: imageCache,
               clientId: "test_key"
           )
           
           // Test that service is properly initialized
           XCTAssertNotNil(service)
           
           // Cleanup
           try? FileManager.default.removeItem(at: tempDir)
       }
}
