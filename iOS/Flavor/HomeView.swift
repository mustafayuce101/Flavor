import SwiftUI

struct HomeView: View {
    @Environment(AppStore.self) private var store
    @State private var selectedCategory: String? = nil
    @State private var path: [String] = []

    private var filteredTopics: [Topic] {
        if let cat = selectedCategory {
            return store.topics.filter { $0.categoryId == cat }
        }
        return store.topics
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Category chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            CategoryChip(
                                name: "All",
                                icon: "square.grid.2x2",
                                colorHex: "8E8E93",
                                isSelected: selectedCategory == nil
                            ) {
                                selectedCategory = nil
                            }

                            ForEach(store.categories) { cat in
                                CategoryChip(
                                    name: cat.name,
                                    icon: cat.icon,
                                    colorHex: cat.colorHex,
                                    isSelected: selectedCategory == cat.id
                                ) {
                                    selectedCategory = cat.id
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }

                    // Topic count
                    Text("\(filteredTopics.count) topics")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)

                    // Topic list
                    LazyVStack(spacing: 0) {
                        ForEach(Array(filteredTopics.enumerated()), id: \.element.id) { index, topic in
                            NavigationLink(value: topic.id) {
                                TopicRowView(
                                    topic: topic,
                                    category: store.category(for: topic.categoryId)
                                )
                            }
                            .buttonStyle(.plain)

                            if index < filteredTopics.count - 1 {
                                Rectangle()
                                    .fill(Color(.separator))
                                    .frame(height: 1.0 / 3.0)
                                    .padding(.leading, 16)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Flavor")
            .navigationDestination(for: String.self) { topicId in
                TopicDetailView(topicId: topicId)
            }
        }
    }
}

// MARK: - Category Chip

struct CategoryChip: View {
    let name: String
    let icon: String
    let colorHex: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                Text(name)
                    .font(.system(size: 13, weight: .semibold))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                isSelected ? Color(hex: colorHex) : Color(.systemGray6)
            )
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
    }
}

// MARK: - Topic Row

struct TopicRowView: View {
    let topic: Topic
    let category: Category?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Title
            Text(topic.title)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
                .lineLimit(2)

            // Meta row
            HStack(spacing: 12) {
                // Category badge
                if let cat = category {
                    Text(cat.name)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color(hex: cat.colorHex))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color(hex: cat.colorHex).opacity(0.12))
                        .clipShape(Capsule())
                }

                // Entry count
                HStack(spacing: 3) {
                    Image(systemName: "text.bubble")
                        .font(.system(size: 11))
                    Text("\(topic.entryCount)")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundStyle(.secondary)

                // View count
                HStack(spacing: 3) {
                    Image(systemName: "eye")
                        .font(.system(size: 11))
                    Text(formatCount(topic.viewCount))
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundStyle(.secondary)

                Spacer()

                // Time
                Text(topic.lastEntryAt.timeAgoDisplay)
                    .font(.system(size: 12))
                    .foregroundStyle(.tertiary)

                // Trending badge
                if topic.isTrending {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.orange)
                }
            }

            // Author
            HStack(spacing: 4) {
                Text(topic.createdBy.avatarEmoji)
                    .font(.system(size: 12))
                Text(topic.createdBy.username)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color(.systemBackground))
    }

    private func formatCount(_ count: Int) -> String {
        if count >= 1000 {
            return String(format: "%.1fk", Double(count) / 1000)
        }
        return "\(count)"
    }
}
