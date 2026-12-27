//
//  File.swift
//  ImageServiceKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation

/// Represents an image from Unsplash API
public struct UnsplashImage: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let urls: URLs
    public let user: User
    public let description: String?
    
    public init(
        id: String,
        urls: URLs,
        user: User,
        description: String?
    ) {
        self.id = id
        self.urls = urls
        self.user = user
        self.description = description
    }
    
    public struct URLs: Codable, Equatable, Sendable {
        public let regular: String
        public let small: String
        public let thumb: String
        
        public init(regular: String, small: String, thumb: String) {
            self.regular = regular
            self.small = small
            self.thumb = thumb
        }
    }
    
    public struct User: Codable, Equatable, Sendable {
        public let name: String
        public let username: String
        
        public init(name: String, username: String) {
            self.name = name
            self.username = username
        }
    }
}
