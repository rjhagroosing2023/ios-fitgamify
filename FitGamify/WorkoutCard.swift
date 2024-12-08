//
//  WorkoutCard.swift
//  FitGamify
//
//  Created by Rudra Jhagroosingh on 12/8/24.
//

import SwiftUI

struct WorkoutCard: View {
    let workout: UserWorkout // Reference to the UserWorkout model

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(workout.name)
                .font(.headline)
                .foregroundColor(.primary)

            Text("Duration: \(workout.duration) minutes")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text("Calories: \(workout.calories) kcal")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.systemGray6))
                .shadow(radius: 2)
        )
    }
}

struct WorkoutCard_Previews: PreviewProvider {
    static var previews: some View {
        WorkoutCard(
            workout: UserWorkout(name: "Morning Run", duration: 30, calories: 250)
        )
        .previewLayout(.sizeThatFits)
        .padding()
    }
}
