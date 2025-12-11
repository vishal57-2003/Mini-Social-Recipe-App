import Foundation

struct Recipe: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let description: String
    let ingredients: [String]
    let instructions: [String]
    let imageURL: String?
    let cookingTime: Int // in minutes
    let servings: Int
    let difficulty: Difficulty
    let category: Category
    let author: User
    let createdAt: Date
    let updatedAt: Date
    var likes: [String] // User IDs
    var comments: [Comment]
    
    enum Difficulty: String, CaseIterable, Codable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
    }
    
    enum Category: String, CaseIterable, Codable {
        case breakfast = "Breakfast"
        case lunch = "Lunch"
        case dinner = "Dinner"
        case dessert = "Dessert"
        case snack = "Snack"
        case appetizer = "Appetizer"
        case beverage = "Beverage"
    }
    
    init(id: String = UUID().uuidString, title: String, description: String, ingredients: [String], instructions: [String], imageURL: String? = nil, cookingTime: Int, servings: Int, difficulty: Difficulty, category: Category, author: User) {
        self.id = id
        self.title = title
        self.description = description
        self.ingredients = ingredients
        self.instructions = instructions
        self.imageURL = imageURL
        self.cookingTime = cookingTime
        self.servings = servings
        self.difficulty = difficulty
        self.category = category
        self.author = author
        self.createdAt = Date()
        self.updatedAt = Date()
        self.likes = []
        self.comments = []
    }
    
    var likesCount: Int {
        likes.count
    }
    
    var commentsCount: Int {
        comments.count
    }
}