//
//  TaskModel.swift
//  GuiltPet
//
//  SwiftData model for task management
//

import Foundation
import SwiftData

@Model
class Task {
    var id: UUID
    var title: String
    var taskDescription: String
    var category: TaskCategory
    var dueDate: Date
    var isCompleted: Bool
    var createdAt: Date
    var completedAt: Date?
    
    // Computed property
    var isOverdue: Bool {
        !isCompleted && dueDate < Date()
    }
    
    var daysOverdue: Int {
        guard isOverdue else { return 0 }
        return Calendar.current.dateComponents([.day], from: dueDate, to: Date()).day ?? 0
    }
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String = "",
        category: TaskCategory,
        dueDate: Date,
        isCompleted: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.taskDescription = description
        self.category = category
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.createdAt = createdAt
    }
}

enum TaskCategory: String, Codable, CaseIterable {
    case violin = "Violin"
    case biology = "Biology/School"
    case gym = "Gym"
    case coding = "Coding"
    
    var icon: String {
        switch self {
        case .violin: return "🎻"
        case .biology: return "🧬"
        case .gym: return "💪"
        case .coding: return "💻"
        }
    }
    
    var color: String {
        switch self {
        case .violin: return "#C7CEEA" // Lavender
        case .biology: return "#FFB3D9" // Pink
        case .gym: return "#FF6B6B" // Red
        case .coding: return "#4ECDC4" // Teal
        }
    }
    
    // Maps to disease type when neglected
    var associatedDisease: DiseaseType {
        switch self {
        case .violin: return .fingerNecrosis
        case .biology: return .heartFailure
        case .gym: return .muscleAtrophy
        case .coding: return .brainFever
        }
    }
}
