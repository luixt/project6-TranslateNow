//
//  TranslationManager.swift
//  project6-TranslateNow
//
//  Created by Luis Delgado on 3/30/26.
//

import Foundation
import FirebaseFirestore
import Observation

@Observable
@MainActor
class TranslationManager {
    var history: [TranslationRecord] = []
    var translatedResult: String = ""
    private var db = Firestore.firestore()
    
    init() {
        fetchHistory()
    }
    
    func translate(_ text: String) async {
        // 1. Build the URL Safely using URLComponents
        var components = URLComponents(string: "https://api.mymemory.translated.net/get")!
        components.queryItems = [
            URLQueryItem(name: "q", value: text),
            URLQueryItem(name: "langpair", value: "en|es")
        ]
        
        guard let url = components.url else { return }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(MyMemoryResponse.self, from: data)
            
            var translated = decoded.responseData.translatedText
            
            // Clean up HTML/Percent encoding
            translated = translated.removingPercentEncoding ?? translated
            if let data = translated.data(using: .utf8) {
                let options: [NSAttributedString.DocumentReadingOptionKey: Any] = [
                    .documentType: NSAttributedString.DocumentType.html,
                    .characterEncoding: String.Encoding.utf8.rawValue
                ]
                if let attributedString = try? NSAttributedString(data: data, options: options, documentAttributes: nil) {
                    translated = attributedString.string
                }
            }

            self.translatedResult = translated
            
            // 2. Save to Firestore and check for success
            self.saveToFirestore(original: text, translated: translated)
            
        } catch {
            print("❌ Translation API Error: \(error.localizedDescription)")
        }
    }
    
    private func saveToFirestore(original: String, translated: String) {
        let record = TranslationRecord(originalText: original, translatedText: translated, timestamp: Date())
        
        do {
            // This is the collection name: "history"
            try db.collection("history").addDocument(from: record)
            print("✅ Successfully saved to Firestore!")
        } catch {
            print("❌ Firestore Save Error: \(error.localizedDescription)")
        }
    }
    
    func fetchHistory() {
        db.collection("history").order(by: "timestamp", descending: true)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("❌ Firestore Fetch Error: \(error.localizedDescription)")
                    return
                }
                self.history = snapshot?.documents.compactMap { try? $0.data(as: TranslationRecord.self) } ?? []
            }
    }
    
    func clearHistory() {
        db.collection("history").getDocuments { snapshot, _ in
            snapshot?.documents.forEach { $0.reference.delete() }
        }
    }
}
