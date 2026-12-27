//
//  UnsplashImageTests.swift
//  ImageServiceKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import XCTest
@testable import ImageServiceKit

final class UnsplashImageTests: XCTestCase {
    
    func testUnsplashImageDecoding() throws {
        let json = """
        {
            "id": "abc123",
            "urls": {
                "regular": "https://images.unsplash.com/photo-123?w=1080",
                "small": "https://images.unsplash.com/photo-123?w=400",
                "thumb": "https://images.unsplash.com/photo-123?w=200"
            },
            "user": {
                "name": "John Doe",
                "username": "johndoe"
            },
            "description": "A beautiful landscape"
        }
        """.data(using: .utf8)!
        
        let decoder = JSONDecoder()
        let image = try decoder.decode(UnsplashImage.self, from: json)
        
        XCTAssertEqual(image.id, "abc123")
        XCTAssertEqual(image.urls.regular, "https://images.unsplash.com/photo-123?w=1080")
        XCTAssertEqual(image.urls.small, "https://images.unsplash.com/photo-123?w=400")
        XCTAssertEqual(image.urls.thumb, "https://images.unsplash.com/photo-123?w=200")
        XCTAssertEqual(image.user.name, "John Doe")
        XCTAssertEqual(image.user.username, "johndoe")
        XCTAssertEqual(image.description, "A beautiful landscape")
    }
    
    func testUnsplashImageWithNullDescription() throws {
        let json = """
        {
            "id": "abc123",
            "urls": {
                "regular": "https://images.unsplash.com/photo-123?w=1080",
                "small": "https://images.unsplash.com/photo-123?w=400",
                "thumb": "https://images.unsplash.com/photo-123?w=200"
            },
            "user": {
                "name": "John Doe",
                "username": "johndoe"
            },
            "description": null
        }
        """.data(using: .utf8)!
        
        let decoder = JSONDecoder()
        let image = try decoder.decode(UnsplashImage.self, from: json)
        
        XCTAssertNil(image.description)
    }
    
    func testUnsplashImageArrayDecoding() throws {
        let json = """
        [
            {
                "id": "1",
                "urls": {
                    "regular": "https://url1.com",
                    "small": "https://url1-small.com",
                    "thumb": "https://url1-thumb.com"
                },
                "user": {
                    "name": "User 1",
                    "username": "user1"
                },
                "description": "Image 1"
            },
            {
                "id": "2",
                "urls": {
                    "regular": "https://url2.com",
                    "small": "https://url2-small.com",
                    "thumb": "https://url2-thumb.com"
                },
                "user": {
                    "name": "User 2",
                    "username": "user2"
                },
                "description": null
            }
        ]
        """.data(using: .utf8)!
        
        let decoder = JSONDecoder()
        let images = try decoder.decode([UnsplashImage].self, from: json)
        
        XCTAssertEqual(images.count, 2)
        XCTAssertEqual(images[0].id, "1")
        XCTAssertEqual(images[1].id, "2")
        XCTAssertEqual(images[0].description, "Image 1")
        XCTAssertNil(images[1].description)
    }
    
    func testUnsplashImageIsEquatable() {
        let image1 = UnsplashImage(
            id: "123",
            urls: UnsplashImage.URLs(
                regular: "url1",
                small: "url2",
                thumb: "url3"
            ),
            user: UnsplashImage.User(name: "John", username: "john"),
            description: "Test"
        )
        
        let image2 = UnsplashImage(
            id: "123",
            urls: UnsplashImage.URLs(
                regular: "url1",
                small: "url2",
                thumb: "url3"
            ),
            user: UnsplashImage.User(name: "John", username: "john"),
            description: "Test"
        )
        
        let image3 = UnsplashImage(
            id: "456",
            urls: UnsplashImage.URLs(
                regular: "url1",
                small: "url2",
                thumb: "url3"
            ),
            user: UnsplashImage.User(name: "Jane", username: "jane"),
            description: "Different"
        )
        
        XCTAssertEqual(image1, image2)
        XCTAssertNotEqual(image1, image3)
    }
}

