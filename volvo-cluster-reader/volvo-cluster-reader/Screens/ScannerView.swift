//
//  ContentView.swift
//  volvo-cluster-reader
//
//  Created by Michael Sikorski on 05/06/2026.
//

import SwiftData
import SwiftUI
import Vision

struct Banner: Equatable {
    enum Kind { case success, failure }
    let kind: Kind
    let text: String
}

enum Route: Hashable {
    case storage
}

struct ScannerView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var banner: Banner?
    @State private var dismissTask: Task<Void, Never>?

    @StateObject private var frameHandler = FrameHandler()
    private var textExtractor = TextExtractor()

    private let instructionsBannerMessage: String =
        "Point the camera at gauge cluster."

    private func translate() {
        Task {
            // Capture the frame after the user clicks the Translate button.
            guard let frame = await frameHandler.captureFrame() else {
                show(Banner(kind: .failure, text: "Frame capture failed."))
                return
            }
            // Extract the text from the guage cluster capture frame.
            guard
                let scannedText =
                    await textExtractor.getHighestConfidenceMessageFromFrame(
                        frame
                    ), !scannedText.isEmpty
            else {
                show(
                    Banner(
                        kind: .failure,
                        text: "Failed to extract text from captured frame."
                    )
                )
                return
            }

            // Display the extracted text.
            show(Banner(kind: .success, text: scannedText))

            // TODO: Add a spinner icon and send extracted text to the model API.

            // Save the scan result and it's translation in device memory.
            let record = ScanRecord(
                originalTitle: scannedText,
                translation: "<IMPLEMENT TRANSLATION>"
            )
            modelContext.insert(record)
            // Add explicit save method call for safety.
            try? modelContext.save()
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {

                // Frame view acts as background for the app. It takes the live
                // camera feed and uses it as the background.
                CameraPreview(session: frameHandler.captureSession)
                    .ignoresSafeArea()

                // User instructions header.
                // Tells the user what to do after opening the app and landing on the main screen.
                HStack {
                    Image(systemName: "info.circle")
                        .imageScale(Image.Scale.medium)
                        .foregroundStyle(Color.white)
                    Text(instructionsBannerMessage).foregroundStyle(Color.white)
                }
                .padding(10.0)
                .background(Color.black)
                .cornerRadius(30.0)
                .zIndex(1.0)

                // Camera crosshair and control buttons section.
                VStack {
                    Spacer()

                    CameraCrosshairView()
                        .overlay(alignment: .center) {
                            if let banner {
                                Text(banner.text)
                                    .fontWeight(
                                        banner.kind == .success
                                            ? .semibold : .regular
                                    )
                                    .font(.callout)
                                    .foregroundStyle(.white)
                                    .monospaced()
                                    .transition(.opacity)
                            }
                        }

                    Spacer()

                    // Navigation/function buttons section
                    VStack(alignment: HorizontalAlignment.center, spacing: 12.0)
                    {
                        // Camera scan and translation logic button
                        Button {
                            translate()
                        } label: {
                            Label("Translate message", systemImage: "translate")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 20.0)
                                .padding(.horizontal, 10.0)
                                .fontWeight(.bold)
                        }
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.roundedRectangle(radius: 16))
                        .tint(.blue)

                        // Navigation to StorageView
                        NavigationLink(value: Route.storage) {
                            Label(
                                "To storage",
                                systemImage: "cylinder.split.1x2"
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20.0)
                            .padding(.horizontal, 10.0)
                            .fontWeight(.bold)
                        }
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.roundedRectangle(radius: 16))
                        .tint(
                            Color(
                                red: 44 / 255,
                                green: 44 / 255,
                                blue: 46 / 255
                            )
                        )
                        .foregroundStyle(.white)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20.0)
                }
            }
            .navigationDestination(for: Route.self) {
                route in
                switch route {
                case .storage:
                    StorageView()
                }
            }
            .task { await frameHandler.startSession() }
            .onDisappear { frameHandler.stopSession() }
        }
    }

    private func show(_ newBanner: Banner, duration: Double = 2.5) {
        dismissTask?.cancel()

        withAnimation(.easeInOut(duration: 0.3)) {
            banner = newBanner
        }

        dismissTask = Task {
            try? await Task.sleep(for: .seconds(duration))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.3)) {
                banner = nil
            }
        }
    }
}

#Preview {
    ScannerView().modelContainer(for: ScanRecord.self, inMemory: true)
}
