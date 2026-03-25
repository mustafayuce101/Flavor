import Foundation

// MARK: - User

struct User: Identifiable, Hashable {
    let id: String
    let username: String
    let displayName: String
    let avatarEmoji: String
    let joinDate: Date
    var topicCount: Int
    var entryCount: Int
    var favoriteCount: Int
    var bio: String
    var profilePhotoData: Data?

    static func == (lhs: User, rhs: User) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - Category

struct Category: Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
    let colorHex: String
    var topicCount: Int
}

// MARK: - Topic

struct Topic: Identifiable {
    let id: String
    let title: String
    let categoryId: String
    let createdBy: User
    let createdAt: Date
    var entryCount: Int
    var lastEntryAt: Date
    var isTrending: Bool
    var viewCount: Int
}

// MARK: - Entry

enum VoteState {
    case none, upvoted, downvoted
}

struct Entry: Identifiable {
    let id: String
    let topicId: String
    let author: User
    let content: String
    let createdAt: Date
    var upvotes: Int
    var downvotes: Int
    var isFavorited: Bool
    var userVote: VoteState = .none
}

// MARK: - Message

struct Message: Identifiable {
    let id: String
    let senderId: String
    let receiverId: String
    let content: String
    let sentAt: Date
    var isRead: Bool
}

// MARK: - Conversation

struct Conversation: Identifiable {
    let id: String
    let participant: User
    let messages: [Message]
    var lastMessage: Message? { messages.last }
    var unreadCount: Int {
        messages.filter { !$0.isRead && $0.senderId == participant.id }.count
    }
}
