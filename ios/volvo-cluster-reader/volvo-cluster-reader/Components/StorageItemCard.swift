//
//  StorageItemCard.swift
//  volvo-cluster-reader
//
//  Created by Michael Sikorski on 20/11/2026.
//

import SwiftData
import SwiftUI

struct StorageItemCard: View {
    let firstLine: String
    let secondLine: String
    let date: Date

    // Functions parameters that let the caller implement onShow and onDelete
    // functionality.
    let onShow: () -> Void
    let onDelete: () -> Void

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "dd.MM.yyyy @HH:mm"
        return f
    }()

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            // Scanned text details on the left of the card.
            VStack(alignment: .leading, spacing: 6) {
                Text(firstLine)
                    .font(.title3)
                    .foregroundStyle(.white)
                    .truncationMode(.tail)
                Text("→ \(secondLine)")
                    .font(.title3)
                    .foregroundStyle(.white)
                    .truncationMode(.tail)
                Text("From: \(Self.dateFormatter.string(from: date))")
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .truncationMode(.tail)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .lineLimit(1)

            // Options on the right of the card.
            VStack(spacing: 8) {
                Button(action: onShow) {
                    Label("Show", systemImage: "eye")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .foregroundStyle(.white)
                        .background(
                            Color.white.opacity(0.18),
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                }

                Button(action: onDelete) {
                    Label("Delete", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .foregroundStyle(Color.red.opacity(0.9))
                        .background(
                            Color.red.opacity(0.2),
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                }
            }
            .buttonStyle(.plain)
            .frame(width: 100)
        }
        .padding(16)
        .background(Color(white: 0.15), in: RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal, 16)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        StorageItemCard(
            firstLine: "Foreign Text",
            secondLine: "Translation",
            date: Date(),
            onShow: {},
            onDelete: {}
        )
    }
}
