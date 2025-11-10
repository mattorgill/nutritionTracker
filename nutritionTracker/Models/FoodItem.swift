import Foundation

struct FoodItem: Identifiable, Codable {
    let id: UUID
    var name: String
    var servingSize: Double // in grams
    var calories: Double
    var protein: Double? // in grams
    var fat: Double? // in grams
    var carbs: Double? // in grams
    var sugar: Double? // in grams
    var lastUsedDate: Date?
    var category: MealCategory?
    
    init(id: UUID = UUID(), name: String, servingSize: Double, calories: Double,
         protein: Double? = nil, fat: Double? = nil, carbs: Double? = nil,
         sugar: Double? = nil, category: MealCategory? = nil) {
        self.id = id
        self.name = name
        self.servingSize = servingSize
        self.calories = calories
        self.protein = protein
        self.fat = fat
        self.carbs = carbs
        self.sugar = sugar
        self.category = category
        self.lastUsedDate = Date()
    }
}

enum MealCategory: String, Codable, CaseIterable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case snacks = "Snacks"
}
