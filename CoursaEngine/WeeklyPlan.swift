//
//  WeeklyPlan.swift
//  CoursaEngine
//
//  Created by Zikar Nurizky on 09/11/25.
//

import Foundation

struct WeeklyPlan {
    var weekId: UUID
    var weekStartDate: Date
    var targetTotalTime: TimeInterval // in seconds
    var targetTRIMP: Double
    var overloadFactor: Double
    var workouts: [ScheduledWorkout]
    var adaptationReason: String
}
