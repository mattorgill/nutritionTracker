//
//  Meals.swift
//  nutritionTracker
//
//  Created by Matthew Orgill on 4/3/25.
//

import Foundation

struct Meal: Identifiable, Codable {
    let id: UUID
    var name: String
    var foodItems: [FoodItem]
    var dateCreated: Date
    
    init(id: UUID = UUID(), name: String, foodItems: [FoodItem], dateCreated: Date = Date()) {
        self.id = id
        self.name = name
        self.foodItems = foodItems
        self.dateCreated = dateCreated
    }
    
    // Computed properties for meal totals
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
}
