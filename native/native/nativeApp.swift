//
//  nativeApp.swift
//  native
//
//  Created by Vasile Draguta on 10/14/25.
//

import SwiftUI

@main
struct nativeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(ModelData())
        }
    }
}
