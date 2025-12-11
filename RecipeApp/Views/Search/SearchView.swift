import SwiftUI

struct SearchView: View {
    @EnvironmentObject var appState: AppState
    @State private var searchText = ""
    @State private var selectedCategory: Recipe.Category?
    @State private var selectedDifficulty: Recipe.Difficulty?
    @State private var maxCookingTime: Double = 120
    @State private var showingFilters = false
    
    var filteredRecipes: [Recipe] {
        var recipes = appState.recipes
        
        // Text search
        if !searchText.isEmpty {
            recipes = recipes.filter { recipe in
                recipe.title.localizedCaseInsensitiveContains(searchText) ||
                recipe.description.localizedCaseInsensitiveContains(searchText) ||
                recipe.ingredients.joined().localizedCaseInsensitiveContains(searchText) ||
                recipe.author.username.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Category filter
        if let category = selectedCategory {
            recipes = recipes.filter { $0.category == category }
        }
        
        // Difficulty filter
        if let difficulty = selectedDifficulty {
            recipes = recipes.filter { $0.difficulty == difficulty }
        }
        
        // Cooking time filter
        recipes = recipes.filter { Double($0.cookingTime) <= maxCookingTime }
        
        return recipes
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Header
                VStack(spacing: 12) {
                    // Search Bar
                    HStack {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                            
                            TextField("Search recipes, ingredients, or chefs...", text: $searchText)
                        }
                        .padding(12)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        
                        Button(action: { showingFilters.toggle() }) {
                            Image(systemName: showingFilters ? "slider.horizontal.3" : "line.3.horizontal.decrease.circle")
                                .font(.title2)
                                .foregroundColor(.orange)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Active Filters
                    if hasActiveFilters {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                if let category = selectedCategory {
                                    FilterChip(title: category.rawValue) {
                                        selectedCategory = nil
                                    }
                                }
                                
                                if let difficulty = selectedDifficulty {
                                    FilterChip(title: difficulty.rawValue) {
                                        selectedDifficulty = nil
                                    }
                                }
                                
                                if maxCookingTime < 120 {
                                    FilterChip(title: "≤ \(Int(maxCookingTime)) min") {
                                        maxCookingTime = 120
                                    }
                                }
                                
                                Button("Clear All") {
                                    clearAllFilters()
                                }
                                .font(.caption)
                                .foregroundColor(.red)
                                .padding(.horizontal, 8)
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical, 8)
                .background(Color(.systemBackground))
                
                // Results
                if searchText.isEmpty && !hasActiveFilters {
                    // Search suggestions
                    VStack(spacing: 20) {
                        Image(systemName: "magnifyingglass.circle")
                            .font(.system(size: 60))
                            .foregroundColor(.orange)
                        
                        Text("Discover Recipes")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Search for recipes by name, ingredients, or chef")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        // Quick search suggestions
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Popular Searches")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 8) {
                                ForEach(popularSearches, id: \.self) { search in
                                    Button(search) {
                                        searchText = search
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color(.systemGray6))
                                    .foregroundColor(.primary)
                                    .cornerRadius(8)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                } else if filteredRecipes.isEmpty {
                    EmptyStateView(
                        icon: "magnifyingglass",
                        title: "No Results Found",
                        subtitle: "Try adjusting your search terms or filters"
                    )
                } else {
                    List(filteredRecipes) { recipe in
                        NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                            SearchResultRow(recipe: recipe, searchText: searchText)
                        }
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingFilters) {
                SearchFiltersView(
                    selectedCategory: $selectedCategory,
                    selectedDifficulty: $selectedDifficulty,
                    maxCookingTime: $maxCookingTime
                )
            }
        }
    }
    
    private var hasActiveFilters: Bool {
        selectedCategory != nil || selectedDifficulty != nil || maxCookingTime < 120
    }
    
    private func clearAllFilters() {
        selectedCategory = nil
        selectedDifficulty = nil
        maxCookingTime = 120
    }
    
    private let popularSearches = [
        "Chocolate", "Pasta", "Chicken", "Vegetarian",
        "Quick meals", "Desserts", "Healthy", "Italian"
    ]
}

struct SearchResultRow: View {
    let recipe: Recipe
    let searchText: String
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
            VStack(alignment: .leading, spacing: 4) {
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
                    
                    Label(recipe.difficulty.rawValue, systemImage: "chart.bar")
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.red)
                        Text("\(recipe.likesCount)")
                    }
                }
                .font(.caption)
                .foregroundColor(.secondary)
                
                HStack {
                    Text("by \(recipe.author.username)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(recipe.category.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.orange.opacity(0.2))
                        .foregroundColor(.orange)
                        .cornerRadius(4)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct FilterChip: View {
    let title: String
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 4) {
            Text(title)
                .font(.caption)
            
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.caption)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.orange.opacity(0.2))
        .foregroundColor(.orange)
        .cornerRadius(12)
    }
}

struct SearchFiltersView: View {
    @Binding var selectedCategory: Recipe.Category?
    @Binding var selectedDifficulty: Recipe.Difficulty?
    @Binding var maxCookingTime: Double
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section("Category") {
                    Picker("Category", selection: $selectedCategory) {
                        Text("Any Category").tag(Recipe.Category?.none)
                        ForEach(Recipe.Category.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(Recipe.Category?.some(category))
                        }
                    }
                    .pickerStyle(WheelPickerStyle())
                }
                
                Section("Difficulty") {
                    Picker("Difficulty", selection: $selectedDifficulty) {
                        Text("Any Difficulty").tag(Recipe.Difficulty?.none)
                        ForEach(Recipe.Difficulty.allCases, id: \.self) { difficulty in
                            Text(difficulty.rawValue).tag(Recipe.Difficulty?.some(difficulty))
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                Section("Cooking Time") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Maximum: \(Int(maxCookingTime)) minutes")
                            .font(.subheadline)
                        
                        Slider(value: $maxCookingTime, in: 5...180, step: 5) {
                            Text("Cooking Time")
                        } minimumValueLabel: {
                            Text("5m")
                                .font(.caption)
                        } maximumValueLabel: {
                            Text("3h")
                                .font(.caption)
                        }
                        .accentColor(.orange)
                    }
                }
                
                Section {
                    Button("Reset All Filters") {
                        selectedCategory = nil
                        selectedDifficulty = nil
                        maxCookingTime = 120
                    }
                    .foregroundColor(.red)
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
    SearchView()
        .environmentObject(AppState())
}