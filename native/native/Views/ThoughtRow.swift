//
//  ThoughtRow.swift
//  native
//
//  Created by Vasile Draguta on 10/15/25.
//

import SwiftUI

struct ThoughtRow: View {
    var thought: Thought

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(thought.title)
                .font(.headline.bold())
                .lineLimit(1)

            Text(thought.content)
                .font(.subheadline)
                .foregroundStyle(.gray)
                .opacity(0.8)
                .lineLimit(1)
                .truncationMode(.tail)
            Text(thought.timestamp, style: .date)
                .font(Font.caption.smallCaps())
        }

    }
}
