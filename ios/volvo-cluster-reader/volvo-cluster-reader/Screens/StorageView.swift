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
    @State private var selectedRecord: ScanRecord?

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(records) { record in
                    StorageItemCard(
                        firstLine: record.originalTitle,
                        secondLine: record.translation,
                        date: record.date,
                        // Opens the popup with full scan details.
                        onShow: {
                            withAnimation(.spring(duration: 0.35)) {
                                selectedRecord = record
                            }
                        },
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
        .overlay { detailPopup }
    }

    private func closePopup() {
        withAnimation(.spring(duration: 0.3)) { selectedRecord = nil }
    }

    private var detailPopup: some View {
        ZStack {
            if let record = selectedRecord {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .ignoresSafeArea()
                    .onTapGesture(perform: closePopup)
                    .transition(.opacity)

                VStack(alignment: .trailing, spacing: 10) {
                    Button(action: closePopup) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.white)
                    }

                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Original").font(.caption).foregroundStyle(
                                .secondary
                            )
                            Text(record.originalTitle).font(.title3)

                            Text("Translation").font(.caption).foregroundStyle(
                                .secondary
                            )
                            Text(record.translation).font(.title3)

                            Text(
                                record.date,
                                format: .dateTime.day().month().year().hour()
                                    .minute()
                            )
                            .font(.footnote).foregroundStyle(.secondary)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(20)
                    }
                    .frame(maxHeight: 400)
                    .fixedSize(horizontal: false, vertical: true)
                    .background(
                        Color(white: 0.15),
                        in: RoundedRectangle(cornerRadius: 20)
                    )
                }
                .padding(24)
                .transition(.scale(scale: 0.85).combined(with: .opacity))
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
