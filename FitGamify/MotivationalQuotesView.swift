//
//  MotivationalQuotesView.swift
//  FitGamify
//
//  Created by Rudra Jhagroosingh on 12/8/24.
//

import SwiftUI

struct MotivationalQuotesView: View {
    @State private var quote: String = "Loading..."
    @State private var author: String = ""
    @State private var isLoading: Bool = true
    @State private var errorMessage: String? = nil

    private let quotesAPI = "https://api.quotable.io/random"

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if isLoading {
                    ProgressView("Fetching Quote...")
                        .scaleEffect(1.5)
                        .padding()
                } else if let errorMessage = errorMessage {
                    Text("Error: \(errorMessage)")
                        .foregroundColor(.red)
                        .padding()
                } else {
                    VStack(spacing: 15) {
                        Text("“\(quote)”")
                            .font(.title2)
                            .italic()
                            .multilineTextAlignment(.center)
                            .padding()

                        Text("- \(author)")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                }

                Spacer()

                Button(action: {
                    fetchQuote()
                }) {
                    Text("Get Another Quote")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                        .shadow(radius: 5)
                }
                .padding(.horizontal, 30)
            }
            .navigationTitle("Motivational Quotes")
            .onAppear {
                fetchQuote()
            }
        }
    }

    // MARK: - Fetch Quote
    private func fetchQuote() {
        isLoading = true
        errorMessage = nil

        guard let url = URL(string: quotesAPI) else {
            errorMessage = "Invalid API URL."
            isLoading = false
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                    return
                }

                guard let data = data,
                      let jsonResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                      let fetchedQuote = jsonResponse["content"] as? String,
                      let fetchedAuthor = jsonResponse["author"] as? String else {
                    self.errorMessage = "Invalid response from server."
                    self.isLoading = false
                    return
                }

                self.quote = fetchedQuote
                self.author = fetchedAuthor
                self.isLoading = false
            }
        }.resume()
    }
}

struct MotivationalQuotesView_Previews: PreviewProvider {
    static var previews: some View {
        MotivationalQuotesView()
    }
}
