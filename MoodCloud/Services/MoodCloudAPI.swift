//
//  MoodCloudAPI.swift
//  MoodCloud
//
//  Created by Om Jatinchandra Patel on 5/26/26.
//


import Foundation

// MARK: - Request / Response models

struct CheckInRequest: Codable {
    let mood: String
    let stress_level: Int
    let energy_level: Int
    let note: String?
    let suggestion_limit: Int
}

struct CheckInResponse: Codable {
    let mood_entry_id: Int
    let suggestions: [Suggestion]
}

struct Suggestion: Codable, Identifiable, Hashable {
    var id: String { name }
    let name: String
    let label: String
    let description: String
}

struct FeedbackRequest: Codable {
    let intervention_log_id: Int
    let selected: Bool
    let helpful: Bool?
    let completed: Bool?
    let duration_seconds: Int?
    let journal_prompt_text: String?
}

// MARK: - Errors

enum APIError: LocalizedError {
    case badURL
    case serverError(Int)
    case decodingFailed(Error)
    case networkUnavailable

    var errorDescription: String? {
        switch self {
        case .badURL:             return "Invalid URL"
        case .serverError(let c): return "Server returned \(c)"
        case .decodingFailed:     return "Unexpected server response"
        case .networkUnavailable: return "Network unavailable"
        }
    }
}

// MARK: - Client

final class MoodCloudAPI {
    static let shared = MoodCloudAPI()

    /// Change to your server address when running on a real device.
    private let baseURL = "http://127.0.0.1:8000"

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 8
        return URLSession(configuration: config)
    }()

    // MARK: Check-in

    func submitCheckIn(
        mood: String,
        stressLevel: Int,
        energyLevel: Int,
        note: String?,
        limit: Int = 3
    ) async throws -> CheckInResponse {
        let body = CheckInRequest(
            mood: mood,
            stress_level: stressLevel,
            energy_level: energyLevel,
            note: note,
            suggestion_limit: limit
        )
        return try await post(path: "/checkin", body: body)
    }

    // MARK: Feedback

    func submitFeedback(
        logId: Int,
        helpful: Bool?,
        completed: Bool?,
        durationSeconds: Int?,
        journalText: String?
    ) async throws {
        let body = FeedbackRequest(
            intervention_log_id: logId,
            selected: true,
            helpful: helpful,
            completed: completed,
            duration_seconds: durationSeconds,
            journal_prompt_text: journalText
        )
        let _: [String: String] = try await post(path: "/feedback", body: body)
    }

    // MARK: Analytics

    func fetchDashboard() async throws -> DashboardResponse {
        try await get(path: "/dashboard")
    }

    // MARK: - Helpers

    private func post<Body: Encodable, Response: Decodable>(
        path: String,
        body: Body
    ) async throws -> Response {
        guard let url = URL(string: baseURL + path) else { throw APIError.badURL }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        return try await perform(request)
    }

    private func get<Response: Decodable>(path: String) async throws -> Response {
        guard let url = URL(string: baseURL + path) else { throw APIError.badURL }
        return try await perform(URLRequest(url: url))
    }

    private func perform<Response: Decodable>(_ request: URLRequest) async throws -> Response {
        do {
            let (data, response) = try await session.data(for: request)
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                throw APIError.serverError(http.statusCode)
            }
            do {
                return try JSONDecoder().decode(Response.self, from: data)
            } catch {
                throw APIError.decodingFailed(error)
            }
        } catch let e as APIError { throw e }
        catch { throw APIError.networkUnavailable }
    }
}

// MARK: - Dashboard response stub (extend as needed)

struct DashboardResponse: Codable {
    struct Summary: Codable {
        let total_entries: Int
        let most_common_mood: String?
        let average_stress: Double?
        let average_energy: Double?
    }
    let summary: Summary
}
