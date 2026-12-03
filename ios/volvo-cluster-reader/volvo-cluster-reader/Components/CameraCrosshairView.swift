//
//  CameraCrosshairView.swift
//  volvo-cluster-reader
//
//  Created by Michael Atta on 07/06/2026.
//

import SwiftUI

struct CameraCrosshairView: View {
    var width: CGFloat = 300
    var height: CGFloat = 300

    var body: some View {
        ZStack {
            CornerCrosshair(corner: .topLeft)
            CornerCrosshair(corner: .topRight)
            CornerCrosshair(corner: .bottomLeft)
            CornerCrosshair(corner: .bottomRight)
        }
        .frame(width: width, height: height)
        .foregroundColor(.white)
    }
}

private struct CornerCrosshair: View {
    enum CornerPosition {
        case topLeft, topRight, bottomLeft, bottomRight
    }

    let corner: CornerPosition
    var lineWidth: CGFloat = 2
    var length: CGFloat = 50

    var body: some View {
        Path { path in
            switch corner {
            case .topLeft:
                path.move(to: CGPoint(x: 0, y: length))
                path.addLine(to: CGPoint(x: 0, y: 0))
                path.addLine(to: CGPoint(x: length, y: 0))
            case .topRight:
                path.move(to: CGPoint(x: 300 - length, y: 0))
                path.addLine(to: CGPoint(x: 300, y: 0))
                path.addLine(to: CGPoint(x: 300, y: length))
            case .bottomLeft:
                path.move(to: CGPoint(x: 0, y: 300 - length))
                path.addLine(to: CGPoint(x: 0, y: 300))
                path.addLine(to: CGPoint(x: length, y: 300))
            case .bottomRight:
                path.move(to: CGPoint(x: 300 - length, y: 300))
                path.addLine(to: CGPoint(x: 300, y: 300))
                path.addLine(to: CGPoint(x: 300, y: 300 - length))
            }
        }
        .stroke(lineWidth: lineWidth)
    }
}
