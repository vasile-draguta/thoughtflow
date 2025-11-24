//
//  Create.swift
//  native
//
//  Created by Vasile Draguta on 10/15/25.
//

import SwiftUI

struct Create: View {
    var body: some View {
        ThoughtForm()
    }
}

#Preview {
    NavigationStack {
        Create()
            .environmentObject(ThoughtRepository.preview)
    }
}
