//
//  DashboardView.swift
//  FitGamify
//
//  Created by Rudra Jhagroosingh on 12/7/24.
//

import SwiftUI

struct DashboardView: View {
    @State private var caloriesBurned: Int = 0
    @State private var workoutsLogged: Int = 0
    @State private var pointsEarned: Int = 0
    @State private var motivationalQuote: String = "Loading inspirational quote..."
    @State private var motivationalAuthor: String = ""
    @State private var isLoading: Bool = true
    
    private let firebaseStatsURL = "https://firestore.googleapis.com/v1/projects/fitgamify-9304b/databases/(default)/documents/users/user123"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    Text("Welcome Back, Fit Gamer!")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(Color.purple)
                        .padding(.top, 20)

                    // Quick Stats
                    HStack(spacing: 20) {
                        StatCard(title: "Calories", value: "\(caloriesBurned)", unit: "kcal")
                        StatCard(title: "Workouts", value: "\(workoutsLogged)", unit: "")
                        StatCard(title: "Points", value: "\(pointsEarned)", unit: "pts")
                    }
                    .padding(.horizontal)

                    // Motivational Quote
                    VStack(spacing: 10) {
                        if isLoading {
                            ProgressView()
                                .scaleEffect(1.5)
                        } else {
                            Text("“\(motivationalQuote)”")
                                .font(.title2)
                                .italic()
                                .multilineTextAlignment(.center)
                                .padding()

                            Text("- \(motivationalAuthor)")
                                .font(.headline)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
                    .shadow(radius: 5)
                    .padding(.horizontal, 20)

                    // Navigation Buttons
                    VStack(spacing: 15) {
                        NavigationLink(destination: WorkoutLogView()) {
                            ActionButton(title: "Log a Workout", backgroundColor: .blue)
                        }
                        NavigationLink(destination: LeaderboardView()) {
                            ActionButton(title: "View Leaderboard", backgroundColor: .green)
                        }
                        NavigationLink(destination: ProfileView()) {
                            ActionButton(title: "View Profile", backgroundColor: .purple)
                        }
                    }
                }
                .padding(.bottom, 30)
            }
            .onAppear {
                fetchUserStats()
                fetchMotivationalQuote()
            }
            .background(Color(UIColor.systemGroupedBackground))
            .ignoresSafeArea(edges: .bottom)
        }
    }

    // MARK: - Fetch User Stats
    private func fetchUserStats() {
        guard let url = URL(string: firebaseStatsURL) else {
            print("Invalid Firebase URL")
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error fetching stats: \(error.localizedDescription)")
                    return
                }

                guard let data = data,
                      let jsonResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                      let fields = jsonResponse["fields"] as? [String: Any] else {
                    print("Invalid response format")
                    return
                }

                if let caloriesField = fields["caloriesBurned"] as? [String: Any],
                   let caloriesValue = caloriesField["integerValue"] as? String,
                   let calories = Int(caloriesValue) {
                    self.caloriesBurned = calories
                }

                if let workoutsField = fields["workoutsLogged"] as? [String: Any],
                   let workoutsValue = workoutsField["integerValue"] as? String,
                   let workouts = Int(workoutsValue) {
                    self.workoutsLogged = workouts
                }

                if let pointsField = fields["pointsEarned"] as? [String: Any],
                   let pointsValue = pointsField["integerValue"] as? String,
                   let points = Int(pointsValue) {
                    self.pointsEarned = points
                }
            }
        }.resume()
    }

    // MARK: - Fetch Motivational Quote
    private func fetchMotivationalQuote() {
        guard let url = URL(string: "https://zenquotes.io/api/random") else {
            self.motivationalQuote = "Failed to fetch quote."
            self.motivationalAuthor = ""
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    self.motivationalQuote = "Error: \(error.localizedDescription)"
                    self.motivationalAuthor = ""
                    self.isLoading = false
                    return
                }

                guard let data = data,
                      let jsonResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]],
                      let firstQuote = jsonResponse.first,
                      let quoteText = firstQuote["q"] as? String,
                      let author = firstQuote["a"] as? String else {
                    self.motivationalQuote = "Could not load quote."
                    self.motivationalAuthor = ""
                    self.isLoading = false
                    return
                }

                self.motivationalQuote = quoteText
                self.motivationalAuthor = author
                self.isLoading = false
            }
        }.resume()
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let unit: String

    var body: some View {
        VStack {
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.blue)

            Text(title)
                .font(.headline)

            if !unit.isEmpty {
                Text(unit)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .shadow(radius: 5)
    }
}

struct ActionButton: View {
    let title: String
    let backgroundColor: Color

    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(backgroundColor)
            .cornerRadius(10)
            .shadow(radius: 5)
    }
}

struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        DashboardView()
    }
}
