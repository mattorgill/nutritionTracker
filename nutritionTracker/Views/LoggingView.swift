import SwiftUI

struct LoggingView: View {
    @EnvironmentObject var nutritionStore: NutritionStore
    @State private var showingAddFoodSheet = false
    @State private var selectedCategory: MealCategory?
    @State private var refreshID = UUID()
    @State private var selectedDate: Date = Date()
    @State private var showingFoodItemEditor = false
    @State private var selectedFoodItem: FoodItem?
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return formatter
    }()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Date selector
                    DateSelectorView(
                        selectedDate: $selectedDate,
                        dateFormatter: dateFormatter
                    )
                    .padding(.horizontal)
                    
                    // Daily nutrition summary
                    DailyNutritionSummary(selectedDate: selectedDate)
                        .padding(.horizontal)
                    
                    // Category sections
                    ForEach(MealCategory.allCases, id: \.self) { category in
                        MealCategorySection(
                            category: category,
                            showingAddFoodSheet: $showingAddFoodSheet,
                            selectedCategory: $selectedCategory,
                            refreshID: $refreshID,
                            selectedDate: selectedDate,
                            onFoodItemTap: { foodItem in
                                selectedFoodItem = foodItem
                                showingFoodItemEditor = true
                            }
                        )
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
                .id(refreshID)
            }
            .navigationTitle("Food Log")
            .background(Color(.systemGroupedBackground))
            .refreshable {
                refreshID = UUID()
            }
            .sheet(isPresented: $showingAddFoodSheet) {
                if let category = selectedCategory {
                    AddFoodSheet(
                        category: category,
                        isPresented: $showingAddFoodSheet,
                        selectedDate: selectedDate
                    )
                    .environmentObject(nutritionStore)
                }
            }
            .sheet(isPresented: $showingFoodItemEditor) {
                if let foodItem = selectedFoodItem {
                    FoodItemEditorSheet(
                        isPresented: $showingFoodItemEditor,
                        foodItem: foodItem,
                        selectedDate: selectedDate
                    )
                    .environmentObject(nutritionStore)
                }
            }
        }
    }
}

struct DateSelectorView: View {
    @Binding var selectedDate: Date
    let dateFormatter: DateFormatter
    
    var body: some View {
        HStack(spacing: 20) {
            Button(action: {
                goToPreviousDay()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.accentColor)
            }
            
            Text(dateFormatter.string(from: selectedDate))
                .font(.headline)
                .frame(minWidth: 120)
            
            Button(action: {
                goToNextDay()
            }) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.accentColor)
            }
        }
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
    
    private func goToPreviousDay() {
        withAnimation {
            selectedDate = Calendar.current.date(byAdding: .day, value: -1, to: selectedDate) ?? selectedDate
        }
    }
    
    private func goToNextDay() {
        withAnimation {
            selectedDate = Calendar.current.date(byAdding: .day, value: 1, to: selectedDate) ?? selectedDate
        }
    }
}

struct DailyNutritionSummary: View {
    @EnvironmentObject var nutritionStore: NutritionStore
    let selectedDate: Date
    
    // Hard-coded goals for now (would come from settings)
    let calorieGoal: Double = 2000
    let proteinGoal: Double = 150
    let fatGoal: Double = 65
    let carbsGoal: Double = 200
    let sugarGoal: Double = 50
    
    var body: some View {
        let dailyLog = nutritionStore.getDayLog(for: selectedDate)
        
        return VStack(spacing: 12) {
            Text("Today's Nutrition")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 8) {
                NutrientProgressRow(
                    label: "Calories",
                    current: dailyLog.totalCalories,
                    goal: calorieGoal,
                    unit: "",
                    color: .orange
                )
                
                NutrientProgressRow(
                    label: "Protein",
                    current: dailyLog.totalProtein,
                    goal: proteinGoal,
                    unit: "g",
                    color: .blue
                )
                
                NutrientProgressRow(
                    label: "Fat",
                    current: dailyLog.totalFat,
                    goal: fatGoal,
                    unit: "g",
                    color: .yellow
                )
                
                NutrientProgressRow(
                    label: "Carbs",
                    current: dailyLog.totalCarbs,
                    goal: carbsGoal,
                    unit: "g",
                    color: .green
                )
                
                NutrientProgressRow(
                    label: "Sugar",
                    current: dailyLog.totalSugar,
                    goal: sugarGoal,
                    unit: "g",
                    color: .pink
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

struct NutrientProgressRow: View {
    let label: String
    let current: Double
    let goal: Double
    let unit: String
    let color: Color
    
    var percentage: Double {
        if goal > 0 {
            return min(current / goal, 1.0)
        }
        return 0
    }
    
    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(label)
                    .font(.subheadline)
                
                Spacer()
                
                Text("\(Int(current))/\(Int(goal))\(unit)")
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            
            ProgressBar(value: percentage, color: color)
                .frame(height: 6)
        }
    }
}

struct ProgressBar: View {
    var value: Double
    var color: Color
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .opacity(0.2)
                    .foregroundColor(color)
                
                Rectangle()
                    .frame(width: min(CGFloat(value) * geometry.size.width, geometry.size.width), height: geometry.size.height)
                    .foregroundColor(color)
            }
            .cornerRadius(10)
        }
    }
}

struct MealCategorySection: View {
    let category: MealCategory
    @Binding var showingAddFoodSheet: Bool
    @Binding var selectedCategory: MealCategory?
    @Binding var refreshID: UUID
    let selectedDate: Date
    let onFoodItemTap: (FoodItem) -> Void
    @EnvironmentObject var nutritionStore: NutritionStore
    
    var body: some View {
        let dayLog = nutritionStore.getDayLog(for: selectedDate)
        let items = dayLog.foodItems(for: category)
        let totals = dayLog.categoryTotals(for: category)
        
        return VStack(alignment: .leading, spacing: 12) {
            // Section header with title
            HStack {
                Text(category.rawValue)
                    .font(.headline)
                
                Spacer()
            }
            
            // Category content
            VStack(spacing: 12) {
                // Summary bar with add button
                HStack {
                    // Short summary (calories, protein, fat)
                    HStack(spacing: 12) {
                        Text("\(Int(totals.calories)) cal")
                            .foregroundColor(.orange)
                        
                        Text("P: \(Int(totals.protein))g")
                            .foregroundColor(.blue)
                        
                        Text("F: \(Int(totals.fat))g")
                            .foregroundColor(.yellow)
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    
                    Spacer()
                    
                    // Add food button
                    Button(action: {
                        selectedCategory = category
                        showingAddFoodSheet = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(.accentColor)
                    }
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(Color(.systemGray6))
                .cornerRadius(8)
                
                // Food items list
                if items.isEmpty {
                    Text("No items logged")
                        .foregroundColor(.secondary)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                } else {
                    ForEach(items) { item in
                        Button(action: {
                            onFoodItemTap(item)
                        }) {
                            FoodItemRow(item: item)
                                .padding(.vertical, 6)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        if item.id != items.last?.id {
                            Divider()
                        }
                    }
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
    }
}

struct FoodItemRow: View {
    let item: FoodItem
    @EnvironmentObject var nutritionStore: NutritionStore
    
    var body: some View {
        HStack {
            // Food info
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.body)
                
                Text("\(Int(item.servingSize))g")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Nutrition values
            HStack(spacing: 8) {
                Text("\(Int(item.calories)) cal")
                    .foregroundColor(.orange)
                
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
            .fontWeight(.medium)
        }
        .contentShape(Rectangle())
    }
}

struct FoodItemEditorSheet: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var nutritionStore: NutritionStore
    @Binding var isPresented: Bool
    
    let foodItem: FoodItem
    let selectedDate: Date
    
    @State private var servingMultiplier: Double = 1.0
    @State private var servingSizeText: String = ""
    
    private var originalItemBaseValues: (
        servingSize: Double,
        calories: Double,
        protein: Double?,
        fat: Double?,
        carbs: Double?,
        sugar: Double?
    ) {
        // Get the original base values (per serving) from the food database
        if let originalItem = nutritionStore.foodItems.first(where: { $0.name == foodItem.name }) {
            return (
                originalItem.servingSize,
                originalItem.calories,
                originalItem.protein,
                originalItem.fat,
                originalItem.carbs,
                originalItem.sugar
            )
        }
        
        // If not found, use the current item values
        return (
            foodItem.servingSize,
            foodItem.calories,
            foodItem.protein,
            foodItem.fat,
            foodItem.carbs,
            foodItem.sugar
        )
    }
    
    private var adjustedValues: (
        servingSize: Double,
        calories: Double,
        protein: Double?,
        fat: Double?,
        carbs: Double?,
        sugar: Double?
    ) {
        return (
            originalItemBaseValues.servingSize * servingMultiplier,
            originalItemBaseValues.calories * servingMultiplier,
            originalItemBaseValues.protein.map { $0 * servingMultiplier },
            originalItemBaseValues.fat.map { $0 * servingMultiplier },
            originalItemBaseValues.carbs.map { $0 * servingMultiplier },
            originalItemBaseValues.sugar.map { $0 * servingMultiplier }
        )
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Food Item")) {
                    HStack {
                        Text("Name")
                        Spacer()
                        Text(foodItem.name)
                            .foregroundColor(.secondary)
                    }
                    
                    Stepper(value: $servingMultiplier, in: 0.1...10.0, step: 0.1) {
                        HStack {
                            Text("Serving Size")
                            Spacer()
                            
                            VStack(alignment: .trailing) {
                                Text("\(servingMultiplier, specifier: "%.1f") serving(s)")
                                    .foregroundColor(.secondary)
                                
                                Text("\(Int(adjustedValues.servingSize))g")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
                
                Section(header: Text("Nutritional Information")) {
                    NutrientRow(label: "Calories", value: Int(adjustedValues.calories), unit: "", color: .orange)
                    
                    if let protein = adjustedValues.protein {
                        NutrientRow(label: "Protein", value: Int(protein), unit: "g", color: .blue)
                    }
                    
                    if let fat = adjustedValues.fat {
                        NutrientRow(label: "Fat", value: Int(fat), unit: "g", color: .yellow)
                    }
                    
                    if let carbs = adjustedValues.carbs {
                        NutrientRow(label: "Carbs", value: Int(carbs), unit: "g", color: .green)
                    }
                    
                    if let sugar = adjustedValues.sugar {
                        NutrientRow(label: "Sugar", value: Int(sugar), unit: "g", color: .pink)
                    }
                }
                
                Section {
                    Button(action: {
                        deleteItem()
                    }) {
                        Text("Remove Item")
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Edit Food Item")
            .navigationBarItems(
                leading: Button("Cancel") {
                    isPresented = false
                },
                trailing: Button("Save") {
                    saveChanges()
                }
                .fontWeight(.bold)
            )
            .onAppear {
                // Set initial serving multiplier to match the current item
                if let originalItem = nutritionStore.foodItems.first(where: { $0.name == foodItem.name }) {
                    // Calculate the current multiplier
                    servingMultiplier = foodItem.servingSize / originalItem.servingSize
                } else {
                    servingMultiplier = 1.0
                }
            }
        }
    }
    
    private func saveChanges() {
        let updatedItem = FoodItem(
            id: foodItem.id,
            name: foodItem.name,
            servingSize: adjustedValues.servingSize,
            calories: adjustedValues.calories,
            protein: adjustedValues.protein,
            fat: adjustedValues.fat,
            carbs: adjustedValues.carbs,
            sugar: adjustedValues.sugar,
            category: foodItem.category
        )
        
        nutritionStore.updateFoodItemInLog(fromID: foodItem.id, to: updatedItem, on: selectedDate)
        isPresented = false
    }
    
    private func deleteItem() {
        nutritionStore.removeItemFromLog(withID: foodItem.id, on: selectedDate)
        isPresented = false
    }
}

struct NutrientRow: View {
    let label: String
    let value: Int
    let unit: String
    let color: Color
    
    var body: some View {
        HStack {
            Text(label)
            
            Spacer()
            
            Text("\(value)\(unit)")
                .foregroundColor(color)
                .fontWeight(.medium)
        }
    }
}
