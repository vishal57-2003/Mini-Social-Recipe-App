import Foundation

struct Comment: Identifiable, Codable, Equatable {
    let id: String
    let content: String
    let author: User
    let createdAt: Date
    var likes: [String] // User IDs
    
    init(id: String = UUID().uuidString, content: String, author: User) {
        self.id = id
        self.content = content
        self.author = author
        self.createdAt = Date()
        self.likes = []
    }
    
    var likesCount: Int {
        likes.count
    }
}