import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var appState: AppState
    
    var likedRecipes: [Recipe] {
        guard let currentUserId = appState.currentUser?.id else { return [] }
        return appState.recipes.filter { $0.likes.contains(currentUserId) }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if likedRecipes.isEmpty {
                    EmptyStateView(
                        icon: "heart",
                        title: "No Favorites Yet",
                        subtitle: "Recipes you like will appear here"
                    )
                } else {
                    List(likedRecipes) { recipe in
                        NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                            FavoriteRecipeRow(recipe: recipe)
                        }
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Favorites")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct FavoriteRecipeRow: View {
    let recipe: Recipe
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        HStack(spacing: 12) {
            // Recipe Image
            AsyncImage(url: URL(string: recipe.imageURL ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(Color(.systemGray5))
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    }
            }
            .frame(width: 80, height: 80)
            .clipped()
            .cornerRadius(8)
            
            // Recipe Info
            VStack(alignment: .leading, spacing: 6) {
                Text(recipe.title)
                    .font(.headline)
                    .lineLimit(2)
                
                Text(recipe.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                HStack {
                    Label("\(recipe.cookingTime) min", systemImage: "clock")
                    
                    Spacer()
                    
                    Label("\(recipe.servings)", systemImage: "person.2")
                    
                    Spacer()
                    
                    Text(recipe.category.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.orange.opacity(0.2))
                        .foregroundColor(.orange)
                        .cornerRadius(4)
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Like Button
            Button(action: { appState.likeRecipe(id: recipe.id) }) {
                Image(systemName: "heart.fill")
                    .font(.title2)
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    FavoritesView()
        .environmentObject(AppState())
}