import SwiftUI

struct AddRecipeView: View {
    @EnvironmentObject var appState: AppState
    @State private var title = ""
    @State private var description = ""
    @State private var ingredients: [String] = [""]
    @State private var instructions: [String] = [""]
    @State private var cookingTime = 30
    @State private var servings = 4
    @State private var difficulty: Recipe.Difficulty = .medium
    @State private var category: Recipe.Category = .dinner
    @State private var imageURL = ""
    @State private var showingImagePicker = false
    @State private var showingSuccessAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Basic Information") {
                    TextField("Recipe Title", text: $title)
                    
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                    
                    TextField("Image URL (optional)", text: $imageURL)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                }
                
                Section("Recipe Details") {
                    Picker("Category", selection: $category) {
                        ForEach(Recipe.Category.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                    
                    Picker("Difficulty", selection: $difficulty) {
                        ForEach(Recipe.Difficulty.allCases, id: \.self) { difficulty in
                            Text(difficulty.rawValue).tag(difficulty)
                        }
                    }
                    
                    HStack {
                        Text("Cooking Time")
                        Spacer()
                        Stepper("\(cookingTime) minutes", value: $cookingTime, in: 5...300, step: 5)
                    }
                    
                    HStack {
                        Text("Servings")
                        Spacer()
                        Stepper("\(servings)", value: $servings, in: 1...20)
                    }
                }
                
                Section("Ingredients") {
                    ForEach(ingredients.indices, id: \.self) { index in
                        HStack {
                            TextField("Ingredient \(index + 1)", text: $ingredients[index])
                            
                            if ingredients.count > 1 {
                                Button(action: { removeIngredient(at: index) }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                    }
                    
                    Button("Add Ingredient") {
                        addIngredient()
                    }
                    .foregroundColor(.orange)
                }
                
                Section("Instructions") {
                    ForEach(instructions.indices, id: \.self) { index in
                        HStack(alignment: .top) {
                            Text("\(index + 1).")
                                .fontWeight(.bold)
                                .foregroundColor(.orange)
                                .frame(width: 20, alignment: .leading)
                            
                            TextField("Step \(index + 1)", text: $instructions[index], axis: .vertical)
                                .lineLimit(2...5)
                            
                            if instructions.count > 1 {
                                Button(action: { removeInstruction(at: index) }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                    }
                    
                    Button("Add Step") {
                        addInstruction()
                    }
                    .foregroundColor(.orange)
                }
                
                Section {
                    Button("Save Recipe") {
                        saveRecipe()
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundColor(.white)
                    .listRowBackground(Color.orange)
                    .disabled(!isFormValid)
                }
            }
            .navigationTitle("Add Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Clear") {
                        clearForm()
                    }
                }
            }
            .alert("Recipe Saved!", isPresented: $showingSuccessAlert) {
                Button("OK") {
                    clearForm()
                    appState.selectedTab = 0 // Navigate to home
                }
            } message: {
                Text("Your recipe has been added successfully!")
            }
        }
    }
    
    private var isFormValid: Bool {
        !title.isEmpty &&
        !description.isEmpty &&
        ingredients.allSatisfy { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } &&
        instructions.allSatisfy { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
    
    private func addIngredient() {
        ingredients.append("")
    }
    
    private func removeIngredient(at index: Int) {
        ingredients.remove(at: index)
    }
    
    private func addInstruction() {
        instructions.append("")
    }
    
    private func removeInstruction(at index: Int) {
        instructions.remove(at: index)
    }
    
    private func saveRecipe() {
        guard let currentUser = appState.currentUser else { return }
        
        let recipe = Recipe(
            title: title,
            description: description,
            ingredients: ingredients.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty },
            instructions: instructions.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty },
            imageURL: imageURL.isEmpty ? nil : imageURL,
            cookingTime: cookingTime,
            servings: servings,
            difficulty: difficulty,
            category: category,
            author: currentUser
        )
        
        appState.addRecipe(recipe)
        showingSuccessAlert = true
    }
    
    private func clearForm() {
        title = ""
        description = ""
        ingredients = [""]
        instructions = [""]
        cookingTime = 30
        servings = 4
        difficulty = .medium
        category = .dinner
        imageURL = ""
    }
}

#Preview {
    AddRecipeView()
        .environmentObject(AppState())
}