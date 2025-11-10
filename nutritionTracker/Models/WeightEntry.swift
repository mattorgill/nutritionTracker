//
//  WeightEntry.swift
//  nutritionTracker
//
//  Created by Matthew Orgill on 4/3/25.
//

import Foundation

struct WeightEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let weight: Double // in pounds
    let note: String?
    
    init(id: UUID = UUID(), date: Date = Date(), weight: Double, note: String? = nil) {
        self.id = id
        self.date = date
        self.weight = weight
        self.note = note
    }
}
