//
//  File.swift
//  ImageServiceKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation
import CoreKit
import NetworkKit
import CacheKit

/// Concrete implementation of ImageService
public actor ImageServiceImpl: ImageService {
    
    private let networkClient: any NetworkClient
    private let imageCache: ImageCache
    private let clientId: String
    
    public init(
        networkClient: any NetworkClient,
        imageCache: ImageCache,
        clientId: String
    ) {
        self.networkClient = networkClient
        self.imageCache = imageCache
        self.clientId = clientId
    }
    
    // MARK: - ImageService Protocol
    
    public func fetchImages(page: Int, perPage: Int) async throws -> [UnsplashImage] {
        let request = ImageRequest.list(
            page: page,
            perPage: perPage,
            clientId: clientId
        )
        
        let images: [UnsplashImage] = try await networkClient.request(request)
        return images
    }
    
    public func fetchImageData(url: String) async throws -> Data {
        // Check cache first
        if let cachedData = await imageCache.get(url) {
            return cachedData
        }
        
        // Fetch from network
        guard url.isValidURL else {
            throw NetworkError.invalidURL
        }
        
        let data = try await fetchFromNetwork(url: url)
        
        // Cache for future use
        await imageCache.set(url, value: data)
        
        return data
    }
    
    // MARK: - Private Helpers
    
    private func fetchFromNetwork(url: String) async throws -> Data {
        guard let imageURL = URL(string: url) else {
            throw NetworkError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: imageURL)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError(statusCode: (response as? HTTPURLResponse)?.statusCode ?? -1)
        }
        
        return data
    }
}
