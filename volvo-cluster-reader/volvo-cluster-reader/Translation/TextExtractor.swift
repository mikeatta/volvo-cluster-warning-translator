//
//  TextExtractor.swift
//  volvo-cluster-reader
//
//  Created by Michael Sikorski on 25/11/2026.
//

import Vision

class TextExtractor {
    private var extractor = RecognizeTextRequest()

    init(
        language recognitionLanguages: [Locale.Language]? = nil,
        level recognitionLevel: RecognizeTextRequest.RecognitionLevel =
            .accurate
    ) {
        // Set custom chosen languages for the detector if the caller provided
        // them. Fallback to auto-detect language if parameter was omitted.
        if let languages = recognitionLanguages {
            extractor.recognitionLanguages = languages
        } else {
            extractor.automaticallyDetectsLanguage = true
        }
        // Set the recognition level.
        extractor.recognitionLevel = recognitionLevel
    }

    func getHighestConfidenceMessageFromFrame(_ frame: CGImage) async -> String?
    {
        var candidates: [String: Float] = [:]
        let observations: [RecognizedTextObservation]

        do {
            observations = try await extractor.perform(on: frame)
        } catch {
            print("Scan extraction failed: \(error)")
            return nil
        }

        for observation in observations {
            if let candidate = observation.topCandidates(1).first {
                print(
                    "Candidate: \(candidate.string) Confidence: \(candidate.confidence)"
                )
                candidates[candidate.string] = candidate.confidence
            }
        }

        // From the found strings in the scans, return the string with the
        // highest confidence score.
        if let highestConfidenceString = candidates.max(by: {
            $0.value < $1.value
        })?.key {
            return highestConfidenceString
        } else {
            return ""
        }
    }
}
