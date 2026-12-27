//
//  File.swift
//  ImageServiceKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation

/// Protocol defining image service operations
public protocol ImageService: Actor {
    /// Fetches a list of images from the API
    /// - Parameters:
    ///   - page: Page number (1-indexed)
    ///   - perPage: Number of images per page
    /// - Returns: Array of UnsplashImage objects
    /// - Throws: NetworkError if the request fails
    func fetchImages(page: Int, perPage: Int) async throws -> [UnsplashImage]
    
    /// Fetches image data from a URL (with caching)
    /// - Parameter url: The URL of the image
    /// - Returns: Raw image data
    /// - Throws: NetworkError if the request fails
    func fetchImageData(url: String) async throws -> Data
}
