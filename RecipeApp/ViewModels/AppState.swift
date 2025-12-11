import Foundation
import SwiftUI

@MainActor
class AppState: ObservableObject {
    @Published var currentUser: User?
    @Published var recipes: [Recipe] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedTab = 0
    @Published var isDarkMode = false
    
    // Cache for offline support
    private let userDefaultsKey = "RecipeAppData"
    
    init() {
        loadFromCache()
        setupSampleData()
    }
    
    // MARK: - Authentication
    func login(username: String, email: String) {
        let user = User(username: username, email: email)
        currentUser = user
        saveToCache()
    }
    
    func logout() {
        currentUser = nil
        saveToCache()
    }
    
    // MARK: - Recipe Management
    func addRecipe(_ recipe: Recipe) {
        recipes.insert(recipe, at: 0)
        saveToCache()
    }
    
    func updateRecipe(_ recipe: Recipe) {
        if let index = recipes.firstIndex(where: { $0.id == recipe.id }) {
            recipes[index] = recipe
            saveToCache()
        }
    }
    
    func deleteRecipe(id: String) {
        recipes.removeAll { $0.id == id }
        saveToCache()
    }
    
    func likeRecipe(id: String) {
        guard let currentUser = currentUser else { return }
        
        if let index = recipes.firstIndex(where: { $0.id == id }) {
            if recipes[index].likes.contains(currentUser.id) {
                recipes[index].likes.removeAll { $0 == currentUser.id }
            } else {
                recipes[index].likes.append(currentUser.id)
            }
            saveToCache()
        }
    }
    
    func addComment(to recipeId: String, content: String) {
        guard let currentUser = currentUser else { return }
        
        let comment = Comment(content: content, author: currentUser)
        if let index = recipes.firstIndex(where: { $0.id == recipeId }) {
            recipes[index].comments.append(comment)
            saveToCache()
        }
    }
    
    func likeComment(recipeId: String, commentId: String) {
        guard let currentUser = currentUser else { return }
        
        if let recipeIndex = recipes.firstIndex(where: { $0.id == recipeId }),
           let commentIndex = recipes[recipeIndex].comments.firstIndex(where: { $0.id == commentId }) {
            
            if recipes[recipeIndex].comments[commentIndex].likes.contains(currentUser.id) {
                recipes[recipeIndex].comments[commentIndex].likes.removeAll { $0 == currentUser.id }
            } else {
                recipes[recipeIndex].comments[commentIndex].likes.append(currentUser.id)
            }
            saveToCache()
        }
    }
    
    // MARK: - Error Handling
    func setError(_ message: String) {
        errorMessage = message
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Loading State
    func setLoading(_ loading: Bool) {
        isLoading = loading
    }
    
    // MARK: - Theme
    func toggleDarkMode() {
        isDarkMode.toggle()
        saveToCache()
    }
    
    // MARK: - Persistence
    private func saveToCache() {
        let data = CacheData(
            currentUser: currentUser,
            recipes: recipes,
            isDarkMode: isDarkMode
        )
        
        if let encoded = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    private func loadFromCache() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let decoded = try? JSONDecoder().decode(CacheData.self, from: data) else {
            return
        }
        
        currentUser = decoded.currentUser
        recipes = decoded.recipes
        isDarkMode = decoded.isDarkMode
    }
    
    private func setupSampleData() {
        guard recipes.isEmpty else { return }
        
        let sampleUser = User(username: "chef_demo", email: "demo@example.com")
        
        let sampleRecipes = [
            Recipe(
                title: "Classic Chocolate Chip Cookies",
                description: "Soft and chewy chocolate chip cookies that are perfect for any occasion.",
                ingredients: [
                    "2 1/4 cups all-purpose flour",
                    "1 tsp baking soda",
                    "1 tsp salt",
                    "1 cup butter, softened",
                    "3/4 cup granulated sugar",
                    "3/4 cup brown sugar",
                    "2 large eggs",
                    "2 tsp vanilla extract",
                    "2 cups chocolate chips"
                ],
                instructions: [
                    "Preheat oven to 375°F (190°C)",
                    "Mix flour, baking soda, and salt in a bowl",
                    "Cream butter and sugars until fluffy",
                    "Beat in eggs and vanilla",
                    "Gradually blend in flour mixture",
                    "Stir in chocolate chips",
                    "Drop rounded tablespoons onto ungreased cookie sheets",
                    "Bake 9-11 minutes until golden brown"
                ],
                cookingTime: 25,
                servings: 48,
                difficulty: .easy,
                category: .dessert,
                author: sampleUser
            ),
            Recipe(
                title: "Creamy Mushroom Risotto",
                description: "Rich and creamy Italian risotto with mixed mushrooms and parmesan cheese.",
                ingredients: [
                    "1 1/2 cups Arborio rice",
                    "4 cups warm chicken broth",
                    "1 lb mixed mushrooms, sliced",
                    "1 medium onion, diced",
                    "3 cloves garlic, minced",
                    "1/2 cup white wine",
                    "1/2 cup grated Parmesan cheese",
                    "2 tbsp butter",
                    "2 tbsp olive oil",
                    "Salt and pepper to taste"
                ],
                instructions: [
                    "Heat olive oil in a large pan",
                    "Sauté mushrooms until golden, set aside",
                    "In same pan, cook onion until translucent",
                    "Add garlic and rice, stir for 2 minutes",
                    "Add wine and stir until absorbed",
                    "Add warm broth one ladle at a time",
                    "Stir constantly until rice is creamy",
                    "Fold in mushrooms, butter, and Parmesan",
                    "Season with salt and pepper"
                ],
                cookingTime: 35,
                servings: 4,
                difficulty: .medium,
                category: .dinner,
                author: sampleUser
            )
        ]
        
        recipes = sampleRecipes
        saveToCache()
    }
}

struct CacheData: Codable {
    let currentUser: User?
    let recipes: [Recipe]
    let isDarkMode: Bool
}