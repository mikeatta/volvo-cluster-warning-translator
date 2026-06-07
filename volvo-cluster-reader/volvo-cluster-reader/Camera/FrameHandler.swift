//
//  FrameHandler.swift
//  volvo-cluster-reader
//
//  Created by Michael Sikorski on 22/11/2026.
//

import AVFoundation
import Combine
import CoreImage

final class FrameHandler: NSObject, ObservableObject {
    let captureSession = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "sessionQueue")
    private let context = CIContext()

    private var isConfigured = false
    private var pendingCapture: CheckedContinuation<CGImage?, Never>?

    var isAuthorized: Bool {
        get async {
            let status = AVCaptureDevice.authorizationStatus(for: .video)

            // Determine if the user previously authorized camera access.
            var isAuthorized = status == .authorized

            // If the system hasn't determined the user's authorization status,
            // explicitly prompt them for approval.
            if status == .notDetermined {
                isAuthorized = await AVCaptureDevice.requestAccess(for: .video)
            }

            return isAuthorized
        }
    }

    func startSession() async {
        guard await isAuthorized else { return }
        sessionQueue.async {
            if self.configureSessionIfNeeded(), !self.captureSession.isRunning {
                self.captureSession.startRunning()
            }
        }
    }

    func stopSession() {
        sessionQueue.async {
            if self.captureSession.isRunning {
                self.captureSession.stopRunning()
            }
        }

    }

    func captureFrame() async -> CGImage? {
        guard await isAuthorized else { return nil }

        return await withCheckedContinuation {
            cont in
            sessionQueue.async {
                guard self.captureSession.isRunning else {
                    cont.resume(returning: nil)
                    return
                }
                self.pendingCapture?.resume(returning: nil)
                self.pendingCapture = cont
            }
        }
    }

    private func configureSessionIfNeeded() -> Bool {
        if isConfigured { return true }

        captureSession.beginConfiguration()
        defer { captureSession.commitConfiguration() }

        guard
            let device = AVCaptureDevice.default(
                .builtInDualWideCamera,
                for: .video,
                position: .back
            )
                ?? AVCaptureDevice.default(
                    .builtInWideAngleCamera,
                    for: .video,
                    position: .back
                ),
            let input = try? AVCaptureDeviceInput(device: device),
            captureSession.canAddInput(input)
        else { return false }
        captureSession.addInput(input)

        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: sessionQueue)
        guard captureSession.canAddOutput(output) else { return false }
        captureSession.addOutput(output)

        if let connection = output.connection(with: .video),
            connection.isVideoRotationAngleSupported(90)
        {
            connection.videoRotationAngle = 90  // Set to portrait.
        }

        isConfigured = true
        return true
    }
}

extension FrameHandler: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard let cont = pendingCapture else { return }
        pendingCapture = nil

        // Process captured frame to covert it to an image for the text
        // extraction step.
        guard let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return
        }
        let ci = CIImage(cvPixelBuffer: buffer)
        // Return the CGImage to the caller.
        cont.resume(returning: context.createCGImage(ci, from: ci.extent))
    }
}
