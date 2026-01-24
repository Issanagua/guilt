//
//  PetModel.swift
//  GuiltPet
//
//  Pet state management and disease system
//

import Foundation
import SwiftUI

struct PetState {
    var health: Double = 100.0 // 0-100
    var mood: PetMood = .neutral
    var activeDiseases: [DiseaseType: Double] = [:] // Disease: Severity (0-100)
    
    var isDying: Bool {
        health < 20.0
    }
    
    var toxicityLevel: Int {
        let diseaseCount = activeDiseases.count
        let avgSeverity = activeDiseases.values.reduce(0.0, +) / Double(max(diseaseCount, 1))
        
        switch (diseaseCount, avgSeverity) {
        case (0, _):
            return 0 // Healthy, happy pet
        case (1...2, 0..<30):
            return 1 // Mildly disappointed
        case (1...2, 30..<60):
            return 2 // Passive-aggressive
        case (1...2, 60...100):
            return 3 // Hostile
        case (3...4, _):
            return 4 // Extremely toxic
        default:
            return 5 // Maximum toxicity - critical condition
        }
    }
    
    mutating func updateDiseases(from overdueTasks: [Task]) {
        // Clear existing diseases
        activeDiseases.removeAll()
        
        // Group overdue tasks by category
        let tasksByCategory = Dictionary(grouping: overdueTasks, by: { $0.category })
        
        for (category, tasks) in tasksByCategory {
            let disease = category.associatedDisease
            
            // Calculate severity based on number of tasks and days overdue
            let totalOverdueDays = tasks.reduce(0) { $0 + $1.daysOverdue }
            let taskCount = Double(tasks.count)
            
            // Severity formula: more tasks + more days = worse
            var severity = min(100.0, (taskCount * 15.0) + Double(totalOverdueDays) * 3.0)
            activeDiseases[disease] = severity
        }
        
        // Update overall health based on diseases
        let totalSeverity = activeDiseases.values.reduce(0.0, +)
        health = max(0.0, 100.0 - (totalSeverity / 2.0))
    }
    
    mutating func cure(disease: DiseaseType) {
        activeDiseases.removeValue(forKey: disease)
        recalculateHealth()
    }
    
    mutating func recalculateHealth() {
        let totalSeverity = activeDiseases.values.reduce(0.0, +)
        health = max(0.0, 100.0 - (totalSeverity / 2.0))
    }
}

enum PetMood: String {
    case happy = "😊"
    case neutral = "😐"
    case disappointed = "😔"
    case angry = "😠"
    case dying = "💀"
    
    static func from(health: Double) -> PetMood {
        switch health {
        case 80...100: return .happy
        case 50..<80: return .neutral
        case 20..<50: return .disappointed
        case 1..<20: return .angry
        default: return .dying
        }
    }
}

enum DiseaseType: String, CaseIterable, Codable {
    case fingerNecrosis = "Finger Necrosis"
    case heartFailure = "Heart Failure"
    case muscleAtrophy = "Muscle Atrophy"
    case brainFever = "Brain Fever"
    
    var icon: String {
        switch self {
        case .fingerNecrosis: return "🖐️‍🩹"
        case .heartFailure: return "💔"
        case .muscleAtrophy: return "🦴"
        case .brainFever: return "🧠🔥"
        }
    }
    
    var description: String {
        switch self {
        case .fingerNecrosis:
            return "Hands turning black and brittle from lack of practice"
        case .heartFailure:
            return "Cardiac tissue degrading, irregular rhythm detected"
        case .muscleAtrophy:
            return "Muscle mass deteriorating rapidly"
        case .brainFever:
            return "Neural pathways overheating, cognitive failure imminent"
        }
    }
    
    var visualEffect: String {
        switch self {
        case .fingerNecrosis:
            return "Fingers blackened, falling off"
        case .heartFailure:
            return "Clutching chest, erratic heartbeat"
        case .muscleAtrophy:
            return "Deflated, weak appearance"
        case .brainFever:
            return "Head glowing red, glitching"
        }
    }
    
    var medicalTerminology: String {
        switch self {
        case .fingerNecrosis:
            return "Peripheral tissue necrosis, grade IV"
        case .heartFailure:
            return "Acute cardiac insufficiency, arrhythmia present"
        case .muscleAtrophy:
            return "Severe myopathy, type II fiber loss"
        case .brainFever:
            return "Hyperpyrexia-induced encephalopathy"
        }
    }
}
