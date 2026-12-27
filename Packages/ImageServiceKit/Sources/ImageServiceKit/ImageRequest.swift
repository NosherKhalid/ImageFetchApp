//
//  File.swift
//  ImageServiceKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation
import NetworkKit

/// Concrete HTTP requests for image operations
public enum ImageRequest: HTTPRequest {
    case list(page: Int, perPage: Int, clientId: String)
    
    public var path: String {
        switch self {
        case .list:
            return "/photos"
        }
    }
    
    public var method: HTTPMethod {
        switch self {
        case .list:
            return .get
        }
    }
    
    public var headers: [String: String]? {
        return nil
    }
    
    public var queryParameters: [String: String]? {
        switch self {
        case .list(let page, let perPage, let clientId):
            return [
                "page": "\(page)",
                "per_page": "\(perPage)",
                "client_id": clientId
            ]
        }
    }
    
    public var body: Data? {
        return nil
    }
}
