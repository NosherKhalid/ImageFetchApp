//
//  URLExtensionTests.swift
//  CoreKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import XCTest
@testable import CoreKit

final class URLExtensionTests: XCTestCase {

    func testAppendingQueryParameter() {
        let baseUrl = URL(string: "https://api.unsplash.com/photos")!
        let urlWithQuery = baseUrl.appendingQueryParameter(name: "page", value: "1")
        XCTAssertEqual(urlWithQuery?.absoluteString, "https://api.unsplash.com/photos?page=1")
    }
}
