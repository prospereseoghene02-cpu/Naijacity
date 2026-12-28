import Foundation
import SceneKit
import UIKit

/// Equality is based on the stable sector ID. The builder may load a packaged
/// SceneKit scene or create a procedural fallback.
struct WorldSector: Identifiable, Hashable {
    let id: String
    let packID: String
    let center: SCNVector3
    let loadRadius: Float
    let unloadRadius: Float
    let buildNode: (URL?) -> SCNNode

    static func == (lhs: WorldSector, rhs: WorldSector) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

@MainActor
final class SectorStreamer {
    private let rootNode: SCNNode
    private let packRootURL: URL
    private let sectors: [WorldSector]
    private let ioQueue = DispatchQueue(
        label: "com.naijacity.sector-streamer",
        qos: .utility,
        attributes: .concurrent
    )

    private var loadedNodes: [String: SCNNode] = [:]
    private var loadingIDs: Set<String> = []

    var loadedSectorIDs: [String] {
        loadedNodes.keys.sorted()
    }

    init(rootNode: SCNNode, packRootURL: URL, sectors: [WorldSector]) {
        self.rootNode = rootNode
        self.packRootURL = packRootURL
        self.sectors = sectors
    }

    func update(playerPosition: SCNVector3) {
        for sector in sectors {
            let distance = Self.distance(playerPosition, sector.center)
            let isLoaded = loadedNodes[sector.id] != nil
            let isLoading = loadingIDs.contains(sector.id)

            if !isLoaded && !isLoading && distance <= sector.loadRadius {
                load(sector)
            } else if isLoaded && distance >= sector.unloadRadius {
                unload(sector.id)
            }
        }
    }

    func unloadAll() {
        for id in Array(loadedNodes.keys) {
            unload(id)
        }
    }

    private func load(_ sector: WorldSector) {
        loadingIDs.insert(sector.id)

        let packDirectory = packRootURL.appendingPathComponent(
            sector.packID,
            isDirectory: true
        )
        let availablePackDirectory = FileManager.default.fileExists(
            atPath: packDirectory.path
        ) ? packDirectory : nil

        ioQueue.async { [weak self] in
            let node = sector.buildNode(availablePackDirectory)
            node.name = "sector_\(sector.id)"

            DispatchQueue.main.async {
                guard let self else { return }
                self.loadingIDs.remove(sector.id)
                guard self.loadedNodes[sector.id] == nil else { return }
                self.rootNode.addChildNode(node)
                self.loadedNodes[sector.id] = node
            }
        }
    }

    private func unload(_ id: String) {
        guard let node = loadedNodes.removeValue(forKey: id) else { return }
        node.removeFromParentNode()
    }

    private static func distance(_ a: SCNVector3, _ b: SCNVector3) -> Float {
        let dx = a.x - b.x
        let dy = a.y - b.y
        let dz = a.z - b.z
        return sqrt(dx * dx + dy * dy + dz * dz)
    }
}

enum SectorAssetLoader {
    static func loadScene(from packDirectory: URL?, candidates: [String]) -> SCNNode? {
        guard let packDirectory else { return nil }

        for candidate in candidates {
            let assetURL = packDirectory.appendingPathComponent(candidate)
            guard FileManager.default.fileExists(atPath: assetURL.path) else { continue }
            guard let loadedScene = try? SCNScene(url: assetURL, options: nil) else { continue }

            let container = SCNNode()
            container.name = "Loaded sector asset: \(candidate)"
            for child in loadedScene.rootNode.childNodes {
                container.addChildNode(child.clone())
            }
            return container
        }

        return nil
    }
}

enum ThirdMainlandInterchangeBuilder {
    static func makeInterchange() -> SCNNode {
        let root = SCNNode()
        root.name = "Third Mainland elevated interchange"

        let mainRamp: [SCNVector3] = [
            SCNVector3(-105, 9, -70),
            SCNVector3(-70, 10, -48),
            SCNVector3(-28, 12, -30),
            SCNVector3(18, 14, -18),
            SCNVector3(62, 15, 1),
            SCNVector3(100, 13, 32)
        ]
        let upperRamp: [SCNVector3] = [
            SCNVector3(-72, 15, 55),
            SCNVector3(-38, 17, 38),
            SCNVector3(0, 19, 18),
            SCNVector3(42, 19, -8),
            SCNVector3(76, 17, -42)
        ]

        root.addChildNode(SplineRoadBuilder.makeRoad(
            controlPoints: mainRamp,
            width: 13,
            name: "Third Mainland sweeping carriageway"
        ))
        root.addChildNode(SplineRoadBuilder.makeRoad(
            controlPoints: upperRamp,
            width: 9,
            name: "Third Mainland upper interchange ramp"
        ))

        let supportMaterial = SCNMaterial()
        supportMaterial.diffuse.contents = UIColor(white: 0.56, alpha: 1)
        for point in [
            SCNVector3(-45, 4.5, -36),
            SCNVector3(8, 7, -12),
            SCNVector3(64, 6, 8),
            SCNVector3(8, 9, 12)
        ] {
            let geometry = SCNCylinder(radius: 0.85, height: CGFloat(point.y * 2))
            geometry.firstMaterial = supportMaterial
            let pier = SCNNode(geometry: geometry)
            pier.name = "Interchange support pier"
            pier.position = SCNVector3(point.x, point.y, point.z)
            pier.physicsBody = SCNPhysicsBody(type: .static, shape: nil)
            root.addChildNode(pier)
        }

        return root
    }
}

enum SplineRoadBuilder {
    static func makeRoad(
        controlPoints: [SCNVector3],
        width: Float,
        name: String
    ) -> SCNNode {
        let root = SCNNode()
        root.name = name
        guard controlPoints.count >= 2, width > 0 else { return root }

        let samples = sampleCatmullRom(controlPoints, stepsPerSegment: 12)
        guard samples.count >= 2 else { return root }

        var vertices: [SCNVector3] = []
        vertices.reserveCapacity(samples.count * 2)

        for index in samples.indices {
            let previous = samples[max(0, index - 1)]
            let next = samples[min(samples.count - 1, index + 1)]
            let tangentX = next.x - previous.x
            let tangentZ = next.z - previous.z
            let tangentLength = max(0.0001, sqrt(tangentX * tangentX + tangentZ * tangentZ))
            let lateralX = tangentZ / tangentLength
            let lateralZ = -tangentX / tangentLength
            let halfWidth = width * 0.5
            let bank = curvatureBank(samples: samples, index: index)

            vertices.append(SCNVector3(
                samples[index].x + lateralX * halfWidth,
                samples[index].y - bank * halfWidth,
                samples[index].z + lateralZ * halfWidth
            ))
            vertices.append(SCNVector3(
                samples[index].x - lateralX * halfWidth,
                samples[index].y + bank * halfWidth,
                samples[index].z - lateralZ * halfWidth
            ))
        }

        var indices: [Int32] = []
        indices.reserveCapacity((samples.count - 1) * 6)
        for index in 0..<(samples.count - 1) {
            let leftA = Int32(index * 2)
            let rightA = leftA + 1
            let leftB = leftA + 2
            let rightB = leftA + 3
            indices.append(contentsOf: [
                leftA, rightA, leftB,
                rightA, rightB, leftB
            ])
        }

        let source = SCNGeometrySource(vertices: vertices)
        let element = SCNGeometryElement(indices: indices, primitiveType: .triangles)
        let geometry = SCNGeometry(sources: [source], elements: [element])

        let material = SCNMaterial()
        material.diffuse.contents = UIColor(red: 0.15, green: 0.17, blue: 0.19, alpha: 1)
        material.roughness.contents = 0.82
        material.isDoubleSided = true
        geometry.materials = [material]

        let deck = SCNNode(geometry: geometry)
        deck.name = "\(name) road deck"
        deck.physicsBody = SCNPhysicsBody(
            type: .static,
            shape: SCNPhysicsShape(geometry: geometry, options: nil)
        )
        root.addChildNode(deck)
        return root
    }

    private static func sampleCatmullRom(
        _ points: [SCNVector3],
        stepsPerSegment: Int
    ) -> [SCNVector3] {
        guard points.count >= 2 else { return points }
        var result: [SCNVector3] = []

        for segment in 0..<(points.count - 1) {
            let p0 = points[max(0, segment - 1)]
            let p1 = points[segment]
            let p2 = points[segment + 1]
            let p3 = points[min(points.count - 1, segment + 2)]

            for step in 0..<stepsPerSegment {
                let t = Float(step) / Float(stepsPerSegment)
                result.append(catmullRom(p0, p1, p2, p3, t: t))
            }
        }
        result.append(points[points.count - 1])
        return result
    }

    private static func catmullRom(
        _ p0: SCNVector3,
        _ p1: SCNVector3,
        _ p2: SCNVector3,
        _ p3: SCNVector3,
        t: Float
    ) -> SCNVector3 {
        let t2 = t * t
        let t3 = t2 * t

        func component(_ a: Float, _ b: Float, _ c: Float, _ d: Float) -> Float {
            0.5 * (
                (2 * b) +
                (-a + c) * t +
                (2 * a - 5 * b + 4 * c - d) * t2 +
                (-a + 3 * b - 3 * c + d) * t3
            )
        }

        return SCNVector3(
            component(p0.x, p1.x, p2.x, p3.x),
            component(p0.y, p1.y, p2.y, p3.y),
            component(p0.z, p1.z, p2.z, p3.z)
        )
    }

    private static func curvatureBank(samples: [SCNVector3], index: Int) -> Float {
        guard index > 0, index < samples.count - 1 else { return 0 }
        let a = samples[index - 1]
        let b = samples[index]
        let c = samples[index + 1]
        let crossY = (b.x - a.x) * (c.z - b.z) - (b.z - a.z) * (c.x - b.x)
        return max(-0.035, min(0.035, crossY * 0.0008))
    }
}
