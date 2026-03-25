import SwiftUI
import PhotosUI

struct ProfileView: View {
    @Environment(AppStore.self) private var store
    @State private var selectedPhoto: PhotosPickerItem?

    private var user: User { store.currentUser }

    private var userEntries: [Entry] {
        // Collect entries authored by current user across all topics
        store.topics.flatMap { topic in
            store.entries(for: topic.id).filter { $0.author.id == user.id }
        }
        .sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Profile header
                    VStack(spacing: 14) {
                        // Avatar with photo picker
                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            if let data = user.profilePhotoData,
                               let uiImage = UIImage(data: data) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 88, height: 88)
                                    .clipShape(Circle())
                                    .overlay(cameraOverlay)
                            } else {
                                Text(user.avatarEmoji)
                                    .font(.system(size: 48))
                                    .frame(width: 88, height: 88)
                                    .background(Color(.systemGray5))
                                    .clipShape(Circle())
                                    .overlay(cameraOverlay)
                            }
                        }
                        .onChange(of: selectedPhoto) { _, newValue in
                            Task {
                                if let data = try? await newValue?.loadTransferable(type: Data.self) {
                                    store.updateProfilePhoto(data)
                                }
                            }
                        }

                        // Name
                        VStack(spacing: 4) {
                            Text(user.displayName)
                                .font(.system(size: 22, weight: .bold))
                            Text("@\(user.username)")
                                .font(.system(size: 15))
                                .foregroundStyle(.secondary)
                        }

                        // Bio
                        Text(user.bio)
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)

                        // Join date
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.system(size: 12))
                            Text("Joined \(user.joinDate.formatted(.dateTime.month(.wide).year()))")
                                .font(.system(size: 13))
                        }
                        .foregroundStyle(.tertiary)
                    }
                    .padding(.vertical, 24)
                    .frame(maxWidth: .infinity)

                    // Stats row
                    HStack(spacing: 0) {
                        StatBox(value: "\(user.topicCount)", label: "Topics")
                        StatBox(value: "\(user.entryCount)", label: "Entries")
                        StatBox(value: "\(user.favoriteCount)", label: "Favorites")
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)

                    // Theme switcher
                    VStack(spacing: 8) {
                        HStack {
                            Image(systemName: "moon.circle.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(.secondary)
                            Text("Appearance")
                                .font(.system(size: 15, weight: .semibold))
                            Spacer()
                        }
                        .padding(.horizontal, 16)

                        Picker("Theme", selection: Bindable(store).theme) {
                            ForEach(AppTheme.allCases, id: \.self) { theme in
                                Text(theme.label).tag(theme)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 12)
                    .background(Color(.systemBackground))

                    Rectangle()
                        .fill(Color(.separator))
                        .frame(height: 1.0 / 3.0)

                    // Section header
                    HStack {
                        Text("Recent Entries")
                            .font(.system(size: 15, weight: .semibold))
                        Spacer()
                        Text("\(userEntries.count) total")
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color(.systemGray6))

                    // User's entries
                    LazyVStack(spacing: 0) {
                        ForEach(Array(userEntries.enumerated()), id: \.element.id) { index, entry in
                            ProfileEntryRow(entry: entry, topicTitle: topicTitle(for: entry.topicId))

                            if index < userEntries.count - 1 {
                                Rectangle()
                                    .fill(Color(.separator))
                                    .frame(height: 1.0 / 3.0)
                                    .padding(.leading, 16)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func topicTitle(for topicId: String) -> String {
        store.topics.first { $0.id == topicId }?.title ?? "unknown topic"
    }

    private var cameraOverlay: some View {
        Image(systemName: "camera.fill")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 28, height: 28)
            .background(Color.accentColor)
            .clipShape(Circle())
            .overlay(Circle().stroke(Color(.systemBackground), lineWidth: 2))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            .offset(x: -2, y: -2)
    }
}

// MARK: - Stat Box

struct StatBox: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 20, weight: .bold))
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Profile Entry Row

struct ProfileEntryRow: View {
    let entry: Entry
    let topicTitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Topic link
            HStack(spacing: 4) {
                Image(systemName: "bubble.left")
                    .font(.system(size: 11))
                Text(topicTitle)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(Color(hex: "007AFF"))

            // Entry content preview
            Text(entry.content)
                .font(.system(size: 14))
                .foregroundStyle(.primary)
                .lineLimit(3)
                .lineSpacing(2)

            // Meta
            HStack(spacing: 12) {
                HStack(spacing: 3) {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 11))
                    Text("\(entry.upvotes)")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundStyle(.secondary)

                Text(entry.createdAt.timeAgoDisplay)
                    .font(.system(size: 12))
                    .foregroundStyle(.tertiary)

                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
