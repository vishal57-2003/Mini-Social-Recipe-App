import SwiftUI

struct RecipeListView: View {
    @EnvironmentObject var appState: AppState
    @State private var searchText = ""
    @State private var selectedCategory: Recipe.Category?
    @State private var showingFilters = false
    
    var filteredRecipes: [Recipe] {
        var recipes = appState.recipes
        
        if !searchText.isEmpty {
            recipes = recipes.filter { recipe in
                recipe.title.localizedCaseInsensitiveContains(searchText) ||
                recipe.description.localizedCaseInsensitiveContains(searchText) ||
                recipe.ingredients.joined().localizedCaseInsensitiveContains(searchText)
            }
        }
        
        if let category = selectedCategory {
            recipes = recipes.filter { $0.category == category }
        }
        
        return recipes
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        
                        TextField("Search recipes...", text: $searchText)
                    }
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    
                    Button(action: { showingFilters.toggle() }) {
                        Image(systemName: "slider.horizontal.3")
                            .foregroundColor(.orange)
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                
                // Category Filter
                if selectedCategory != nil {
                    HStack {
                        Text("Filtered by: \(selectedCategory?.rawValue ?? "")")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Button("Clear") {
                            selectedCategory = nil
                        }
                        .font(.caption)
                        .foregroundColor(.orange)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                }
                
                // Recipe List
                if filteredRecipes.isEmpty {
                    EmptyStateView(
                        icon: "fork.knife",
                        title: "No Recipes Found",
                        subtitle: searchText.isEmpty ? "Start by adding your first recipe!" : "Try adjusting your search terms"
                    )
                } else {
                    List(filteredRecipes) { recipe in
                        NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                            RecipeRowView(recipe: recipe)
                        }
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    }
                    .listStyle(PlainListStyle())
                    .refreshable {
                        // Simulate refresh
                        await Task.sleep(1_000_000_000)
                    }
                }
            }
            .navigationTitle("Recipes")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingFilters) {
                FilterView(selectedCategory: $selectedCategory)
            }
        }
    }
}

struct RecipeRowView: View {
    let recipe: Recipe
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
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
                            .font(.title)
                            .foregroundColor(.gray)
                    }
            }
            .frame(height: 200)
            .clipped()
            .cornerRadius(12)
            
            // Recipe Info
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(recipe.title)
                        .font(.headline)
                        .lineLimit(2)
                    
                    Spacer()
                    
                    Text(recipe.category.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.2))
                        .foregroundColor(.orange)
                        .cornerRadius(8)
                }
                
                Text(recipe.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                HStack {
                    Label("\(recipe.cookingTime) min", systemImage: "clock")
                    
                    Spacer()
                    
                    Label("\(recipe.servings)", systemImage: "person.2")
                    
                    Spacer()
                    
                    Label(recipe.difficulty.rawValue, systemImage: "chart.bar")
                    
                    Spacer()
                    
                    HStack(spacing: 16) {
                        Button(action: { appState.likeRecipe(id: recipe.id) }) {
                            HStack(spacing: 4) {
                                Image(systemName: recipe.likes.contains(appState.currentUser?.id ?? "") ? "heart.fill" : "heart")
                                    .foregroundColor(recipe.likes.contains(appState.currentUser?.id ?? "") ? .red : .gray)
                                Text("\(recipe.likesCount)")
                                    .font(.caption)
                            }
                        }
                        
                        HStack(spacing: 4) {
                            Image(systemName: "bubble.left")
                                .foregroundColor(.gray)
                            Text("\(recipe.commentsCount)")
                                .font(.caption)
                        }
                    }
                }
                .font(.caption)
                .foregroundColor(.secondary)
                
                HStack {
                    AsyncImage(url: URL(string: recipe.author.profileImageURL ?? "")) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Circle()
                            .fill(Color(.systemGray4))
                            .overlay {
                                Image(systemName: "person.fill")
                                    .foregroundColor(.white)
                                    .font(.caption)
                            }
                    }
                    .frame(width: 24, height: 24)
                    .clipShape(Circle())
                    
                    Text("by \(recipe.author.username)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(recipe.createdAt, style: .relative)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 4)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct FilterView: View {
    @Binding var selectedCategory: Recipe.Category?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section("Category") {
                    ForEach(Recipe.Category.allCases, id: \.self) { category in
                        HStack {
                            Text(category.rawValue)
                            Spacer()
                            if selectedCategory == category {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.orange)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedCategory = selectedCategory == category ? nil : category
                        }
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    RecipeListView()
        .environmentObject(AppState())
}