import SwiftUI

@main
struct FlavorApp: App {
    @State private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .preferredColorScheme(store.theme.colorScheme)
        }
    }
}

struct ContentView: View {
    @State private var selectedTab = "home"

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(value: "home") {
                HomeView()
            } label: {
                Label("Home", systemImage: "house.fill")
            }
            Tab(value: "trending") {
                TrendingView()
            } label: {
                Label("Trending", systemImage: "flame.fill")
            }
            Tab(value: "newtopic") {
                CreateTopicView()
            } label: {
                Label("New Topic", systemImage: "plus.circle.fill")
            }
            Tab(value: "messages") {
                MessagesListView()
            } label: {
                Label("Messages", systemImage: "bubble.left.and.bubble.right.fill")
            }
            Tab(value: "profile") {
                ProfileView()
            } label: {
                Label("Profile", systemImage: "person.fill")
            }
        }
        .tint(Color(hex: "007AFF"))
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Date Formatting

extension Date {
    var timeAgoDisplay: String {
        let seconds = Int(-self.timeIntervalSinceNow)
        if seconds < 60 { return "just now" }
        if seconds < 3600 { return "\(seconds / 60)m ago" }
        if seconds < 86400 { return "\(seconds / 3600)h ago" }
        if seconds < 604800 { return "\(seconds / 86400)d ago" }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: self)
    }
}
