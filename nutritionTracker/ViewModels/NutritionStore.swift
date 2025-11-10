import Foundation
import SwiftUI

class NutritionStore: ObservableObject {
    @Published var dailyLogs: [DailyLog] = []
    @Published var foodItems: [FoodItem] = []
    @Published var meals: [Meal] = []
    @Published var weightEntries: [WeightEntry] = []
    
    private let dailyLogsKey = "dailyLogs"
    private let foodItemsKey = "foodItems"
    private let mealsKey = "meals"
    private let weightEntriesKey = "weightEntries"
    
    init() {
        loadData()
        
        // If no data exists, initialize with sample data
        if foodItems.isEmpty {
            initializeSampleData()
        }
    }
    
    // MARK: - Data Management
    
    private func loadData() {
        if let data = UserDefaults.standard.data(forKey: dailyLogsKey),
           let logs = try? JSONDecoder().decode([DailyLog].self, from: data) {
            dailyLogs = logs
        }
        
        if let data = UserDefaults.standard.data(forKey: foodItemsKey),
           let items = try? JSONDecoder().decode([FoodItem].self, from: data) {
            foodItems = items
        }
        
        if let data = UserDefaults.standard.data(forKey: mealsKey),
           let savedMeals = try? JSONDecoder().decode([Meal].self, from: data) {
            meals = savedMeals
        }
        
        if let data = UserDefaults.standard.data(forKey: weightEntriesKey),
           let entries = try? JSONDecoder().decode([WeightEntry].self, from: data) {
            weightEntries = entries
        }
    }
    
    private func saveData() {
        if let encoded = try? JSONEncoder().encode(dailyLogs) {
            UserDefaults.standard.set(encoded, forKey: dailyLogsKey)
        }
        
        if let encoded = try? JSONEncoder().encode(foodItems) {
            UserDefaults.standard.set(encoded, forKey: foodItemsKey)
        }
        
        if let encoded = try? JSONEncoder().encode(meals) {
            UserDefaults.standard.set(encoded, forKey: mealsKey)
        }
        
        if let encoded = try? JSONEncoder().encode(weightEntries) {
            UserDefaults.standard.set(encoded, forKey: weightEntriesKey)
        }
    }
    
    func logFoodItem(_ item: FoodItem, withServingMultiplier multiplier: Double, to category: MealCategory, on date: Date) {
        // Create a copy of the food item with adjusted values based on the serving multiplier
        var scaledItem = item
        scaledItem.servingSize *= multiplier
        scaledItem.calories *= multiplier
        scaledItem.protein = item.protein.map { $0 * multiplier }
        scaledItem.fat = item.fat.map { $0 * multiplier }
        scaledItem.carbs = item.carbs.map { $0 * multiplier }
        scaledItem.sugar = item.sugar.map { $0 * multiplier }
        scaledItem.category = category
        scaledItem.lastUsedDate = Date()
        
        // Add the scaled item to the log
        addFoodItemToLog(scaledItem, to: category, on: date)
    }
    
    private func initializeSampleData() {
        // Add some sample food items
        let sampleItems: [FoodItem] = [
            FoodItem(name: "Banana", servingSize: 118, calories: 105, protein: 1.3, fat: 0.4, carbs: 27, sugar: 14.4, category: .snacks),
            FoodItem(name: "Greek Yogurt", servingSize: 170, calories: 100, protein: 17, fat: 0.4, carbs: 6, sugar: 4, category: .breakfast),
            FoodItem(name: "Chicken Breast", servingSize: 100, calories: 165, protein: 31, fat: 3.6, carbs: 0, sugar: 0, category: .lunch),
            FoodItem(name: "Brown Rice", servingSize: 100, calories: 111, protein: 2.6, fat: 0.9, carbs: 23, sugar: 0.4, category: .dinner),
            FoodItem(name: "Salmon", servingSize: 100, calories: 208, protein: 22, fat: 13, carbs: 0, sugar: 0, category: .dinner),
            FoodItem(name: "Apple", servingSize: 182, calories: 95, protein: 0.5, fat: 0.3, carbs: 25, sugar: 19, category: .snacks),
            FoodItem(name: "Oatmeal", servingSize: 100, calories: 389, protein: 16.9, fat: 6.9, carbs: 66, sugar: 0, category: .breakfast),
            FoodItem(name: "Almonds", servingSize: 28, calories: 164, protein: 6, fat: 14, carbs: 6, sugar: 1, category: .snacks),
            FoodItem(name: "Protein Shake", servingSize: 300, calories: 150, protein: 25, fat: 3, carbs: 5, sugar: 2, category: .snacks),
            FoodItem(name: "Avocado", servingSize: 150, calories: 240, protein: 3, fat: 22, carbs: 12, sugar: 1, category: .lunch),
            FoodItem(name: "Eggs", servingSize: 100, calories: 155, protein: 13, fat: 11, carbs: 1, sugar: 0, category: .breakfast),
            FoodItem(name: "Sweet Potato", servingSize: 150, calories: 135, protein: 2, fat: 0, carbs: 31, sugar: 6, category: .dinner)
        ]
        
        foodItems = sampleItems
        
        // Add some sample meals
        let breakfastBowl = Meal(
            name: "Breakfast Bowl",
            foodItems: [sampleItems[1], sampleItems[6], sampleItems[5]] // Yogurt, Oatmeal, Apple
        )
        
        let lunchPlate = Meal(
            name: "Protein Lunch",
            foodItems: [sampleItems[2], sampleItems[3], sampleItems[9]] // Chicken, Rice, Avocado
        )
        
        meals = [breakfastBowl, lunchPlate]
        
        // Add some items to today's log
        let breakfast = [sampleItems[1], sampleItems[6]] // Greek Yogurt and Oatmeal
        let lunch = [sampleItems[2]] // Chicken Breast
        let dinner = [sampleItems[3], sampleItems[4]] // Brown Rice and Salmon
        let snacks = [sampleItems[0]] // Banana
        
        let allItems = breakfast + lunch + dinner + snacks
        let today = DailyLog(date: Date(), foodItems: allItems)
        dailyLogs = [today]
        
        // Add some sample data for yesterday
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        let yesterdayBreakfast = [sampleItems[10]] // Eggs
        let yesterdayLunch = [sampleItems[9]] // Avocado
        let yesterdayDinner = [sampleItems[4]] // Salmon
        let yesterdaySnacks = [sampleItems[7], sampleItems[5]] // Almonds, Apple
        
        let yesterdayItems = yesterdayBreakfast + yesterdayLunch + yesterdayDinner + yesterdaySnacks
        let yesterdayLog = DailyLog(date: yesterday, foodItems: yesterdayItems)
        dailyLogs.append(yesterdayLog)
        
        // Add sample weight entries
        let calendar = Calendar.current
        let now = Date()
        
        // Create weight entries for the last 14 days with a slight downward trend
        var sampleWeights: [WeightEntry] = []
        
        for day in 0..<14 {
            let entryDate = calendar.date(byAdding: .day, value: -day, to: now)!
            let randomVariation = Double.random(in: -0.8...0.8)
            let weight = 185.0 - (Double(day) * 0.2) + randomVariation
            
            let entry = WeightEntry(
                date: entryDate,
                weight: weight,
                note: day == 0 ? "Started new workout routine" : nil
            )
            
            sampleWeights.append(entry)
        }
        
        weightEntries = sampleWeights.sorted(by: { $0.date < $1.date })
        
        saveData()
    }
    
    // MARK: - Food Items
    
    func addFoodItem(_ item: FoodItem) {
        foodItems.append(item)
        saveData()
    }
    
    func updateFoodItem(_ item: FoodItem) {
        if let index = foodItems.firstIndex(where: { $0.id == item.id }) {
            foodItems[index] = item
            saveData()
        }
    }
    
    func deleteFoodItem(_ item: FoodItem) {
        foodItems.removeAll { $0.id == item.id }
        saveData()
    }
    
    func getRecentFoodItems(for category: MealCategory, limit: Int = 5) -> [FoodItem] {
        return foodItems
            .filter { $0.category == category }
            .sorted { ($0.lastUsedDate ?? Date.distantPast) > ($1.lastUsedDate ?? Date.distantPast) }
            .prefix(limit)
            .map { $0 }
    }
    
    func getFoodItemsByCategory(_ category: MealCategory) -> [FoodItem] {
        return foodItems.filter { $0.category == category }
    }
    
    // MARK: - Meals Management
    
    func addMeal(_ meal: Meal) {
        meals.append(meal)
        saveData()
    }
    
    func updateMeal(_ meal: Meal) {
        if let index = meals.firstIndex(where: { $0.id == meal.id }) {
            meals[index] = meal
            saveData()
        }
    }
    
    func deleteMeal(_ meal: Meal) {
        meals.removeAll { $0.id == meal.id }
        saveData()
    }
    
    func getRecentMeals(limit: Int = 5) -> [Meal] {
        return meals
            .sorted { $0.dateCreated > $1.dateCreated }
            .prefix(limit)
            .map { $0 }
    }
    
    // MARK: - Weight Tracking
    
    func addWeightEntry(_ entry: WeightEntry) {
        // Remove any existing entries for the same day
        let calendar = Calendar.current
        let entriesForSameDay = weightEntries.filter {
            calendar.isDate($0.date, inSameDayAs: entry.date)
        }
        
        for existingEntry in entriesForSameDay {
            weightEntries.removeAll { $0.id == existingEntry.id }
        }
        
        weightEntries.append(entry)
        weightEntries.sort { $0.date < $1.date }
        saveData()
    }
    
    func updateWeightEntry(_ entry: WeightEntry) {
        if let index = weightEntries.firstIndex(where: { $0.id == entry.id }) {
            weightEntries[index] = entry
            saveData()
        }
    }
    
    func deleteWeightEntry(_ entry: WeightEntry) {
        weightEntries.removeAll { $0.id == entry.id }
        saveData()
    }
    
    func getWeightEntryForToday() -> WeightEntry? {
        let calendar = Calendar.current
        return weightEntries.first {
            calendar.isDate($0.date, inSameDayAs: Date())
        }
    }
    
    func getRecentWeightEntries(days: Int = 30) -> [WeightEntry] {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -days, to: Date())!
        
        return weightEntries
            .filter { $0.date >= startDate }
            .sorted { $0.date > $1.date }
    }
    
    func getWeightChange(for days: Int = 7) -> Double? {
        let recentEntries = getRecentWeightEntries(days: days)
        guard recentEntries.count >= 2 else { return nil }
        
        let latestWeight = recentEntries.first!.weight
        let earliestInPeriod = recentEntries.last!.weight
        
        return latestWeight - earliestInPeriod
    }
    
    // MARK: - Daily Logs
    
    func getDayLog(for date: Date) -> DailyLog {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        
        if let existingLog = dailyLogs.first(where: { calendar.isDate($0.date, inSameDayAs: startOfDay) }) {
            return existingLog
        } else {
            let newLog = DailyLog(date: startOfDay)
            dailyLogs.append(newLog)
            saveData()
            return newLog
        }
    }
    
    func getCurrentDayLog() -> DailyLog {
        return getDayLog(for: Date())
    }
    
    func addFoodItemToLog(_ item: FoodItem, to category: MealCategory, on date: Date = Date()) {
        var updatedItem = item
        updatedItem.category = category
        updatedItem.lastUsedDate = Date()
        
        let calendar = Calendar.current
        
        if let index = dailyLogs.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: date) }) {
            dailyLogs[index].foodItems.append(updatedItem)
        } else {
            let newLog = DailyLog(date: calendar.startOfDay(for: date), foodItems: [updatedItem])
            dailyLogs.append(newLog)
        }
        
        saveData()
    }
    
    func updateFoodItemInLog(fromID oldItemID: UUID, to newItem: FoodItem, on date: Date) {
        let calendar = Calendar.current
        
        if let logIndex = dailyLogs.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: date) }) {
            if let itemIndex = dailyLogs[logIndex].foodItems.firstIndex(where: { $0.id == oldItemID }) {
                dailyLogs[logIndex].foodItems[itemIndex] = newItem
                saveData()
            }
        }
    }
    
    func removeItemFromLog(at index: Int, on date: Date = Date()) {
        let calendar = Calendar.current
        
        if let logIndex = dailyLogs.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: date) }) {
            if index < dailyLogs[logIndex].foodItems.count {
                dailyLogs[logIndex].foodItems.remove(at: index)
                saveData()
            }
        }
    }
    
    func removeItemFromLog(withID id: UUID, on date: Date = Date()) {
        let calendar = Calendar.current
        
        if let logIndex = dailyLogs.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: date) }) {
            dailyLogs[logIndex].foodItems.removeAll { $0.id == id }
            saveData()
        }
    }
    
    // MARK: - Statistics and Reports
    
    func getWeeklyCalories() -> [(date: Date, calories: Double)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var result: [(date: Date, calories: Double)] = []
        
        for dayOffset in -6...0 {
            let date = calendar.date(byAdding: .day, value: dayOffset, to: today)!
            let calories = dailyLogs.first(where: { calendar.isDate($0.date, inSameDayAs: date) })?.totalCalories ?? 0
            result.append((date: date, calories: calories))
        }
        
        return result
    }
    
    func getWeeklyNutrients() -> [(protein: Double, fat: Double, carbs: Double)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var result: [(protein: Double, fat: Double, carbs: Double)] = []
        
        for dayOffset in -6...0 {
            let date = calendar.date(byAdding: .day, value: dayOffset, to: today)!
            let log = dailyLogs.first(where: { calendar.isDate($0.date, inSameDayAs: date) })
            let protein = log?.totalProtein ?? 0
            let fat = log?.totalFat ?? 0
            let carbs = log?.totalCarbs ?? 0
            
            result.append((protein: protein, fat: fat, carbs: carbs))
        }
        
        return result
    }
    
    func getMostFrequentFoods(limit: Int = 5) -> [FoodItem] {
        var foodCounts: [UUID: Int] = [:]
        
        // Count occurrences of each food item across all logs
        for log in dailyLogs {
            for item in log.foodItems {
                foodCounts[item.id, default: 0] += 1
            }
        }
        
        // Sort food items by count and return the top ones
        return foodItems
            .filter { foodCounts[$0.id] != nil }
            .sorted { foodCounts[$0.id]! > foodCounts[$1.id]! }
            .prefix(limit)
            .map { $0 }
    }
}
