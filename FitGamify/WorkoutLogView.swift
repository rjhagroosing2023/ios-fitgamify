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
    @State private var workoutType: String = "Cardio" // Default type
    @State private var loggedWorkouts: [UserWorkout] = [] // Array to hold fetched workouts
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let workoutTypes = ["Cardio", "Strength", "Flexibility"]
    private let firebaseURL = "https://firestore.googleapis.com/v1/projects/fitgamify-9304b/databases/(default)/documents/workouts"

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Log Your Workout")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                    .padding(.top, 20)

                // Workout Input Fields
                VStack(spacing: 15) {
                    CustomTextField(placeholder: "Workout Name (e.g., Running)", text: $workoutName)
                    CustomTextField(placeholder: "Duration (minutes)", text: $duration)
                        .keyboardType(.numberPad)
                    CustomTextField(placeholder: "Calories Burned", text: $caloriesBurned)
                        .keyboardType(.numberPad)

                    Picker("Workout Type", selection: $workoutType) {
                        ForEach(workoutTypes, id: \.self) { type in
                            Text(type)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                // Submit Button
                Button(action: logWorkout) {
                    Text("Log Workout")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(10)
                }
                .padding(.top, 10)

                // Display Logged Workouts
                List(loggedWorkouts) { workout in
                    WorkoutCard(workout: workout)
                }
                .listStyle(PlainListStyle())

                Spacer()
            }
            .padding()
            .alert(isPresented: $showAlert) {
                Alert(title: Text("Workout Log"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
            }
            .onAppear(perform: fetchLoggedWorkouts)
        }
    }

    // MARK: - Log Workout
    private func logWorkout() {
        guard let url = URL(string: firebaseURL),
              let durationInt = Int(duration),
              let caloriesInt = Int(caloriesBurned) else {
            alertMessage = "Please enter valid inputs."
            showAlert = true
            return
        }

        let workoutData: [String: Any] = [
            "fields": [
                "name": ["stringValue": workoutName],
                "type": ["stringValue": workoutType],
                "duration": ["integerValue": String(durationInt)],
                "calories": ["integerValue": String(caloriesInt)]
            ]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: workoutData, options: [])

        URLSession.shared.dataTask(with: request) { _, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    alertMessage = "Error logging workout: \(error.localizedDescription)"
                    showAlert = true
                }
                return
            }

            DispatchQueue.main.async {
                alertMessage = "Workout logged successfully!"
                showAlert = true
                clearInputs()
                fetchLoggedWorkouts()
            }
        }.resume()
    }

    // MARK: - Fetch Logged Workouts
    private func fetchLoggedWorkouts() {
        guard let url = URL(string: firebaseURL) else {
            print("Invalid Firebase URL")
            return
        }

        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else {
                print("Error fetching workouts: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            do {
                if let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let documents = jsonResponse["documents"] as? [[String: Any]] {
                    DispatchQueue.main.async {
                        self.loggedWorkouts = documents.compactMap { document in
                            guard let fields = document["fields"] as? [String: Any],
                                  let nameField = fields["name"] as? [String: Any],
                                  let name = nameField["stringValue"] as? String,
                                  let typeField = fields["type"] as? [String: Any],
                                  let type = typeField["stringValue"] as? String,
                                  let durationField = fields["duration"] as? [String: Any],
                                  let durationString = durationField["integerValue"] as? String,
                                  let duration = Int(durationString),
                                  let caloriesField = fields["calories"] as? [String: Any],
                                  let caloriesString = caloriesField["integerValue"] as? String,
                                  let calories = Int(caloriesString) else {
                                return nil
                            }
                            return UserWorkout(
                                id: UUID().uuidString,
                                name: name,
                                type: type,
                                duration: duration,
                                calories: calories
                            )
                        }
                    }
                } else {
                    print("Invalid response structure.")
                }
            } catch {
                print("Error parsing JSON: \(error.localizedDescription)")
            }
        }.resume()
    }

    // MARK: - Clear Inputs
    private func clearInputs() {
        workoutName = ""
        duration = ""
        caloriesBurned = ""
        workoutType = "Cardio"
    }
}
