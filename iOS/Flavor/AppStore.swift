import Foundation
import Observation
import SwiftUI

enum AppTheme: String, CaseIterable {
    case system, light, dark

    var label: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

@Observable
final class AppStore {
    var categories: [Category] = MockData.categories
    var topics: [Topic] = MockData.topics
    var conversations: [Conversation] = MockData.conversations
    var currentUser: User = MockData.currentUser
    var theme: AppTheme = .system

    func entries(for topicId: String) -> [Entry] {
        if let cached = entryCache[topicId] {
            return cached
        }
        let entries = MockData.entries(for: topicId)
        entryCache[topicId] = entries
        return entries
    }

    func addTopic(title: String, categoryId: String, firstEntryContent: String) {
        let topic = Topic(
            id: "t\(topics.count + 1)-\(UUID().uuidString.prefix(4))",
            title: title.lowercased(),
            categoryId: categoryId,
            createdBy: currentUser,
            createdAt: Date(),
            entryCount: 1,
            lastEntryAt: Date(),
            isTrending: false,
            viewCount: 0
        )
        let entry = Entry(
            id: "e-new-\(UUID().uuidString.prefix(4))",
            topicId: topic.id,
            author: currentUser,
            content: firstEntryContent,
            createdAt: Date(),
            upvotes: 0,
            downvotes: 0,
            isFavorited: false
        )
        topics.insert(topic, at: 0)
        entryCache[topic.id] = [entry]

        if let idx = categories.firstIndex(where: { $0.id == categoryId }) {
            categories[idx].topicCount += 1
        }
    }

    func addEntry(topicId: String, content: String) {
        let entry = Entry(
            id: "e-new-\(UUID().uuidString.prefix(4))",
            topicId: topicId,
            author: currentUser,
            content: content,
            createdAt: Date(),
            upvotes: 0,
            downvotes: 0,
            isFavorited: false
        )
        var existing = entries(for: topicId)
        existing.append(entry)
        entryCache[topicId] = existing

        if let idx = topics.firstIndex(where: { $0.id == topicId }) {
            topics[idx].entryCount += 1
            topics[idx].lastEntryAt = Date()
        }
    }

    func toggleVote(entryId: String, topicId: String, isUpvote: Bool) {
        guard var entries = entryCache[topicId],
              let idx = entries.firstIndex(where: { $0.id == entryId }) else { return }

        let current = entries[idx].userVote

        if isUpvote {
            if current == .upvoted {
                // Undo upvote
                entries[idx].upvotes -= 1
                entries[idx].userVote = .none
            } else {
                // Remove existing downvote if any
                if current == .downvoted {
                    entries[idx].downvotes -= 1
                }
                entries[idx].upvotes += 1
                entries[idx].userVote = .upvoted
            }
        } else {
            if current == .downvoted {
                // Undo downvote
                entries[idx].downvotes -= 1
                entries[idx].userVote = .none
            } else {
                // Remove existing upvote if any
                if current == .upvoted {
                    entries[idx].upvotes -= 1
                }
                entries[idx].downvotes += 1
                entries[idx].userVote = .downvoted
            }
        }

        entryCache[topicId] = entries
    }

    func toggleFavorite(entryId: String, topicId: String) {
        guard var entries = entryCache[topicId],
              let idx = entries.firstIndex(where: { $0.id == entryId }) else { return }
        entries[idx].isFavorited.toggle()
        entryCache[topicId] = entries
    }

    func sendMessage(to userId: String, content: String) {
        let message = Message(
            id: "m-\(UUID().uuidString.prefix(4))",
            senderId: currentUser.id,
            receiverId: userId,
            content: content,
            sentAt: Date(),
            isRead: true
        )
        if let idx = conversations.firstIndex(where: { $0.participant.id == userId }) {
            var msgs = conversations[idx].messages
            msgs.append(message)
            conversations[idx] = Conversation(id: conversations[idx].id, participant: conversations[idx].participant, messages: msgs)
        }
    }

    func updateProfilePhoto(_ data: Data?) {
        currentUser.profilePhotoData = data
    }

    func category(for id: String) -> Category? {
        categories.first { $0.id == id }
    }

    func trendingTopics() -> [Topic] {
        topics.sorted { $0.entryCount > $1.entryCount }
    }

    func topics(for categoryId: String) -> [Topic] {
        topics.filter { $0.categoryId == categoryId }
    }

    // MARK: - Private

    private var entryCache: [String: [Entry]] = [:]
}
