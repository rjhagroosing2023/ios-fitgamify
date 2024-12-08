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

    // Mock Data (Replace with actual user data from Firebase)
    @State private var userName: String = "John Doe"
    @State private var userEmail: String = "john@example.com"
    @State private var userPoints: Int = 250
    @State private var totalWorkouts: Int = 10
    @State private var totalCalories: Int = 3000
    @State private var motivationalQuote: String = "Push yourself, because no one else is going to do it for you."

    var body: some View {
        NavigationStack {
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

                    // Edit Button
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
}
