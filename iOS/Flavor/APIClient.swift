import Foundation

/// API client for connecting to the OrchardCore Discussions backend.
///
/// Architecture decision: The client uses a protocol-based approach so the app can
/// swap between mock data (for development/testing) and real API calls seamlessly.
/// The AppStore checks `useMockData` to decide which source to use.
///
/// All endpoints match the backend's /api/discussions/* routes.
actor APIClient {
    static let shared = APIClient()

    private let baseURL: URL
    private let session: URLSession
    private var authToken: String?

    init(baseURL: URL = URL(string: "http://localhost:5050")!) {
        self.baseURL = baseURL
        self.session = URLSession.shared
    }

    // MARK: - Auth

    func setAuthToken(_ token: String?) {
        self.authToken = token
    }

    // MARK: - Categories

    func fetchCategories() async throws -> [CategoryDTO] {
        let data = try await get("/api/discussions/categories")
        let response = try JSONDecoder.api.decode(CategoryListDTO.self, from: data)
        return response.categories
    }

    // MARK: - Topics

    func fetchTopics(categoryId: String? = nil, page: Int = 1) async throws -> TopicListDTO {
        var path = "/api/discussions/topics?page=\(page)"
        if let categoryId {
            path += "&categoryId=\(categoryId)"
        }
        let data = try await get(path)
        return try JSONDecoder.api.decode(TopicListDTO.self, from: data)
    }

    func fetchTopicDetail(id: String) async throws -> TopicDetailDTO {
        let data = try await get("/api/discussions/topics/\(id)")
        return try JSONDecoder.api.decode(TopicDetailDTO.self, from: data)
    }

    func createTopic(title: String, categoryId: String, firstEntryBody: String) async throws -> TopicDTO {
        let body = CreateTopicBody(title: title, categoryId: categoryId, firstEntryBody: firstEntryBody)
        let data = try await post("/api/discussions/topics", body: body)
        return try JSONDecoder.api.decode(TopicDTO.self, from: data)
    }

    // MARK: - Entries

    func createEntry(topicId: String, body: String) async throws -> EntryDTO {
        let requestBody = CreateEntryBody(topicId: topicId, body: body)
        let data = try await post("/api/discussions/entries", body: requestBody)
        return try JSONDecoder.api.decode(EntryDTO.self, from: data)
    }

    func vote(entryId: String, isUpvote: Bool) async throws {
        let body = VoteBody(isUpvote: isUpvote)
        _ = try await put("/api/discussions/entries/\(entryId)/vote", body: body)
    }

    // MARK: - Trending

    func fetchTrending(count: Int = 10) async throws -> [TopicDTO] {
        let data = try await get("/api/discussions/trending?count=\(count)")
        let response = try JSONDecoder.api.decode(TopicListDTO.self, from: data)
        return response.topics
    }

    // MARK: - User Entries

    func fetchUserEntries(author: String) async throws -> [EntryDTO] {
        let data = try await get("/api/discussions/user/\(author)/entries")
        let response = try JSONDecoder.api.decode(EntryListDTO.self, from: data)
        return response.entries
    }

    // MARK: - HTTP Helpers

    private func get(_ path: String) async throws -> Data {
        var request = URLRequest(url: baseURL.appendingPathComponent(path))
        request.httpMethod = "GET"
        addAuthHeader(to: &request)
        let (data, response) = try await session.data(for: request)
        try validate(response)
        return data
    }

    private func post<T: Encodable>(_ path: String, body: T) async throws -> Data {
        var request = URLRequest(url: baseURL.appendingPathComponent(path))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)
        addAuthHeader(to: &request)
        let (data, response) = try await session.data(for: request)
        try validate(response)
        return data
    }

    private func put<T: Encodable>(_ path: String, body: T) async throws -> Data {
        var request = URLRequest(url: baseURL.appendingPathComponent(path))
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)
        addAuthHeader(to: &request)
        let (data, response) = try await session.data(for: request)
        try validate(response)
        return data
    }

    private func addAuthHeader(to request: inout URLRequest) {
        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
    }

    private func validate(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw APIError.requestFailed
        }
    }
}

// MARK: - DTOs (matching backend response shapes)

struct CategoryListDTO: Codable {
    let categories: [CategoryDTO]
}

struct CategoryDTO: Codable {
    let id: String
    let name: String
    let icon: String?
    let colorHex: String?
    let sortOrder: Int
    let topicCount: Int
}

struct TopicListDTO: Codable {
    let topics: [TopicDTO]
    let totalCount: Int
    let page: Int?
    let pageSize: Int?
}

struct TopicDTO: Codable {
    let id: String
    let title: String
    let categoryId: String?
    let author: String?
    let createdUtc: String?
    let entryCount: Int
    let viewCount: Int?
    let isOpen: Bool?
    let isPinned: Bool?
}

struct TopicDetailDTO: Codable {
    let topic: TopicDTO
    let entries: [EntryDTO]
}

struct EntryListDTO: Codable {
    let entries: [EntryDTO]
}

struct EntryDTO: Codable {
    let id: String
    let topicId: String?
    let body: String?
    let author: String?
    let createdUtc: String?
    let upvotes: Int
    let downvotes: Int
    let entryNumber: Int
}

struct CreateTopicBody: Codable {
    let title: String
    let categoryId: String
    let firstEntryBody: String
}

struct CreateEntryBody: Codable {
    let topicId: String
    let body: String
}

struct VoteBody: Codable {
    let isUpvote: Bool
}

enum APIError: Error {
    case requestFailed
    case decodingFailed
}

extension JSONDecoder {
    static let api: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
}
