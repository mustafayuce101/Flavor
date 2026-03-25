import SwiftUI

struct CreateEntryView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let topicId: String
    @State private var content = ""

    private var topic: Topic? {
        store.topics.first { $0.id == topicId }
    }

    private var isValid: Bool {
        !content.trimmingCharacters(in: .whitespaces).isEmpty && content.count >= 10
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Topic context
                    if let topic {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Adding entry to")
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                            Text(topic.title)
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    // Entry content
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your Entry")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)

                        TextEditor(text: $content)
                            .font(.system(size: 15))
                            .lineSpacing(4)
                            .frame(minHeight: 200)
                            .padding(8)
                            .scrollContentBackground(.hidden)
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        HStack {
                            Text("\(content.count) characters")
                                .font(.system(size: 12))
                                .foregroundStyle(.tertiary)
                            Spacer()
                            if content.count > 0 && content.count < 10 {
                                Text("minimum 10 characters")
                                    .font(.system(size: 12))
                                    .foregroundStyle(.red)
                            }
                        }
                    }

                    // Author preview
                    HStack(spacing: 8) {
                        Text(store.currentUser.avatarEmoji)
                            .font(.system(size: 16))
                            .frame(width: 32, height: 32)
                            .background(Color(.systemGray5))
                            .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Posting as")
                                .font(.system(size: 11))
                                .foregroundStyle(.tertiary)
                            Text(store.currentUser.displayName)
                                .font(.system(size: 13, weight: .medium))
                        }
                        Spacer()
                    }
                    .padding(12)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .padding(16)
            }
            .navigationTitle("Add Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        store.addEntry(topicId: topicId, content: content)
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .disabled(!isValid)
                }
            }
        }
    }
}
