//
//  ImageListViewModelTests.swift
//  ImageListFeature
//
//  Created by Nosher Khalid on 1/18/26.
//

import XCTest
import CoreKit
@testable import ImageListFeature
@testable import ImageServiceKit

final class ImageListViewModelTests: XCTestCase {
    
    // MARK: - Mock Image Service
    
    actor MockImageService: ImageService {
        var images: [UnsplashImage] = []
        var imageData: [String: Data] = [:]
        var shouldFailFetchImages: Bool = false
        var shouldFailFetchImageData: Bool = false
        var fetchImagesCallCount: Int = 0
        
        func fetchImages(page: Int, perPage: Int) async throws -> [UnsplashImage] {
            fetchImagesCallCount += 1
            
            if shouldFailFetchImages {
                throw NetworkError.serverError(statusCode: 500)
            }
            
            return images
        }
        
        func fetchImageData(url: String) async throws -> Data {
            if shouldFailFetchImageData {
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
        
        func setShouldFailFetchImages(_ shouldFail: Bool) {
            self.shouldFailFetchImages = shouldFail
        }
    }
    
    // MARK: - Tests
    
    @MainActor
    func testViewModelInitialState() async {
        let mockService = MockImageService()
        let viewModel = ImageListViewModel(imageService: mockService)
        
        let state = viewModel.state
        
        XCTAssertTrue(state.images.isEmpty)
        XCTAssertFalse(state.isLoading)
        XCTAssertNil(state.error)
        XCTAssertEqual(state.currentPage, 1)
    }
    
    @MainActor
    func testViewModelLoadImages() async throws {
        let mockService = MockImageService()
        
        let mockImages = [
            UnsplashImage(
                id: "1",
                urls: UnsplashImage.URLs(regular: "url1", small: "small1", thumb: "thumb1"),
                user: UnsplashImage.User(name: "User 1", username: "user1"),
                description: "Image 1"
            ),
            UnsplashImage(
                id: "2",
                urls: UnsplashImage.URLs(regular: "url2", small: "small2", thumb: "thumb2"),
                user: UnsplashImage.User(name: "User 2", username: "user2"),
                description: "Image 2"
            )
        ]
        
        await mockService.setMockImages(mockImages)
        
        let viewModel = ImageListViewModel(imageService: mockService)
        
        await viewModel.loadImages()
        
        let state = viewModel.state
        XCTAssertEqual(state.images.count, 2)
        XCTAssertEqual(state.images[0].id, "1")
        XCTAssertEqual(state.images[1].id, "2")
        XCTAssertFalse(state.isLoading)
        XCTAssertNil(state.error)
    }
    
    @MainActor
    func testViewModelLoadingState() async {
        let mockService = MockImageService()
        await mockService.setMockImages([])
        
        let viewModel = ImageListViewModel(imageService: mockService)
        
        // Start loading
        Task {
            await viewModel.loadImages()
        }
        
        // Give it a tiny moment to start
        try? await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
        
        // Should eventually finish loading
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        let state = viewModel.state
        XCTAssertFalse(state.isLoading)
    }
    
    @MainActor
    func testViewModelHandlesError() async {
        let mockService = MockImageService()
        await mockService.setShouldFailFetchImages(true)
        
        let viewModel = ImageListViewModel(imageService: mockService)
        
        await viewModel.loadImages()
        
        let state = viewModel.state
        XCTAssertNotNil(state.error)
        XCTAssertFalse(state.isLoading)
        XCTAssertTrue(state.images.isEmpty)
    }
    
//    @MainActor
//    func testViewModelPagination() async {
//        let mockService = MockImageService()
//        
//        // First page
//        let firstPageImages = [
//            UnsplashImage(
//                id: "1",
//                urls: UnsplashImage.URLs(regular: "url1", small: "small1", thumb: "thumb1"),
//                user: UnsplashImage.User(name: "User 1", username: "user1"),
//                description: nil
//            )
//        ]
//        
//        await mockService.setMockImages(firstPageImages)
//        
//        let viewModel = ImageListViewModel(imageService: mockService)
//        
//        // Load first page
//        await viewModel.loadImages()
//        
//        var state = viewModel.state
//        XCTAssertEqual(state.images.count, 1)
//        XCTAssertEqual(state.currentPage, 1)
//        
//        // Prepare second page - only the NEW images for page 2
//        let secondPageImages = [
//            UnsplashImage(
//                id: "2",
//                urls: UnsplashImage.URLs(regular: "url2", small: "small2", thumb: "thumb2"),
//                user: UnsplashImage.User(name: "User 2", username: "user2"),
//                description: nil
//            )
//        ]
//        
//        // Set mock to return only the second page images
//        await mockService.setMockImages(secondPageImages)
//        
//        // Load next page
//        await viewModel.loadMoreImages()
//        
//        state = viewModel.state
//        XCTAssertEqual(state.images.count, 2)
//        XCTAssertEqual(state.currentPage, 2)
//        XCTAssertEqual(state.images[0].id, "1")
//        XCTAssertEqual(state.images[1].id, "2")
//    }
    
    @MainActor
    func testViewModelRefresh() async {
        let mockService = MockImageService()
        
        let initialImages = [
            UnsplashImage(
                id: "1",
                urls: UnsplashImage.URLs(regular: "url1", small: "small1", thumb: "thumb1"),
                user: UnsplashImage.User(name: "User 1", username: "user1"),
                description: nil
            )
        ]
        
        await mockService.setMockImages(initialImages)
        
        let viewModel = ImageListViewModel(imageService: mockService)
        await viewModel.loadImages()
        
        var state = viewModel.state
        XCTAssertEqual(state.images.count, 1)
        
        // Prepare new data for refresh
        let refreshedImages = [
            UnsplashImage(
                id: "2",
                urls: UnsplashImage.URLs(regular: "url2", small: "small2", thumb: "thumb2"),
                user: UnsplashImage.User(name: "User 2", username: "user2"),
                description: nil
            ),
            UnsplashImage(
                id: "3",
                urls: UnsplashImage.URLs(regular: "url3", small: "small3", thumb: "thumb3"),
                user: UnsplashImage.User(name: "User 3", username: "user3"),
                description: nil
            )
        ]
        
        await mockService.setMockImages(refreshedImages)
        
        // Refresh
        await viewModel.refresh()
        
        state = viewModel.state
        XCTAssertEqual(state.images.count, 2)
        XCTAssertEqual(state.currentPage, 1)
        XCTAssertEqual(state.images[0].id, "2")
    }
    
    @MainActor
    func testViewModelDoesNotLoadIfAlreadyLoading() async {
        let mockService = MockImageService()
        await mockService.setMockImages([])
        
        let viewModel = ImageListViewModel(imageService: mockService)
        
        // Start first load
        Task {
            await viewModel.loadImages()
        }
        
        // Try to load again immediately
        Task {
            await viewModel.loadImages()
        }
        
        // Wait for completion
        try? await Task.sleep(nanoseconds: 200_000_000) // 0.2 seconds
        
        let callCount = await mockService.fetchImagesCallCount
        XCTAssertEqual(callCount, 1, "Should only call fetch once when already loading")
    }
}

