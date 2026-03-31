//
//  ContentView.swift
//  project6-TranslateNow
//
//  Created by Luis Delgado on 3/30/26.
//

import SwiftUI

struct ContentView: View {
    @State private var manager = TranslationManager()
    @State private var inputText: String = ""
    @State private var translatedText: String = ""
    
    var body: some View {
        VStack(spacing: 20) {
            Text("TranslationNow")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .padding(.top)

            // Input and Output Fields
            VStack(spacing: 15) {
                HStack {
                    TextField("Type English here...", text: $inputText)
                        .textFieldStyle(.plain) // Use plain to style the background ourselves
                        
                    if !inputText.isEmpty {
                        Button(action: {
                            inputText = ""
                            manager.translatedResult = "" // Also clears the translated output
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                Button(action: {
                    Task {
                            await manager.translate(inputText)
                        }
                }) {
                    Text("Translate to Spanish")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                
                Text(manager.translatedResult.isEmpty ? "Translation will appear here" : manager.translatedResult)
                    .frame(maxWidth: .infinity, minHeight: 60)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
            }
            .padding(.horizontal)

            Divider().padding(.vertical)

            // History Section
            HStack {
                Text("Recent History")
                    .font(.headline)
                Spacer()
                Button("Clear") {
                    manager.clearHistory()
                }
                .foregroundColor(.red)
            }
            .padding(.horizontal)

            List(manager.history) { record in
                VStack(alignment: .leading) {
                    Text(record.originalText)
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text(record.translatedText)
                        .font(.body)
                }
            }
            .listStyle(.plain)
        }
    }
}
