//
//  File.swift
//  NetworkKit
//
//  Created by Nosher Khalid on 1/18/26.
//


import Foundation
import CoreKit

/// Concrete implementation of NetworkClient using URLSession
public actor NetworkClientImpl: NetworkClient {
    
    public let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder
    
    public init(
        baseURL: URL,
        session: URLSession = .shared,
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = decoder
    }
    
    // MARK: - NetworkClient Protocol
    
    public func request<T: Decodable>(_ request: HTTPRequest) async throws -> T {
        let data = try await requestData(request)
        
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingFailed
        }
    }
    
    public func requestData(_ request: HTTPRequest) async throws -> Data {
        let urlRequest = try buildURLRequest(from: request)
        
        let (data, response) = try await session.data(for: urlRequest)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.unknown(NSError(domain: "Invalid response", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError(statusCode: httpResponse.statusCode)
        }
        
        return data
    }
    
    // MARK: - Helper Methods
    
    func buildURL(from request: HTTPRequest) -> URL? {
        guard var components = URLComponents(
            url: baseURL.appendingPathComponent(request.path),
            resolvingAgainstBaseURL: true
        ) else {
            return nil
        }
        
        if let queryParams = request.queryParameters {
            components.queryItems = queryParams.map {
                URLQueryItem(name: $0.key, value: $0.value)
            }
        }
        
        return components.url
    }
    
    func buildURLRequest(from request: HTTPRequest) throws -> URLRequest {
        guard let url = buildURL(from: request) else {
            throw NetworkError.invalidURL
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method.rawValue
        urlRequest.httpBody = request.body
        
        // Add headers
        request.headers?.forEach { key, value in
            urlRequest.setValue(value, forHTTPHeaderField: key)
        }
        
        // Add default headers if not present
        if urlRequest.value(forHTTPHeaderField: "Content-Type") == nil {
            urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        
        return urlRequest
    }
}
