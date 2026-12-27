//
//  File.swift
//  ImageListFeature
//
//  Created by Nosher Khalid on 1/31/26.
//

import Foundation

import SwiftUI
import ImageServiceKit

/// Coordinator for ImageList feature navigation
public class ImageListCoordinator: ObservableObject {
    
    private let imageService: any ImageService
    
    public init(imageService: any ImageService) {
        self.imageService = imageService
    }
    
    /// Creates the root view for this feature
    @MainActor
    public func start() -> some View {
        let viewModel = ImageListViewModel(imageService: imageService)
        return ImageListView(viewModel: viewModel)
    }
    
    /// Called when an image is selected (for future navigation to detail)
    public func didSelectImage(_ image: UnsplashImage) {
        // TODO: Navigate to ImageDetailFeature
        print("Selected image: \(image.id)")
    }
}
