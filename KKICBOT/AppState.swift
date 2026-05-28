//
//  AppState.swift
//  KKICBOT
//
//  Created by ParkChaeHyun on 5/28/26.
//

import Foundation

struct AppState: Equatable {
    var bots: [Bot]
    var messagesByBotId: [String: [ChatMessage]]
    var typingBotIds: Set<String>

    init(
        bots: [Bot] = [],
        messagesByBotId: [String: [ChatMessage]] = [:],
        typingBotIds: Set<String> = []
    ) {
        self.bots = bots
        self.messagesByBotId = messagesByBotId
        self.typingBotIds = typingBotIds

        for bot in bots where self.messagesByBotId[bot.id] == nil {
            self.messagesByBotId[bot.id] = []
        }
    }

    func bot(id: String) -> Bot? {
        bots.first { $0.id == id }
    }

    func messages(for botId: String) -> [ChatMessage] {
        messagesByBotId[botId] ?? []
    }

    func latestBotReply(for botId: String) -> String? {
        messages(for: botId).last { !$0.isUser }?.text
    }

    func isTyping(botId: String) -> Bool {
        typingBotIds.contains(botId)
    }

    static let defaultBots: [Bot] = [
        Bot(
            id: "hunbugi",
            name: "훈부기",
            intro: "짧게 툭 던지는 랜덤 답변",
            symbolName: "bolt.fill",
            tintName: "orange",
            replies: [
                "ㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋ",
                "ㅇㅈ?",
                "wow~",
                "야무치다~",
                "케케"
            ]
        ),
        Bot(
            id: "usagi",
            name: "우사기",
            intro: "리액션 큰 랜덤 답변",
            symbolName: "sparkles",
            tintName: "pink",
            replies: [
                "ㅋㅋㅋㅋ",
                "ㄹㅇ",
                "그럴 수 있지",
                "에바야",
                "오,,"
            ]
        ),
        Bot(
            id: "gwonpyonyo",
            name: "권표뇨",
            intro: "팩폭 섞인 랜덤 답변",
            symbolName: "flame.fill",
            tintName: "green",
            replies: [
                "ㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋㅋ",
                "흠미",
                "진짜 왜 그럼",
                "그건 좀...",
                "ㄷㄷ,,"
            ]
        )
    ]
}
