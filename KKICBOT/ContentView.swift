//
//  ContentView.swift
//  KKICBOT
//
//  Created by ParkChaeHyun on 5/28/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var store = AppStore()

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundGradient()

                List {
                    Section {
                        ForEach(store.state.bots) { bot in
                            NavigationLink {
                                ChatView(botId: bot.id)
                                    .environmentObject(store)
                            } label: {
                                BotRow(
                                    bot: bot,
                                    subtitle: store.state.latestBotReply(for: bot.id) ?? bot.intro,
                                    messageCount: store.state.messages(for: bot.id).count
                                )
                            }
                            .listRowBackground(Color.clear)
                        }
                    } header: {
                        Text("친구봇")
                    } footer: {
                        Text("사용자가 어떤 말을 보내도 봇마다 저장된 대답 중 하나가 랜덤으로 나옵니다.")
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.clear)
            }
            .navigationTitle("KKICBOT")
        }
    }
}

struct AppBackgroundGradient: View {
    var body: some View {
        RadialGradient(
            colors: [
                Color(red: 0.84, green: 0.94, blue: 1.0),
                Color(red: 0.92, green: 0.98, blue: 1.0),
                Color(red: 0.96, green: 0.98, blue: 1.0)
            ],
            center: .center,
            startRadius: 40,
            endRadius: 520
        )
        .ignoresSafeArea()
    }
}

struct BotRow: View {
    let bot: Bot
    let subtitle: String
    let messageCount: Int

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(bot.tint.opacity(0.18))
                Image(systemName: bot.symbolName)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(bot.tint)
            }
            .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 4) {
                Text(bot.name)
                    .font(.headline)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            if messageCount > 0 {
                Text("\(messageCount)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.secondary.opacity(0.12), in: Capsule())
            }
        }
        .padding(.vertical, 6)
    }
}

struct ChatView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: AppStore

    let botId: String

    @State private var draft = ""
    @State private var isReplySheetPresented = false

    private var bot: Bot {
        store.state.bot(id: botId) ?? Bot(id: botId, name: "봇", intro: "", symbolName: "bubble.left.fill", tintName: "blue", replies: [])
    }

    private var messages: [ChatMessage] {
        store.state.messages(for: botId)
    }

    private var isTyping: Bool {
        store.state.isTyping(botId: botId)
    }

    var body: some View {
        ZStack {
            AppBackgroundGradient()

            VStack(spacing: 0) {
                ChatHeaderView(
                    bot: bot,
                    onBack: { dismiss() },
                    onManageReplies: { isReplySheetPresented = true },
                    onClearChat: { store.send(.clearChat(botId: botId)) },
                    canClearChat: !messages.isEmpty
                )
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 8)

                if messages.isEmpty && !isTyping {
                    EmptyChatView(bot: bot)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(messages) { message in
                                    MessageBubble(message: message, tint: bot.tint)
                                        .id(message.id)
                                }

                                if isTyping {
                                    TypingBubble(tint: bot.tint)
                                        .id("typing-\(botId)")
                                }
                            }
                            .padding(.horizontal, 18)
                            .padding(.top, 12)
                            .padding(.bottom, 18)
                        }
                        .scrollIndicators(.hidden)
                        .onChange(of: messages.count) { _, _ in
                            scrollToBottom(proxy)
                        }
                        .onChange(of: isTyping) { _, _ in
                            scrollToBottom(proxy)
                        }
                    }
                }

                ChatInputBar(
                    draft: $draft,
                    onAddReply: { isReplySheetPresented = true },
                    onSend: send
                )
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 12)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $isReplySheetPresented) {
            ReplyListView(botId: botId)
                .environmentObject(store)
        }
    }

    private func send() {
        let text = draft
        draft = ""
        store.send(.sendMessage(botId: botId, text: text))
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        withAnimation(.easeOut(duration: 0.2)) {
            if isTyping {
                proxy.scrollTo("typing-\(botId)", anchor: .bottom)
            } else if let last = messages.last {
                proxy.scrollTo(last.id, anchor: .bottom)
            }
        }
    }
}

struct ChatHeaderView: View {
    let bot: Bot
    let onBack: () -> Void
    let onManageReplies: () -> Void
    let onClearChat: () -> Void
    let canClearChat: Bool

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.primary)
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.78), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.85), lineWidth: 1))
            }

            Spacer()

            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.84))
                    Image(systemName: bot.symbolName)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(bot.tint)
                }
                .frame(width: 48, height: 48)

                VStack(spacing: 2) {
                    Text(bot.name)
                        .font(.headline.weight(.bold))
                    Text("랜덤 답변 모드")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Menu {
                Button(action: onManageReplies) {
                    Label("대답 관리", systemImage: "text.badge.plus")
                }

                Button(role: .destructive, action: onClearChat) {
                    Label("채팅 지우기", systemImage: "trash")
                }
                .disabled(!canClearChat)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.primary)
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.78), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.85), lineWidth: 1))
            }
        }
    }
}

struct ChatInputBar: View {
    @Binding var draft: String

    let onAddReply: () -> Void
    let onSend: () -> Void

    private var canSend: Bool {
        !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onAddReply) {
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.primary)
                    .frame(width: 50, height: 50)
                    .background(.white.opacity(0.92), in: Circle())
            }

            HStack(spacing: 10) {
                TextField("메시지 입력...", text: $draft, axis: .vertical)
                    .font(.subheadline)
                    .lineLimit(1...4)
                    .submitLabel(.send)
                    .onSubmit {
                        if canSend {
                            onSend()
                        }
                    }

                Button(action: onSend) {
                    Image(systemName: canSend ? "paperplane.fill" : "waveform")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(canSend ? .white : .secondary)
                        .frame(width: 34, height: 34)
                        .background(canSend ? Color.primary : Color.clear, in: Circle())
                }
                .disabled(!canSend)
            }
            .padding(.leading, 16)
            .padding(.trailing, 8)
            .padding(.vertical, 8)
            .frame(minHeight: 50)
            .background(.white.opacity(0.92), in: Capsule())
        }
    }
}

struct EmptyChatView: View {
    let bot: Bot

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(.white.opacity(0.82))
                Image(systemName: bot.symbolName)
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(bot.tint)
            }
            .frame(width: 84, height: 84)

            VStack(spacing: 6) {
                Text(bot.name)
                    .font(.title2.weight(.bold))
                Text("아무 말이나 보내면 저장된 대답이 랜덤으로 나와요.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(28)
    }
}

struct MessageBubble: View {
    let message: ChatMessage
    let tint: Color

    var body: some View {
        HStack {
            if message.isUser {
                Spacer(minLength: 48)
            }

            Text(message.text)
                .font(.body)
                .foregroundStyle(.primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(message.isUser ? .white.opacity(0.96) : .white.opacity(0.72), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(message.isUser ? tint.opacity(0.22) : .white.opacity(0.65), lineWidth: 1)
                )

            if !message.isUser {
                Spacer(minLength: 48)
            }
        }
    }
}

struct TypingBubble: View {
    let tint: Color

    @State private var activeDot = 0

    var body: some View {
        HStack {
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(tint.opacity(activeDot == index ? 0.95 : 0.35))
                        .frame(width: 7, height: 7)
                        .scaleEffect(activeDot == index ? 1.15 : 0.9)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(.white.opacity(0.65), lineWidth: 1)
            )

            Spacer(minLength: 48)
        }
        .animation(.easeInOut(duration: 0.18), value: activeDot)
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 420_000_000)
                activeDot = (activeDot + 1) % 3
            }
        }
    }
}

struct ReplyListView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: AppStore

    let botId: String

    @State private var newReply = ""

    private var bot: Bot {
        store.state.bot(id: botId) ?? Bot(id: botId, name: "봇", intro: "", symbolName: "bubble.left.fill", tintName: "blue", replies: [])
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 10) {
                        TextField("추가할 대답", text: $newReply, axis: .vertical)
                            .lineLimit(1...3)

                        Button {
                            store.send(.addReply(botId: botId, text: newReply))
                            newReply = ""
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                        }
                        .disabled(newReply.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                } header: {
                    Text("새 대답")
                }

                Section {
                    ForEach(bot.replies, id: \.self) { reply in
                        Text(reply)
                    }
                    .onDelete { offsets in
                        store.send(.deleteReplies(botId: botId, offsets: offsets))
                    }
                } header: {
                    Text("저장된 대답 \(bot.replies.count)개")
                } footer: {
                    Text("채팅에서는 이 목록 중 하나가 랜덤으로 선택됩니다.")
                }
            }
            .navigationTitle("\(bot.name) 대답")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("닫기") {
                        dismiss()
                    }
                }
            }
        }
    }
}
