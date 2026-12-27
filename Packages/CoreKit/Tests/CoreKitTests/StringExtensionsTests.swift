//
//  File.swift
//  CoreKit
//
//  Created by Nosher Khalid on 1/11/26.
//

import Foundation
import XCTest

@testable import CoreKit

final class StringExtensionsTests: XCTestCase {
    
    func testValidURLWithHTTPS() {
        let url = "https://api.unsplash.com"
        XCTAssertTrue(url.isValidURL, "HTTPS URL should be valid")
    }
    
    func testValidURLWithHTTP() {
        let url = "http://api.unsplash.com"
        XCTAssertTrue(url.isValidURL, "HTTP URL should be valid")
    }
    
    func testInvalidURLWithoutScheme() {
        let url = "unsplash.com"
        XCTAssertFalse(url.isValidURL, "URL without a scheme should be invalid")
    }
    
    func testInvalidURLWithoutHost() {
        let url = "https://"
        XCTAssertFalse(url.isValidURL, "URL without host should be invalid")
    }
    
    func testInvalidURLWithSpaces() {
        let url = "https://api unsplash.com"
        XCTAssertFalse(url.isValidURL, "URL with spaces should be invalid")
    }
    
    func testEmptyString() {
        let url = ""
        XCTAssertFalse(url.isValidURL, "Empty string should be invalid")
    }
    
    func testInvalidCharacters() {
        let url = "not a url at all"
        XCTAssertFalse(url.isValidURL, "Plain text should be invalid")
    }
    
    func testURLWithPath() {
        let url = "https://api.unsplash.com/photos"
        XCTAssertTrue(url.isValidURL, "URL with path should be valid")
    }
    
    func testURLWithQueryParameters() {
        let url = "https://api.unsplash.com/photos?page=1&per_page=10"
        XCTAssertTrue(url.isValidURL, "URL with query parameters should be valid")
    }
}
