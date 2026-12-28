import Foundation
import SceneKit
import UIKit

struct TrafficWaypoint {
    let position: SCNVector3
    let speedLimit: Float // metres per second
}

final class TrafficVehicle {
    let id: UUID
    let node: SCNNode
    let laneIndex: Int
    var waypointIndex: Int
    var progress: Float
    var currentSpeed: Float = 0
    var isPromotedToPhysics = false
    var isWaitingForRespawn = false
    let spawnFraction: Float

    init(
        id: UUID = UUID(),
        node: SCNNode,
        laneIndex: Int,
        waypointIndex: Int,
        progress: Float = 0,
        spawnFraction: Float = 0
    ) {
        self.id = id
        self.node = node
        self.laneIndex = laneIndex
        self.waypointIndex = waypointIndex
        self.progress = progress
        self.spawnFraction = spawnFraction
    }
}

/// Lightweight kinematic lane traffic. Call spawnInitialTraffic, update and
/// promoteToPhysics on the main thread because SceneKit nodes are mutated here.
final class TrafficManager {
    static let trafficCategory: Int = 1 << 2
    static let playerCategory: Int = 1 << 0
    static let playerVehicleCategory: Int = 1 << 1

    private let rootNode: SCNNode
    private let lanes: [[TrafficWaypoint]]
    private var vehicles: [TrafficVehicle] = []
    private let maxActiveVehicles: Int

    private let trafficColors: [UIColor] = [
        .systemGray3,
        .white,
        .systemBlue,
        .systemRed,
        UIColor(white: 0.14, alpha: 1),
        UIColor(red: 0.72, green: 0.62, blue: 0.43, alpha: 1)
    ]

    var activeVehicleCount: Int {
        vehicles.count
    }

    var physicsVehicleCount: Int {
        vehicles.filter(\.isPromotedToPhysics).count
    }

    init(
        rootNode: SCNNode,
        lanes: [[TrafficWaypoint]],
        maxActiveVehicles: Int = 8
    ) {
        self.rootNode = rootNode
        self.lanes = lanes.filter { $0.count >= 2 }
        self.maxActiveVehicles = max(0, min(maxActiveVehicles, 16))
    }

    func spawnInitialTraffic() {
        clear()
        guard !lanes.isEmpty, maxActiveVehicles > 0 else { return }

        for laneIndex in lanes.indices {
            let countForLane = vehiclesPerLane(at: laneIndex)
            guard countForLane > 0 else { continue }

            for slot in 0..<countForLane {
                let routeFraction = (Float(slot) + 0.5) / Float(countForLane)
                let location = location(on: lanes[laneIndex], at: routeFraction)

                let bodyGeometry = SCNBox(
                    width: 1.95,
                    height: 1.25,
                    length: 4.5,
                    chamferRadius: 0.12
                )
                let bodyMaterial = SCNMaterial()
                bodyMaterial.diffuse.contents = trafficColors[
                    (laneIndex * countForLane + slot) % trafficColors.count
                ]
                bodyMaterial.roughness.contents = 0.42
                bodyMaterial.metalness.contents = 0.08
                bodyGeometry.materials = [bodyMaterial]

                let node = SCNNode(geometry: bodyGeometry)
                node.name = "traffic_car_\(laneIndex)_\(slot)"
                node.position = location.position
                node.eulerAngles.y = location.yaw

                let physicsShape = SCNPhysicsShape(
                    geometry: bodyGeometry,
                    options: [.collisionMargin: 0.04]
                )
                let body = SCNPhysicsBody(type: .kinematic, shape: physicsShape)
                body.categoryBitMask = Self.trafficCategory
                body.collisionBitMask = Self.playerCategory | Self.playerVehicleCategory
                body.contactTestBitMask = Self.playerCategory | Self.playerVehicleCategory
                body.mass = 1500
                body.friction = 0.75
                body.restitution = 0.08
                node.physicsBody = body

                rootNode.addChildNode(node)
                vehicles.append(
                    TrafficVehicle(
                        node: node,
                        laneIndex: laneIndex,
                        waypointIndex: location.segmentIndex,
                        progress: location.segmentProgress,
                        spawnFraction: routeFraction
                    )
                )
            }
        }
    }

    func update(
        deltaTime: Float,
        playerPosition: SCNVector3,
        despawnRadius: Float = 260
    ) {
        let dt = max(0.001, min(deltaTime, 0.05))

        for vehicle in vehicles {
            guard !vehicle.isPromotedToPhysics else { continue }
            let lane = lanes[vehicle.laneIndex]
            guard lane.count >= 2 else { continue }

            let respawnLocation = location(on: lane, at: vehicle.spawnFraction)
            if vehicle.isWaitingForRespawn {
                // Re-enter traffic only when the vehicle's original route position
                // is close enough to the currently active player sector.
                if distance(respawnLocation.position, playerPosition) < despawnRadius * 0.72 {
                    vehicle.waypointIndex = respawnLocation.segmentIndex
                    vehicle.progress = respawnLocation.segmentProgress
                    vehicle.node.position = respawnLocation.position
                    vehicle.node.eulerAngles.y = respawnLocation.yaw
                    vehicle.node.isHidden = false
                    vehicle.currentSpeed = 0
                    vehicle.isWaitingForRespawn = false
                }
                continue
            }

            let playerDistance = distance(vehicle.node.position, playerPosition)
            if playerDistance > despawnRadius {
                vehicle.node.isHidden = true
                vehicle.isWaitingForRespawn = true
                vehicle.currentSpeed = 0
                continue
            }

            let nextIndex = vehicle.waypointIndex + 1
            guard nextIndex < lane.count else {
                vehicle.node.isHidden = true
                vehicle.isWaitingForRespawn = true
                vehicle.currentSpeed = 0
                continue
            }

            let currentWaypoint = lane[vehicle.waypointIndex]
            let targetWaypoint = lane[nextIndex]

            // Use the full fixed waypoint-to-waypoint length. Measuring from the
            // moving car each frame would shorten the denominator and accelerate
            // the vehicle unnaturally as it approaches the waypoint.
            let dx = targetWaypoint.position.x - currentWaypoint.position.x
            let dy = targetWaypoint.position.y - currentWaypoint.position.y
            let dz = targetWaypoint.position.z - currentWaypoint.position.z
            let segmentLength = max(0.001, sqrt(dx * dx + dy * dy + dz * dz))

            let direction = SCNVector3(
                dx / segmentLength,
                dy / segmentLength,
                dz / segmentLength
            )

            let gapAhead = minGapAhead(for: vehicle, direction: direction)
            let targetSpeed: Float
            if gapAhead < 7.5 {
                targetSpeed = 0
            } else if gapAhead < 16 {
                targetSpeed = targetWaypoint.speedLimit * 0.42
            } else {
                targetSpeed = min(currentWaypoint.speedLimit, targetWaypoint.speedLimit)
            }

            let response: Float = targetSpeed < vehicle.currentSpeed ? 6.0 : 2.8
            vehicle.currentSpeed = lerp(
                vehicle.currentSpeed,
                targetSpeed,
                t: min(1, dt * response)
            )

            vehicle.progress += vehicle.currentSpeed * dt / segmentLength

            while vehicle.progress >= 1 {
                vehicle.progress -= 1
                vehicle.waypointIndex += 1

                // Each lane is one-way. At its terminal waypoint the car leaves
                // this sector rather than reversing down the same carriageway.
                if vehicle.waypointIndex >= lane.count - 1 {
                    vehicle.node.isHidden = true
                    vehicle.isWaitingForRespawn = true
                    vehicle.currentSpeed = 0
                    break
                }
            }

            if vehicle.isWaitingForRespawn {
                continue
            }

            let activeNextIndex = vehicle.waypointIndex + 1
            let from = lane[vehicle.waypointIndex].position
            let to = lane[activeNextIndex].position
            let t = min(1, max(0, vehicle.progress))

            vehicle.node.position = SCNVector3(
                from.x + (to.x - from.x) * t,
                from.y + (to.y - from.y) * t,
                from.z + (to.z - from.z) * t
            )

            let yaw = atan2(-(to.x - from.x), -(to.z - from.z))
            vehicle.node.eulerAngles = SCNVector3(0, yaw, 0)
        }

        // Remove physics-promoted crash vehicles once they leave the active area.
        let expiredPhysicsVehicles = vehicles.filter {
            $0.isPromotedToPhysics
                && distance($0.node.presentation.position, playerPosition) > despawnRadius
        }
        for vehicle in expiredPhysicsVehicles {
            vehicle.node.removeFromParentNode()
        }
        if !expiredPhysicsVehicles.isEmpty {
            let expiredIDs = Set(expiredPhysicsVehicles.map(\.id))
            vehicles.removeAll { expiredIDs.contains($0.id) }
        }
    }

    /// Promotes a lane car to a full dynamic body after a player collision.
    /// Returns false if the supplied node is not an active, unpromoted traffic car.
    @discardableResult
    func promoteToPhysics(node: SCNNode, impulse: SCNVector3) -> Bool {
        guard let vehicle = vehicles.first(where: { $0.node === node }),
              !vehicle.isPromotedToPhysics,
              let geometry = node.geometry else {
            return false
        }

        vehicle.isPromotedToPhysics = true

        let shape = SCNPhysicsShape(
            geometry: geometry,
            options: [.collisionMargin: 0.02]
        )
        let body = SCNPhysicsBody(type: .dynamic, shape: shape)
        body.mass = 1650
        body.restitution = 0.22
        body.friction = 0.78
        body.damping = 0.12
        body.angularDamping = 0.32
        body.categoryBitMask = Self.trafficCategory
        body.collisionBitMask = ~0
        body.contactTestBitMask = ~0
        node.physicsBody = body

        let direction = node.presentation.convertVector(
            SCNVector3(0, 0, -vehicle.currentSpeed),
            to: nil
        )
        body.velocity = direction
        body.applyForce(impulse, asImpulse: true)
        return true
    }

    func isTrafficNode(_ node: SCNNode) -> Bool {
        vehicles.contains { $0.node === node }
    }

    func clear() {
        for vehicle in vehicles {
            vehicle.node.removeFromParentNode()
        }
        vehicles.removeAll()
    }

    private func vehiclesPerLane(at laneIndex: Int) -> Int {
        guard laneIndex < lanes.count else { return 0 }
        let base = maxActiveVehicles / lanes.count
        let remainder = maxActiveVehicles % lanes.count
        return base + (laneIndex < remainder ? 1 : 0)
    }

    private func minGapAhead(
        for vehicle: TrafficVehicle,
        direction: SCNVector3
    ) -> Float {
        var minimumGap = Float.greatestFiniteMagnitude
        let position = vehicle.node.position

        for other in vehicles where other.id != vehicle.id
            && other.laneIndex == vehicle.laneIndex
            && !other.isPromotedToPhysics {
            let offset = SCNVector3(
                other.node.position.x - position.x,
                other.node.position.y - position.y,
                other.node.position.z - position.z
            )

            let forward = offset.x * direction.x
                + offset.y * direction.y
                + offset.z * direction.z

            guard forward > 0.1 else { continue }

            let offsetLengthSquared = offset.x * offset.x
                + offset.y * offset.y
                + offset.z * offset.z
            let lateralSquared = max(0, offsetLengthSquared - forward * forward)
            let lateralDistance = sqrt(lateralSquared)

            // Only treat a car as being ahead if it occupies roughly the same lane.
            if lateralDistance < 2.8 {
                minimumGap = min(minimumGap, forward)
            }
        }

        return minimumGap
    }

    private func location(
        on lane: [TrafficWaypoint],
        at routeFraction: Float
    ) -> (
        position: SCNVector3,
        yaw: Float,
        segmentIndex: Int,
        segmentProgress: Float
    ) {
        var segmentLengths: [Float] = []
        var totalLength: Float = 0

        for index in 0..<(lane.count - 1) {
            let a = lane[index].position
            let b = lane[index + 1].position
            let length = distance(a, b)
            segmentLengths.append(length)
            totalLength += length
        }

        let targetDistance = min(0.9999, max(0, routeFraction)) * max(0.001, totalLength)
        var accumulated: Float = 0

        for index in segmentLengths.indices {
            let segmentLength = max(0.001, segmentLengths[index])
            if targetDistance <= accumulated + segmentLength || index == segmentLengths.count - 1 {
                let progress = min(1, max(0, (targetDistance - accumulated) / segmentLength))
                let a = lane[index].position
                let b = lane[index + 1].position
                let position = SCNVector3(
                    a.x + (b.x - a.x) * progress,
                    a.y + (b.y - a.y) * progress,
                    a.z + (b.z - a.z) * progress
                )
                let yaw = atan2(-(b.x - a.x), -(b.z - a.z))
                return (position, yaw, index, progress)
            }
            accumulated += segmentLength
        }

        let lastIndex = max(0, lane.count - 2)
        return (lane[lastIndex].position, 0, lastIndex, 0)
    }

    private func distance(_ a: SCNVector3, _ b: SCNVector3) -> Float {
        let dx = a.x - b.x
        let dy = a.y - b.y
        let dz = a.z - b.z
        return sqrt(dx * dx + dy * dy + dz * dz)
    }

    private func lerp(_ a: Float, _ b: Float, t: Float) -> Float {
        a + (b - a) * t
    }
}

enum LagosTrafficLanes {
    static func makeBridgeAndCMSLanes() -> [[TrafficWaypoint]] {
        let outbound: [TrafficWaypoint] = [
            .init(position: SCNVector3(-4.2, 0.8, 70), speedLimit: 14),
            .init(position: SCNVector3(-4.2, 0.8, -40), speedLimit: 18),
            .init(position: SCNVector3(-4.2, 6.2, -175), speedLimit: 22),
            .init(position: SCNVector3(-4.2, 1.2, -260), speedLimit: 18)
        ]

        let inbound: [TrafficWaypoint] = [
            .init(position: SCNVector3(4.2, 1.2, -260), speedLimit: 18),
            .init(position: SCNVector3(4.2, 6.2, -175), speedLimit: 22),
            .init(position: SCNVector3(4.2, 0.8, -40), speedLimit: 18),
            .init(position: SCNVector3(4.2, 0.8, 70), speedLimit: 14)
        ]

        return [outbound, inbound]
    }
}

/// SceneKit contact delegate: collisions are bounced to the main queue before
/// traffic bodies and gameplay callbacks are changed.
final class TrafficContactRelay: NSObject, SCNPhysicsContactDelegate {
    weak var trafficManager: TrafficManager?
    var onTrafficImpact: ((SCNNode, SCNVector3) -> Void)?

    init(trafficManager: TrafficManager) {
        self.trafficManager = trafficManager
    }

    func physicsWorld(_ world: SCNPhysicsWorld, didBegin contact: SCNPhysicsContact) {
        // Use the stable node name on SceneKit's callback thread; inspect manager
        // state and replace physics bodies only after hopping to the main queue.
        let trafficNode: SCNNode
        let normal: SCNVector3

        if contact.nodeA.name?.hasPrefix("traffic_car_") == true {
            trafficNode = contact.nodeA
            normal = contact.contactNormal
        } else if contact.nodeB.name?.hasPrefix("traffic_car_") == true {
            trafficNode = contact.nodeB
            normal = SCNVector3(
                -contact.contactNormal.x,
                -contact.contactNormal.y,
                -contact.contactNormal.z
            )
        } else {
            return
        }

        let impulse = SCNVector3(
            normal.x * 1800,
            max(180, normal.y * 900),
            normal.z * 1800
        )

        DispatchQueue.main.async { [weak self] in
            guard let self,
                  let manager = self.trafficManager,
                  manager.promoteToPhysics(node: trafficNode, impulse: impulse) else {
                return
            }
            self.onTrafficImpact?(trafficNode, impulse)
        }
    }
}
