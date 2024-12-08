//
//  LoginView.swift
//  FitGamify
//
//  Created by Rudra Jhagroosingh on 12/7/24.
//

import SwiftUI

struct LoginView: View {
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isSignUp: Bool = false
    @State private var errorMessage: String?
    @State private var showAlert: Bool = false
    @State private var isLoading: Bool = false
    @State private var isLoggedIn: Bool = false

    private let apiKey: String = "AIzaSyAfdQmwygmFn2DzQTOWEvjRmPFmw53lWsg"

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color.purple, Color.blue]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 20) {
                    Text(isSignUp ? "Create an Account" : "Welcome Back")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.top, 40)

                    // Input Fields
                    VStack(spacing: 15) {
                        CustomTextField(placeholder: "Email", text: $email)
                        CustomSecureField(placeholder: "Password", text: $password)
                    }
                    .padding(.horizontal, 30)

                    // Buttons
                    VStack(spacing: 15) {
                        Button(action: {
                            isSignUp ? handleSignUp() : handleLogin()
                        }) {
                            Text(isSignUp ? "Sign Up" : "Login")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(10)
                                .shadow(radius: 5)
                        }

                        Button(action: {
                            isSignUp.toggle()
                        }) {
                            Text(isSignUp ? "Already have an account? Login" : "Don't have an account? Sign Up")
                                .foregroundColor(.white.opacity(0.8))
                                .font(.footnote)
                        }

                        Button(action: {
                            resetPassword()
                        }) {
                            Text("Forgot your password?")
                                .foregroundColor(.white.opacity(0.8))
                                .font(.footnote)
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 20)
                }
                .alert(isPresented: $showAlert) {
                    Alert(title: Text("Error"), message: Text(errorMessage ?? "Unknown Error"), dismissButton: .default(Text("OK")))
                }

                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(2)
                }

                NavigationLink(
                    destination: DashboardView(),
                    isActive: $isLoggedIn
                ) {
                    EmptyView()
                }
            }
        }
    }

    // MARK: - Handle Login
    private func handleLogin() {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter both email and password."
            showAlert = true
            return
        }

        isLoading = true
        let url = "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=\(apiKey)"
        let body: [String: Any] = ["email": email, "password": password, "returnSecureToken": true]

        postRequest(url: url, body: body) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                switch result {
                case .success(let response):
                    if let idToken = response["idToken"] as? String {
                        saveSession(idToken: idToken)
                        self.isLoggedIn = true
                    } else {
                        self.errorMessage = "Unexpected error. Please try again."
                        self.showAlert = true
                    }
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                    self.showAlert = true
                }
            }
        }
    }

    // MARK: - Handle Sign-Up
    private func handleSignUp() {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter both email and password."
            showAlert = true
            return
        }

        guard password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters long."
            showAlert = true
            return
        }

        isLoading = true
        let url = "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=\(apiKey)"
        let body: [String: Any] = ["email": email, "password": password, "returnSecureToken": true]

        postRequest(url: url, body: body) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                switch result {
                case .success(let response):
                    self.errorMessage = "Account created successfully! Please log in."
                    self.showAlert = true
                    self.isSignUp = false
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                    self.showAlert = true
                }
            }
        }
    }

    // MARK: - Handle Reset Password
    private func resetPassword() {
        guard !email.isEmpty else {
            errorMessage = "Please enter your email to reset your password."
            showAlert = true
            return
        }

        isLoading = true
        let url = "https://identitytoolkit.googleapis.com/v1/accounts:sendOobCode?key=\(apiKey)"
        let body: [String: Any] = ["requestType": "PASSWORD_RESET", "email": email]

        postRequest(url: url, body: body) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                switch result {
                case .success(_):
                    self.errorMessage = "Password reset email sent!"
                    self.showAlert = true
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                    self.showAlert = true
                }
            }
        }
    }

    // MARK: - Save Session
    private func saveSession(idToken: String) {
        UserDefaults.standard.set(idToken, forKey: "idToken")
    }

    // MARK: - POST Request Function
    private func postRequest(url: String, body: [String: Any], completion: @escaping (Result<[String: Any], Error>) -> Void) {
        guard let requestUrl = URL(string: url) else { return }
        var request = URLRequest(url: requestUrl)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body, options: [])

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data,
                  let jsonResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
                completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid response from server"])))
                return
            }

            completion(.success(jsonResponse))
        }.resume()
    }
}
