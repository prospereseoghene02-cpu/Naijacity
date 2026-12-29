import SwiftUI
import SceneKit
import UIKit

enum CameraPreset: String, CaseIterable, Identifiable, Hashable {
    case chase = "Chase"
    case hood = "Hood"
    case cockpit = "Cockpit"

    var id: String { rawValue }

    var fieldOfView: CGFloat {
        switch self {
        case .chase: return 64
        case .hood: return 68
        case .cockpit: return 72
        }
    }
}

enum DriveMode: String, CaseIterable, Identifiable, Hashable {
    case comfort = "Comfort"
    case sportPlus = "Sport+"

    var id: String { rawValue }

    var engineMultiplier: CGFloat {
        switch self {
        case .comfort: return 0.78
        case .sportPlus: return 1.25
        }
    }

    var steerScale: CGFloat {
        switch self {
        case .comfort: return 0.45
        case .sportPlus: return 0.62
        }
    }

    var fov: CGFloat {
        switch self {
        case .comfort: return 60
        case .sportPlus: return 72
        }
    }
}

// MARK: - Procedural Textures
enum ProceduralTextures {
    static func asphaltTexture(size: CGSize = CGSize(width: 512, height: 512)) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { renderer in
            let context = renderer.cgContext
            context.setFillColor(UIColor(white: 0.16, alpha: 1).cgColor)
            context.fill(CGRect(origin: .zero, size: size))

            for _ in 0..<4500 {
                let x = CGFloat.random(in: 0..<size.width)
                let y = CGFloat.random(in: 0..<size.height)
                let shade = CGFloat.random(in: 0.10...0.26)
                context.setFillColor(UIColor(white: shade, alpha: 0.42).cgColor)
                context.fill(CGRect(x: x, y: y, width: 2, height: 2))
            }

            context.setStrokeColor(
                UIColor(red: 0.95, green: 0.80, blue: 0.25, alpha: 0.9).cgColor
            )
            context.setLineWidth(7)
            context.setLineDash(phase: 0, lengths: [34, 30])
            context.move(to: CGPoint(x: size.width / 2, y: 0))
            context.addLine(to: CGPoint(x: size.width / 2, y: size.height))
            context.strokePath()
        }
    }

    static func buildingWindowsTexture(
        nightGlow: Bool,
        size: CGSize = CGSize(width: 512, height: 512)
    ) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { renderer in
            let context = renderer.cgContext
            context.setFillColor(
                UIColor(white: nightGlow ? 0.055 : 0.22, alpha: 1).cgColor
            )
            context.fill(CGRect(origin: .zero, size: size))

            let columns = 8
            let rows = 16
            let cellWidth = size.width / CGFloat(columns)
            let cellHeight = size.height / CGFloat(rows)
            let paddingX: CGFloat = 14
            let paddingY: CGFloat = 8

            for row in 0..<rows {
                for column in 0..<columns {
                    let isLit = Int.random(in: 0..<100) < (nightGlow ? 58 : 20)
                    let rect = CGRect(
                        x: CGFloat(column) * cellWidth + paddingX * 0.5,
                        y: CGFloat(row) * cellHeight + paddingY * 0.5,
                        width: cellWidth - paddingX,
                        height: cellHeight - paddingY
                    )

                    if nightGlow && isLit {
                        context.setFillColor(
                            UIColor(
                                red: 1.0,
                                green: 0.82,
                                blue: 0.48,
                                alpha: CGFloat.random(in: 0.48...0.95)
                            ).cgColor
                        )
                    } else if isLit {
                        context.setFillColor(
                            UIColor(
                                red: 0.48,
                                green: 0.63,
                                blue: 0.74,
                                alpha: 0.72
                            ).cgColor
                        )
                    } else {
                        context.setFillColor(UIColor(white: 0.10, alpha: 1).cgColor)
                    }
                    context.fill(rect)
                }
            }
        }
    }
}

// MARK: - Procedural Lekki–Ikoyi Style Cable Bridge
enum LagosBridgeBuilder {
    static func makeBridgeSpan(length: Float = 140, width: Float = 18) -> SCNNode {
        let root = SCNNode()
        root.name = "Lekki–Ikoyi Bridge Span"

        let deckGeometry = SCNBox(
            width: CGFloat(width),
            height: 1.4,
            length: CGFloat(length),
            chamferRadius: 0.12
        )

        let roadMaterial = SCNMaterial()
        roadMaterial.diffuse.contents = ProceduralTextures.asphaltTexture()
        roadMaterial.diffuse.wrapS = .repeat
        roadMaterial.diffuse.wrapT = .repeat
        roadMaterial.diffuse.contentsTransform = SCNMatrix4MakeScale(2, length / 18, 1)
        roadMaterial.roughness.contents = 0.78
        deckGeometry.materials = [roadMaterial]

        let deck = SCNNode(geometry: deckGeometry)
        deck.name = "Cable bridge deck"
        deck.physicsBody = SCNPhysicsBody(
            type: .static,
            shape: SCNPhysicsShape(geometry: deckGeometry, options: nil)
        )
        root.addChildNode(deck)

        let railMaterial = SCNMaterial()
        railMaterial.diffuse.contents = UIColor(white: 0.72, alpha: 1)
        railMaterial.metalness.contents = 0.38
        railMaterial.roughness.contents = 0.42

        for side: Float in [-1, 1] {
            let railGeometry = SCNBox(
                width: 0.42,
                height: 1.05,
                length: CGFloat(length),
                chamferRadius: 0.04
            )
            railGeometry.materials = [railMaterial]
            let rail = SCNNode(geometry: railGeometry)
            rail.name = "Bridge guardrail"
            rail.position = SCNVector3(side * (width * 0.5 - 0.22), 1.18, 0)
            rail.physicsBody = SCNPhysicsBody(
                type: .static,
                shape: SCNPhysicsShape(geometry: railGeometry, options: nil)
            )
            root.addChildNode(rail)
        }

        // Twin angled pylon legs.
        let pylonHeight: Float = 46
        let pylonGeometry = SCNBox(
            width: 2.2,
            height: CGFloat(pylonHeight),
            length: 2.6,
            chamferRadius: 0.18
        )
        let pylonMaterial = SCNMaterial()
        pylonMaterial.diffuse.contents = UIColor(white: 0.87, alpha: 1)
        pylonMaterial.roughness.contents = 0.72
        pylonGeometry.materials = [pylonMaterial]

        let pylonTops: [SCNVector3] = [
            SCNVector3(-5.4, pylonHeight - 2, 0),
            SCNVector3(5.4, pylonHeight - 2, 0)
        ]

        for (index, x) in [-5.5 as Float, 5.5].enumerated() {
            let leg = SCNNode(geometry: pylonGeometry)
            leg.name = "Bridge angled pylon"
            leg.position = SCNVector3(x, pylonHeight * 0.5, 0)
            leg.eulerAngles.z = index == 0 ? -0.14 : 0.14
            leg.physicsBody = SCNPhysicsBody(type: .static, shape: nil)
            root.addChildNode(leg)
        }

        // Procedural stay cables from both pylon tops to deck anchor stations.
        let cableMaterial = SCNMaterial()
        cableMaterial.diffuse.contents = UIColor(white: 0.82, alpha: 1)
        cableMaterial.metalness.contents = 0.35
        cableMaterial.roughness.contents = 0.38

        for anchorOffset in stride(from: -54 as Float, through: 54, by: 9) {
            if abs(anchorOffset) < 8 { continue }

            for sideIndex in 0..<2 {
                let side: Float = sideIndex == 0 ? -1 : 1
                let start = pylonTops[sideIndex]
                let end = SCNVector3(
                    side * (width * 0.44),
                    0.85,
                    anchorOffset
                )
                let cable = cylinderBetween(
                    start: start,
                    end: end,
                    radius: 0.055,
                    material: cableMaterial
                )
                cable.name = "Procedural bridge stay cable"
                root.addChildNode(cable)
            }
        }

        return root
    }

    private static func cylinderBetween(
        start: SCNVector3,
        end: SCNVector3,
        radius: CGFloat,
        material: SCNMaterial
    ) -> SCNNode {
        let vector = SCNVector3(
            end.x - start.x,
            end.y - start.y,
            end.z - start.z
        )
        let distance = sqrt(
            vector.x * vector.x +
            vector.y * vector.y +
            vector.z * vector.z
        )
        guard distance > 0.001 else { return SCNNode() }

        let geometry = SCNCylinder(radius: radius, height: CGFloat(distance))
        geometry.materials = [material]

        let node = SCNNode(geometry: geometry)
        node.position = SCNVector3(
            (start.x + end.x) * 0.5,
            (start.y + end.y) * 0.5,
            (start.z + end.z) * 0.5
        )

        let up = SCNVector3(0, 1, 0)
        let direction = SCNVector3(
            vector.x / distance,
            vector.y / distance,
            vector.z / distance
        )
        let axis = cross(up, direction)
        let axisLength = sqrt(axis.x * axis.x + axis.y * axis.y + axis.z * axis.z)
        let dotValue = max(-1, min(1, dot(up, direction)))
        let angle = acos(dotValue)

        if axisLength > 0.0001 {
            node.rotation = SCNVector4(
                axis.x / axisLength,
                axis.y / axisLength,
                axis.z / axisLength,
                angle
            )
        } else if dotValue < 0 {
            node.rotation = SCNVector4(1, 0, 0, Float.pi)
        }

        return node
    }

    private static func dot(_ a: SCNVector3, _ b: SCNVector3) -> Float {
        a.x * b.x + a.y * b.y + a.z * b.z
    }

    private static func cross(_ a: SCNVector3, _ b: SCNVector3) -> SCNVector3 {
        SCNVector3(
            a.y * b.z - a.z * b.y,
            a.z * b.x - a.x * b.z,
            a.x * b.y - a.y * b.x
        )
    }
}

// MARK: - Camera and Drive Mode Controls
struct DrivingModeBar: View {
    @Binding var cameraPreset: CameraPreset
    @Binding var driveMode: DriveMode

    var body: some View {
        HStack(spacing: 9) {
            Picker("Camera", selection: $cameraPreset) {
                ForEach(CameraPreset.allCases) { preset in
                    Text(preset.rawValue).tag(preset)
                }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 205)

            Picker("Drive mode", selection: $driveMode) {
                ForEach(DriveMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 175)
        }
        .padding(8)
        .background(.black.opacity(0.58), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.15)))
    }
}
