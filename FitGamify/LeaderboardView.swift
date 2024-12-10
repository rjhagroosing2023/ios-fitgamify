//
//  LeaderboardView.swift
//  FitGamify
//
//  Created by Rudra Jhagroosingh on 12/7/24.
//

import SwiftUI

struct LeaderboardView: View {
    @State private var leaderboardData: [LeaderboardEntry] = []
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?

    // Firebase API Endpoint
    private let leaderboardURL = "https://firestore.googleapis.com/v1/projects/fitgamify-9304b/databases/(default)/documents/leaderboard"

    var body: some View {
        NavigationStack {
            ZStack {
                // Gradient Background
                LinearGradient(
                    gradient: Gradient(colors: [Color.orange, Color.red]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack {
                    Text("Leaderboard")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.top, 20)

                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(2)
                    } else if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.white)
                            .padding()
                    } else {
                        List(leaderboardData) { entry in
                            HStack {
                                Text(entry.name)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(entry.points) pts")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            .padding()
                            .background(Color.black.opacity(0.2))
                            .cornerRadius(8)
                        }
                        .listStyle(PlainListStyle())
                        .background(Color.clear)
                        .refreshable {
                            fetchLeaderboardData()
                        }
                    }
                }
                .padding()
            }
        }
        .onAppear(perform: fetchLeaderboardData)
    }

    // Fetch leaderboard data from Firebase
    private func fetchLeaderboardData() {
        guard let url = URL(string: leaderboardURL) else {
            errorMessage = "Invalid leaderboard URL"
            return
        }

        isLoading = true
        errorMessage = nil

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                if let error = error {
                    errorMessage = "Error fetching data: \(error.localizedDescription)"
                    return
                }

                guard let data = data else {
                    errorMessage = "No data received"
                    return
                }

                do {
                    // Decode JSON response
                    if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                       let documents = json["documents"] as? [[String: Any]] {
                        leaderboardData = documents.compactMap { doc in
                            if let fields = doc["fields"] as? [String: Any],
                               let nameField = fields["name"] as? [String: Any],
                               let pointsField = fields["points"] as? [String: Any],
                               let name = nameField["stringValue"] as? String,
                               let points = pointsField["integerValue"] as? String,
                               let pointsInt = Int(points) {
                                return LeaderboardEntry(name: name, points: pointsInt)
                            }
                            return nil
                        }
                        .sorted(by: { $0.points > $1.points }) // Sort in descending order of points
                    } else {
                        errorMessage = "Invalid JSON structure"
                    }
                } catch {
                    errorMessage = "Error decoding JSON: \(error.localizedDescription)"
                }
            }
        }.resume()
    }
}

// LeaderboardEntry Model
struct LeaderboardEntry: Identifiable {
    let id = UUID()
    let name: String
    let points: Int
}

struct LeaderboardView_Previews: PreviewProvider {
    static var previews: some View {
        LeaderboardView()
    }
}
