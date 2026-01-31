//
//  ContentView.swift
//  ImageFetchApp
//
//  Created by Nosher Khalid on 1/31/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var appCoordinator = AppCoordinator()
    
    var body: some View {
        appCoordinator.start()
    }
}

#Preview {
    ContentView()
}
