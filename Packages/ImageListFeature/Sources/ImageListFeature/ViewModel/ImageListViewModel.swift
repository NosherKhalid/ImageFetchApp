//
//  File.swift
//  ImageListFeature
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation
import SwiftUI
import CoreKit
import ImageServiceKit

/// ViewModel for the image list screen
@MainActor
public class ImageListViewModel: ObservableObject {
    
    // MARK: - State
    
    @Published public private(set) var state: State
    
    public struct State {
        public var images: [UnsplashImage] = []
        public var isLoading: Bool = false
        public var error: String? = nil
        public var currentPage: Int = 1
        public var hasMorePages: Bool = true
        
        public init() {}
    }
    
    // MARK: - Dependencies
    
    private let imageService: any ImageService
    private let imagesPerPage: Int = 20
    
    // MARK: - Initialization
    
    public init(imageService: any ImageService) {
        self.imageService = imageService
        self.state = State()
    }
    
    // MARK: - Public Methods
    
    /// Loads the first page of images
    public func loadImages() async {
        guard !state.isLoading else { return }
        
        state.isLoading = true
        state.error = nil
        
        do {
            let images = try await imageService.fetchImages(
                page: state.currentPage,
                perPage: imagesPerPage
            )
            
            state.images = images
            state.hasMorePages = images.count == imagesPerPage
            state.isLoading = false
        } catch {
            state.error = error.localizedDescription
            state.isLoading = false
        }
    }
    
    /// Loads the next page of images (pagination)
    public func loadMoreImages() async {
        guard !state.isLoading && state.hasMorePages else { return }
        
        state.isLoading = true
        state.error = nil
        
        let nextPage = state.currentPage + 1
        
        do {
            let newImages = try await imageService.fetchImages(
                page: nextPage,
                perPage: imagesPerPage
            )
            
            state.images.append(contentsOf: newImages)
            state.currentPage = nextPage
            state.hasMorePages = newImages.count == imagesPerPage
            state.isLoading = false
        } catch {
            state.error = error.localizedDescription
            state.isLoading = false
        }
    }
    
    /// Refreshes the image list (pull to refresh)
    public func refresh() async {
        state.currentPage = 1
        state.images = []
        state.hasMorePages = true
        await loadImages()
    }
}
