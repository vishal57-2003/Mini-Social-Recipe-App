import Foundation

struct User: Identifiable, Codable, Equatable {
    let id: String
    let username: String
    let email: String
    let profileImageURL: String?
    let bio: String?
    let createdAt: Date
    
    init(id: String = UUID().uuidString, username: String, email: String, profileImageURL: String? = nil, bio: String? = nil) {
        self.id = id
        self.username = username
        self.email = email
        self.profileImageURL = profileImageURL
        self.bio = bio
        self.createdAt = Date()
    }
}