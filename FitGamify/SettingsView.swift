//
//  SettingsView.swift
//  FitGamify
//
//  Created by Rudra Jhagroosingh on 12/8/24.
//

import SwiftUI

struct SettingsView: View {
    @State private var isNotificationsEnabled: Bool = true // Toggle for notifications
    @State private var showAbout: Bool = false // To present the About modal
    @State private var showLogoutAlert: Bool = false // Logout confirmation alert
    @State private var alertMessage: String? // For any errors or confirmations
    @State private var showAlert: Bool = false

    var body: some View {
        NavigationStack {
            List {
                // Notifications Toggle
                Toggle(isOn: $isNotificationsEnabled) {
                    Text("Enable Notifications")
                        .font(.headline)
                }
                .onChange(of: isNotificationsEnabled) { value in
                    handleNotificationToggle(isEnabled: value)
                }

                // About Section
                Button(action: {
                    showAbout = true
                }) {
                    HStack {
                        Text("About the App")
                            .font(.headline)
                        Spacer()
                        Image(systemName: "info.circle")
                            .foregroundColor(.blue)
                    }
                }
                .sheet(isPresented: $showAbout) {
                    AboutView()
                }

                // Log Out Section
                Button(action: {
                    showLogoutAlert = true
                }) {
                    HStack {
                        Text("Log Out")
                            .font(.headline)
                            .foregroundColor(.red)
                        Spacer()
                        Image(systemName: "arrowshape.turn.up.left.fill")
                            .foregroundColor(.red)
                    }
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
            .navigationTitle("Settings")
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Message"), message: Text(alertMessage ?? ""), dismissButton: .default(Text("OK")))
        }
    }

    // MARK: - Handle Notification Toggle
    private func handleNotificationToggle(isEnabled: Bool) {
        // Add functionality to handle notification preferences
        // Example: Store the preference in UserDefaults
        UserDefaults.standard.set(isEnabled, forKey: "isNotificationsEnabled")
        print("Notifications enabled: \(isEnabled)")
    }

    // MARK: - Handle Logout
    private func handleLogout() {
        // Firebase REST API doesn't have a specific "logout" endpoint.
        // Clearing session data locally to simulate a logout.
        UserDefaults.standard.removeObject(forKey: "idToken") // Clear session token
        alertMessage = "You have been logged out."
        showAlert = true
        // Here, you would redirect the user to the LoginView, if needed.
    }
}

// MARK: - About View
struct AboutView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("About FitGamify")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top)

                Text("FitGamify is your fitness companion app designed to track workouts, manage goals, and provide motivational content to keep you engaged and healthy!")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                Spacer()
            }
            .padding()
            .navigationTitle("About")
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
