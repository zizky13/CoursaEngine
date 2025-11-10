//
//  CoursaEngine.swift
//  CoursaEngine
//
//  Created by Zikar Nurizky on 09/11/25.
//

import Foundation

// MARK: - Enhanced Coursa Engine with Multi-Metric Adaptation
class CoursaEngine {
    private var currentUser: UserProfile?
    private var currentPlan: WeeklyPlan?
    
    // MARK: Component 1: Onboarding & Baseline Estimation
    func onboardUser(age: Int, gender: String, runningFrequency: Int) -> UserProfile {
        // DUMMY DATA: Using fixed values for unprovided fields
        let weight = 70.0 // kg (dummy value)
        let recentBestRun = 1800.0 // 30 minutes for 5k (dummy baseline)
        let baselinePace = 360.0 // 6:00 min/km pace (dummy value)
        
        // Calculate Max Heart Rate
        let maxHR = 220 - age
        
        // Define Heart Rate Zones (simplified to Zone 2 only)
        let zone2Lower = Int(Double(maxHR) * 0.6)
        let zone2Upper = Int(Double(maxHR) * 0.7)
        
        let user = UserProfile(
            userId: UUID(),
            age: age,
            gender: gender,
            maxHR: maxHR,
            zone2LowerBound: zone2Lower,
            zone2UpperBound: zone2Upper,
            runningFrequency: runningFrequency,
            baselinePace: baselinePace
        )
        
        currentUser = user
        print("✅ Onboarding complete. Zone 2: \(zone2Lower)-\(zone2Upper) BPM")
        return user
    }
    
    // MARK: Component 2: Plan Generation Engine
    func generateWeeklyPlan(weeklyGoalMinutes: Double, adaptationSignal: AdaptationSignal) -> WeeklyPlan {
        guard let user = currentUser else {
            fatalError("User must be onboarded first")
        }
        
        let targetTotalTime = weeklyGoalMinutes * 60 * adaptationSignal.overloadFactor
        let sessionDuration = targetTotalTime / Double(user.runningFrequency)
        
        var workouts: [ScheduledWorkout] = []
        for _ in 1...user.runningFrequency {
            workouts.append(ScheduledWorkout(
                workoutId: UUID(),
                targetDuration: sessionDuration,
                status: "pending"
            ))
        }
        
        let plan = WeeklyPlan(
            weekId: UUID(),
            weekStartDate: Date(),
            targetTotalTime: targetTotalTime,
            targetTRIMP: 0,
            overloadFactor: adaptationSignal.overloadFactor,
            workouts: workouts,
            adaptationReason: adaptationSignal.reason
        )
        
        currentPlan = plan
        print("✅ Generated plan: \(user.runningFrequency) workouts of \(Int(sessionDuration/60)) mins each")
        print("📈 Adaptation factor: \(adaptationSignal.overloadFactor) - \(adaptationSignal.reason)")
        return plan
    }
    
    // MARK: Component 3: In-Run Monitoring (Simulated)
    func simulateRun(for workout: ScheduledWorkout, user: UserProfile, fitnessLevel: Double) -> CompletedWorkout {
        // DUMMY DATA: Simulated workout metrics with variability based on fitness level
        
        // Actual duration can vary based on user consistency
        let durationVariability = Double.random(in: 0.85...1.05)
        let actualDuration = workout.targetDuration * durationVariability
        
        // Zone 2 adherence improves with fitness level
        let baseAdherence = 0.6 + (fitnessLevel * 0.3) // 60% to 90% adherence
        let adherenceVariability = Double.random(in: -0.1...0.1)
        let zone2Adherence = min(1.0, max(0.5, baseAdherence + adherenceVariability))
        
        let timeInZone2 = actualDuration * zone2Adherence
        
        // Pace improves (decreases) with fitness level
        let paceImprovementFactor = 1.0 - (fitnessLevel * 0.2) // 0% to 20% faster
        let avgPaceInZone2 = user.baselinePace * paceImprovementFactor * Double.random(in: 0.95...1.05)
        
        // Heart rate varies based on how hard they push
        let hrVariability = Double.random(in: -5.0...5.0)
        let hrBounds = Double(user.zone2UpperBound - user.zone2LowerBound) * 0.5
        let avgHRInZone2 = Double(Double(user.zone2LowerBound) + hrBounds + hrVariability)
        
        // Elevation gain based on duration and terrain factor
        let terrainFactor = Double.random(in: 10...25) // meters per minute
        let elevationGain = (actualDuration / 60) * terrainFactor
        
        // Calculate TRIMP score
        let trimp = calculateTRIMP(
            durationSec: actualDuration,
            avgHR: avgHRInZone2,
            maxHR: Double(user.maxHR),
            gender: user.gender
        )
        
        let completed = CompletedWorkout(
            runId: UUID(),
            actualDuration: actualDuration,
            timeInZone2: timeInZone2,
            avgHRInZone2: avgHRInZone2,
            avgPaceInZone2: avgPaceInZone2,
            elevationGain: elevationGain,
            trimpScore: trimp,
            zone2Adherence: zone2Adherence
        )
        
        print("✅ Simulated run: \(Int(actualDuration/60)) mins, \(Int(timeInZone2/60)) mins in Zone 2 (\(Int(zone2Adherence*100))%), TRIMP: \(String(format: "%.1f", trimp)), Pace: \(String(format: "%.1f", avgPaceInZone2/60)) min/km")
        return completed
    }
    
    // MARK: Component 4: Enhanced Analysis & Adaptation Engine
    func analyzeWeek(workouts: [CompletedWorkout], lastWeekData: WeekData?) -> AdaptationSignal {
        let weeklyTRIMP = workouts.reduce(0) { $0 + $1.trimpScore }
        let totalTimeInZone2 = workouts.reduce(0) { $0 + $1.timeInZone2 }
        let avgZone2Adherence = workouts.reduce(0) { $0 + $1.zone2Adherence } / Double(workouts.count)
        let avgPace = workouts.reduce(0) { $0 + $1.avgPaceInZone2 } / Double(workouts.count)
        
        // Calculate TRIMP change if we have last week's data
        var trimpChange: Double = 0.0
        if let lastWeekTRIMP = lastWeekData?.weeklyTRIMP, lastWeekTRIMP > 0 {
            trimpChange = weeklyTRIMP / lastWeekTRIMP
        }
        
        // Determine adaptation signal based on multiple metrics
        var adaptation = determineAdaptationSignal(
            weeklyTRIMP: weeklyTRIMP,
            trimpChange: trimpChange,
            zone2Adherence: avgZone2Adherence,
            avgPace: avgPace,
            lastWeekData: lastWeekData
        )
        
        // Print detailed analysis
        print("\n📊 WEEKLY ANALYSIS REPORT")
        print("TRIMP Score: \(String(format: "%.1f", weeklyTRIMP))")
        print("TRIMP Change: \(trimpChange > 0 ? String(format: "%.1f", trimpChange) + "x" : "N/A")")
        print("Zone 2 Adherence: \(String(format: "%.1f", avgZone2Adherence*100))%")
        print("Average Pace in Zone 2: \(String(format: "%.1f", avgPace/60)) min/km")
        print("Adaptation Decision: \(adaptation.reason)")
        print("Next Week's Overload Factor: \(String(format: "%.3f", adaptation.overloadFactor))")
        
        return adaptation
    }
    
    private func determineAdaptationSignal(weeklyTRIMP: Double, trimpChange: Double, zone2Adherence: Double, avgPace: Double, lastWeekData: WeekData?) -> AdaptationSignal {
        // DUMMY DATA: This would normally come from user's historical data
        let targetAdherence = 0.85 // 85% time in Zone 2 is ideal
        let paceImprovementThreshold = 0.03 // 3% pace improvement is significant
        
        // First week logic - establish baseline
        guard let lastWeekData = lastWeekData else {
            return AdaptationSignal(
                overloadFactor: 1.0,
                reason: "First week baseline establishment"
            )
        }
        
        // Check for severe cases first
        if weeklyTRIMP < lastWeekData.weeklyTRIMP * 0.7 {
            return AdaptationSignal(
                overloadFactor: 0.85,
                reason: "Significant under-training detected. Reducing load by 15% to ensure recovery and build consistency."
            )
        }
        
        if weeklyTRIMP > lastWeekData.weeklyTRIMP * 1.3 {
            return AdaptationSignal(
                overloadFactor: 0.90,
                reason: "Severe overreaching detected. Reducing load by 10% to prevent injury risk and promote recovery."
            )
        }
        
        // Moderate under-training
        if weeklyTRIMP < lastWeekData.weeklyTRIMP * 0.9 {
            if zone2Adherence < 0.7 {
                return AdaptationSignal(
                    overloadFactor: 0.95,
                    reason: "Moderate under-training with poor zone adherence. Slight reduction to focus on quality over quantity."
                )
            } else {
                return AdaptationSignal(
                    overloadFactor: 1.0,
                    reason: "Moderate under-training but good zone adherence. Maintaining load to build consistency."
                )
            }
        }
        
        // Overreaching but not severe
        if weeklyTRIMP > lastWeekData.weeklyTRIMP * 1.15 {
            if zone2Adherence < 0.75 {
                return AdaptationSignal(
                    overloadFactor: 0.95,
                    reason: "Mild overreaching with suboptimal zone control. Slight reduction to improve quality."
                )
            } else {
                return AdaptationSignal(
                    overloadFactor: 1.0,
                    reason: "Mild overreaching but excellent zone control. Maintaining load as adaptation is occurring."
                )
            }
        }
        
        // Good training zone
        if weeklyTRIMP >= lastWeekData.weeklyTRIMP * 0.9 && weeklyTRIMP <= lastWeekData.weeklyTRIMP * 1.15 {
            // Check pace improvements - key indicator of aerobic development
            let paceImprovement = (lastWeekData.avgPaceInZone2 - avgPace) / lastWeekData.avgPaceInZone2
            
            if paceImprovement > paceImprovementThreshold && zone2Adherence > targetAdherence {
                // Significant improvement with good adherence - aggressive progression
                return AdaptationSignal(
                    overloadFactor: 1.10,
                    reason: "Excellent progress: Significant pace improvement (\(String(format: "%.1f", paceImprovement*100))%) with high zone adherence (\(String(format: "%.1f", zone2Adherence*100))%). Increasing load by 10%."
                )
            } else if paceImprovement > 0 && zone2Adherence > 0.8 {
                // Good improvement with good adherence - standard progression
                return AdaptationSignal(
                    overloadFactor: 1.05,
                    reason: "Good progress: Pace improving (\(String(format: "%.1f", paceImprovement*100))%) with strong zone adherence (\(String(format: "%.1f", zone2Adherence*100))%). Standard 5% increase."
                )
            } else if paceImprovement <= 0 && zone2Adherence > targetAdherence {
                // No pace improvement but good adherence - conservative progression
                return AdaptationSignal(
                    overloadFactor: 1.03,
                    reason: "Stable progress: No pace improvement but excellent zone adherence (\(String(format: "%.1f", zone2Adherence*100))%). Conservative 3% increase to build volume."
                )
            } else {
                // Poor metrics despite good TRIMP - need to focus on quality
                return AdaptationSignal(
                    overloadFactor: 1.0,
                    reason: "Maintaining load to focus on quality: Zone adherence (\(String(format: "%.1f", zone2Adherence*100))%) needs improvement before increasing volume."
                )
            }
        }
        
        // Default conservative approach
        return AdaptationSignal(
            overloadFactor: 1.02,
            reason: "Default conservative progression with 2% increase"
        )
    }
    
    func getAdaptationSignal(weeklyTRIMP: Double, lastWeekTRIMP: Double?) -> Double {
            guard let last = lastWeekTRIMP, last > 0 else {
                return 1.0 // Week 1
            }
            
            if weeklyTRIMP < last * 0.9 {
                print("📉 Under-trained: \(Double(weeklyTRIMP)) < 90% of \(Double(last)) → overload = 1.0")
                return 1.0
            } else if weeklyTRIMP > last * 1.2 {
                print("⚠️ Over-reached: \(Double(weeklyTRIMP)) > 120% of \(Double(last)) → overload = 1.0")
                return 1.0
            } else {
                print("📈 Good progress: \(Double(weeklyTRIMP)) in [90%-120%] of \(Double(last)) → overload = 1.05")
                return 1.05
            }
        }
    
    // MARK: TRIMP Calculation Helper
    func calculateTRIMP(durationSec: TimeInterval, avgHR: Double, maxHR: Double, gender: String) -> Double {
            let Ttrain = durationSec / 60.0 // minutes
            let ptrain = avgHR / maxHR
            
            let (k1, k2): (Double, Double)
            switch gender.lowercased() {
            case "male": (k1, k2) = (0.64, 1.92)
            case "female": (k1, k2) = (0.86, 1.67)
            default: (k1, k2) = (0.64, 1.92)
            }
            
            return Ttrain * (exp(k1 * ptrain) - 1) / (exp(k2) - 1)
        }
}
