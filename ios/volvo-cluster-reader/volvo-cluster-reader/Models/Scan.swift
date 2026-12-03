//
//  Scan.swift
//  volvo-cluster-reader
//
//  Created by Michael Sikorski on 20/11/2026.
//

import Foundation
import SwiftData

@Model
final class ScanRecord {
    @Attribute(.unique) var id: UUID
    var originalTitle: String
    var translation: String
    var date: Date

    init(originalTitle: String, translation: String, date: Date = .now) {
        self.id = UUID()
        self.originalTitle = originalTitle
        self.translation = translation
        self.date = date
    }
}
