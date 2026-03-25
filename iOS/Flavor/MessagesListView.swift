import SwiftUI

struct MessagesListView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.conversations) { conversation in
                    NavigationLink(value: conversation.id) {
                        ConversationRow(conversation: conversation)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Messages")
            .navigationDestination(for: String.self) { conversationId in
                if let conversation = store.conversations.first(where: { $0.id == conversationId }) {
                    ConversationView(conversation: conversation)
                }
            }
        }
    }
}

// MARK: - Conversation Row

struct ConversationRow: View {
    let conversation: Conversation

    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            Text(conversation.participant.avatarEmoji)
                .font(.system(size: 22))
                .frame(width: 48, height: 48)
                .background(Color(.systemGray5))
                .clipShape(Circle())

            // Content
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(conversation.participant.displayName)
                        .font(.system(size: 15, weight: .semibold))

                    Spacer()

                    if let last = conversation.lastMessage {
                        Text(last.sentAt.timeAgoDisplay)
                            .font(.system(size: 12))
                            .foregroundStyle(.tertiary)
                    }
                }

                HStack {
                    if let last = conversation.lastMessage {
                        Text(last.content)
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }

                    Spacer()

                    if conversation.unreadCount > 0 {
                        Text("\(conversation.unreadCount)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 20, height: 20)
                            .background(Color(hex: "007AFF"))
                            .clipShape(Circle())
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Conversation View

struct ConversationView: View {
    @Environment(AppStore.self) private var store
    let conversation: Conversation
    @State private var newMessage = ""

    var body: some View {
        VStack(spacing: 0) {
            // Messages
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(conversation.messages) { message in
                        MessageBubbleView(
                            message: message,
                            isFromCurrentUser: message.senderId == store.currentUser.id,
                            participant: conversation.participant
                        )
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }

            // Input bar
            HStack(spacing: 10) {
                TextField("Write a message...", text: $newMessage)
                    .font(.system(size: 15))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color(.systemGray6))
                    .clipShape(Capsule())

                Button {
                    guard !newMessage.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                    store.sendMessage(to: conversation.participant.id, content: newMessage)
                    newMessage = ""
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(
                            newMessage.trimmingCharacters(in: .whitespaces).isEmpty
                                ? Color(.systemGray4)
                                : Color(hex: "007AFF")
                        )
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemBackground))
        }
        .navigationTitle(conversation.participant.displayName)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Message Bubble

struct MessageBubbleView: View {
    let message: Message
    let isFromCurrentUser: Bool
    let participant: User

    var body: some View {
        HStack {
            if isFromCurrentUser { Spacer(minLength: 60) }

            VStack(alignment: isFromCurrentUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(.system(size: 15))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        isFromCurrentUser
                            ? Color(hex: "007AFF")
                            : Color(.systemGray5)
                    )
                    .foregroundStyle(isFromCurrentUser ? .white : .primary)
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                Text(message.sentAt.timeAgoDisplay)
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal, 4)
            }

            if !isFromCurrentUser { Spacer(minLength: 60) }
        }
    }
}
