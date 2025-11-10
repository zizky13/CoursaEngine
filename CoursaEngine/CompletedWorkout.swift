//
//  CompletedWorkout.swift
//  CoursaEngine
//
//  Created by Zikar Nurizky on 09/11/25.
//

import Foundation

struct CompletedWorkout {
    var runId: UUID
    var actualDuration: TimeInterval
    var timeInZone2: TimeInterval
    var avgHRInZone2: Double
    var avgPaceInZone2: Double // seconds per meter
    var elevationGain: Double
    var trimpScore: Double
    var zone2Adherence: Double // percentage of time in zone 2
}
