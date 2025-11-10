import SwiftUI

// Main Dashboard View
struct DashboardView: View {
    @EnvironmentObject var nutritionStore: NutritionStore
    @State private var refreshID = UUID()
    @State private var showingWeightEntry = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    let dailyLog = nutritionStore.getCurrentDayLog()
                    
                    // Daily summary card
                    DailySummaryCard(dailyLog: dailyLog)
                    
                    // Weight tracking card
                    WeightTrackingCard(
                        todayEntry: nutritionStore.getWeightEntryForToday(),
                        showEntrySheet: $showingWeightEntry,
                        weightChange: nutritionStore.getWeightChange(for: 7)
                    )
                    
                    // Macro distribution card (conditionally displayed)
                    if dailyLog.totalCalories > 0 {
                        MacroDistributionCard(dailyLog: dailyLog)
                    }
                    
                    // Meal category breakdowns
                    ForEach(MealCategory.allCases, id: \.self) { category in
                        let totals = dailyLog.categoryTotals(for: category)
                        CategoryCard(category: category, totals: totals)
                    }
                }
                .padding()
                .id(refreshID)
            }
            .navigationTitle("Dashboard")
            .background(Color(.systemGroupedBackground))
            .refreshable {
                refreshID = UUID()
            }
            .sheet(isPresented: $showingWeightEntry) {
                WeightEntrySheet(
                    isPresented: $showingWeightEntry,
                    existingEntry: nutritionStore.getWeightEntryForToday()
                )
                .environmentObject(nutritionStore)
            }
        }
    }
}

// Daily Summary Card
struct DailySummaryCard: View {
    let dailyLog: DailyLog
    
    var body: some View {
        VStack(spacing: 20) {
            // Summary header
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Today's Summary")
                        .font(.headline)
                    
                    Text(Date(), style: .date)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Calorie progress circle
                Circle()
                    .trim(from: 0, to: min(CGFloat(dailyLog.totalCalories / 2500), 1.0))
                    .stroke(
                        style: StrokeStyle(
                            lineWidth: 10,
                            lineCap: .round
                        )
                    )
                    .foregroundColor(.orange)
                    .frame(width: 60, height: 60)
                    .rotationEffect(.degrees(-90))
                    .overlay(
                        Text("\(Int(dailyLog.totalCalories))")
                            .font(.system(size: 14, weight: .bold))
                    )
            }
            
            Divider()
            
            // Nutrition metrics
            HStack(spacing: 20) {
                NutritionSummaryItem(
                    title: "Protein",
                    value: dailyLog.totalProtein,
                    unit: "g",
                    icon: "figure.arms.open",
                    color: .blue
                )
                
                NutritionSummaryItem(
                    title: "Fat",
                    value: dailyLog.totalFat,
                    unit: "g",
                    icon: "drop.fill",
                    color: .yellow
                )
                
                NutritionSummaryItem(
                    title: "Carbs",
                    value: dailyLog.totalCarbs,
                    unit: "g",
                    icon: "chart.pie.fill",
                    color: .green
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// Nutrition Summary Item
struct NutritionSummaryItem: View {
    let title: String
    let value: Double
    let unit: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text("\(Int(value))\(unit)")
                .font(.system(size: 18, weight: .bold))
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// Weight Tracking Card
struct WeightTrackingCard: View {
    let todayEntry: WeightEntry?
    @Binding var showEntrySheet: Bool
    let weightChange: Double?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Weight Tracking")
                    .font(.headline)
                
                Spacer()
                
                if todayEntry != nil {
                    Button(action: {
                        showEntrySheet = true
                    }) {
                        Text("Update")
                            .font(.subheadline)
                            .foregroundColor(.accentColor)
                    }
                }
            }
            
            if let entry = todayEntry {
                HStack(alignment: .center, spacing: 20) {
                    // Current weight display
                    VStack(spacing: 6) {
                        Text("\(String(format: "%.1f", entry.weight))")
                            .font(.system(size: 32, weight: .bold))
                        
                        Text("lbs")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Divider()
                        .frame(height: 50)
                    
                    // Weekly change
                    VStack(alignment: .leading, spacing: 8) {
                        if let change = weightChange {
                            HStack(spacing: 4) {
                                Image(systemName: change < 0 ? "arrow.down" : "arrow.up")
                                    .foregroundColor(change < 0 ? .green : .orange)
                                
                                Text("\(String(format: "%.1f", abs(change))) lbs")
                                    .fontWeight(.medium)
                                    .foregroundColor(change < 0 ? .green : .orange)
                                
                                Text("past 7 days")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        if let note = entry.note, !note.isEmpty {
                            Text(note)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            } else {
                // No entry for today
                HStack {
                    Text("No weight logged today")
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Button(action: {
                        showEntrySheet = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Log Weight")
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.accentColor)
                        .cornerRadius(8)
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

// Weight Entry Sheet
struct WeightEntrySheet: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var nutritionStore: NutritionStore
    @Binding var isPresented: Bool
    
    let existingEntry: WeightEntry?
    
    @State private var weightText: String = ""
    @State private var noteText: String = ""
    @State private var date: Date = Date()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Weight")) {
                    HStack {
                        TextField("Enter weight", text: $weightText)
                            .keyboardType(.decimalPad)
                        
                        Text("lbs")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section(header: Text("Date"), footer: Text("Weight will be recorded for this date.")) {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }
                
                Section(header: Text("Notes (Optional)")) {
                    TextField("How are you feeling?", text: $noteText)
                }
                
                if existingEntry != nil {
                    Section {
                        Button(action: deleteEntry) {
                            Text("Delete Entry")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .navigationTitle(existingEntry != nil ? "Update Weight" : "Log Weight")
            .navigationBarItems(
                leading: Button("Cancel") {
                    isPresented = false
                },
                trailing: Button("Save") {
                    saveEntry()
                }
                .disabled(weightText.isEmpty)
                .fontWeight(.bold)
            )
            .onAppear {
                if let entry = existingEntry {
                    weightText = String(format: "%.1f", entry.weight)
                    noteText = entry.note ?? ""
                    date = entry.date
                }
            }
        }
    }
    
    private func saveEntry() {
        guard let weight = Double(weightText) else { return }
        
        let entry = WeightEntry(
            id: existingEntry?.id ?? UUID(),
            date: date,
            weight: weight,
            note: noteText.isEmpty ? nil : noteText
        )
        
        nutritionStore.addWeightEntry(entry)
        isPresented = false
    }
    
    private func deleteEntry() {
        if let entry = existingEntry {
            nutritionStore.deleteWeightEntry(entry)
            isPresented = false
        }
    }
}

// Macro Distribution Card
struct MacroDistributionCard: View {
    let dailyLog: DailyLog
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Macro Distribution")
                .font(.headline)
            
            MacroVisual(dailyLog: dailyLog)
            
            MacroLegend(dailyLog: dailyLog)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// Simplified Macro Chart Visual
struct MacroVisual: View {
    let dailyLog: DailyLog
    
    var body: some View {
        let proteinCal = dailyLog.totalProtein * 4
        let fatCal = dailyLog.totalFat * 9
        let carbsCal = dailyLog.totalCarbs * 4
        let totalCal = proteinCal + fatCal + carbsCal
        
        return VStack(spacing: 16) {
            // Basic bar chart instead of complex pie chart
            HStack(spacing: 0) {
                if totalCal > 0 {
                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: CGFloat(proteinCal / totalCal) * 300)
                        .frame(height: 30)
                    
                    Rectangle()
                        .fill(Color.yellow)
                        .frame(width: CGFloat(fatCal / totalCal) * 300)
                        .frame(height: 30)
                    
                    Rectangle()
                        .fill(Color.green)
                        .frame(width: CGFloat(carbsCal / totalCal) * 300)
                        .frame(height: 30)
                }
            }
            .cornerRadius(8)
            .frame(height: 30)
            
            // Calorie summary
            HStack {
                Spacer()
                
                Text("Total Calories: \(Int(dailyLog.totalCalories))")
                    .font(.headline)
                
                Spacer()
            }
        }
        .padding(.vertical, 8)
    }
}

// Macro Legend
struct MacroLegend: View {
    let dailyLog: DailyLog
    
    var body: some View {
        let proteinCal = dailyLog.totalProtein * 4
        let fatCal = dailyLog.totalFat * 9
        let carbsCal = dailyLog.totalCarbs * 4
        let totalCal = dailyLog.totalCalories
        
        return HStack(spacing: 16) {
            // Protein
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 12, height: 12)
                    
                    Text("Protein")
                        .font(.caption)
                }
                
                Text("\(Int(dailyLog.totalProtein))g")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                if totalCal > 0 {
                    Text("\(Int((proteinCal / totalCal) * 100))%")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            
            // Fat
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.yellow)
                        .frame(width: 12, height: 12)
                    
                    Text("Fat")
                        .font(.caption)
                }
                
                Text("\(Int(dailyLog.totalFat))g")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                if totalCal > 0 {
                    Text("\(Int((fatCal / totalCal) * 100))%")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            
            // Carbs
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 12, height: 12)
                    
                    Text("Carbs")
                        .font(.caption)
                }
                
                Text("\(Int(dailyLog.totalCarbs))g")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                if totalCal > 0 {
                    Text("\(Int((carbsCal / totalCal) * 100))%")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// Category Card
struct CategoryCard: View {
    let category: MealCategory
    let totals: (calories: Double, protein: Double, fat: Double, carbs: Double, sugar: Double)
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Category header
            HStack {
                Label(
                    title: { Text(category.rawValue).font(.headline) },
                    icon: {
                        Image(systemName: iconForCategory(category))
                            .foregroundColor(colorForCategory(category))
                    }
                )
                
                Spacer()
                
                if totals.calories > 0 {
                    Text("\(Int(totals.calories)) cal")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.orange)
                }
            }
            
            if totals.calories > 0 {
                Divider()
                
                // Macro breakdown - simplified
                HStack {
                    Text("P: \(Int(totals.protein))g")
                        .foregroundColor(.blue)
                    
                    Spacer()
                    
                    Text("F: \(Int(totals.fat))g")
                        .foregroundColor(.yellow)
                    
                    Spacer()
                    
                    Text("C: \(Int(totals.carbs))g")
                        .foregroundColor(.green)
                    
                    if totals.sugar > 0 {
                        Spacer()
                        
                        Text("S: \(Int(totals.sugar))g")
                            .foregroundColor(.pink)
                    }
                }
                .font(.subheadline)
            } else {
                Text("No items logged")
                    .foregroundColor(.secondary)
                    .padding(.vertical, 8)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private func iconForCategory(_ category: MealCategory) -> String {
        switch category {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.stars.fill"
        case .snacks: return "carrot.fill"
        }
    }
    
    private func colorForCategory(_ category: MealCategory) -> Color {
        switch category {
        case .breakfast: return .orange
        case .lunch: return .yellow
        case .dinner: return .purple
        case .snacks: return .green
        }
    }
}
