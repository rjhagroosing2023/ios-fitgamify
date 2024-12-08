//
//  CustomTextField.swift
//  FitGamify
//
//  Created by Rudra Jhagroosingh on 12/8/24.
//

import SwiftUI

struct CustomTextField: View {
    var placeholder: String
    @Binding var text: String

    var body: some View {
        TextField(placeholder, text: $text)
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
            .shadow(radius: 2)
    }
}

struct CustomTextField_Previews: PreviewProvider {
    static var previews: some View {
        CustomTextField(placeholder: "Email", text: .constant(""))
            .padding()
            .previewLayout(.sizeThatFits)
    }
}
