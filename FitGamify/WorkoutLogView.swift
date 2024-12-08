//
//  WorkoutLogView.swift
//  FitGamify
//
//  Created by Rudra Jhagroosingh on 12/7/24.
//

import SwiftUI

struct WorkoutLogView: View {
    @State private var workoutName: String = ""
    @State private var duration: String = ""
    @State private var caloriesBurned: String = ""
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let firebaseURL = "https://firestore.googleapis.com/v1/projects/fitgamify-9304b/databases/(default)/documents/workouts"

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Log Your Workout")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                    .padding(.top, 20)

                VStack(spacing: 15) {
                    CustomTextField(placeholder: "Workout Name (e.g., Running)", text: $workoutName)
                    CustomTextField(placeholder: "Duration (minutes)", text: $duration)
                        .keyboardType(.numberPad)
                    CustomTextField(placeholder: "Calories Burned", text: $caloriesBurned)
                        .keyboardType(.numberPad)
                }
                .padding(.horizontal, 30)

                Button(action: {
                    logWorkout()
                }) {
                    Text("Save Workout")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                        .shadow(radius: 5)
                }
                .padding(.horizontal, 30)
                .padding(.top, 20)
                .alert(isPresented: $showAlert) {
                    Alert(title: Text("Workout Log"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
                }

                Spacer()
            }
            .background(Color(UIColor.systemGroupedBackground))
            .ignoresSafeArea(edges: .bottom)
        }
    }

    // MARK: - Log Workout
    private func logWorkout() {
        guard !workoutName.isEmpty,
              let durationInt = Int(duration),
              let caloriesInt = Int(caloriesBurned) else {
            alertMessage = "Please fill in all fields correctly."
            showAlert = true
            return
        }

        let workoutData: [String: Any] = [
            "fields": [
                "name": ["stringValue": workoutName],
                "duration": ["integerValue": durationInt],
                "calories": ["integerValue": caloriesInt],
                "timestamp": ["timestampValue": ISO8601DateFormatter().string(from: Date())]
            ]
        ]

        guard let url = URL(string: firebaseURL) else {
            alertMessage = "Invalid Firebase URL."
            showAlert = true
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: workoutData, options: [])

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    alertMessage = "Error logging workout: \(error.localizedDescription)"
                    showAlert = true
                    return
                }

                guard let data = data,
                      let jsonResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
                    alertMessage = "Invalid response from server."
                    showAlert = true
                    return
                }

                alertMessage = "Workout logged successfully!"
                showAlert = true
                clearInputs()
            }
        }.resume()
    }

    // MARK: - Clear Inputs
    private func clearInputs() {
        workoutName = ""
        duration = ""
        caloriesBurned = ""
    }
}

struct WorkoutLogView_Previews: PreviewProvider {
    static var previews: some View {
        WorkoutLogView()
    }
}
