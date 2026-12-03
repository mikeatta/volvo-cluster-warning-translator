//
//  volvo_cluster_readerApp.swift
//  volvo-cluster-reader
//
//  Created by Michael Sikorski on 05/06/2026.
//

import SwiftData
import SwiftUI

@main
struct volvo_cluster_readerApp: App {
    var body: some Scene {
        WindowGroup {
            ScannerView()
        }.modelContainer(for: ScanRecord.self)
    }
}
