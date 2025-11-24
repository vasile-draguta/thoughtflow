//
//  Edit.swift
//  native
//
//  Created by Vasile Draguta on 10/15/25.
//

import SwiftUI

struct Edit: View {
    let thought: Thought

    var body: some View {
        ThoughtForm(thought: thought)
    }
}

#Preview {
    NavigationStack {
        Edit(
            thought: Thought(
                id: UUID(),
                timestamp: Date(),
                title: "Sample Title",
                content: "Sample content here",
                mood: "Happy",
                topic: "Life",
                intensity: 4
            )
        )
        .environmentObject(ThoughtRepository.preview)
    }
}
