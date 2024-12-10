//
//  ProfileView.swift
//  FitGamify
//
//  Created by Rudra Jhagroosingh on 12/7/24.
//

import SwiftUI

struct ProfileView: View {
    @State private var isEditing: Bool = false
    @State private var editedName: String = ""
    @State private var editedEmail: String = ""
    @State private var showImagePicker: Bool = false
    @State private var profileImage: UIImage? = nil
    @State private var showLogoutAlert: Bool = false
    @State private var alertMessage: String?
    @State private var showAlert: Bool = false
    @State private var navigateToLogin: Bool = false // Added for navigation

    // User data
    @State private var userName: String = "John Doe"
    @State private var userEmail: String = "john@example.com"
    @State private var userPoints: Int = 250
    @State private var totalWorkouts: Int = 10
    @State private var totalCalories: Int = 3000
    @State private var motivationalQuote: String = "Push yourself, because no one else is going to do it for you."
    @State private var achievements: [String] = []

    @State private var isLoading: Bool = false
    @State private var errorMessage: String?

    // Firebase API Endpoint
    private let userProfileURL = "https://firestore.googleapis.com/v1/projects/fitgamify-9304b/databases/(default)/documents/users/userProfile"

    var body: some View {
        NavigationStack {
            if navigateToLogin {
                LoginView() // Navigate to LoginView
            } else {
                ScrollView {
                    VStack(spacing: 20) {
                        // Profile Picture
                        if let image = profileImage {
                            Image(uiImage: image)
                                .resizable()
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                                .shadow(radius: 5)
                                .onTapGesture {
                                    showImagePicker = true
                                }
                        } else {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .frame(width: 100, height: 100)
                                .foregroundColor(.gray)
                                .onTapGesture {
                                    showImagePicker = true
                                }
                        }

                        // User Info
                        VStack(spacing: 10) {
                            Text(userName)
                                .font(.title)
                                .fontWeight(.bold)

                            Text(userEmail)
                                .foregroundColor(.gray)

                            Text("Points: \(userPoints)")
                                .foregroundColor(.blue)
                        }

                        Divider()

                        // Activity Summary
                        VStack(spacing: 10) {
                            Text("Activity Summary")
                                .font(.headline)

                            HStack {
                                Text("Total Workouts: \(totalWorkouts)")
                                Spacer()
                                Text("Calories Burned: \(totalCalories)")
                            }
                            .padding(.horizontal)
                        }

                        Divider()

                        // Motivational Quote
                        VStack(spacing: 10) {
                            Text("Motivational Quote")
                                .font(.headline)

                            Text(motivationalQuote)
                                .italic()
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }

                        Divider()

                        // Achievements
                        VStack(spacing: 10) {
                            Text("Achievements")
                                .font(.headline)

                            if achievements.isEmpty {
                                Text("No achievements yet.")
                                    .foregroundColor(.gray)
                            } else {
                                ForEach(achievements, id: \.self) { achievement in
                                    Text("• \(achievement)")
                                        .foregroundColor(.primary)
                                        .padding(.vertical, 2)
                                }
                            }
                        }

                        // Edit Profile Button
                        Button(action: {
                            isEditing.toggle()
                            editedName = userName
                            editedEmail = userEmail
                        }) {
                            Text("Edit Profile")
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(10)
                        }

                        // Logout Button
                        Button(action: {
                            showLogoutAlert = true
                        }) {
                            Text("Log Out")
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red)
                                .cornerRadius(10)
                        }
                        .alert(isPresented: $showLogoutAlert) {
                            Alert(
                                title: Text("Log Out"),
                                message: Text("Are you sure you want to log out?"),
                                primaryButton: .destructive(Text("Log Out")) {
                                    handleLogout()
                                },
                                secondaryButton: .cancel()
                            )
                        }
                    }
                    .padding()
                }
                .sheet(isPresented: $showImagePicker) {
                    ImagePicker(image: $profileImage)
                }
                .sheet(isPresented: $isEditing) {
                    VStack(spacing: 20) {
                        Text("Edit Profile")
                            .font(.headline)

                        TextField("Name", text: $editedName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .padding(.horizontal)

                        TextField("Email", text: $editedEmail)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .padding(.horizontal)

                        Button(action: {
                            userName = editedName
                            userEmail = editedEmail
                            isEditing = false
                        }) {
                            Text("Save")
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .cornerRadius(10)
                        }

                        Button(action: {
                            isEditing = false
                        }) {
                            Text("Cancel")
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red)
                                .cornerRadius(10)
                        }
                    }
                    .padding()
                }
                .navigationTitle("Profile")
            }
        }
        .onAppear(perform: fetchProfileData)
    }

    // Fetch Profile Data
    private func fetchProfileData() {
        guard let url = URL(string: userProfileURL) else {
            errorMessage = "Invalid Firebase URL"
            return
        }

        isLoading = true
        errorMessage = nil

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                if let error = error {
                    errorMessage = "Error fetching profile: \(error.localizedDescription)"
                    return
                }

                guard let data = data else {
                    errorMessage = "No data received"
                    return
                }

                do {
                    if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                       let fields = json["fields"] as? [String: Any] {
                        
                        userName = (fields["name"] as? [String: Any])?["stringValue"] as? String ?? userName
                        userEmail = (fields["email"] as? [String: Any])?["stringValue"] as? String ?? userEmail
                        userPoints = Int((fields["points"] as? [String: Any])?["integerValue"] as? String ?? "0") ?? userPoints
                        totalWorkouts = Int((fields["totalWorkouts"] as? [String: Any])?["integerValue"] as? String ?? "0") ?? totalWorkouts
                        totalCalories = Int((fields["totalCalories"] as? [String: Any])?["integerValue"] as? String ?? "0") ?? totalCalories

                        if let achievementsArray = fields["achievements"] as? [String: Any],
                           let arrayValue = achievementsArray["arrayValue"] as? [String: Any],
                           let values = arrayValue["values"] as? [[String: Any]] {
                            achievements = values.compactMap { $0["stringValue"] as? String }
                        }
                    } else {
                        errorMessage = "Invalid JSON structure"
                    }
                } catch {
                    errorMessage = "Error decoding profile: \(error.localizedDescription)"
                }
            }
        }.resume()
    }

    // Handle Logout
    private func handleLogout() {
        UserDefaults.standard.removeObject(forKey: "idToken")
        navigateToLogin = true // Redirect to LoginView
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
    }
}
