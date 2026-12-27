//
//  File.swift
//  CoreKit
//
//  Created by Nosher Khalid on 1/11/26.
//

import Foundation

public extension String {
    
    var isValidURL: Bool {
        guard let url = URL(string: self) else { return false }
        return url.scheme != nil && url.host != nil
    }
}
