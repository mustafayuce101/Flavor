import SwiftUI

struct TrendingView: View {
    @Environment(AppStore.self) private var store
    @State private var timeFilter = TimeFilter.today

    enum TimeFilter: String, CaseIterable {
        case today = "Today"
        case thisWeek = "This Week"
        case allTime = "All Time"
    }

    private var trendingTopics: [Topic] {
        store.trendingTopics()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Time filter
                    Picker("Time", selection: $timeFilter) {
                        ForEach(TimeFilter.allCases, id: \.self) { filter in
                            Text(filter.rawValue).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)

                    // Top 3 highlight
                    VStack(spacing: 12) {
                        ForEach(Array(trendingTopics.prefix(3).enumerated()), id: \.element.id) { index, topic in
                            NavigationLink(value: topic.id) {
                                TrendingTopCard(
                                    rank: index + 1,
                                    topic: topic,
                                    category: store.category(for: topic.categoryId)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)

                    // Rest of trending
                    HStack {
                        Text("More Trending")
                            .font(.system(size: 15, weight: .semibold))
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color(.systemGray6))

                    LazyVStack(spacing: 0) {
                        ForEach(Array(trendingTopics.dropFirst(3).enumerated()), id: \.element.id) { index, topic in
                            NavigationLink(value: topic.id) {
                                TrendingRowView(
                                    rank: index + 4,
                                    topic: topic,
                                    category: store.category(for: topic.categoryId)
                                )
                            }
                            .buttonStyle(.plain)

                            if index < trendingTopics.count - 4 {
                                Rectangle()
                                    .fill(Color(.separator))
                                    .frame(height: 1.0 / 3.0)
                                    .padding(.leading, 52)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Trending")
            .navigationDestination(for: String.self) { topicId in
                TopicDetailView(topicId: topicId)
            }
        }
    }
}

// MARK: - Top 3 Card

struct TrendingTopCard: View {
    let rank: Int
    let topic: Topic
    let category: Category?

    private var rankColor: Color {
        switch rank {
        case 1: return Color(hex: "FFD700")
        case 2: return Color(hex: "C0C0C0")
        case 3: return Color(hex: "CD7F32")
        default: return .secondary
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            // Rank badge
            Text("\(rank)")
                .font(.system(size: 18, weight: .black))
                .foregroundStyle(rankColor)
                .frame(width: 32)

            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(topic.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                HStack(spacing: 10) {
                    if let cat = category {
                        Text(cat.name)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color(hex: cat.colorHex))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Color(hex: cat.colorHex).opacity(0.12))
                            .clipShape(Capsule())
                    }

                    HStack(spacing: 3) {
                        Image(systemName: "text.bubble")
                            .font(.system(size: 11))
                        Text("\(topic.entryCount)")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(.secondary)

                    HStack(spacing: 3) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 11))
                        Text(topic.lastEntryAt.timeAgoDisplay)
                            .font(.system(size: 12))
                    }
                    .foregroundStyle(.orange)
                }
            }

            Spacer()
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Trending Row

struct TrendingRowView: View {
    let rank: Int
    let topic: Topic
    let category: Category?

    var body: some View {
        HStack(spacing: 12) {
            Text("\(rank)")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.tertiary)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 4) {
                Text(topic.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    if let cat = category {
                        Text(cat.name)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color(hex: cat.colorHex))
                    }

                    HStack(spacing: 3) {
                        Image(systemName: "text.bubble")
                            .font(.system(size: 10))
                        Text("\(topic.entryCount)")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
