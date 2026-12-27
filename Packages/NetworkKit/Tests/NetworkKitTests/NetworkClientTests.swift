//
//  NetworkClientTests.swift
//  NetworkKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import XCTest
import CoreKit
@testable import NetworkKit

final class NetworkClientTests: XCTestCase {
    
    // MARK: - Mock Implementation for Testing
    
    struct MockRequest: HTTPRequest {
        let path: String
        let method: HTTPMethod
        let headers: [String: String]?
        let queryParameters: [String: String]?
        let body: Data?
        
        init(path: String) {
            self.path = path
            self.method = .get
            self.headers = nil
            self.queryParameters = nil
            self.body = nil
        }
    }
    
    actor MockNetworkClient: NetworkClient {
        var baseURL: URL
        var shouldSucceed: Bool
        var mockData: Data?
        var requestedURLs: [URL] = []
        
        init(baseURL: URL, shouldSucceed: Bool = true, mockData: Data? = nil) {
            self.baseURL = baseURL
            self.shouldSucceed = shouldSucceed
            self.mockData = mockData
        }
        
        func request<T: Decodable>(_ request: HTTPRequest) async throws -> T {
            // Build URL for tracking
            if let url = buildURL(from: request) {
                requestedURLs.append(url)
            }
            
            if shouldSucceed {
                if let data = mockData {
                    let decoder = JSONDecoder()
                    return try decoder.decode(T.self, from: data)
                } else {
                    throw NetworkError.noData
                }
            } else {
                throw NetworkError.serverError(statusCode: 500)
            }
        }
        
        func requestData(_ request: HTTPRequest) async throws -> Data {
            if shouldSucceed {
                return mockData ?? Data()
            } else {
                throw NetworkError.serverError(statusCode: 500)
            }
        }
        
        private func buildURL(from request: HTTPRequest) -> URL? {
            guard var components = URLComponents(url: baseURL.appendingPathComponent(request.path), resolvingAgainstBaseURL: true) else {
                return nil
            }
            
            if let queryParams = request.queryParameters {
                components.queryItems = queryParams.map { URLQueryItem(name: $0.key, value: $0.value) }
            }
            
            return components.url
        }
        
        func getRequestedURLs() -> [URL] {
            return requestedURLs
        }
    }
    
    // MARK: - Tests
    
    func testNetworkClientProtocolConformance() async throws {
        let baseURL = URL(string: "https://api.unsplash.com")!
        let client = MockNetworkClient(baseURL: baseURL)
        
        // Test that baseURL is accessible
        let clientBaseURL = await client.baseURL
        XCTAssertEqual(clientBaseURL, baseURL)
    }
    
    func testNetworkClientSuccessfulRequest() async throws {
        struct TestResponse: Codable {
            let id: String
            let name: String
        }
        
        let mockResponse = TestResponse(id: "123", name: "Test")
        let mockData = try JSONEncoder().encode(mockResponse)
        
        let baseURL = URL(string: "https://api.unsplash.com")!
        let client = MockNetworkClient(baseURL: baseURL, shouldSucceed: true, mockData: mockData)
        
        let request = MockRequest(path: "/photos")
        let response: TestResponse = try await client.request(request)
        
        XCTAssertEqual(response.id, "123")
        XCTAssertEqual(response.name, "Test")
    }
    
    func testNetworkClientFailedRequest() async throws {
        let baseURL = URL(string: "https://api.unsplash.com")!
        let client = MockNetworkClient(baseURL: baseURL, shouldSucceed: false)
        
        let request = MockRequest(path: "/photos")
        
        do {
            let _: String = try await client.request(request)
            XCTFail("Should have thrown an error")
        } catch let error as NetworkError {
            XCTAssertEqual(error, NetworkError.serverError(statusCode: 500))
        }
    }
    
    func testNetworkClientDataRequest() async throws {
        let mockData = "test data".data(using: .utf8)!
        let baseURL = URL(string: "https://api.unsplash.com")!
        let client = MockNetworkClient(baseURL: baseURL, shouldSucceed: true, mockData: mockData)
        
        let request = MockRequest(path: "/image.jpg")
        let data = try await client.requestData(request)
        
        XCTAssertEqual(data, mockData)
    }
}

