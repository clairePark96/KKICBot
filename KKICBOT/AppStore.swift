//
//  AppStore.swift
//  KKICBOT
//
//  Created by ParkChaeHyun on 5/28/26.
//

import Foundation
import Combine

@MainActor
final class AppStore: ObservableObject {
    @Published private(set) var state: AppState {
        didSet { persistIfNeeded(oldValue: oldValue) }
    }

    private let botsKey = "kkicbot.bots"
    private let messagesKey = "kkicbot.messages"

    init() {
        let bots: [Bot] = Self.load(AppState.defaultBots, key: botsKey)
        let messages: [String: [ChatMessage]] = Self.load([:], key: messagesKey)
        state = AppState(bots: bots, messagesByBotId: messages)
    }

    func send(_ intent: AppIntent) {
        reduce(intent)
    }

    private func reduce(_ intent: AppIntent) {
        switch intent {
        case let .sendMessage(botId, text):
            sendMessage(text, botId: botId)

        case let .addReply(botId, text):
            addReply(text, botId: botId)

        case let .deleteReplies(botId, offsets):
            deleteReplies(at: offsets, botId: botId)

        case let .clearChat(botId):
            state.messagesByBotId[botId] = []

        case let .finishTyping(botId):
            finishTyping(botId: botId)
        }
    }

    private func sendMessage(_ text: String, botId: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        append(ChatMessage(id: UUID(), botId: botId, isUser: true, text: trimmed, createdAt: Date()))
        state.typingBotIds.insert(botId)

        Task { @MainActor [weak self] in
            let delay = UInt64.random(in: 2_000_000_000...3_000_000_000)
            try? await Task.sleep(nanoseconds: delay)
            self?.send(.finishTyping(botId: botId))
        }
    }

    private func addReply(_ text: String, botId: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let index = state.bots.firstIndex(where: { $0.id == botId }) else { return }
        state.bots[index].replies.insert(trimmed, at: 0)
    }

    private func deleteReplies(at offsets: IndexSet, botId: String) {
        guard let index = state.bots.firstIndex(where: { $0.id == botId }) else { return }
        for offset in offsets.sorted(by: >) {
            state.bots[index].replies.remove(at: offset)
        }
    }

    private func finishTyping(botId: String) {
        let replies = state.bot(id: botId)?.replies ?? []
        let latestReply = state.latestBotReply(for: botId)
        let candidates = replies.count > 1 ? replies.filter { $0 != latestReply } : replies
        let reply = candidates.randomElement() ?? "아직 저장된 대답이 없어"

        state.typingBotIds.remove(botId)
        append(ChatMessage(id: UUID(), botId: botId, isUser: false, text: reply, createdAt: Date()))
    }

    private func append(_ message: ChatMessage) {
        state.messagesByBotId[message.botId, default: []].append(message)
    }

    private func persistIfNeeded(oldValue: AppState) {
        if oldValue.bots != state.bots {
            Self.save(state.bots, key: botsKey)
        }

        if oldValue.messagesByBotId != state.messagesByBotId {
            Self.save(state.messagesByBotId, key: messagesKey)
        }
    }

    private static func load<Value: Decodable>(_ fallback: Value, key: String) -> Value {
        guard let data = UserDefaults.standard.data(forKey: key),
              let value = try? JSONDecoder().decode(Value.self, from: data) else {
            return fallback
        }
        return value
    }

    private static func save<Value: Encodable>(_ value: Value, key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
