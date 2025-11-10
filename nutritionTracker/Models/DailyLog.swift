import Foundation

struct DailyLog: Identifiable, Codable {
    let id: UUID
    let date: Date
    var foodItems: [FoodItem]
    
    init(id: UUID = UUID(), date: Date = Date(), foodItems: [FoodItem] = []) {
        self.id = id
        self.date = date
        self.foodItems = foodItems
    }
    
    // Computed properties for daily totals
    var totalCalories: Double {
        foodItems.reduce(0) { $0 + $1.calories }
    }
    
    var totalProtein: Double {
        foodItems.reduce(0) { $0 + ($1.protein ?? 0) }
    }
    
    var totalFat: Double {
        foodItems.reduce(0) { $0 + ($1.fat ?? 0) }
    }
    
    var totalCarbs: Double {
        foodItems.reduce(0) { $0 + ($1.carbs ?? 0) }
    }
    
    var totalSugar: Double {
        foodItems.reduce(0) { $0 + ($1.sugar ?? 0) }
    }
    
    // Get food items by category
    func foodItems(for category: MealCategory) -> [FoodItem] {
        foodItems.filter { $0.category == category }
    }
    
    // Calculate totals for a specific category
    func categoryTotals(for category: MealCategory) -> (calories: Double, protein: Double, fat: Double, carbs: Double, sugar: Double) {
        let items = foodItems(for: category)
        return (
            calories: items.reduce(0) { $0 + $1.calories },
            protein: items.reduce(0) { $0 + ($1.protein ?? 0) },
            fat: items.reduce(0) { $0 + ($1.fat ?? 0) },
            carbs: items.reduce(0) { $0 + ($1.carbs ?? 0) },
            sugar: items.reduce(0) { $0 + ($1.sugar ?? 0) }
        )
    }
}
