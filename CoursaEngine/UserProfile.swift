//
//  UserProfile.swift
//  CoursaEngine
//
//  Created by Zikar Nurizky on 09/11/25.
//
import Foundation

struct UserProfile {
    var userId: UUID
    var age: Int
    var gender: String // "male", "female", "other"
    var maxHR: Int
    var zone2LowerBound: Int
    var zone2UpperBound: Int
    var runningFrequency: Int // days per week
    var baselinePace: Double // seconds per meter (calculated after first run)
}
