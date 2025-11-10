//
//  nutritionTrackerApp.swift
//  nutritionTracker
//
//  Created by Matthew Orgill on 3/16/25.
//

import SwiftUI

@main
struct nutritionTrackerApp: App {
    @StateObject private var nutritionStore = NutritionStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(nutritionStore)
        }
    }
}
