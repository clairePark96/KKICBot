//
//  Models.swift
//  KKICBOT
//
//  Created by ParkChaeHyun on 5/28/26.
//

import Foundation

struct Bot: Identifiable, Codable, Equatable {
    let id: String
    var name: String
    var intro: String
    var symbolName: String
    var tintName: String
    var replies: [String]
}

struct ChatMessage: Identifiable, Codable, Equatable {
    let id: UUID
    let botId: String
    let isUser: Bool
    let text: String
    let createdAt: Date
}
