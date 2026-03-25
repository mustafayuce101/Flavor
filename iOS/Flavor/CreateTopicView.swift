import SwiftUI

struct CreateTopicView: View {
    @Environment(AppStore.self) private var store
    @State private var title = ""
    @State private var selectedCategoryId: String = ""
    @State private var firstEntryContent = ""
    @State private var showSuccess = false

    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !selectedCategoryId.isEmpty &&
        !firstEntryContent.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Start a new topic")
                            .font(.system(size: 24, weight: .bold))
                        Text("Pick a category, give it a title, and write the first entry.")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }

                    // Category picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(store.categories) { cat in
                                    Button {
                                        selectedCategoryId = cat.id
                                    } label: {
                                        HStack(spacing: 5) {
                                            Image(systemName: cat.icon)
                                                .font(.system(size: 12))
                                            Text(cat.name)
                                                .font(.system(size: 13, weight: .medium))
                                        }
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            selectedCategoryId == cat.id
                                                ? Color(hex: cat.colorHex)
                                                : Color(.systemGray6)
                                        )
                                        .foregroundStyle(
                                            selectedCategoryId == cat.id ? .white : .primary
                                        )
                                        .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                    }

                    // Title input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Topic Title")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)

                        TextField("e.g. the future of remote education", text: $title)
                            .font(.system(size: 16))
                            .padding(12)
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    // First entry
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your First Entry")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)

                        TextEditor(text: $firstEntryContent)
                            .font(.system(size: 15))
                            .frame(minHeight: 150)
                            .padding(8)
                            .scrollContentBackground(.hidden)
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        Text("\(firstEntryContent.count) characters")
                            .font(.system(size: 12))
                            .foregroundStyle(.tertiary)
                    }

                    // Submit
                    Button {
                        store.addTopic(
                            title: title,
                            categoryId: selectedCategoryId,
                            firstEntryContent: firstEntryContent
                        )
                        showSuccess = true
                        // Reset form
                        title = ""
                        selectedCategoryId = ""
                        firstEntryContent = ""
                    } label: {
                        Text("Create Topic")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(isValid ? Color(hex: "007AFF") : Color(.systemGray4))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(!isValid)

                    // Info
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 13))
                        Text("Topics are lowercase by convention. Your entry will be the first under this topic.")
                            .font(.system(size: 12))
                    }
                    .foregroundStyle(.tertiary)
                }
                .padding(16)
            }
            .navigationTitle("New Topic")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Topic Created", isPresented: $showSuccess) {
                Button("OK") {}
            } message: {
                Text("Your topic is now live. Others can add their entries.")
            }
        }
    }
}
