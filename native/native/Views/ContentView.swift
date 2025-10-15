//
//  ContentView.swift
//  native
//
//  Created by Vasile Draguta on 10/14/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List(thoughts) { thought in
                NavigationLink(destination: Text("Detail for \(thought.title)"))
                {
                    ThoughtRow(thought: thought)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Your Thoughts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {}) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .foregroundStyle(Color.blue)

                }
            }
        }
    }
}

#Preview {
    ContentView()
}
