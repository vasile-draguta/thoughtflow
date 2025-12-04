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
