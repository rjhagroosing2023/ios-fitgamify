//
//  UserWorkout.swift
//  FitGamify
//
//  Created by Rudra Jhagroosingh on 12/8/24.
//

import Foundation

struct UserWorkout: Identifiable {
    let id = UUID() // Automatically generate a unique ID for each workout
    let name: String
    let duration: Int // Workout duration in minutes
    let calories: Int // Calories burned during the workout
}
