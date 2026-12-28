import Foundation

struct Channel: Identifiable, Codable {
    let id: UUID
    let name: String
    let logoURL: URL
    let streamURL: URL
    let category: String?
}
