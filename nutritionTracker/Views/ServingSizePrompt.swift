import SwiftUI

struct ServingSizePrompt: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var nutritionStore: NutritionStore
    
    let foodItem: FoodItem
    let category: MealCategory
    let selectedDate: Date
    let onCompletion: () -> Void
    
    @State private var servingMultiplier: Double = 1.0
    
    var adjustedValues: (
        servingSize: Double,
        calories: Double,
        protein: Double?,
        fat: Double?,
        carbs: Double?,
        sugar: Double?
    ) {
        return (
            servingSize: foodItem.servingSize * servingMultiplier,
            calories: foodItem.calories * servingMultiplier,
            protein: foodItem.protein.map { $0 * servingMultiplier },
            fat: foodItem.fat.map { $0 * servingMultiplier },
            carbs: foodItem.carbs.map { $0 * servingMultiplier },
            sugar: foodItem.sugar.map { $0 * servingMultiplier }
        )
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Food item info
                VStack(alignment: .center, spacing: 8) {
                    Text(foodItem.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Standard serving: \(Int(foodItem.servingSize))g")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 20)
                
                // Serving size selector
                VStack(spacing: 16) {
                    Text("Serving Size")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    HStack {
                        Button(action: { decreaseServing() }) {
                            Image(systemName: "minus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.accentColor)
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 8) {
                            Text("\(servingMultiplier, specifier: "%.1f")")
                                .font(.system(size: 32, weight: .bold))
                            
                            Text("servings")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button(action: { increaseServing() }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.accentColor)
                        }
                    }
                    .padding(.horizontal, 40)
                    
                    Text("\(Int(adjustedValues.servingSize))g")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Nutritional info preview
                VStack(spacing: 16) {
                    Text("Nutritional Info")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    HStack(spacing: 20) {
                        NutrientInfoItem(
                            value: Int(adjustedValues.calories),
                            unit: "",
                            label: "Calories",
                            color: .orange
                        )
                        
                        if let protein = adjustedValues.protein {
                            NutrientInfoItem(
                                value: Int(protein),
                                unit: "g",
                                label: "Protein",
                                color: .blue
                            )
                        }
                        
                        if let fat = adjustedValues.fat {
                            NutrientInfoItem(
                                value: Int(fat),
                                unit: "g",
                                label: "Fat",
                                color: .yellow
                            )
                        }
                        
                        if let carbs = adjustedValues.carbs {
                            NutrientInfoItem(
                                value: Int(carbs),
                                unit: "g",
                                label: "Carbs",
                                color: .green
                            )
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
                
                Spacer()
                
                // Log button
                Button(action: {
                    logFoodItem()
                }) {
                    Text("Add to \(category.rawValue)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func decreaseServing() {
        if servingMultiplier > 0.1 {
            servingMultiplier -= 0.1
        }
    }
    
    private func increaseServing() {
        if servingMultiplier < 10.0 {
            servingMultiplier += 0.1
        }
    }
    
    private func logFoodItem() {
        nutritionStore.logFoodItem(
            foodItem,
            withServingMultiplier: servingMultiplier,
            to: category,
            on: selectedDate
        )
        
        onCompletion()
        presentationMode.wrappedValue.dismiss()
    }
}

struct NutrientInfoItem: View {
    let value: Int
    let unit: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)\(unit)")
                .font(.headline)
                .foregroundColor(color)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct MealServingSizePrompt: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var nutritionStore: NutritionStore
    
    let meal: Meal
    let category: MealCategory
    let selectedDate: Date
    let onCompletion: () -> Void
    
    @State private var servingMultiplier: Double = 1.0
    
    // Calculate values directly without using the nutritionStore
    private var mealTotals: (calories: Double, protein: Double, fat: Double, carbs: Double) {
        var calories: Double = 0
        var protein: Double = 0
        var fat: Double = 0
        var carbs: Double = 0
        
        for item in meal.foodItems {
            calories += item.calories
            if let p = item.protein { protein += p }
            if let f = item.fat { fat += f }
            if let c = item.carbs { carbs += c }
        }
        
        return (calories: calories, protein: protein, fat: fat, carbs: carbs)
    }
    
    private var adjustedCalories: Double {
        return mealTotals.calories * servingMultiplier
    }
    
    private var adjustedProtein: Double {
        return mealTotals.protein * servingMultiplier
    }
    
    private var adjustedFat: Double {
        return mealTotals.fat * servingMultiplier
    }
    
    private var adjustedCarbs: Double {
        return mealTotals.carbs * servingMultiplier
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Meal info
                VStack(alignment: .center, spacing: 8) {
                    Text(meal.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("\(meal.foodItems.count) items")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 20)
                
                // Serving size selector
                VStack(spacing: 16) {
                    Text("Serving Size")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    HStack {
                        Button(action: { decreaseServing() }) {
                            Image(systemName: "minus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.accentColor)
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 8) {
                            Text("\(servingMultiplier, specifier: "%.1f")")
                                .font(.system(size: 32, weight: .bold))
                            
                            Text("servings")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button(action: { increaseServing() }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.accentColor)
                        }
                    }
                    .padding(.horizontal, 40)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Nutritional info preview
                VStack(spacing: 16) {
                    Text("Nutritional Info")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    HStack(spacing: 20) {
                        NutrientInfoItem(
                            value: Int(adjustedCalories),
                            unit: "",
                            label: "Calories",
                            color: .orange
                        )
                        
                        NutrientInfoItem(
                            value: Int(adjustedProtein),
                            unit: "g",
                            label: "Protein",
                            color: .blue
                        )
                        
                        NutrientInfoItem(
                            value: Int(adjustedFat),
                            unit: "g",
                            label: "Fat",
                            color: .yellow
                        )
                        
                        NutrientInfoItem(
                            value: Int(adjustedCarbs),
                            unit: "g",
                            label: "Carbs",
                            color: .green
                        )
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Meal items list
                VStack(alignment: .leading, spacing: 12) {
                    Text("Includes")
                        .font(.headline)
                    
                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(meal.foodItems) { item in
                                HStack {
                                    Text(item.name)
                                        .font(.subheadline)
                                    
                                    Spacer()
                                    
                                    Text("\(Int(item.calories * servingMultiplier)) cal")
                                        .font(.caption)
                                        .foregroundColor(.orange)
                                }
                                .padding(.vertical, 6)
                                
                                if item.id != meal.foodItems.last?.id {
                                    Divider()
                                }
                            }
                        }
                    }
                    .frame(height: 150)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
                
                Spacer()
                
                // Log button
                Button(action: {
                    logMeal()
                }) {
                    Text("Add to \(category.rawValue)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func decreaseServing() {
        if servingMultiplier > 0.1 {
            servingMultiplier -= 0.1
        }
    }
    
    private func increaseServing() {
        if servingMultiplier < 10.0 {
            servingMultiplier += 0.1
        }
    }
    
    private func logMeal() {
        // Log all food items in the meal with the selected serving multiplier
        for foodItem in meal.foodItems {
            nutritionStore.logFoodItem(
                foodItem,
                withServingMultiplier: servingMultiplier,
                to: category,
                on: selectedDate
            )
        }
        
        onCompletion()
        presentationMode.wrappedValue.dismiss()
    }
}
