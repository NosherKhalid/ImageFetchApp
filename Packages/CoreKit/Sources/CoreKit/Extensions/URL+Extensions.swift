//
//  File.swift
//  CoreKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation

public extension URL {
    /// Appends a query parameter to the URL
    /// - Parameters:
    ///   - name: The parameter name
    ///   - value: The parameter value
    /// - Returns: A new URL with the parameter appended, or nil if failed
    /// 
    func appendingQueryParameter(name: String, value: String) -> URL? {
        guard var components = URLComponents(url: self, resolvingAgainstBaseURL: true) else {
            return nil
        }
        
        var queryItems = components.queryItems ?? []
        queryItems.append(URLQueryItem(name: name, value: value))
        components.queryItems = queryItems
        
        return components.url
    }
}
