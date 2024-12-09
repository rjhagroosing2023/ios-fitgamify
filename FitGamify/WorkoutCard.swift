//
//  WorkoutCard.swift
//  FitGamify
//
//  Created by Rudra Jhagroosingh on 12/8/24.
//

import SwiftUI

struct WorkoutCard: View {
    let workout: UserWorkout

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(workout.name)
                .font(.headline)
            Text("Type: \(workout.type)")
            Text("Duration: \(workout.duration) minutes")
            Text("Calories: \(workout.calories) kcal")
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .shadow(radius: 5)
        .padding(.bottom, 10)
    }
}
