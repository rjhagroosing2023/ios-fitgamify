//
//  UserWorkout.swift
//  FitGamify
//
//  Created by Rudra Jhagroosingh on 12/8/24.
//

import Foundation

struct UserWorkout: Identifiable {
    let id: String // Unique identifier
    let name: String
    let type: String
    let duration: Int
    let calories: Int
}
