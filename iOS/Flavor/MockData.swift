import Foundation

enum MockData {

    // MARK: - Users

    static let currentUser = User(
        id: "u1",
        username: "alexcoder",
        displayName: "Alex Rivera",
        avatarEmoji: "🧑‍💻",
        joinDate: date(2024, 3, 15),
        topicCount: 12,
        entryCount: 87,
        favoriteCount: 34,
        bio: "Software engineer and coffee enthusiast. Love discussing tech, design, and the future of AI."
    )

    static let users: [User] = [
        currentUser,
        User(id: "u2", username: "bookworm_sara", displayName: "Sara Chen", avatarEmoji: "📚",
             joinDate: date(2024, 1, 10), topicCount: 24, entryCount: 156, favoriteCount: 89,
             bio: "Literature teacher by day, avid reader by night."),
        User(id: "u3", username: "marco_adventures", displayName: "Marco Rossi", avatarEmoji: "🌍",
             joinDate: date(2024, 6, 22), topicCount: 8, entryCount: 45, favoriteCount: 12,
             bio: "Travel photographer. 47 countries and counting."),
        User(id: "u4", username: "dev_priya", displayName: "Priya Sharma", avatarEmoji: "⚡",
             joinDate: date(2024, 2, 5), topicCount: 31, entryCount: 210, favoriteCount: 67,
             bio: "Full-stack developer. Opinions on everything tech."),
        User(id: "u5", username: "chef_jordan", displayName: "Jordan Blake", avatarEmoji: "👨‍🍳",
             joinDate: date(2024, 8, 1), topicCount: 15, entryCount: 92, favoriteCount: 41,
             bio: "Professional chef. Food is art, and I have opinions about it."),
        User(id: "u6", username: "astro_nina", displayName: "Nina Kovacs", avatarEmoji: "🔭",
             joinDate: date(2024, 4, 18), topicCount: 19, entryCount: 134, favoriteCount: 78,
             bio: "Astrophysics PhD candidate. Making space accessible."),
    ]

    // MARK: - Categories

    static let categories: [Category] = [
        Category(id: "c1", name: "Technology", icon: "laptopcomputer", colorHex: "007AFF", topicCount: 142),
        Category(id: "c2", name: "Science", icon: "atom", colorHex: "FF9500", topicCount: 89),
        Category(id: "c3", name: "Culture", icon: "theatermasks", colorHex: "AF52DE", topicCount: 67),
        Category(id: "c4", name: "Food", icon: "fork.knife", colorHex: "FF3B30", topicCount: 53),
        Category(id: "c5", name: "Travel", icon: "airplane", colorHex: "34C759", topicCount: 41),
        Category(id: "c6", name: "Books", icon: "book", colorHex: "5856D6", topicCount: 78),
        Category(id: "c7", name: "Music", icon: "music.note", colorHex: "FF2D55", topicCount: 36),
        Category(id: "c8", name: "Sports", icon: "sportscourt", colorHex: "00C7BE", topicCount: 62),
    ]

    // MARK: - Topics

    static let topics: [Topic] = [
        Topic(id: "t1", title: "the mass adoption of AI coding assistants",
              categoryId: "c1", createdBy: users[3], createdAt: date(2026, 3, 18),
              entryCount: 47, lastEntryAt: hoursAgo(1), isTrending: true, viewCount: 2340),
        Topic(id: "t2", title: "why vinyl records are making a comeback",
              categoryId: "c7", createdBy: users[1], createdAt: date(2026, 3, 15),
              entryCount: 23, lastEntryAt: hoursAgo(3), isTrending: true, viewCount: 1120),
        Topic(id: "t3", title: "best street food cities in southeast asia",
              categoryId: "c5", createdBy: users[2], createdAt: date(2026, 3, 10),
              entryCount: 38, lastEntryAt: hoursAgo(2), isTrending: false, viewCount: 890),
        Topic(id: "t4", title: "the sourdough obsession that never died",
              categoryId: "c4", createdBy: users[4], createdAt: date(2026, 3, 12),
              entryCount: 19, lastEntryAt: hoursAgo(5), isTrending: false, viewCount: 560),
        Topic(id: "t5", title: "dark matter experiments and what they mean for physics",
              categoryId: "c2", createdBy: users[5], createdAt: date(2026, 3, 19),
              entryCount: 31, lastEntryAt: hoursAgo(1), isTrending: true, viewCount: 1780),
        Topic(id: "t6", title: "novels that changed your worldview",
              categoryId: "c6", createdBy: users[1], createdAt: date(2026, 3, 8),
              entryCount: 54, lastEntryAt: hoursAgo(4), isTrending: true, viewCount: 3210),
        Topic(id: "t7", title: "remote work is killing office culture and that is fine",
              categoryId: "c3", createdBy: users[0], createdAt: date(2026, 3, 14),
              entryCount: 42, lastEntryAt: hoursAgo(2), isTrending: false, viewCount: 1950),
        Topic(id: "t8", title: "the future of electric vehicles in developing countries",
              categoryId: "c1", createdBy: users[3], createdAt: date(2026, 3, 20),
              entryCount: 16, lastEntryAt: hoursAgo(6), isTrending: false, viewCount: 430),
        Topic(id: "t9", title: "underrated hiking trails in europe",
              categoryId: "c5", createdBy: users[2], createdAt: date(2026, 3, 16),
              entryCount: 27, lastEntryAt: hoursAgo(8), isTrending: false, viewCount: 670),
        Topic(id: "t10", title: "is modern art really art",
              categoryId: "c3", createdBy: users[5], createdAt: date(2026, 3, 11),
              entryCount: 63, lastEntryAt: hoursAgo(1), isTrending: true, viewCount: 4120),
    ]

    // MARK: - Entries (for topic t1: AI coding assistants)

    static let entriesForTopic1: [Entry] = [
        Entry(id: "e1", topicId: "t1", author: users[3], content:
            "I have been using Copilot and Claude for about a year now, and honestly my workflow has completely changed. I write code faster, but more importantly I think about problems differently. Instead of googling stack overflow, I describe what I want and iterate. The question is not whether these tools are useful. The question is what happens to junior developers who never learn to struggle through problems on their own.",
              createdAt: date(2026, 3, 18), upvotes: 34, downvotes: 3, isFavorited: true),
        Entry(id: "e2", topicId: "t1", author: users[0], content:
            "I teach a bootcamp and I can already see the difference. Students who rely too heavily on AI assistants struggle when they need to debug something the AI gets wrong. But students who use AI as a learning tool, asking it to explain concepts rather than just write code, they actually learn faster than previous cohorts. The tool is not the problem. The approach is.",
              createdAt: date(2026, 3, 18), upvotes: 21, downvotes: 1, isFavorited: false),
        Entry(id: "e3", topicId: "t1", author: users[5], content:
            "From a scientific computing perspective, AI assistants are incredible for boilerplate but dangerous for algorithms. I had Claude write a perfectly clean implementation of a numerical method that was subtly wrong in a way that would have taken weeks to catch in production. Trust but verify, always.",
              createdAt: date(2026, 3, 19), upvotes: 45, downvotes: 2, isFavorited: true),
        Entry(id: "e4", topicId: "t1", author: users[1], content:
            "I am not a developer but I used Claude to build a small tool for my classroom that tracks reading progress. Took me a weekend. That would have been impossible before. Whatever the debates about professional developers, the democratization of coding is real and it matters.",
              createdAt: date(2026, 3, 19), upvotes: 18, downvotes: 0, isFavorited: false),
        Entry(id: "e5", topicId: "t1", author: users[4], content:
            "Hot take: in five years, not using an AI coding assistant will be like not using an IDE. It will just be how programming works. The resistance reminds me of people who refused to use autocomplete.",
              createdAt: date(2026, 3, 20), upvotes: 29, downvotes: 8, isFavorited: false),
    ]

    // MARK: - Entries (for topic t6: novels that changed your worldview)

    static let entriesForTopic6: [Entry] = [
        Entry(id: "e10", topicId: "t6", author: users[1], content:
            "I will start. One Hundred Years of Solitude by Garcia Marquez. I read it at 19 and it completely broke my understanding of what a novel could be. Time is not linear, history repeats, and somehow a family saga became a meditation on the entire human condition. Nothing was the same after that book.",
              createdAt: date(2026, 3, 8), upvotes: 42, downvotes: 1, isFavorited: true),
        Entry(id: "e11", topicId: "t6", author: users[5], content:
            "Siddhartha by Herman Hesse. Short, simple, and it rewired my brain. The idea that wisdom cannot be taught, only experienced, changed how I approach learning entirely. I re-read it every few years and get something new each time.",
              createdAt: date(2026, 3, 9), upvotes: 31, downvotes: 0, isFavorited: false),
        Entry(id: "e12", topicId: "t6", author: users[2], content:
            "The Alchemist gets mocked a lot online but I read it while backpacking through Morocco at 22 and it genuinely changed my trajectory. Sometimes a book hits different because of when and where you read it, and that is valid.",
              createdAt: date(2026, 3, 10), upvotes: 19, downvotes: 5, isFavorited: false),
        Entry(id: "e13", topicId: "t6", author: users[0], content:
            "Sapiens by Yuval Noah Harari. I know it is not technically a novel but it changed how I think about literally everything. The chapter on imagined realities and how humans cooperate through shared fiction was mind-blowing. Every institution, every currency, every border is just a story we agreed to believe.",
              createdAt: date(2026, 3, 12), upvotes: 27, downvotes: 3, isFavorited: true),
    ]

    // MARK: - Messages

    static let conversations: [Conversation] = [
        Conversation(id: "conv1", participant: users[1], messages: [
            Message(id: "m1", senderId: "u2", receiverId: "u1", content: "Hey! Loved your entry about bootcamp teaching.", sentAt: hoursAgo(5), isRead: true),
            Message(id: "m2", senderId: "u1", receiverId: "u2", content: "Thanks Sara! Your reading tracker idea is brilliant.", sentAt: hoursAgo(4), isRead: true),
            Message(id: "m3", senderId: "u2", receiverId: "u1", content: "Would you be open to collaborating on a tutorial about it?", sentAt: hoursAgo(2), isRead: false),
        ]),
        Conversation(id: "conv2", participant: users[3], messages: [
            Message(id: "m4", senderId: "u4", receiverId: "u1", content: "Great discussion on the AI topic! We should start a series.", sentAt: hoursAgo(8), isRead: true),
            Message(id: "m5", senderId: "u1", receiverId: "u4", content: "Absolutely. Maybe a weekly roundup of AI dev tools?", sentAt: hoursAgo(7), isRead: true),
            Message(id: "m6", senderId: "u4", receiverId: "u1", content: "Perfect. Let me draft an outline this weekend.", sentAt: hoursAgo(3), isRead: false),
        ]),
        Conversation(id: "conv3", participant: users[2], messages: [
            Message(id: "m7", senderId: "u3", receiverId: "u1", content: "Saw your comment about remote work. Totally agree!", sentAt: daysAgo(2), isRead: true),
            Message(id: "m8", senderId: "u1", receiverId: "u3", content: "Right? The office culture argument is so overblown.", sentAt: daysAgo(2), isRead: true),
        ]),
    ]

    // MARK: - Helpers

    private static func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day)) ?? Date()
    }

    private static func hoursAgo(_ hours: Int) -> Date {
        Calendar.current.date(byAdding: .hour, value: -hours, to: Date()) ?? Date()
    }

    private static func daysAgo(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
    }

    static func entries(for topicId: String) -> [Entry] {
        switch topicId {
        case "t1": return entriesForTopic1
        case "t6": return entriesForTopic6
        default:
            // Generate some entries for other topics
            return generateEntries(for: topicId)
        }
    }

    private static func generateEntries(for topicId: String) -> [Entry] {
        let sampleContents = [
            "This is such an interesting topic. I have been thinking about this for a while and I believe the key insight is that most people approach it from the wrong angle entirely. We need to step back and consider the broader context before jumping to conclusions.",
            "I disagree with the premise here. The data simply does not support this conclusion. If you look at recent studies, the picture is much more nuanced than what is being presented. That said, the discussion itself is valuable.",
            "Adding my perspective as someone who has worked in this field for over a decade. The reality on the ground is very different from what you read online. There are practical constraints that most armchair experts completely overlook.",
            "This reminds me of a similar debate from about ten years ago. We went through the exact same cycle of hype, backlash, and eventual normalization. History does not repeat but it rhymes.",
        ]
        return sampleContents.enumerated().map { index, content in
            Entry(
                id: "gen-\(topicId)-\(index)",
                topicId: topicId,
                author: users[(index + 1) % users.count],
                content: content,
                createdAt: hoursAgo(index * 3 + 1),
                upvotes: Int.random(in: 5...40),
                downvotes: Int.random(in: 0...5),
                isFavorited: index == 0
            )
        }
    }
}
