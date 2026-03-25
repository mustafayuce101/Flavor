import SwiftUI

struct TopicDetailView: View {
    @Environment(AppStore.self) private var store
    let topicId: String
    @State private var showCreateEntry = false

    private var topic: Topic? {
        store.topics.first { $0.id == topicId }
    }

    private var entries: [Entry] {
        store.entries(for: topicId)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Topic header
                if let topic {
                    TopicHeaderView(topic: topic, category: store.category(for: topic.categoryId))
                }

                // Entry count divider
                HStack {
                    Text("\(entries.count) entries")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("oldest first")
                        .font(.system(size: 12))
                        .foregroundStyle(.tertiary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color(.systemGray6))

                // Entries
                LazyVStack(spacing: 0) {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                        EntryCardView(
                            entry: entry,
                            entryNumber: index + 1,
                            topicId: topicId
                        )

                        if index < entries.count - 1 {
                            Rectangle()
                                .fill(Color(.separator))
                                .frame(height: 1.0 / 3.0)
                                .padding(.leading, 60)
                        }
                    }
                }
            }
        }
        .navigationTitle(topic?.title ?? "Topic")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showCreateEntry = true
                } label: {
                    Image(systemName: "plus.bubble")
                        .font(.system(size: 16, weight: .semibold))
                }
            }
        }
        .sheet(isPresented: $showCreateEntry) {
            CreateEntryView(topicId: topicId)
        }
    }
}

// MARK: - Topic Header

struct TopicHeaderView: View {
    let topic: Topic
    let category: Category?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Title
            Text(topic.title)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.primary)

            // Meta
            HStack(spacing: 12) {
                if let cat = category {
                    Text(cat.name)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color(hex: cat.colorHex))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color(hex: cat.colorHex).opacity(0.12))
                        .clipShape(Capsule())
                }

                HStack(spacing: 3) {
                    Image(systemName: "eye")
                        .font(.system(size: 12))
                    Text("\(topic.viewCount)")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundStyle(.secondary)

                if topic.isTrending {
                    HStack(spacing: 3) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 12))
                        Text("trending")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(.orange)
                }

                Spacer()
            }

            // Author and date
            HStack(spacing: 6) {
                Text(topic.createdBy.avatarEmoji)
                    .font(.system(size: 14))
                Text("opened by")
                    .font(.system(size: 13))
                    .foregroundStyle(.tertiary)
                Text(topic.createdBy.username)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
                Text("·")
                    .foregroundStyle(.tertiary)
                Text(topic.createdAt.timeAgoDisplay)
                    .font(.system(size: 13))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
    }
}

// MARK: - Entry Card

struct EntryCardView: View {
    @Environment(AppStore.self) private var store
    let entry: Entry
    let entryNumber: Int
    let topicId: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Author row
            HStack(spacing: 8) {
                // Avatar circle
                Text(entry.author.avatarEmoji)
                    .font(.system(size: 18))
                    .frame(width: 36, height: 36)
                    .background(Color(.systemGray5))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 1) {
                    Text(entry.author.displayName)
                        .font(.system(size: 14, weight: .semibold))
                    Text("@\(entry.author.username)")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // Entry number and time
                VStack(alignment: .trailing, spacing: 1) {
                    Text("#\(entryNumber)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.tertiary)
                    Text(entry.createdAt.timeAgoDisplay)
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                }
            }

            // Content
            Text(entry.content)
                .font(.system(size: 15, weight: .regular))
                .lineSpacing(4)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)

            // Action row
            HStack(spacing: 20) {
                // Upvote
                Button {
                    store.toggleVote(entryId: entry.id, topicId: topicId, isUpvote: true)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: entry.userVote == .upvoted ? "arrow.up.circle.fill" : "arrow.up")
                            .font(.system(size: 13, weight: .medium))
                        Text("\(entry.upvotes)")
                            .font(.system(size: 13, weight: .medium))
                    }
                    .foregroundStyle(entry.userVote == .upvoted ? .green : .secondary)
                }

                // Downvote
                Button {
                    store.toggleVote(entryId: entry.id, topicId: topicId, isUpvote: false)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: entry.userVote == .downvoted ? "arrow.down.circle.fill" : "arrow.down")
                            .font(.system(size: 13, weight: .medium))
                        Text("\(entry.downvotes)")
                            .font(.system(size: 13, weight: .medium))
                    }
                    .foregroundStyle(entry.userVote == .downvoted ? .red : .secondary)
                }

                // Favorite
                Button {
                    store.toggleFavorite(entryId: entry.id, topicId: topicId)
                } label: {
                    Image(systemName: entry.isFavorited ? "heart.fill" : "heart")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(entry.isFavorited ? .red : .secondary)
                }

                // Share
                Button {
                    // placeholder
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .padding(.top, 4)
        }
        .padding(16)
        .background(Color(.systemBackground))
    }
}
