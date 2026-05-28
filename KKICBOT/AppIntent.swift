//
//  AppIntent.swift
//  KKICBOT
//
//  Created by ParkChaeHyun on 5/28/26.
//

import Foundation

enum AppIntent {
    case sendMessage(botId: String, text: String)
    case addReply(botId: String, text: String)
    case deleteReplies(botId: String, offsets: IndexSet)
    case clearChat(botId: String)
    case finishTyping(botId: String)
}
