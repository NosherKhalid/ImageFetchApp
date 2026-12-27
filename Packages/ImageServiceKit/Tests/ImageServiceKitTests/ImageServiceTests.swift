//
//  ImageServiceTests.swift
//  ImageServiceKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import XCTest
import CoreKit
import NetworkKit
import CacheKit
@testable import ImageServiceKit

final class ImageServiceTests: XCTestCase {
    
    // MARK: - Mock Implementation
    
    actor MockImageService: ImageService {
        var images: [UnsplashImage] = []
        var imageData: [String: Data] = [:]
        var shouldFail: Bool = false
        
        init(shouldFail: Bool = false) {
            self.shouldFail = shouldFail
        }
        
        func fetchImages(page: Int, perPage: Int) async throws -> [UnsplashImage] {
            if shouldFail {
                throw NetworkError.serverError(statusCode: 500)
            }
            return images
        }
        
        func fetchImageData(url: String) async throws -> Data {
            if shouldFail {
                throw NetworkError.noData
            }
            
            guard let data = imageData[url] else {
                throw NetworkError.noData
            }
            
            return data
        }
        
        func setMockImages(_ images: [UnsplashImage]) {
            self.images = images
        }
        
        func setMockImageData(url: String, data: Data) {
            self.imageData[url] = data
        }
    }
    
    // MARK: - Tests
    
    func testImageServiceFetchImages() async throws {
        let mockService = MockImageService()
        
        let mockImages = [
            UnsplashImage(
                id: "1",
                urls: UnsplashImage.URLs(
                    regular: "url1",
                    small: "url1-small",
                    thumb: "url1-thumb"
                ),
                user: UnsplashImage.User(name: "User 1", username: "user1"),
                description: "Image 1"
            ),
            UnsplashImage(
                id: "2",
                urls: UnsplashImage.URLs(
                    regular: "url2",
                    small: "url2-small",
                    thumb: "url2-thumb"
                ),
                user: UnsplashImage.User(name: "User 2", username: "user2"),
                description: "Image 2"
            )
        ]
        
        await mockService.setMockImages(mockImages)
        
        let images = try await mockService.fetchImages(page: 1, perPage: 10)
        
        XCTAssertEqual(images.count, 2)
        XCTAssertEqual(images[0].id, "1")
        XCTAssertEqual(images[1].id, "2")
    }
    
    func testImageServiceFetchImageData() async throws {
        let mockService = MockImageService()
        let testData = Data([1, 2, 3, 4, 5])
        
        await mockService.setMockImageData(url: "https://example.com/image.jpg", data: testData)
        
        let data = try await mockService.fetchImageData(url: "https://example.com/image.jpg")
        
        XCTAssertEqual(data, testData)
    }
    
    func testImageServiceHandlesError() async {
        let mockService = MockImageService(shouldFail: true)
        
        do {
            _ = try await mockService.fetchImages(page: 1, perPage: 10)
            XCTFail("Should throw error")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }
    
    func testImageServiceFetchImageDataThrowsForMissingURL() async {
        let mockService = MockImageService()
        
        do {
            _ = try await mockService.fetchImageData(url: "https://nonexistent.com/image.jpg")
            XCTFail("Should throw error")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }
}


