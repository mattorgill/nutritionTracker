//
//  ContentView.swift
//  nutritionTracker
//
//  Created by Matthew Orgill on 3/16/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var nutritionStore = NutritionStore()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }
                .tag(0)
            
            LoggingView()
                .tabItem {
                    Label("Log Food", systemImage: "plus.circle.fill")
                }
                .tag(1)
            
            StatisticsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.xyaxis.line")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .accentColor(.blue)
        .environmentObject(nutritionStore)
    }
}

//struct StatisticsView: View {
//    @EnvironmentObject var nutritionStore: NutritionStore
//
//    var body: some View {
//        NavigationView {
//            ScrollView {
//                VStack(spacing: 24) {
//                    // Weekly calorie summary
//                    WeeklyCalorieCard(nutritionStore: nutritionStore)
//
//                    // Nutrient breakdown
//                    WeeklyNutrientCard(nutritionStore: nutritionStore)
//
//                    // Most frequent foods
//                    MostFrequentFoodsCard(nutritionStore: nutritionStore)
//                }
//                .padding()
//            }
//            .navigationTitle("Statistics")
//            .background(Color(.systemGroupedBackground))
//        }
//    }
//}

struct WeeklyCalorieCard: View {
    let nutritionStore: NutritionStore
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Weekly Calories")
                .font(.headline)
            
            WeeklyCalorieChart(weekData: nutritionStore.getWeeklyCalories())
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct WeeklyCalorieChart: View {
    let weekData: [(date: Date, calories: Double)]
    let targetCalories: Double = 2000
    
    var body: some View {
        VStack(spacing: 12) {
            // Bar chart using GeometryReader
            GeometryReader { geometry in
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(0..<weekData.count, id: \.self) { index in
                        let item = weekData[index]
                        let maxHeight = geometry.size.height - 20
                        let barHeight = item.calories > 0 ? (item.calories / targetCalories) * maxHeight : 0
                        
                        VStack {
                            // Day label
                            Text(formatDay(item.date))
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            // Bar
                            RoundedRectangle(cornerRadius: 6)
                                .fill(barColor(calories: item.calories))
                                .frame(
                                    width: (geometry.size.width - CGFloat(weekData.count - 1) * 8) / CGFloat(weekData.count),
                                    height: max(CGFloat(barHeight), 1)
                                )
                            
                            // Calories
                            Text("\(Int(item.calories))")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .frame(height: 200)
            
            // Legend and target information
            HStack {
                Text("Target: \(Int(targetCalories)) cal")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                    Text("Within target")
                        .font(.caption)
                    
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 8, height: 8)
                    Text("Over target")
                        .font(.caption)
                }
            }
        }
    }
    
    private func formatDay(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
    
    private func barColor(calories: Double) -> Color {
        return calories > targetCalories ? .orange : .green
    }
}

struct WeeklyNutrientCard: View {
    let nutritionStore: NutritionStore
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Weekly Nutrients")
                .font(.headline)
            
            let weeklyNutrients = nutritionStore.getWeeklyNutrients()
            
            VStack(spacing: 12) {
                ForEach(0..<weeklyNutrients.count, id: \.self) { index in
                    let item = weeklyNutrients[index]
                    DailyNutrientRow(
                        day: formatDayLong(offsetDays: index - 6),
                        protein: item.protein,
                        fat: item.fat,
                        carbs: item.carbs
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private func formatDayLong(offsetDays: Int) -> String {
        let date = Calendar.current.date(byAdding: .day, value: offsetDays, to: Date())!
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }
}

struct DailyNutrientRow: View {
    let day: String
    let protein: Double
    let fat: Double
    let carbs: Double
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text(day)
                    .font(.subheadline)
                
                Spacer()
                
                HStack(spacing: 12) {
                    Text("P: \(Int(protein))g")
                        .foregroundColor(.blue)
                    Text("F: \(Int(fat))g")
                        .foregroundColor(.yellow)
                    Text("C: \(Int(carbs))g")
                        .foregroundColor(.green)
                }
                .font(.caption)
            }
            
            GeometryReader { geometry in
                HStack(spacing: 0) {
                    let total = protein + fat + carbs
                    let proteinWidth = total > 0 ? CGFloat(protein / total * geometry.size.width) : 0
                    let fatWidth = total > 0 ? CGFloat(fat / total * geometry.size.width) : 0
                    let carbsWidth = total > 0 ? CGFloat(carbs / total * geometry.size.width) : 0
                    
                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: proteinWidth)
                    
                    Rectangle()
                        .fill(Color.yellow)
                        .frame(width: fatWidth)
                    
                    Rectangle()
                        .fill(Color.green)
                        .frame(width: carbsWidth)
                }
                .frame(height: 8)
                .cornerRadius(4)
            }
            .frame(height: 8)
        }
    }
}

struct MostFrequentFoodsCard: View {
    let nutritionStore: NutritionStore
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Most Frequent Foods")
                .font(.headline)
            
            let foods = nutritionStore.getMostFrequentFoods()
            if foods.isEmpty {
                Text("No data yet")
                    .foregroundColor(.secondary)
                    .padding(.vertical, 8)
            } else {
                ForEach(foods) { food in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(food.name)
                                .font(.system(size: 16, weight: .medium))
                            
                            Text("\(Int(food.calories)) cal per \(Int(food.servingSize))g")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 8) {
                            if let protein = food.protein {
                                Text("P: \(Int(protein))g")
                                    .foregroundColor(.blue)
                            }
                            if let fat = food.fat {
                                Text("F: \(Int(fat))g")
                                    .foregroundColor(.yellow)
                            }
                            if let carbs = food.carbs {
                                Text("C: \(Int(carbs))g")
                                    .foregroundColor(.green)
                            }
                        }
                        .font(.caption)
                    }
                    .padding(.vertical, 8)
                    
                    if food.id != foods.last?.id {
                        Divider()
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct SettingsView: View {
    @State private var calorieGoal: String = "2000"
    @State private var proteinGoal: String = "150"
    @State private var fatGoal: String = "65"
    @State private var carbGoal: String = "200"
    @State private var showWeightUnit: Bool = true
    @State private var useMetricUnits: Bool = true
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Nutrition Goals")) {
                    HStack {
                        Text("Calories")
                        Spacer()
                        TextField("Calories", text: $calorieGoal)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Protein")
                        Spacer()
                        TextField("Protein", text: $proteinGoal)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                        Text("g")
                    }
                    
                    HStack {
                        Text("Fat")
                        Spacer()
                        TextField("Fat", text: $fatGoal)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                        Text("g")
                    }
                    
                    HStack {
                        Text("Carbohydrates")
                        Spacer()
                        TextField("Carbs", text: $carbGoal)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                        Text("g")
                    }
                }
                
                Section(header: Text("Display Settings")) {
                    Toggle("Show Weight Units", isOn: $showWeightUnit)
                    
                    Picker("Units", selection: $useMetricUnits) {
                        Text("Metric (g)").tag(true)
                        Text("Imperial (oz)").tag(false)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                Section(header: Text("Data Management")) {
                    Button(action: {
                        // Reset all data
                    }) {
                        Text("Reset All Data")
                            .foregroundColor(.red)
                    }
                    
                    Button(action: {
                        // Export data
                    }) {
                        Text("Export Data")
                    }
                    
                    Button(action: {
                        // Import data
                    }) {
                        Text("Import Data")
                    }
                }
                
                Section(header: Text("About")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    Link("Rate the App", destination: URL(string: "https://apps.apple.com")!)
                    
                    Link("Privacy Policy", destination: URL(string: "https://example.com/privacy")!)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
