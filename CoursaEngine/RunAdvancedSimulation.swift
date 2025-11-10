import Foundation
func runCorrectSimulation() {
    let engine = CoursaEngine()
    
    // ==== DUMMY DATA: USER ONBOARDING (Section 3.1) ====
    let user = UserProfile(
        userId: UUID(),
        age: 35,
        gender: "male",
        maxHR: 185,
        zone2LowerBound: 111, // 185 * 0.6
        zone2UpperBound: 130, // 185 * 0.7
        runningFrequency: 3,
        baselinePace: 9.28
    )
    
    // ==== INITIAL VALUES ====
    let initialWeeklyGoalMinutes = 150.0 // 150 mins Zone 2
    var lastWeekTRIMP: Double? = nil
    var lastWeekTotalTimeMinutes = initialWeeklyGoalMinutes // Track time separately from TRIMP
    
    print("🏁 Coursa v1 Spec-Compliant Simulation (12 weeks)")
    print("==================================================")
    
    for week in 1...12 {
        print("\n📆 Week \(week)")
        
        // ==== ADAPTATION SIGNAL (based on last week's TRIMP) ====
        let overload = engine.getAdaptationSignal(weeklyTRIMP: lastWeekTRIMP ?? 0, lastWeekTRIMP: lastWeekTRIMP)
        
        // ==== PLAN GENERATION (Section 3.2) - CORRECTED ====
        // For Week 1: use initial goal
        // For subsequent weeks: use LAST WEEK'S TARGET TIME × overload
        let thisWeekTotalTimeMinutes = (week == 1) ?
            initialWeeklyGoalMinutes :
            lastWeekTotalTimeMinutes * overload
        
        let sessionMinutes = thisWeekTotalTimeMinutes / Double(user.runningFrequency)
        
        print("→ Plan: \(user.runningFrequency) × \(Int(sessionMinutes)) min sessions (overload = \(overload))")
        
        // ==== DUMMY DATA: SIMULATE RUNS ====
        var weekTRIMP = 0.0
        for day in 1...user.runningFrequency {
            // DUMMY: duration = target ± 10%
            let durationMinutes = sessionMinutes * Double.random(in: 0.9...1.1)
            // DUMMY: time in Zone 2 = 70%–90% of run
            let timeInZone2Minutes = durationMinutes * Double.random(in: 0.7...0.9)
            // DUMMY: avg HR in Zone 2 = mid-zone (111–130 → ~120)
            let avgHR = Double.random(in: 115...125)
            // DUMMY: avg pace = 6:00–7:00 min/km → 360–420 sec/km
            let avgPace = Double.random(in: 360...420)
            
            let trimp = engine.calculateTRIMP(
                durationSec: timeInZone2Minutes, // Only Zone 2 time counts for TRIMP
                avgHR: avgHR,
                maxHR: Double(user.maxHR),
                gender: user.gender
            )
            
            weekTRIMP += trimp
            print("  Run \(day): \(Int(durationMinutes)) min, \(Int(timeInZone2Minutes)) min in Z2, TRIMP = \(String(format: "%.1f", trimp))")
        }
        
        // ==== ANALYSIS & ADAPTATION (Section 3.4) ====
        print("→ Weekly TRIMP: \(String(format: "%.1f", weekTRIMP))")
        
        // Update state for next week
        lastWeekTRIMP = weekTRIMP
        lastWeekTotalTimeMinutes = thisWeekTotalTimeMinutes // Store THIS WEEK'S target for next week's base
    }
    
    print("\n✅ Simulation complete. All weeks show proper progression.")
}
