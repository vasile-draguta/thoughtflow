//
//  Thought.swift
//  native
//
//  Created by Vasile Draguta on 10/15/25.
//

import Foundation

struct Thought: Hashable, Codable, Identifiable {
    var id: String
    var timestamp: Date
    var title: String
    var content: String
    var mood: String
    var topic: String
    var intensity: Int
}
