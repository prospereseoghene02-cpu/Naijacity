import SceneKit
import UIKit

/// Builds the original Gidi Cruiser SUV for Naija City.
///
/// Coordinate convention:
/// - Vehicle forward is local -Z.
/// - Vehicle right is local +X (right-hand-drive cockpit).
/// - The chassis origin is at the vehicle centre.
struct GidiCruiserAssembly {
    let chassisNode: SCNNode
    let physicsVehicle: SCNPhysicsVehicle
    let headlampMaterials: [SCNMaterial]
    let brakeLampMaterials: [SCNMaterial]
    let headlampLights: [SCNLight]
}

enum GidiCruiserFactory {
    private static let paint = UIColor(red: 0.025, green: 0.032, blue: 0.045, alpha: 1)
    private static let trim = UIColor(red: 0.018, green: 0.022, blue: 0.028, alpha: 1)
    private static let glass = UIColor(red: 0.075, green: 0.15, blue: 0.19, alpha: 0.82)
    private static let satinMetal = UIColor(red: 0.28, green: 0.31, blue: 0.34, alpha: 1)
    private static let warmMetal = UIColor(red: 0.48, green: 0.39, blue: 0.25, alpha: 1)

    static func make(
        scene: SCNScene,
        categoryMask: Int,
        contactTestMask: Int
    ) -> GidiCruiserAssembly {
        // The collision hull is intentionally simple. Decorative bodywork and
        // cabin details are visual children so collision checks stay inexpensive.
        let hullGeometry = SCNBox(
            width: 2.12,
            height: 0.88,
            length: 4.62,
            chamferRadius: 0.26
        )
        hullGeometry.chamferSegmentCount = 5
        hullGeometry.firstMaterial = makeMaterial(paint, roughness: 0.31, metalness: 0.62)

        let chassis = SCNNode(geometry: hullGeometry)
        chassis.name = "Gidi Cruiser - physics chassis"
        chassis.position = SCNVector3(0, 1.12, 0)

        let body = SCNPhysicsBody(
            type: .dynamic,
            shape: SCNPhysicsShape(geometry: hullGeometry, options: nil)
        )
        body.mass = GidiCruiserTuning.massKilograms
        body.categoryBitMask = categoryMask
        body.collisionBitMask = ~0
        body.contactTestBitMask = contactTestMask
        body.friction = 0.78
        body.restitution = 0.035
        body.damping = 0.085
        body.angularDamping = 0.34
        body.centerOfMassOffset = SCNVector3(0, -0.22, 0.06)
        chassis.physicsBody = body
        scene.rootNode.addChildNode(chassis)

        buildLowerBody(on: chassis)
        buildUpperBody(on: chassis)
        buildFrontAndRear(on: chassis)
        buildSideDetails(on: chassis)
        buildInterior(on: chassis)
        buildRoofEquipment(on: chassis)
        let headlampLights = buildHeadlampSpots(on: chassis)

        let wheelOffsets: [SCNVector3] = [
            SCNVector3(-1.02, -0.36, -1.48),
            SCNVector3( 1.02, -0.36, -1.48),
            SCNVector3(-1.02, -0.36,  1.48),
            SCNVector3( 1.02, -0.36,  1.48)
        ]

        let wheels: [SCNPhysicsVehicleWheel] = wheelOffsets.enumerated().map { index, offset in
            let wheelNode = makeWheelNode(index: index)
            wheelNode.position = SCNVector3(0, 0, 0)
            scene.rootNode.addChildNode(wheelNode)

            let wheel = SCNPhysicsVehicleWheel(node: wheelNode)
            wheel.connectionPosition = offset
            wheel.suspensionRestLength = GidiCruiserTuning.suspensionRestLengthMetres
            wheel.suspensionStiffness = GidiCruiserTuning.suspensionStiffness
            wheel.suspensionDamping = GidiCruiserTuning.suspensionDamping
            wheel.frictionSlip = GidiCruiserTuning.tyreFrictionSlip
            return wheel
        }

        let vehicle = SCNPhysicsVehicle(chassisBody: body, wheels: wheels)
        scene.physicsWorld.addBehavior(vehicle)

        return GidiCruiserAssembly(
            chassisNode: chassis,
            physicsVehicle: vehicle,
            headlampMaterials: chassis.childNodes
                .filter { $0.name == "Gidi Cruiser headlamp lens" }
                .compactMap { $0.geometry?.firstMaterial },
            brakeLampMaterials: chassis.childNodes
                .filter { $0.name == "Gidi Cruiser brake lamp lens" }
                .compactMap { $0.geometry?.firstMaterial },
            headlampLights: headlampLights
        )
    }

    static func setHeadlights(
        _ enabled: Bool,
        materials: [SCNMaterial],
        lights: [SCNLight]
    ) {
        let glow = enabled
            ? UIColor(red: 1.0, green: 0.82, blue: 0.52, alpha: 1)
            : UIColor.black
        materials.forEach { $0.emission.contents = glow }
        lights.forEach { $0.isEnabled = enabled }
    }

    private static func buildHeadlampSpots(on chassis: SCNNode) -> [SCNLight] {
        [-0.73, 0.73].map { x in
            let light = SCNLight()
            light.name = "Gidi Cruiser low-beam spotlight"
            light.type = .spot
            light.color = UIColor(red: 1.0, green: 0.84, blue: 0.65, alpha: 1)
            light.intensity = 850
            light.spotInnerAngle = 16
            light.spotOuterAngle = 34
            light.spotFalloffExponent = 2.2
            light.attenuationStartDistance = 1.0
            light.attenuationEndDistance = 42
            light.zNear = 0.05
            light.zFar = 48
            light.castsShadow = false
            light.isEnabled = false

            let lampNode = SCNNode()
            lampNode.name = "Gidi Cruiser low-beam light node"
            lampNode.position = SCNVector3(Float(x), 0.30, -2.38)
            lampNode.light = light
            chassis.addChildNode(lampNode)
            return light
        }
    }

    static func setBrakeLights(_ braking: Bool, materials: [SCNMaterial]) {
        let glow = braking
            ? UIColor(red: 1.0, green: 0.035, blue: 0.018, alpha: 1)
            : UIColor(red: 0.12, green: 0.012, blue: 0.018, alpha: 1)
        materials.forEach { $0.emission.contents = glow }
    }

    // MARK: - Body

    private static func buildLowerBody(on chassis: SCNNode) {
        _ = addBox(
            "Gidi Cruiser lower undertray",
            size: SCNVector3(2.00, 0.22, 4.28),
            position: SCNVector3(0, -0.38, 0.02),
            color: trim,
            roughness: 0.76,
            parent: chassis,
            chamfer: 0.07
        )

        _ = addBox(
            "Gidi Cruiser sculpted hood",
            size: SCNVector3(2.02, 0.25, 1.32),
            position: SCNVector3(0, 0.48, -1.48),
            color: paint,
            roughness: 0.25,
            metalness: 0.68,
            parent: chassis,
            chamfer: 0.12
        )

        _ = addBox(
            "Gidi Cruiser rear deck",
            size: SCNVector3(2.00, 0.25, 0.72),
            position: SCNVector3(0, 0.43, 1.76),
            color: paint,
            roughness: 0.28,
            metalness: 0.62,
            parent: chassis,
            chamfer: 0.10
        )

        for side: Float in [-1, 1] {
            _ = addBox(
                "Gidi Cruiser side sill",
                size: SCNVector3(0.13, 0.34, 2.54),
                position: SCNVector3(side * 1.025, -0.17, 0.03),
                color: trim,
                roughness: 0.68,
                parent: chassis,
                chamfer: 0.07
            )

            _ = addBox(
                "Gidi Cruiser running board",
                size: SCNVector3(0.20, 0.10, 1.92),
                position: SCNVector3(side * 1.12, -0.31, 0.12),
                color: satinMetal,
                roughness: 0.52,
                metalness: 0.58,
                parent: chassis,
                chamfer: 0.035
            )

            for axleZ: Float in [-1.48, 1.48] {
                let flareGeometry = SCNTorus(ringRadius: 0.535, pipeRadius: 0.082)
                flareGeometry.firstMaterial = makeMaterial(trim, roughness: 0.82)
                let flare = SCNNode(geometry: flareGeometry)
                flare.name = "Gidi Cruiser wheel arch flare"
                flare.eulerAngles.y = .pi / 2
                flare.position = SCNVector3(side * 1.055, -0.86, axleZ)
                chassis.addChildNode(flare)
            }
        }
    }

    private static func buildUpperBody(on chassis: SCNNode) {
        // Roof and pillars define an original tall, long-wheelbase SUV profile.
        _ = addBox(
            "Gidi Cruiser floating roof",
            size: SCNVector3(1.88, 0.16, 2.18),
            position: SCNVector3(0, 1.72, -0.08),
            color: paint,
            roughness: 0.28,
            metalness: 0.60,
            parent: chassis,
            chamfer: 0.11
        )

        let pillarPositions: [(Float, Float, Float)] = [
            (-0.84, 1.15, -1.19), (0.84, 1.15, -1.19),
            (-0.86, 1.15, 0.04),  (0.86, 1.15, 0.04),
            (-0.84, 1.14, 0.97),  (0.84, 1.14, 0.97)
        ]
        for (x, y, z) in pillarPositions {
            let pillar = addBox(
                "Gidi Cruiser reinforced cabin pillar",
                size: SCNVector3(0.105, 1.08, 0.13),
                position: SCNVector3(x, y, z),
                color: paint,
                roughness: 0.31,
                metalness: 0.56,
                parent: chassis,
                chamfer: 0.025
            )
            if z < -1 {
                pillar.eulerAngles.x = 0.20
            } else if z > 0.8 {
                pillar.eulerAngles.x = -0.16
            }
        }

        let frontGlass = addBox(
            "Gidi Cruiser front windscreen",
            size: SCNVector3(1.53, 0.70, 0.055),
            position: SCNVector3(0, 1.20, -1.20),
            color: glass,
            roughness: 0.12,
            metalness: 0.20,
            parent: chassis,
            chamfer: 0.035
        )
        frontGlass.eulerAngles.x = 0.22

        let rearGlass = addBox(
            "Gidi Cruiser rear windscreen",
            size: SCNVector3(1.48, 0.64, 0.055),
            position: SCNVector3(0, 1.19, 1.03),
            color: glass,
            roughness: 0.13,
            metalness: 0.18,
            parent: chassis,
            chamfer: 0.03
        )
        rearGlass.eulerAngles.x = -0.16

        for side: Float in [-1, 1] {
            for windowZ: Float in [-0.60, 0.48] {
                _ = addBox(
                    "Gidi Cruiser side window",
                    size: SCNVector3(0.045, 0.57, 0.91),
                    position: SCNVector3(side * 0.855, 1.24, windowZ),
                    color: glass,
                    roughness: 0.13,
                    metalness: 0.16,
                    parent: chassis,
                    chamfer: 0.025
                )
            }

            _ = addBox(
                "Gidi Cruiser window beltline trim",
                size: SCNVector3(0.055, 0.055, 2.02),
                position: SCNVector3(side * 0.91, 0.88, -0.04),
                color: satinMetal,
                roughness: 0.35,
                metalness: 0.62,
                parent: chassis,
                chamfer: 0.015
            )
        }
    }

    private static func buildFrontAndRear(on chassis: SCNNode) {
        _ = addBox(
            "Gidi Cruiser front bumper",
            size: SCNVector3(2.13, 0.28, 0.22),
            position: SCNVector3(0, -0.04, -2.31),
            color: trim,
            roughness: 0.50,
            metalness: 0.22,
            parent: chassis,
            chamfer: 0.075
        )

        _ = addBox(
            "Gidi Cruiser front skid plate",
            size: SCNVector3(1.08, 0.12, 0.10),
            position: SCNVector3(0, -0.22, -2.35),
            color: warmMetal,
            roughness: 0.45,
            metalness: 0.72,
            parent: chassis,
            chamfer: 0.025
        )

        _ = addBox(
            "Gidi Cruiser grille surround",
            size: SCNVector3(0.98, 0.34, 0.075),
            position: SCNVector3(0, 0.24, -2.34),
            color: satinMetal,
            roughness: 0.34,
            metalness: 0.72,
            parent: chassis,
            chamfer: 0.035
        )

        _ = addBox(
            "Gidi Cruiser dark grille inset",
            size: SCNVector3(0.86, 0.25, 0.035),
            position: SCNVector3(0, 0.24, -2.386),
            color: trim,
            roughness: 0.50,
            parent: chassis,
            chamfer: 0.015
        )

        for row in 0..<5 {
            _ = addBox(
                "Gidi Cruiser grille slat",
                size: SCNVector3(0.82, 0.018, 0.026),
                position: SCNVector3(0, 0.145 + Float(row) * 0.047, -2.408),
                color: warmMetal,
                roughness: 0.30,
                metalness: 0.78,
                parent: chassis,
                chamfer: 0.008
            )
        }

        for x: Float in [-0.73, 0.73] {
            _ = addBox(
                "Gidi Cruiser headlamp housing",
                size: SCNVector3(0.49, 0.22, 0.10),
                position: SCNVector3(x, 0.35, -2.32),
                color: trim,
                roughness: 0.24,
                parent: chassis,
                chamfer: 0.055
            )

            let lensMaterial = makeMaterial(
                UIColor(red: 0.78, green: 0.83, blue: 0.86, alpha: 1),
                roughness: 0.16,
                metalness: 0.18
            )
            lensMaterial.emission.contents = UIColor.black
            _ = addBox(
                "Gidi Cruiser headlamp lens",
                size: SCNVector3(0.40, 0.13, 0.035),
                position: SCNVector3(x, 0.35, -2.382),
                material: lensMaterial,
                parent: chassis,
                chamfer: 0.035
            )

            _ = addBox(
                "Gidi Cruiser daytime running light",
                size: SCNVector3(0.31, 0.022, 0.018),
                position: SCNVector3(x, 0.32, -2.407),
                color: UIColor(red: 0.82, green: 0.78, blue: 0.66, alpha: 1),
                roughness: 0.18,
                parent: chassis,
                chamfer: 0.009
            )
        }

        _ = addBox(
            "Gidi Cruiser front number plate",
            size: SCNVector3(0.52, 0.12, 0.025),
            position: SCNVector3(0, -0.055, -2.437),
            color: UIColor(white: 0.90, alpha: 1),
            roughness: 0.48,
            parent: chassis,
            chamfer: 0.015
        )
        _ = addBox(
            "Gidi Cruiser front plate lettering panel",
            size: SCNVector3(0.40, 0.035, 0.012),
            position: SCNVector3(0, -0.055, -2.453),
            color: UIColor(white: 0.12, alpha: 1),
            roughness: 0.72,
            parent: chassis,
            chamfer: 0.004
        )

        _ = addBox(
            "Gidi Cruiser rear bumper",
            size: SCNVector3(2.13, 0.28, 0.22),
            position: SCNVector3(0, -0.04, 2.31),
            color: trim,
            roughness: 0.52,
            metalness: 0.22,
            parent: chassis,
            chamfer: 0.075
        )

        for x: Float in [-0.75, 0.75] {
            let lampMaterial = makeMaterial(
                UIColor(red: 0.42, green: 0.018, blue: 0.024, alpha: 1),
                roughness: 0.22
            )
            lampMaterial.emission.contents = UIColor(red: 0.12, green: 0.012, blue: 0.018, alpha: 1)
            _ = addBox(
                "Gidi Cruiser brake lamp lens",
                size: SCNVector3(0.38, 0.19, 0.055),
                position: SCNVector3(x, 0.43, 2.345),
                material: lampMaterial,
                parent: chassis,
                chamfer: 0.035
            )
        }

        _ = addBox(
            "Gidi Cruiser rear diffuser",
            size: SCNVector3(1.34, 0.16, 0.14),
            position: SCNVector3(0, -0.23, 2.30),
            color: UIColor(white: 0.10, alpha: 1),
            roughness: 0.64,
            parent: chassis,
            chamfer: 0.025
        )

        for x: Float in [-0.72, 0.72] {
            let exhaust = SCNCylinder(radius: 0.075, height: 0.16)
            exhaust.firstMaterial = makeMaterial(warmMetal, roughness: 0.32, metalness: 0.82)
            let exhaustNode = SCNNode(geometry: exhaust)
            exhaustNode.name = "Gidi Cruiser exhaust outlet"
            exhaustNode.eulerAngles.x = .pi / 2
            exhaustNode.position = SCNVector3(x, -0.20, 2.39)
            chassis.addChildNode(exhaustNode)
        }

    }

    private static func buildSideDetails(on chassis: SCNNode) {
        for side: Float in [-1, 1] {
            // Separate, softly chamfered door skins create a clearer SUV side profile
            // over the simple physics hull without increasing collision complexity.
            for (doorZ, doorLength): (Float, Float) in [(-0.49, 0.98), (0.55, 0.78)] {
                _ = addBox(
                    "Gidi Cruiser sculpted side door skin",
                    size: SCNVector3(0.085, 0.54, doorLength),
                    position: SCNVector3(side * 1.065, 0.025, doorZ),
                    color: paint,
                    roughness: 0.27,
                    metalness: 0.66,
                    parent: chassis,
                    chamfer: 0.085
                )
            }

            // A narrow dark door gap keeps the two side doors visually distinct.
            _ = addBox(
                "Gidi Cruiser front rear door shut line",
                size: SCNVector3(0.014, 0.46, 0.018),
                position: SCNVector3(side * 1.116, 0.025, 0.045),
                color: UIColor(white: 0.012, alpha: 1),
                roughness: 0.92,
                parent: chassis,
                chamfer: 0.006
            )

            // Subtle body-side character line catches highlights without a bright chrome stripe.
            _ = addBox(
                "Gidi Cruiser side shoulder crease",
                size: SCNVector3(0.014, 0.018, 2.12),
                position: SCNVector3(side * 1.116, 0.245, 0.02),
                color: UIColor(red: 0.18, green: 0.20, blue: 0.23, alpha: 1),
                roughness: 0.34,
                metalness: 0.48,
                parent: chassis,
                chamfer: 0.006
            )
            for doorZ: Float in [-0.58, 0.56] {
                _ = addBox(
                    "Gidi Cruiser recessed door handle",
                    size: SCNVector3(0.035, 0.055, 0.24),
                    position: SCNVector3(side * 1.12, 0.49, doorZ),
                    color: warmMetal,
                    roughness: 0.27,
                    metalness: 0.78,
                    parent: chassis,
                    chamfer: 0.018
                )
            }

            _ = addBox(
                "Gidi Cruiser side mirror arm",
                size: SCNVector3(0.20, 0.06, 0.10),
                position: SCNVector3(side * 1.03, 1.10, -0.91),
                color: trim,
                roughness: 0.45,
                parent: chassis,
                chamfer: 0.025
            )

            _ = addBox(
                "Gidi Cruiser side mirror housing",
                size: SCNVector3(0.22, 0.18, 0.34),
                position: SCNVector3(side * 1.12, 1.17, -0.91),
                color: paint,
                roughness: 0.27,
                metalness: 0.50,
                parent: chassis,
                chamfer: 0.055
            )

            _ = addBox(
                "Gidi Cruiser mirror indicator",
                size: SCNVector3(0.018, 0.025, 0.22),
                position: SCNVector3(side * 1.235, 1.12, -0.91),
                color: UIColor(red: 0.92, green: 0.68, blue: 0.26, alpha: 1),
                roughness: 0.22,
                parent: chassis,
                chamfer: 0.01
            )

            _ = addBox(
                "Gidi Cruiser front fender vent",
                size: SCNVector3(0.035, 0.18, 0.38),
                position: SCNVector3(side * 1.075, 0.29, -1.50),
                color: trim,
                roughness: 0.55,
                parent: chassis,
                chamfer: 0.025
            )

            for slot in 0..<3 {
                _ = addBox(
                    "Gidi Cruiser fender vent fin",
                    size: SCNVector3(0.018, 0.018, 0.29),
                    position: SCNVector3(side * 1.098, 0.25 + Float(slot) * 0.045, -1.50),
                    color: satinMetal,
                    roughness: 0.40,
                    metalness: 0.62,
                    parent: chassis,
                    chamfer: 0.006
                )
            }
        }
    }

    private static func buildInterior(on chassis: SCNNode) {
        _ = addBox(
            "Gidi Cruiser dashboard",
            size: SCNVector3(1.70, 0.24, 0.48),
            position: SCNVector3(0, 0.83, -0.99),
            color: UIColor(red: 0.045, green: 0.052, blue: 0.060, alpha: 1),
            roughness: 0.62,
            parent: chassis,
            chamfer: 0.08
        )

        _ = addBox(
            "Gidi Cruiser infotainment screen",
            size: SCNVector3(0.44, 0.25, 0.035),
            position: SCNVector3(0, 0.94, -1.22),
            color: UIColor(red: 0.035, green: 0.12, blue: 0.15, alpha: 1),
            roughness: 0.12,
            parent: chassis,
            chamfer: 0.025
        )

        _ = addBox(
            "Gidi Cruiser centre console",
            size: SCNVector3(0.40, 0.16, 0.92),
            position: SCNVector3(0, 0.54, -0.20),
            color: UIColor(white: 0.075, alpha: 1),
            roughness: 0.46,
            parent: chassis,
            chamfer: 0.055
        )

        _ = addBox(
            "Gidi Cruiser gear selector",
            size: SCNVector3(0.095, 0.17, 0.12),
            position: SCNVector3(0.12, 0.69, -0.13),
            color: satinMetal,
            roughness: 0.28,
            metalness: 0.72,
            parent: chassis,
            chamfer: 0.025
        )

        for side: Float in [-1, 1] {
            _ = addBox(
                "Gidi Cruiser front seat cushion",
                size: SCNVector3(0.64, 0.18, 0.66),
                position: SCNVector3(side * 0.49, 0.39, -0.34),
                color: UIColor(red: 0.075, green: 0.080, blue: 0.088, alpha: 1),
                roughness: 0.88,
                parent: chassis,
                chamfer: 0.09
            )
            _ = addBox(
                "Gidi Cruiser front seat backrest",
                size: SCNVector3(0.64, 0.69, 0.18),
                position: SCNVector3(side * 0.49, 0.79, 0.02),
                color: UIColor(red: 0.075, green: 0.080, blue: 0.088, alpha: 1),
                roughness: 0.88,
                parent: chassis,
                chamfer: 0.09
            )
            _ = addBox(
                "Gidi Cruiser front headrest",
                size: SCNVector3(0.34, 0.23, 0.17),
                position: SCNVector3(side * 0.49, 1.22, 0.04),
                color: UIColor(red: 0.085, green: 0.090, blue: 0.098, alpha: 1),
                roughness: 0.84,
                parent: chassis,
                chamfer: 0.075
            )
        }

        _ = addBox(
            "Gidi Cruiser rear bench cushion",
            size: SCNVector3(1.48, 0.18, 0.57),
            position: SCNVector3(0, 0.40, 0.78),
            color: UIColor(red: 0.075, green: 0.080, blue: 0.088, alpha: 1),
            roughness: 0.88,
            parent: chassis,
            chamfer: 0.09
        )
        _ = addBox(
            "Gidi Cruiser rear bench backrest",
            size: SCNVector3(1.48, 0.62, 0.18),
            position: SCNVector3(0, 0.77, 1.04),
            color: UIColor(red: 0.075, green: 0.080, blue: 0.088, alpha: 1),
            roughness: 0.88,
            parent: chassis,
            chamfer: 0.085
        )

        // Nigeria drives on the right; the steering wheel is on the vehicle's left (-X).
        let steeringGeometry = SCNTorus(ringRadius: 0.22, pipeRadius: 0.028)
        steeringGeometry.firstMaterial = makeMaterial(satinMetal, roughness: 0.36, metalness: 0.62)
        let steeringWheel = SCNNode(geometry: steeringGeometry)
        steeringWheel.name = "Gidi Cruiser left-hand-drive steering wheel"
        steeringWheel.position = SCNVector3(-0.52, 0.91, -0.88)
        steeringWheel.eulerAngles.x = 0.18
        chassis.addChildNode(steeringWheel)

        _ = addBox(
            "Gidi Cruiser steering column",
            size: SCNVector3(0.11, 0.10, 0.36),
            position: SCNVector3(-0.52, 0.82, -0.76),
            color: trim,
            roughness: 0.64,
            parent: chassis,
            chamfer: 0.025
        )

        _ = addBox(
            "Gidi Cruiser instrument binnacle",
            size: SCNVector3(0.48, 0.18, 0.14),
            position: SCNVector3(-0.52, 0.91, -1.08),
            color: trim,
            roughness: 0.42,
            parent: chassis,
            chamfer: 0.035
        )
    }

    private static func buildRoofEquipment(on chassis: SCNNode) {
        for side: Float in [-1, 1] {
            let rail = SCNCylinder(radius: 0.035, height: 1.86)
            rail.firstMaterial = makeMaterial(satinMetal, roughness: 0.32, metalness: 0.75)
            let railNode = SCNNode(geometry: rail)
            railNode.name = "Gidi Cruiser roof rail"
            railNode.eulerAngles.x = .pi / 2
            railNode.position = SCNVector3(side * 0.76, 1.83, -0.08)
            chassis.addChildNode(railNode)

            for z: Float in [-0.78, 0.58] {
                _ = addBox(
                    "Gidi Cruiser roof rail mount",
                    size: SCNVector3(0.10, 0.07, 0.11),
                    position: SCNVector3(side * 0.76, 1.79, z),
                    color: trim,
                    roughness: 0.52,
                    parent: chassis,
                    chamfer: 0.02
                )
            }
        }

        _ = addBox(
            "Gidi Cruiser rear roof spoiler",
            size: SCNVector3(1.58, 0.075, 0.20),
            position: SCNVector3(0, 1.70, 1.08),
            color: trim,
            roughness: 0.42,
            parent: chassis,
            chamfer: 0.04
        )
    }

    // MARK: - Wheels

    private static func makeWheelNode(index: Int) -> SCNNode {
        let wheel = SCNNode()
        wheel.name = "Gidi Cruiser wheel \(index + 1)"

        let tyreGeometry = SCNTorus(ringRadius: 0.345, pipeRadius: 0.132)
        tyreGeometry.firstMaterial = makeMaterial(
            UIColor(white: 0.035, alpha: 1),
            roughness: 0.96
        )
        let tyre = SCNNode(geometry: tyreGeometry)
        tyre.name = "Gidi Cruiser all-terrain tyre"
        tyre.eulerAngles.y = .pi / 2
        wheel.addChildNode(tyre)
        buildTreadBlocks(on: wheel)

        let sidewallRing = SCNTorus(ringRadius: 0.355, pipeRadius: 0.018)
        sidewallRing.firstMaterial = makeMaterial(UIColor(white: 0.10, alpha: 1), roughness: 0.80)
        let sidewall = SCNNode(geometry: sidewallRing)
        sidewall.eulerAngles.y = .pi / 2
        wheel.addChildNode(sidewall)

        let rimGeometry = SCNCylinder(radius: 0.285, height: 0.075)
        rimGeometry.firstMaterial = makeMaterial(satinMetal, roughness: 0.28, metalness: 0.82)
        let rim = SCNNode(geometry: rimGeometry)
        rim.name = "Gidi Cruiser forged alloy rim"
        rim.eulerAngles.z = .pi / 2
        wheel.addChildNode(rim)

        let brakeDiscGeometry = SCNCylinder(radius: 0.235, height: 0.035)
        brakeDiscGeometry.firstMaterial = makeMaterial(
            UIColor(red: 0.28, green: 0.29, blue: 0.30, alpha: 1),
            roughness: 0.42,
            metalness: 0.78
        )
        let brakeDisc = SCNNode(geometry: brakeDiscGeometry)
        brakeDisc.name = "Gidi Cruiser ventilated brake disc"
        brakeDisc.eulerAngles.z = .pi / 2
        wheel.addChildNode(brakeDisc)

        let caliperGeometry = SCNBox(width: 0.11, height: 0.22, length: 0.13, chamferRadius: 0.035)
        caliperGeometry.firstMaterial = makeMaterial(
            UIColor(red: 0.48, green: 0.08, blue: 0.06, alpha: 1),
            roughness: 0.48,
            metalness: 0.32
        )
        let caliper = SCNNode(geometry: caliperGeometry)
        caliper.name = "Gidi Cruiser red brake caliper"
        caliper.position = SCNVector3(0, 0.18, 0.08)
        wheel.addChildNode(caliper)

        let hubGeometry = SCNCylinder(radius: 0.105, height: 0.09)
        hubGeometry.firstMaterial = makeMaterial(warmMetal, roughness: 0.25, metalness: 0.85)
        let hub = SCNNode(geometry: hubGeometry)
        hub.eulerAngles.z = .pi / 2
        wheel.addChildNode(hub)

        // Five visible wheel bolts and machined spoke detail.
        for boltIndex in 0..<5 {
            let angle = Float(boltIndex) * (2 * Float.pi / 5)
            let boltGeometry = SCNCylinder(radius: 0.022, height: 0.025)
            boltGeometry.firstMaterial = makeMaterial(
                UIColor(white: 0.78, alpha: 1),
                roughness: 0.24,
                metalness: 0.92
            )
            let bolt = SCNNode(geometry: boltGeometry)
            bolt.eulerAngles.z = .pi / 2
            bolt.position = SCNVector3(
                0.052,
                cos(angle) * 0.145,
                sin(angle) * 0.145
            )
            wheel.addChildNode(bolt)
        }

        for spokeIndex in 0..<5 {
            let spokeGeometry = SCNBox(width: 0.045, height: 0.055, length: 0.31, chamferRadius: 0.018)
            spokeGeometry.firstMaterial = makeMaterial(
                UIColor(red: 0.54, green: 0.57, blue: 0.59, alpha: 1),
                roughness: 0.24,
                metalness: 0.88
            )
            let spoke = SCNNode(geometry: spokeGeometry)
            spoke.name = "Gidi Cruiser alloy spoke"
            spoke.position = SCNVector3(0, 0, 0.17)
            spoke.eulerAngles.x = Float(spokeIndex) * (2 * Float.pi / 5)
            wheel.addChildNode(spoke)
        }

        return wheel
    }

    private static func buildTreadBlocks(on wheel: SCNNode) {
        let treadMaterial = makeMaterial(
            UIColor(white: 0.075, alpha: 1),
            roughness: 0.98
        )
        for blockIndex in 0..<16 {
            let angle = Float(blockIndex) * (2 * Float.pi / 16)
            let blockGeometry = SCNBox(
                width: 0.20,
                height: 0.045,
                length: 0.105,
                chamferRadius: 0.012
            )
            blockGeometry.firstMaterial = treadMaterial
            let block = SCNNode(geometry: blockGeometry)
            block.name = "Gidi Cruiser tyre tread block"
            block.position = SCNVector3(
                0,
                cos(angle) * 0.465,
                sin(angle) * 0.465
            )
            block.eulerAngles.x = angle
            wheel.addChildNode(block)
        }
    }

    // MARK: - Geometry helpers

    @discardableResult
    private static func addBox(
        _ name: String,
        size: SCNVector3,
        position: SCNVector3,
        color: UIColor,
        roughness: CGFloat = 0.58,
        metalness: CGFloat = 0,
        parent: SCNNode,
        chamfer: CGFloat = 0.045
    ) -> SCNNode {
        let boxMaterial = makeMaterial(color, roughness: roughness, metalness: metalness)
        return addBox(
            name,
            size: size,
            position: position,
            material: boxMaterial,
            parent: parent,
            chamfer: chamfer
        )
    }

    @discardableResult
    private static func addBox(
        _ name: String,
        size: SCNVector3,
        position: SCNVector3,
        material: SCNMaterial,
        parent: SCNNode,
        chamfer: CGFloat = 0.045
    ) -> SCNNode {
        let geometry = SCNBox(
            width: CGFloat(size.x),
            height: CGFloat(size.y),
            length: CGFloat(size.z),
            chamferRadius: chamfer
        )
        geometry.firstMaterial = material
        let node = SCNNode(geometry: geometry)
        node.name = name
        node.position = position
        parent.addChildNode(node)
        return node
    }

    private static func makeMaterial(
        _ color: UIColor,
        roughness: CGFloat,
        metalness: CGFloat = 0
    ) -> SCNMaterial {
        let material = SCNMaterial()
        material.diffuse.contents = color
        material.roughness.contents = roughness
        material.metalness.contents = metalness
        material.lightingModel = .physicallyBased
        material.isDoubleSided = true
        return material
    }
}
