//
//  CustomSecureField.swift
//  FitGamify
//
//  Created by Rudra Jhagroosingh on 12/8/24.
//

import SwiftUI

struct CustomSecureField: View {
    var placeholder: String
    @Binding var text: String

    var body: some View {
        SecureField(placeholder, text: $text)
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
            .shadow(radius: 2)
    }
}

struct CustomSecureField_Previews: PreviewProvider {
    static var previews: some View {
        CustomSecureField(placeholder: "Password", text: .constant(""))
            .padding()
            .previewLayout(.sizeThatFits)
    }
}
