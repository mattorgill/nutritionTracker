//
//  WeightStatisticsView.swift
//  nutritionTracker
//
//  Created by Matthew Orgill on 4/3/25.
//

import SwiftUI

struct WeightStatisticsCard: View {
    @EnvironmentObject var nutritionStore: NutritionStore
    @State private var timeRange: TimeRange = .month
    
    enum TimeRange {
        case week
        case month
        case threeMonths
        
        var days: Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .threeMonths: return 90
            }
        }
        
        var title: String {
            switch self {
            case .week: return "Week"
            case .month: return "Month"
            case .threeMonths: return "3 Months"
            }
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Weight Tracking")
                    .font(.headline)
                
                Spacer()
                
                // Time range picker
                Picker("Time Range", selection: $timeRange) {
                    Text("Week").tag(TimeRange.week)
                    Text("Month").tag(TimeRange.month)
                    Text("3 Months").tag(TimeRange.threeMonths)
                }
                .pickerStyle(SegmentedPickerStyle())
                .frame(width: 200)
            }
            
            WeightChart(entries: nutritionStore.getRecentWeightEntries(days: timeRange.days))
                .frame(height: 200)
            
            WeightSummaryInfo(entries: nutritionStore.getRecentWeightEntries(days: timeRange.days))
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct WeightChart: View {
    let entries: [WeightEntry]
    
    private var sortedEntries: [WeightEntry] {
        entries.sorted { $0.date < $1.date }
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter
    }
    
    private var minWeight: Double {
        if let min = sortedEntries.map({ $0.weight }).min() {
            // Return slightly lower than minimum for better visualization
            return max(min - 5, 0)
        }
        return 0
    }
    
    private var maxWeight: Double {
        if let max = sortedEntries.map({ $0.weight }).max() {
            // Return slightly higher than maximum for better visualization
            return max + 5
        }
        return 200
    }
    
    var body: some View {
        GeometryReader { geometry in
            if sortedEntries.count > 1 {
                // Create lines between points
                Path { path in
                    for i in 0..<sortedEntries.count-1 {
                        let startPoint = CGPoint(
                            x: xPosition(for: sortedEntries[i].date, in: geometry),
                            y: yPosition(for: sortedEntries[i].weight, in: geometry)
                        )
                        
                        let endPoint = CGPoint(
                            x: xPosition(for: sortedEntries[i+1].date, in: geometry),
                            y: yPosition(for: sortedEntries[i+1].weight, in: geometry)
                        )
                        
                        if i == 0 {
                            path.move(to: startPoint)
                        }
                        path.addLine(to: endPoint)
                    }
                }
                .stroke(Color.blue, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                
                // Draw data points
                ForEach(sortedEntries) { entry in
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 8, height: 8)
                        .position(
                            x: xPosition(for: entry.date, in: geometry),
                            y: yPosition(for: entry.weight, in: geometry)
                        )
                }
                
                // Add date labels
                let stride = max(1, sortedEntries.count / 5)
                ForEach(0..<sortedEntries.count, id: \.self) { index in
                    if index % stride == 0 {
                        Text(dateFormatter.string(from: sortedEntries[index].date))
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .position(
                                x: xPosition(for: sortedEntries[index].date, in: geometry),
                                y: geometry.size.height - 10
                            )
                    }
                }
                
                // Add weight labels on the left
                VStack(alignment: .leading) {
                    Text("\(Int(maxWeight))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.top, 10)
                    
                    Spacer()
                    
                    if sortedEntries.count > 0 {
                        Text("\(Int(sortedEntries.last!.weight))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text("\(Int(minWeight))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 20)
                }
                .frame(width: 30)
                .position(x: 15, y: geometry.size.height / 2)
            } else {
                Text("Not enough data to display chart")
                    .foregroundColor(.secondary)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
            }
        }
    }
    
    private func xPosition(for date: Date, in geometry: GeometryProxy) -> CGFloat {
        guard let firstDate = sortedEntries.first?.date,
              let lastDate = sortedEntries.last?.date else {
            return 0
        }
        
        // Add padding on both sides
        let padding: CGFloat = 40
        let availableWidth = geometry.size.width - (padding * 2)
        
        if lastDate == firstDate {
            return geometry.size.width / 2
        }
        
        let totalSeconds = lastDate.timeIntervalSince(firstDate)
        let secondsFromStart = date.timeIntervalSince(firstDate)
        let percentage = CGFloat(secondsFromStart / totalSeconds)
        
        return padding + (percentage * availableWidth)
    }
    
    private func yPosition(for weight: Double, in geometry: GeometryProxy) -> CGFloat {
        // Add padding on top and bottom
        let padding: CGFloat = 30
        let availableHeight = geometry.size.height - (padding * 2)
        
        // If min and max are the same, center the line
        if maxWeight == minWeight {
            return geometry.size.height / 2
        }
        
        let weightRange = maxWeight - minWeight
        let relativePosition = 1 - CGFloat((weight - minWeight) / weightRange)
        
        return padding + (relativePosition * availableHeight)
    }
}

struct WeightSummaryInfo: View {
    let entries: [WeightEntry]
    
    private var sortedEntries: [WeightEntry] {
        entries.sorted { $0.date < $1.date }
    }
    
    private var startWeight: Double? {
        sortedEntries.first?.weight
    }
    
    private var endWeight: Double? {
        sortedEntries.last?.weight
    }
    
    private var totalChange: Double? {
        guard let start = startWeight, let end = endWeight else { return nil }
        return end - start
    }
    
    private var averageWeight: Double? {
        guard !sortedEntries.isEmpty else { return nil }
        let sum = sortedEntries.reduce(0) { $0 + $1.weight }
        return sum / Double(sortedEntries.count)
    }
    
    var body: some View {
        HStack {
            // Starting weight
            InfoBox(title: "Starting", value: startWeight, unit: "lbs", color: .blue)
            
            // Current weight
            InfoBox(title: "Current", value: endWeight, unit: "lbs", color: .blue)
            
            // Change
            if let change = totalChange {
                InfoBox(
                    title: "Change",
                    value: change,
                    unit: "lbs",
                    color: change < 0 ? .green : (change > 0 ? .orange : .blue),
                    showSign: true
                )
            } else {
                InfoBox(title: "Change", value: nil, unit: "lbs", color: .blue)
            }
            
            // Average
            InfoBox(title: "Average", value: averageWeight, unit: "lbs", color: .blue)
        }
    }
}

struct InfoBox: View {
    let title: String
    let value: Double?
    let unit: String
    let color: Color
    var showSign: Bool = false
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            if let value = value {
                Text(formattedValue(value))
                    .font(.headline)
                    .foregroundColor(color)
            } else {
                Text("--")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
            
            Text(unit)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color(.systemGray6).opacity(0.5))
        .cornerRadius(8)
    }
    
    private func formattedValue(_ value: Double) -> String {
        let prefix = showSign && value > 0 ? "+" : ""
        return "\(prefix)\(String(format: "%.1f", value))"
    }
}

struct StatisticsView: View {
    @EnvironmentObject var nutritionStore: NutritionStore
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Weight statistics
                    WeightStatisticsCard()
                    
                    // Weekly calorie summary
                    WeeklyCalorieCard(nutritionStore: nutritionStore)
                    
                    // Nutrient breakdown
                    WeeklyNutrientCard(nutritionStore: nutritionStore)
                    
                    // Most frequent foods
                    MostFrequentFoodsCard(nutritionStore: nutritionStore)
                }
                .padding()
            }
            .navigationTitle("Statistics")
            .background(Color(.systemGroupedBackground))
        }
    }
}
