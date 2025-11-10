//
//  ScheduledWorkout.swift
//  CoursaEngine
//
//  Created by Zikar Nurizky on 09/11/25.
//

import Foundation

struct ScheduledWorkout {
    var workoutId: UUID
    var targetDuration: TimeInterval
    var targetZone: Int = 2
    var status: String // "pending", "completed", "skipped"
}
