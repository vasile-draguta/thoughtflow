//
//  nativeApp.swift
//  native
//
//  Created by Vasile Draguta on 10/14/25.
//

import SwiftUI

@main
struct nativeApp: App {
    @StateObject private var thoughtRepository = ThoughtRepository()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(thoughtRepository)
        }
    }
}
