//
//  TranslationModel.swift
//  project6-TranslateNow
//
//  Created by Luis Delgado on 3/30/26.
//

import Foundation
import FirebaseFirestore

struct MyMemoryResponse: Codable, Sendable {
    let responseData: ResponseData
}

struct ResponseData: Codable, Sendable {
    let translatedText: String
}

struct TranslationRecord: Identifiable, Codable, Sendable {
    @DocumentID var id: String?
    let originalText: String
    let translatedText: String
    let timestamp: Date
}
