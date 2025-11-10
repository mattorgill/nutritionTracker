import SwiftUI

struct AddFoodSheet: View {
    let category: MealCategory
    @Binding var isPresented: Bool
    @EnvironmentObject var nutritionStore: NutritionStore
    let selectedDate: Date
    
    @State private var selectedMode: LoggingMode = .foods
    @State private var showingNewItemForm = false
    @State private var showingNewMealForm = false
    @State private var searchText = ""
    
    // States for serving size prompts
    @State private var showingServingSizePrompt = false
    @State private var showingMealServingSizePrompt = false
    @State private var selectedFoodItem: FoodItem?
    @State private var selectedMeal: Meal?
    
    // States for new food item
    @State private var name = ""
    @State private var servingSize = ""
    @State private var calories = ""
    @State private var protein = ""
    @State private var fat = ""
    @State private var carbs = ""
    @State private var sugar = ""
    
    // States for new meal
    @State private var mealName = ""
    @State private var mealItems: [FoodItem] = []
    @State private var showingAddFoodToMealSheet = false
    
    enum LoggingMode {
        case foods
        case meals
    }
    
    var filteredItems: [FoodItem] {
        let allItems = nutritionStore.foodItems
        
        // When search is empty, show recent items for the category or all items if no recent items exist
        if searchText.isEmpty {
            let recentItems = nutritionStore.getRecentFoodItems(for: category)
            return recentItems.isEmpty ? allItems : recentItems
        } else {
            return allItems.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var meals: [Meal] {
        if searchText.isEmpty {
            return nutritionStore.meals
        } else {
            return nutritionStore.meals.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground).edgesIgnoringSafeArea(.all)
                
                if showingNewItemForm {
                    // New food item form
                    NewFoodItemForm()
                } else if showingNewMealForm {
                    // New meal form
                    NewMealForm()
                } else {
                    // Main view with search and items
                    VStack(spacing: 0) {
                        // Search bar
                        SearchBar(text: $searchText)
                            .padding()
                            .background(Color(.systemBackground))
                        
                        // Mode selector
                        HStack(spacing: 0) {
                            ForEach([LoggingMode.foods, LoggingMode.meals], id: \.self) { mode in
                                Button(action: {
                                    withAnimation {
                                        selectedMode = mode
                                    }
                                }) {
                                    Text(mode == .foods ? "Foods" : "Meals")
                                        .fontWeight(selectedMode == mode ? .bold : .regular)
                                        .padding(.vertical, 12)
                                        .frame(maxWidth: .infinity)
                                }
                                .background(
                                    selectedMode == mode ?
                                    Color.accentColor.opacity(0.1) : Color.clear
                                )
                                .overlay(
                                    selectedMode == mode ?
                                    Rectangle()
                                        .frame(height: 2)
                                        .foregroundColor(.accentColor)
                                        .offset(y: 16) : nil,
                                    alignment: .bottom
                                )
                            }
                        }
                        .background(Color(.systemBackground))
                        
                        // Add new button
                        Button(action: {
                            if selectedMode == .foods {
                                showingNewItemForm = true
                            } else {
                                showingNewMealForm = true
                            }
                        }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text(selectedMode == .foods ? "Add New Food Item" : "Create New Meal")
                                    .fontWeight(.medium)
                            }
                            .foregroundColor(.accentColor)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity)
                            .background(Color(.systemBackground))
                            .cornerRadius(8)
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                        }
                        
                        // Items list title
                        Text(searchText.isEmpty ?
                             (selectedMode == .foods ? "Recent Foods" : "Available Meals") :
                             "Search Results")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                            .padding(.top, 8)
                            .padding(.bottom, 4)
                        
                        // List content
                        if selectedMode == .foods {
                            // Foods list
                            if filteredItems.isEmpty {
                                EmptyStateView(
                                    message: "No food items found",
                                    buttonAction: { showingNewItemForm = true },
                                    buttonLabel: "Add New Food Item"
                                )
                            } else {
                                FoodItemsList()
                            }
                        } else {
                            // Meals list
                            if meals.isEmpty {
                                EmptyStateView(
                                    message: "No meals found",
                                    buttonAction: { showingNewMealForm = true },
                                    buttonLabel: "Create New Meal"
                                )
                            } else {
                                MealsList()
                            }
                        }
                    }
                }
            }
            .navigationTitle(
                showingNewItemForm ? "New Food Item" :
                    showingNewMealForm ? "Create New Meal" :
                    "Add to \(category.rawValue)"
            )
            .navigationBarItems(
                leading: Button("Cancel") {
                    if showingNewItemForm {
                        showingNewItemForm = false
                    } else if showingNewMealForm {
                        showingNewMealForm = false
                        mealName = ""
                        mealItems = []
                    } else {
                        isPresented = false
                    }
                },
                trailing: Group {
                    if showingNewItemForm {
                        Button("Save") {
                            saveNewFoodItem()
                        }
                        .disabled(name.isEmpty || servingSize.isEmpty || calories.isEmpty)
                        .fontWeight(.bold)
                    } else if showingNewMealForm {
                        Button("Save") {
                            saveNewMeal()
                        }
                        .disabled(mealName.isEmpty || mealItems.isEmpty)
                        .fontWeight(.bold)
                    } else {
                        EmptyView()
                    }
                }
            )
            .sheet(isPresented: $showingAddFoodToMealSheet) {
                FoodItemPickerView(selectedItems: $mealItems)
                    .environmentObject(nutritionStore)
            }
            .sheet(isPresented: $showingServingSizePrompt) {
                if let foodItem = selectedFoodItem {
                    ServingSizePrompt(
                        foodItem: foodItem,
                        category: category,
                        selectedDate: selectedDate,
                        onCompletion: {
                            isPresented = false
                        }
                    )
                    .environmentObject(nutritionStore)
                }
            }
            .sheet(isPresented: $showingMealServingSizePrompt) {
                if let meal = selectedMeal {
                    MealServingSizePrompt(
                        meal: meal,
                        category: category,
                        selectedDate: selectedDate,
                        onCompletion: {
                            isPresented = false
                        }
                    )
                    .environmentObject(nutritionStore)
                }
            }
        }
    }
    
    @ViewBuilder
    private func FoodItemsList() -> some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredItems) { item in
                    Button(action: {
                        // Show serving size prompt instead of logging directly
                        selectedFoodItem = item
                        showingServingSizePrompt = true
                    }) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.name)
                                    .font(.headline)
                                
                                Text("\(Int(item.servingSize))g • \(Int(item.calories)) calories")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                HStack(spacing: 8) {
                                    if let protein = item.protein {
                                        Text("P: \(Int(protein))g")
                                            .foregroundColor(.blue)
                                    }
                                    if let fat = item.fat {
                                        Text("F: \(Int(fat))g")
                                            .foregroundColor(.yellow)
                                    }
                                }
                                .font(.caption)
                                
                                Text("Add")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 3)
                                    .background(Color.accentColor)
                                    .foregroundColor(.white)
                                    .cornerRadius(4)
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal)
                }
            }
            .padding(.bottom)
        }
    }
    
    @ViewBuilder
    private func MealsList() -> some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(meals) { meal in
                    Button(action: {
                        // Show meal serving size prompt
                        selectedMeal = meal
                        showingMealServingSizePrompt = true
                    }) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(meal.name)
                                    .font(.headline)
                                
                                Spacer()
                                
                                Text("\(Int(meal.totalCalories)) cal")
                                    .font(.subheadline)
                                    .foregroundColor(.orange)
                            }
                            
                            Divider()
                            
                            HStack {
                                Text("\(meal.foodItems.count) items")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                                
                                HStack(spacing: 8) {
                                    Text("P: \(Int(meal.totalProtein))g")
                                        .foregroundColor(.blue)
                                    Text("F: \(Int(meal.totalFat))g")
                                        .foregroundColor(.yellow)
                                    Text("C: \(Int(meal.totalCarbs))g")
                                        .foregroundColor(.green)
                                }
                                .font(.caption)
                            }
                            
                            HStack {
                                Spacer()
                                
                                Text("Add")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 3)
                                    .background(Color.accentColor)
                                    .foregroundColor(.white)
                                    .cornerRadius(4)
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal)
                }
            }
            .padding(.bottom)
        }
    }
    
    @ViewBuilder
    private func NewFoodItemForm() -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Group {
                    FormField(title: "Name", text: $name, placeholder: "e.g. Banana")
                    
                    FormField(
                        title: "Serving Size (g)",
                        text: $servingSize,
                        placeholder: "e.g. 118",
                        keyboardType: .decimalPad
                    )
                    
                    FormField(
                        title: "Calories",
                        text: $calories,
                        placeholder: "e.g. 105",
                        keyboardType: .decimalPad
                    )
                    
                    FormField(
                        title: "Protein (g)",
                        text: $protein,
                        placeholder: "e.g. 1.3",
                        keyboardType: .decimalPad
                    )
                    
                    FormField(
                        title: "Fat (g)",
                        text: $fat,
                        placeholder: "e.g. 0.4",
                        keyboardType: .decimalPad
                    )
                    
                    FormField(
                        title: "Carbs (g)",
                        text: $carbs,
                        placeholder: "e.g. 27",
                        keyboardType: .decimalPad
                    )
                    
                    FormField(
                        title: "Sugar (g)",
                        text: $sugar,
                        placeholder: "e.g. 14.4",
                        keyboardType: .decimalPad
                    )
                }
                .padding(.horizontal)
                
                // Preview card
                if !name.isEmpty && !calories.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Preview")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(name)
                                    .font(.headline)
                                
                                Text("\(servingSize.isEmpty ? "0" : servingSize)g • \(calories.isEmpty ? "0" : calories) calories")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            HStack(spacing: 12) {
                                NutrientPreview(label: "P", value: protein.isEmpty ? "0" : protein, color: .blue)
                                NutrientPreview(label: "F", value: fat.isEmpty ? "0" : fat, color: .yellow)
                                NutrientPreview(label: "C", value: carbs.isEmpty ? "0" : carbs, color: .green)
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                        .padding(.horizontal)
                    }
                    .padding(.top)
                }
            }
            .padding(.top, 20)
        }
    }
    
    @ViewBuilder
    private func NewMealForm() -> some View {
        VStack(spacing: 20) {
            // Meal name field
            FormField(title: "Meal Name", text: $mealName, placeholder: "e.g. Breakfast Bowl")
                .padding(.horizontal)
                .padding(.top, 20)
            
            // Food items section
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Food Items")
                        .font(.headline)
                    
                    Spacer()
                    
                    Button(action: {
                        showingAddFoodToMealSheet = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Food")
                        }
                        .font(.subheadline)
                        .foregroundColor(.accentColor)
                    }
                }
                .padding(.horizontal)
                
                if mealItems.isEmpty {
                    Text("No food items added yet")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 30)
                } else {
                    VStack(spacing: 0) {
                        ForEach(mealItems) { item in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.name)
                                        .font(.body)
                                    
                                    Text("\(Int(item.servingSize))g")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("\(Int(item.calories)) cal")
                                        .font(.subheadline)
                                        .foregroundColor(.orange)
                                    
                                    HStack(spacing: 6) {
                                        if let protein = item.protein {
                                            Text("P: \(Int(protein))g")
                                                .foregroundColor(.blue)
                                        }
                                        if let fat = item.fat {
                                            Text("F: \(Int(fat))g")
                                                .foregroundColor(.yellow)
                                        }
                                    }
                                    .font(.caption)
                                }
                                
                                Button(action: {
                                    removeItemFromMeal(item)
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.secondary)
                                        .padding(.leading, 8)
                                }
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal)
                            
                            if item.id != mealItems.last?.id {
                                Divider()
                                    .padding(.leading)
                            }
                        }
                    }
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    
                    // Meal summary
                    MealSummaryView(items: mealItems)
                        .padding(.horizontal)
                        .padding(.top, 12)
                }
            }
            
            Spacer()
        }
    }
    
    private func saveNewFoodItem() {
        guard let servingSizeDouble = Double(servingSize),
              let caloriesDouble = Double(calories) else { return }
        
        let newItem = FoodItem(
            name: name,
            servingSize: servingSizeDouble,
            calories: caloriesDouble,
            protein: Double(protein),
            fat: Double(fat),
            carbs: Double(carbs),
            sugar: Double(sugar),
            category: category
        )
        
        // First add the new food item to the database
        nutritionStore.addFoodItem(newItem)
        
        // Then show serving size prompt
        selectedFoodItem = newItem
        showingNewItemForm = false
        showingServingSizePrompt = true
    }
    
    private func saveNewMeal() {
        guard !mealName.isEmpty, !mealItems.isEmpty else { return }
        
        let newMeal = Meal(
            name: mealName,
            foodItems: mealItems
        )
        
        nutritionStore.addMeal(newMeal)
        
        // Show serving size prompt for the new meal
        selectedMeal = newMeal
        showingNewMealForm = false
        showingMealServingSizePrompt = true
    }
    
    private func removeItemFromMeal(_ item: FoodItem) {
        mealItems.removeAll { $0.id == item.id }
    }
}

struct EmptyStateView: View {
    let message: String
    let buttonAction: () -> Void
    let buttonLabel: String
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "plus.circle")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text(message)
                .font(.headline)
                .foregroundColor(.secondary)
            
            Button(action: buttonAction) {
                Text(buttonLabel)
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.accentColor)
                    .cornerRadius(12)
            }
            
            Spacer()
        }
    }
}

struct MealSummaryView: View {
    let items: [FoodItem]
    
    var totalCalories: Double {
        items.reduce(0) { $0 + $1.calories }
    }
    
    var totalProtein: Double {
        items.reduce(0) { $0 + ($1.protein ?? 0) }
    }
    
    var totalFat: Double {
        items.reduce(0) { $0 + ($1.fat ?? 0) }
    }
    
    var totalCarbs: Double {
        items.reduce(0) { $0 + ($1.carbs ?? 0) }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Meal Totals")
                .font(.headline)
            
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Calories:")
                            .foregroundColor(.secondary)
                        Text("\(Int(totalCalories))")
                            .foregroundColor(.orange)
                            .fontWeight(.semibold)
                    }
                    
                    HStack {
                        Text("Protein:")
                            .foregroundColor(.secondary)
                        Text("\(Int(totalProtein))g")
                            .foregroundColor(.blue)
                            .fontWeight(.semibold)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Fat:")
                            .foregroundColor(.secondary)
                        Text("\(Int(totalFat))g")
                            .foregroundColor(.yellow)
                            .fontWeight(.semibold)
                    }
                    
                    HStack {
                        Text("Carbs:")
                            .foregroundColor(.secondary)
                        Text("\(Int(totalCarbs))g")
                            .foregroundColor(.green)
                            .fontWeight(.semibold)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}

struct FoodItemPickerView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var nutritionStore: NutritionStore
    @Binding var selectedItems: [FoodItem]
    
    @State private var searchText = ""
    @State private var showingNewItemForm = false
    
    // States for new food item
    @State private var name = ""
    @State private var servingSize = ""
    @State private var calories = ""
    @State private var protein = ""
    @State private var fat = ""
    @State private var carbs = ""
    @State private var sugar = ""
    
    var filteredItems: [FoodItem] {
        let allItems = nutritionStore.foodItems
        
        if searchText.isEmpty {
            return allItems
        } else {
            return allItems.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                if showingNewItemForm {
                    NewFoodItemForm()
                } else {
                    VStack(spacing: 0) {
                        SearchBar(text: $searchText)
                            .padding()
                        
                        HStack {
                            Text("Select Foods for Meal")
                                .font(.headline)
                            
                            Spacer()
                            
                            Button(action: {
                                showingNewItemForm = true
                            }) {
                                Text("Add New Food")
                                    .foregroundColor(.accentColor)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                        
                        List {
                            ForEach(filteredItems) { item in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.name)
                                            .font(.body)
                                        
                                        HStack {
                                            Text("\(Int(item.servingSize))g")
                                            Text("•")
                                            Text("\(Int(item.calories)) cal")
                                        }
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    if selectedItems.contains(where: { $0.id == item.id }) {
                                        Button(action: {
                                            removeFromSelection(item)
                                        }) {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.accentColor)
                                                .font(.title3)
                                        }
                                    } else {
                                        Button(action: {
                                            addToSelection(item)
                                        }) {
                                            Image(systemName: "circle")
                                                .foregroundColor(.secondary)
                                                .font(.title3)
                                        }
                                    }
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    if selectedItems.contains(where: { $0.id == item.id }) {
                                        removeFromSelection(item)
                                    } else {
                                        addToSelection(item)
                                    }
                                }
                            }
                        }
                        
                        // Bottom bar showing selected items count
                        if !selectedItems.isEmpty {
                            HStack {
                                Text("\(selectedItems.count) items selected")
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                                
                                Button(action: {
                                    presentationMode.wrappedValue.dismiss()
                                }) {
                                    Text("Done")
                                        .fontWeight(.bold)
                                }
                                .foregroundColor(.accentColor)
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: -1)
                        }
                    }
                }
            }
            .navigationTitle(showingNewItemForm ? "New Food Item" : "Add Foods to Meal")
            .navigationBarItems(
                leading: Button("Cancel") {
                    if showingNewItemForm {
                        showingNewItemForm = false
                    } else {
                        presentationMode.wrappedValue.dismiss()
                    }
                },
                trailing: showingNewItemForm ? Button("Save") {
                    saveNewFoodItem()
                }
                .disabled(name.isEmpty || servingSize.isEmpty || calories.isEmpty)
                .fontWeight(.bold) : nil
            )
        }
    }
    
    @ViewBuilder
    private func NewFoodItemForm() -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Group {
                    FormField(title: "Name", text: $name, placeholder: "e.g. Banana")
                    
                    FormField(
                        title: "Serving Size (g)",
                        text: $servingSize,
                        placeholder: "e.g. 118",
                        keyboardType: .decimalPad
                    )
                    
                    FormField(
                        title: "Calories",
                        text: $calories,
                        placeholder: "e.g. 105",
                        keyboardType: .decimalPad
                    )
                    
                    FormField(
                        title: "Protein (g)",
                        text: $protein,
                        placeholder: "e.g. 1.3",
                        keyboardType: .decimalPad
                    )
                    
                    FormField(
                        title: "Fat (g)",
                        text: $fat,
                        placeholder: "e.g. 0.4",
                        keyboardType: .decimalPad
                    )
                    
                    FormField(
                        title: "Carbs (g)",
                        text: $carbs,
                        placeholder: "e.g. 27",
                        keyboardType: .decimalPad
                    )
                    
                    FormField(
                        title: "Sugar (g)",
                        text: $sugar,
                        placeholder: "e.g. 14.4",
                        keyboardType: .decimalPad
                    )
                }
                .padding(.horizontal)
            }
            .padding(.top, 20)
        }
    }
    
    private func addToSelection(_ item: FoodItem) {
        if !selectedItems.contains(where: { $0.id == item.id }) {
            selectedItems.append(item)
        }
    }
    
    private func removeFromSelection(_ item: FoodItem) {
        selectedItems.removeAll { $0.id == item.id }
    }
    
    private func saveNewFoodItem() {
        guard let servingSizeDouble = Double(servingSize),
              let caloriesDouble = Double(calories) else { return }
        
        let newItem = FoodItem(
            name: name,
            servingSize: servingSizeDouble,
            calories: caloriesDouble,
            protein: Double(protein),
            fat: Double(fat),
            carbs: Double(carbs),
            sugar: Double(sugar)
        )
        
        nutritionStore.addFoodItem(newItem)
        addToSelection(newItem)
        showingNewItemForm = false
    }
}

struct FormField: View {
    let title: String
    @Binding var text: String
    var placeholder: String
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
        }
    }
}

struct NutrientPreview: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("\(value)g")
                .font(.subheadline)
                .foregroundColor(color)
                .fontWeight(.semibold)
        }
        .frame(width: 40)
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search food items", text: $text)
                .autocapitalization(.none)
                .disableAutocorrection(true)
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal)
    }
}
