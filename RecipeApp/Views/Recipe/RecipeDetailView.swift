import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @EnvironmentObject var appState: AppState
    @State private var showingComments = false
    @State private var newComment = ""
    @State private var showingShareSheet = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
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
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                        }
                }
                .frame(height: 300)
                .clipped()
                
                VStack(alignment: .leading, spacing: 16) {
                    // Title and Category
                    VStack(alignment: .leading, spacing: 8) {
                        Text(recipe.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        HStack {
                            Text(recipe.category.rawValue)
                                .font(.subheadline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.orange.opacity(0.2))
                                .foregroundColor(.orange)
                                .cornerRadius(12)
                            
                            Spacer()
                            
                            Text(recipe.difficulty.rawValue)
                                .font(.subheadline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(difficultyColor.opacity(0.2))
                                .foregroundColor(difficultyColor)
                                .cornerRadius(12)
                        }
                    }
                    
                    // Description
                    Text(recipe.description)
                        .font(.body)
                        .foregroundColor(.secondary)
                    
                    // Recipe Stats
                    HStack(spacing: 30) {
                        VStack {
                            Image(systemName: "clock")
                                .font(.title2)
                                .foregroundColor(.orange)
                            Text("\(recipe.cookingTime) min")
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                        
                        VStack {
                            Image(systemName: "person.2")
                                .font(.title2)
                                .foregroundColor(.orange)
                            Text("\(recipe.servings) servings")
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                        
                        Spacer()
                        
                        // Action Buttons
                        HStack(spacing: 20) {
                            Button(action: { appState.likeRecipe(id: recipe.id) }) {
                                VStack {
                                    Image(systemName: recipe.likes.contains(appState.currentUser?.id ?? "") ? "heart.fill" : "heart")
                                        .font(.title2)
                                        .foregroundColor(recipe.likes.contains(appState.currentUser?.id ?? "") ? .red : .gray)
                                    Text("\(recipe.likesCount)")
                                        .font(.caption)
                                }
                            }
                            
                            Button(action: { showingComments.toggle() }) {
                                VStack {
                                    Image(systemName: "bubble.left")
                                        .font(.title2)
                                        .foregroundColor(.gray)
                                    Text("\(recipe.commentsCount)")
                                        .font(.caption)
                                }
                            }
                            
                            Button(action: { showingShareSheet = true }) {
                                VStack {
                                    Image(systemName: "square.and.arrow.up")
                                        .font(.title2)
                                        .foregroundColor(.gray)
                                    Text("Share")
                                        .font(.caption)
                                }
                            }
                        }
                    }
                    .padding(.vertical)
                    
                    Divider()
                    
                    // Ingredients
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Ingredients")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        ForEach(Array(recipe.ingredients.enumerated()), id: \.offset) { index, ingredient in
                            HStack(alignment: .top) {
                                Text("•")
                                    .foregroundColor(.orange)
                                    .fontWeight(.bold)
                                Text(ingredient)
                                    .font(.body)
                                Spacer()
                            }
                        }
                    }
                    
                    Divider()
                    
                    // Instructions
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Instructions")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        ForEach(Array(recipe.instructions.enumerated()), id: \.offset) { index, instruction in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(index + 1)")
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .frame(width: 28, height: 28)
                                    .background(Color.orange)
                                    .clipShape(Circle())
                                
                                Text(instruction)
                                    .font(.body)
                                    .fixedSize(horizontal: false, vertical: true)
                                
                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    
                    Divider()
                    
                    // Author Info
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
                                }
                        }
                        .frame(width: 50, height: 50)
                        .clipShape(Circle())
                        
                        VStack(alignment: .leading) {
                            Text(recipe.author.username)
                                .font(.headline)
                            Text("Recipe by")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Text(recipe.createdAt, style: .date)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingComments) {
            CommentsView(recipe: recipe)
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(items: [recipe.title, recipe.description])
        }
    }
    
    private var difficultyColor: Color {
        switch recipe.difficulty {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }
}

struct CommentsView: View {
    let recipe: Recipe
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var newComment = ""
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack {
                if recipe.comments.isEmpty {
                    EmptyStateView(
                        icon: "bubble.left",
                        title: "No Comments Yet",
                        subtitle: "Be the first to share your thoughts!"
                    )
                } else {
                    List(recipe.comments) { comment in
                        CommentRowView(comment: comment, recipeId: recipe.id)
                            .listRowSeparator(.hidden)
                    }
                    .listStyle(PlainListStyle())
                }
                
                // Add Comment
                HStack {
                    TextField("Add a comment...", text: $newComment, axis: .vertical)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .focused($isTextFieldFocused)
                    
                    Button("Post") {
                        if !newComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            appState.addComment(to: recipe.id, content: newComment)
                            newComment = ""
                            isTextFieldFocused = false
                        }
                    }
                    .disabled(newComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding()
            }
            .navigationTitle("Comments")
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

struct CommentRowView: View {
    let comment: Comment
    let recipeId: String
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                AsyncImage(url: URL(string: comment.author.profileImageURL ?? "")) { image in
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
                .frame(width: 32, height: 32)
                .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(comment.author.username)
                        .font(.headline)
                        .fontWeight(.medium)
                    
                    Text(comment.createdAt, style: .relative)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            Text(comment.content)
                .font(.body)
            
            HStack {
                Button(action: { appState.likeComment(recipeId: recipeId, commentId: comment.id) }) {
                    HStack(spacing: 4) {
                        Image(systemName: comment.likes.contains(appState.currentUser?.id ?? "") ? "heart.fill" : "heart")
                            .foregroundColor(comment.likes.contains(appState.currentUser?.id ?? "") ? .red : .gray)
                        if comment.likesCount > 0 {
                            Text("\(comment.likesCount)")
                                .font(.caption)
                        }
                    }
                }
                
                Spacer()
            }
        }
        .padding(.vertical, 8)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    let sampleUser = User(username: "chef_demo", email: "demo@example.com")
    let sampleRecipe = Recipe(
        title: "Sample Recipe",
        description: "A delicious sample recipe",
        ingredients: ["Ingredient 1", "Ingredient 2"],
        instructions: ["Step 1", "Step 2"],
        cookingTime: 30,
        servings: 4,
        difficulty: .medium,
        category: .dinner,
        author: sampleUser
    )
    
    return RecipeDetailView(recipe: sampleRecipe)
        .environmentObject(AppState())
}