//
//  StorageView.swift
//  volvo-cluster-reader
//
//  Created by Michael Sikorski on 21/06/2026.
//

import SwiftData
import SwiftUI

struct StorageView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ScanRecord.date, order: .reverse) private var records:
        [ScanRecord]

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(records) { record in
                    StorageItemCard(
                        firstLine: record.originalTitle,
                        secondLine: record.translation,
                        date: record.date,
                        onShow: {},
                        onDelete: {
                            withAnimation {
                                modelContext.delete(record)
                                try? modelContext.save()
                            }
                        }
                    )
                }
            }
            .padding(.vertical)
        }
        .background(Color.black.ignoresSafeArea())
        .overlay {
            if records.isEmpty {
                ContentUnavailableView("No scans yet.", systemImage: "tray")
            }
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: ScanRecord.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    container.mainContext.insert(
        ScanRecord(
            originalTitle: "Service påkrævet",
            translation: "Service required"
        )
    )
    container.mainContext.insert(
        ScanRecord(
            originalTitle: "Bremsesystem fejl",
            translation: "Brake system fault",
            date: .now.addingTimeInterval(-86_400)
        )
    )
    container.mainContext.insert(
        ScanRecord(
            originalTitle: "Lavt dæktryk",
            translation: "Low tyre pressure",
            date: .now.addingTimeInterval(-172_800)
        )
    )

    return StorageView().modelContainer(container)
}
