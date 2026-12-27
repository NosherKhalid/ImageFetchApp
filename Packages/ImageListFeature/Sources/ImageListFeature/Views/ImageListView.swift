//
//  SwiftUIView.swift
//  ImageListFeature
//
//  Created by Nosher Khalid on 1/31/26.
//

import SwiftUI
import ImageServiceKit

public struct ImageListView: View {
    
    @StateObject private var viewModel: ImageListViewModel
    
    public init(viewModel: ImageListViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    public var body: some View {
        NavigationView {
            Group {
                if viewModel.state.isLoading && viewModel.state.images.isEmpty {
                    loadingView
                } else if let error = viewModel.state.error, viewModel.state.images.isEmpty {
                    errorView(error)
                } else {
                    imageGridView
                }
            }
            .navigationTitle("Images")
            .refreshable {
                await viewModel.refresh()
            }
        }
        .task {
            await viewModel.loadImages()
        }
    }
    
    // MARK: - Subviews
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Loading images...")
                .foregroundColor(.secondary)
        }
    }
    
    private func errorView(_ error: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.red)
            
            Text("Error")
                .font(.headline)
            
            Text(error)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Retry") {
                Task {
                    await viewModel.loadImages()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
    
    private var imageGridView: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8)
                ],
                spacing: 8
            ) {
                ForEach(viewModel.state.images) { image in
                    ImageGridCell(image: image)
                        .onAppear {
                            // Load more when reaching the last item
                            if image.id == viewModel.state.images.last?.id {
                                Task {
                                    await viewModel.loadMoreImages()
                                }
                            }
                        }
                }
                
                if viewModel.state.isLoading && !viewModel.state.images.isEmpty {
                    if #available(iOS 16.0, *) {
                        ProgressView()
                            .gridCellColumns(2)
                            .padding()
                    } else {
                        // For iOS 15, span across grid manually
                        HStack {
                            Spacer()
                            ProgressView()
                                .padding()
                            Spacer()
                        }
                    }
                }
            }
            .padding(8)
        }
    }
}

// MARK: - Image Grid Cell

struct ImageGridCell: View {
    let image: UnsplashImage
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            AsyncImage(url: URL(string: image.urls.small)) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .overlay {
                            ProgressView()
                        }
                        .frame(height: 200)
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: 200)
                        .clipped()
                case .failure:
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .overlay {
                            Image(systemName: "photo")
                                .foregroundColor(.gray)
                        }
                        .frame(height: 200)
                @unknown default:
                    EmptyView()
                }
            }
            .frame(height: 200)
            .cornerRadius(8)
            
            Text(image.user.name)
                .font(.caption)
                .lineLimit(1)
            
            if let description = image.description {
                Text(description)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    let mockService = MockImageServiceForPreview()
    let viewModel = ImageListViewModel(imageService: mockService)
    return ImageListView(viewModel: viewModel)
}

// Mock service for preview
actor MockImageServiceForPreview: ImageService {
    func fetchImages(page: Int, perPage: Int) async throws -> [UnsplashImage] {
        return [
            UnsplashImage(
                id: "1",
                urls: UnsplashImage.URLs(
                    regular: "https://images.unsplash.com/photo-1",
                    small: "https://images.unsplash.com/photo-1?w=400",
                    thumb: "https://images.unsplash.com/photo-1?w=200"
                ),
                user: UnsplashImage.User(name: "John Doe", username: "johndoe"),
                description: "A beautiful landscape"
            ),
            UnsplashImage(
                id: "2",
                urls: UnsplashImage.URLs(
                    regular: "https://images.unsplash.com/photo-2",
                    small: "https://images.unsplash.com/photo-2?w=400",
                    thumb: "https://images.unsplash.com/photo-2?w=200"
                ),
                user: UnsplashImage.User(name: "Jane Smith", username: "janesmith"),
                description: "City at night"
            )
        ]
    }
    
    func fetchImageData(url: String) async throws -> Data {
        return Data()
    }
}
