import SwiftUI
import SceneKit
import UIKit
import Combine

enum PlayerMode: Equatable {
    case onFoot
    case inVehicle
}

enum TimeOfDay: String, CaseIterable, Identifiable {
    case day = "Day"
    case sunset = "Sunset"
    case night = "Night"

    var id: String { rawValue }
}

@MainActor
struct GameplayTestView: View {
    @StateObject private var game = GameplayTestController()
    @State private var showDiagnostics = false

    var body: some View {
        ZStack {
            SceneView(
                scene: game.scene,
                pointOfView: game.cameraNode,
                options: [.rendersContinuously]
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                topHUD

                if showDiagnostics {
                    StreamingDebugHUD(
                        loadedSectors: game.loadedSectors,
                        installedBytes: game.installedPackBytes,
                        activeTraffic: game.activeTrafficVehicles,
                        physicsTraffic: game.physicsTrafficVehicles
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 22)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                Spacer(minLength: 12)

                bottomControls
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 18)
        }
        .preferredColorScheme(.dark)
        .onAppear { game.startLoop() }
        .onDisappear { game.stopLoop() }
    }

    private var topHUD: some View {
        HStack(alignment: .top, spacing: 12) {
            HStack(spacing: 12) {
                if game.mode == .inVehicle {
                    ZStack {
                        Circle()
                            .stroke(.white.opacity(0.20), lineWidth: 4)
                        Circle()
                            .trim(from: 0, to: CGFloat(min(1, game.speedKmh / 220)))
                            .stroke(
                                LinearGradient(
                                    colors: [Color.cyan, Color.mint],
                                    startPoint: .bottomLeading,
                                    endPoint: .topTrailing
                                ),
                                style: StrokeStyle(lineWidth: 4, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                        VStack(spacing: 0) {
                            Text(String(format: "%.0f", game.speedKmh))
                                .font(.system(size: 20, weight: .bold, design: .rounded).monospacedDigit())
                            Text("KM/H")
                                .font(.system(size: 8, weight: .bold))
                                .tracking(0.7)
                                .foregroundStyle(.white.opacity(0.65))
                        }
                    }
                    .frame(width: 58, height: 58)
                } else {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.10))
                        Image(systemName: "figure.walk")
                            .font(.system(size: 23, weight: .medium))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 48, height: 48)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(game.mode == .inVehicle ? "GIDI CRUISER" : "LAGOS ISLAND")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .tracking(1.5)
                        .foregroundStyle(.white)
                    Text(game.mode == .inVehicle ? game.driveMode.rawValue.uppercased() : "CMS WATERFRONT")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .tracking(1.0)
                        .foregroundStyle(Color.white.opacity(0.66))
                    if game.mode == .inVehicle {
                        Text(game.cameraPreset.rawValue.uppercased() + " CAMERA")
                            .font(.system(size: 8, weight: .bold, design: .rounded))
                            .tracking(0.8)
                            .foregroundStyle(Color.mint.opacity(0.9))
                    }
                }
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(.white.opacity(0.16), lineWidth: 1)
            )

            Spacer(minLength: 4)

            HStack(spacing: 7) {
                Menu {
                    Picker("Lighting", selection: $game.timeOfDay) {
                        ForEach(TimeOfDay.allCases) { time in
                            Text(time.rawValue).tag(time)
                        }
                    }
                } label: {
                    HUDIconButton(
                        symbol: game.timeOfDay == .night ? "moon.stars.fill" :
                            (game.timeOfDay == .sunset ? "sun.horizon.fill" : "sun.max.fill"),
                        caption: game.timeOfDay.rawValue.uppercased()
                    )
                }

                Menu {
                    if game.mode == .inVehicle {
                        Picker("Camera", selection: $game.cameraPreset) {
                            ForEach(CameraPreset.allCases) { preset in
                                Text(preset.rawValue).tag(preset)
                            }
                        }
                        Picker("Drive mode", selection: $game.driveMode) {
                            ForEach(DriveMode.allCases) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                    } else {
                        Button("Camera settings available in vehicle", systemImage: "camera") {}
                            .disabled(true)
                    }
                } label: {
                    HUDIconButton(
                        symbol: game.mode == .inVehicle ? "camera.viewfinder" : "slider.horizontal.3",
                        caption: game.mode == .inVehicle ? "CAM" : "OPTIONS"
                    )
                }

                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
                        showDiagnostics.toggle()
                    }
                } label: {
                    HUDIconButton(
                        symbol: showDiagnostics ? "waveform.path.ecg.rectangle" : "circle.grid.2x2",
                        caption: "INFO"
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var bottomControls: some View {
        HStack(alignment: .bottom, spacing: 12) {
            HStack(spacing: 8) {
                HoldButton(title: "‹", color: Color.white.opacity(0.13)) {
                    game.inputLeft = $0
                }
                HoldButton(title: "›", color: Color.white.opacity(0.13)) {
                    game.inputRight = $0
                }
            }

            Spacer(minLength: 2)

            if game.canEnterVehicle || game.mode == .inVehicle {
                Button {
                    game.toggleVehicle()
                } label: {
                    HStack(spacing: 9) {
                        Image(systemName: game.mode == .inVehicle ? "figure.walk" : "car.side.fill")
                            .font(.system(size: 15, weight: .bold))
                        Text(game.mode == .inVehicle ? "EXIT" : "ENTER VEHICLE")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .tracking(1.0)
                    }
                    .foregroundStyle(.black)
                    .padding(.horizontal, 19)
                    .frame(height: 52)
                    .background(
                        LinearGradient(
                            colors: [Color.mint, Color(red: 0.18, green: 0.82, blue: 0.69)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: Capsule()
                    )
                    .shadow(color: Color.mint.opacity(0.25), radius: 14, y: 5)
                }
                .buttonStyle(.plain)
            }

            Spacer(minLength: 2)

            HStack(spacing: 8) {
                if game.mode == .inVehicle {
                    HoldButton(title: "BRAKE", color: Color(red: 0.75, green: 0.22, blue: 0.25)) {
                        game.inputBrake = $0
                    }
                    HoldButton(title: "GAS", color: Color(red: 0.12, green: 0.58, blue: 0.43)) {
                        game.inputGas = $0
                    }
                } else {
                    HoldButton(title: "WALK", color: Color(red: 0.12, green: 0.58, blue: 0.43)) {
                        game.inputGas = $0
                    }
                    Button {
                        game.jump()
                    } label: {
                        Text("JUMP")
                            .font(.system(size: 10, weight: .heavy, design: .rounded))
                            .tracking(0.8)
                            .frame(width: 70, height: 52)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 15))
                            .overlay(
                                RoundedRectangle(cornerRadius: 15)
                                    .stroke(.white.opacity(0.18), lineWidth: 1)
                            )
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct HUDIconButton: View {
    let symbol: String
    let caption: String

    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
            Text(caption)
                .font(.system(size: 8, weight: .heavy, design: .rounded))
                .tracking(0.7)
        }
        .foregroundStyle(.white)
        .frame(width: 51, height: 48)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(.white.opacity(0.16), lineWidth: 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: 14))
    }
}

private struct HoldButton: View {
    let title: String
    let color: Color
    let onChange: (Bool) -> Void
    @State private var isPressed = false

    var body: some View {
        Text(title)
            .font(.system(size: 12, weight: .heavy, design: .rounded))
            .tracking(title.count > 2 ? 0.8 : 0)
            .frame(width: title.count > 2 ? 70 : 58, height: 52)
            .background(
                isPressed ? color.opacity(0.95) : color.opacity(0.75),
                in: RoundedRectangle(cornerRadius: 15)
            )
            .foregroundStyle(.white)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(.white.opacity(0.18), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.18), radius: 9, y: 4)
            .contentShape(RoundedRectangle(cornerRadius: 15))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        guard !isPressed else { return }
                        isPressed = true
                        onChange(true)
                    }
                    .onEnded { _ in
                        isPressed = false
                        onChange(false)
                    }
            )
            .onDisappear {
                if isPressed {
                    isPressed = false
                    onChange(false)
                }
            }
            .accessibilityLabel(title)
    }
}

@MainActor
final class GameplayTestController: ObservableObject {
    let scene = SCNScene()
    let cameraNode = SCNNode()

    @Published var mode: PlayerMode = .onFoot
    @Published var speedKmh: Double = 0
    @Published var canEnterVehicle = false
    @Published var timeOfDay: TimeOfDay = .sunset
    @Published var cameraPreset: CameraPreset = .chase
    @Published var driveMode: DriveMode = .comfort
    @Published var loadedSectors: [String] = []
    @Published var installedPackBytes: Int64 = 0
    @Published var activeTrafficVehicles: Int = 0
    @Published var physicsTrafficVehicles: Int = 0

    var inputGas = false
    var inputBrake = false
    var inputLeft = false
    var inputRight = false

    private let sunLightNode = SCNNode()
    private let ambientLightNode = SCNNode()
    private var playerNode = SCNNode()
    private var chassisNode = SCNNode()
    private var physicsVehicle: SCNPhysicsVehicle!
    private var timer: Timer?
    private var playerYaw: Float = 0
    private var contentPackManager: ContentPackManager?
    private var sectorStreamer: SectorStreamer?
    private var trafficManager: TrafficManager?
    private var trafficContactRelay: TrafficContactRelay?

    /// Consumers can connect character reaction or crash-camera behavior here.
    var onTrafficImpact: ((SCNNode, SCNVector3) -> Void)?

    private let roadWidth: CGFloat = 22

    init() {
        scene.physicsWorld.gravity = SCNVector3(0, -9.81, 0)
        scene.physicsWorld.speed = 1

        setupCamera()
        setupLights()
        buildCMSWaterfront()
        buildPlayer()
        buildGidiCruiser()
        applyLighting(for: timeOfDay)
        applyCameraSettings()
        setupSectorStreaming()
        setupTraffic()

        cameraNode.position = SCNVector3(4, 4.2, 11)
        cameraNode.look(at: SCNVector3(4, 1, 2))
    }

    private func material(
        _ color: UIColor,
        roughness: CGFloat = 0.8,
        metalness: CGFloat = 0
    ) -> SCNMaterial {
        let material = SCNMaterial()
        material.diffuse.contents = color
        material.roughness.contents = roughness
        material.metalness.contents = metalness
        material.lightingModel = .physicallyBased
        return material
    }

    private func box(
        _ name: String,
        size: SCNVector3,
        position: SCNVector3,
        color: UIColor,
        parent: SCNNode? = nil,
        roughness: CGFloat = 0.8
    ) -> SCNNode {
        let geometry = SCNBox(
            width: CGFloat(size.x),
            height: CGFloat(size.y),
            length: CGFloat(size.z),
            chamferRadius: 0.08
        )
        geometry.firstMaterial = material(color, roughness: roughness)
        let node = SCNNode(geometry: geometry)
        node.name = name
        node.position = position
        (parent ?? scene.rootNode).addChildNode(node)
        return node
    }

    private func setupCamera() {
        let camera = SCNCamera()
        camera.zNear = 0.1
        camera.zFar = 800
        camera.fieldOfView = 64
        camera.wantsHDR = true
        camera.bloomIntensity = 0.22
        cameraNode.camera = camera
        scene.rootNode.addChildNode(cameraNode)
    }

    private func setupLights() {
        let sun = SCNLight()
        sun.type = .directional
        sun.castsShadow = true
        sun.shadowMode = .deferred
        sun.shadowColor = UIColor.black.withAlphaComponent(0.42)
        sun.shadowRadius = 5
        sunLightNode.light = sun
        sunLightNode.eulerAngles = SCNVector3(-0.68, 0.42, 0)
        scene.rootNode.addChildNode(sunLightNode)

        let ambient = SCNLight()
        ambient.type = .ambient
        ambientLightNode.light = ambient
        scene.rootNode.addChildNode(ambientLightNode)
    }

    func applyLighting(for time: TimeOfDay) {
        switch time {
        case .day:
            scene.background.contents = UIColor(red: 0.58, green: 0.72, blue: 0.84, alpha: 1)
            sunLightNode.light?.color = UIColor(white: 1, alpha: 1)
            sunLightNode.light?.intensity = 1250
            ambientLightNode.light?.intensity = 430
            scene.fogColor = UIColor(red: 0.64, green: 0.73, blue: 0.80, alpha: 1)
        case .sunset:
            scene.background.contents = UIColor(red: 0.84, green: 0.46, blue: 0.31, alpha: 1)
            sunLightNode.light?.color = UIColor(red: 1, green: 0.67, blue: 0.40, alpha: 1)
            sunLightNode.light?.intensity = 1050
            ambientLightNode.light?.intensity = 300
            scene.fogColor = UIColor(red: 0.78, green: 0.48, blue: 0.37, alpha: 1)
        case .night:
            scene.background.contents = UIColor(red: 0.035, green: 0.055, blue: 0.10, alpha: 1)
            sunLightNode.light?.color = UIColor(red: 0.38, green: 0.48, blue: 0.76, alpha: 1)
            sunLightNode.light?.intensity = 230
            ambientLightNode.light?.intensity = 155
            scene.fogColor = UIColor(red: 0.035, green: 0.055, blue: 0.10, alpha: 1)
        }

        scene.fogStartDistance = 90
        scene.fogEndDistance = 360
    }

    private func buildCMSWaterfront() {
        let asphalt = UIColor(red: 0.105, green: 0.12, blue: 0.14, alpha: 1)
        let concrete = UIColor(red: 0.43, green: 0.44, blue: 0.42, alpha: 1)
        let road = box(
            "CMS Marina road",
            size: SCNVector3(Float(roadWidth), 1, 230),
            position: SCNVector3(0, -0.5, -38),
            color: asphalt
        )
        if let roadMaterial = road.geometry?.firstMaterial {
            roadMaterial.diffuse.contents = ProceduralTextures.asphaltTexture()
            roadMaterial.diffuse.wrapS = .repeat
            roadMaterial.diffuse.wrapT = .repeat
            roadMaterial.diffuse.contentsTransform = SCNMatrix4MakeScale(1, 14, 1)
        }
        road.physicsBody = SCNPhysicsBody(
            type: .static,
            shape: SCNPhysicsShape(geometry: road.geometry!, options: nil)
        )

        for side: Float in [-1, 1] {
            let pavement = box(
                "CMS pavement",
                size: SCNVector3(3.2, 0.22, 230),
                position: SCNVector3(side * 12.7, 0.02, -38),
                color: concrete
            )
            pavement.physicsBody = SCNPhysicsBody(type: .static, shape: nil)

            box(
                "CMS curb",
                size: SCNVector3(0.18, 0.34, 230),
                position: SCNVector3(side * 11.1, 0.12, -38),
                color: UIColor(white: 0.60, alpha: 1)
            )
        }

        for z in stride(from: 65, through: -145, by: -10) {
            box(
                "Road centre marking",
                size: SCNVector3(0.16, 0.025, 4.4),
                position: SCNVector3(0, 0.025, Float(z)),
                color: UIColor(red: 0.92, green: 0.83, blue: 0.62, alpha: 1)
            )
        }

        // Lagoon surface and promenade.
        let waterGeometry = SCNPlane(width: 310, height: 500)
        waterGeometry.firstMaterial = material(
            UIColor(red: 0.035, green: 0.20, blue: 0.28, alpha: 1),
            roughness: 0.22,
            metalness: 0.12
        )
        let water = SCNNode(geometry: waterGeometry)
        water.name = "Lagos Lagoon"
        water.eulerAngles.x = -.pi / 2
        water.position = SCNVector3(175, -0.58, -105)
        scene.rootNode.addChildNode(water)

        box(
            "CMS waterfront promenade",
            size: SCNVector3(5, 0.24, 190),
            position: SCNVector3(14.8, -0.02, -80),
            color: concrete
        )

        // Cathedral-inspired massing: nave, twin towers and spires.
        let cathedral = box(
            "Cathedral Church of Christ inspired nave",
            size: SCNVector3(25, 17, 36),
            position: SCNVector3(-34, 8.5, -32),
            color: UIColor(red: 0.78, green: 0.74, blue: 0.65, alpha: 1)
        )
        cathedral.physicsBody = SCNPhysicsBody(type: .static, shape: nil)

        for x: Float in [-43, -25] {
            let tower = box(
                "Cathedral tower",
                size: SCNVector3(6, 29, 7),
                position: SCNVector3(x, 14.5, -43),
                color: UIColor(red: 0.83, green: 0.79, blue: 0.70, alpha: 1)
            )
            tower.physicsBody = SCNPhysicsBody(type: .static, shape: nil)

            let spireGeometry = SCNCone(topRadius: 0.05, bottomRadius: 3.6, height: 9)
            spireGeometry.firstMaterial = material(UIColor(red: 0.31, green: 0.34, blue: 0.37, alpha: 1))
            let spire = SCNNode(geometry: spireGeometry)
            spire.name = "Cathedral spire"
            spire.position = SCNVector3(x, 33.5, -43)
            scene.rootNode.addChildNode(spire)
        }

        // CMS / Marina office blocks.
        buildOfficeBlock(
            name: "Marina office tower",
            position: SCNVector3(31, 0, -52),
            width: 18,
            depth: 19,
            height: 52,
            facade: UIColor(red: 0.23, green: 0.29, blue: 0.34, alpha: 1)
        )
        buildOfficeBlock(
            name: "CMS waterfront offices",
            position: SCNVector3(-33, 0, -103),
            width: 21,
            depth: 18,
            height: 35,
            facade: UIColor(red: 0.56, green: 0.52, blue: 0.44, alpha: 1)
        )

        // The Lekki–Ikoyi cable bridge is attached by SectorStreamer when its
        // sector enters the player's load radius.

        for z in stride(from: -8, through: -130, by: -24) {
            buildPalm(at: SCNVector3(-16, 0, Float(z)))
            buildStreetLamp(at: SCNVector3(10.5, 0, Float(z) - 8))
        }

        // Distant offshore industrial silhouette.
        let rig = box(
            "Distant offshore rig silhouette",
            size: SCNVector3(10, 16, 8),
            position: SCNVector3(112, 8, -170),
            color: UIColor(red: 0.18, green: 0.22, blue: 0.24, alpha: 1)
        )
        rig.opacity = 0.82
    }

    private func buildOfficeBlock(
        name: String,
        position: SCNVector3,
        width: CGFloat,
        depth: CGFloat,
        height: CGFloat,
        facade: UIColor
    ) {
        let building = box(
            name,
            size: SCNVector3(Float(width), Float(height), Float(depth)),
            position: SCNVector3(position.x, Float(height / 2), position.z),
            color: facade
        )
        building.physicsBody = SCNPhysicsBody(type: .static, shape: nil)

        let windowMaterial = material(
            UIColor(red: 0.12, green: 0.24, blue: 0.31, alpha: 1),
            roughness: 0.24,
            metalness: 0.22
        )
        windowMaterial.diffuse.contents = ProceduralTextures.buildingWindowsTexture(nightGlow: true)
        windowMaterial.emission.contents = UIColor(
            red: 0.20,
            green: 0.15,
            blue: 0.07,
            alpha: 1
        )
        for floor in 1...max(1, Int(height / 4)) {
            for column in 0..<4 {
                let window = SCNBox(width: 2.2, height: 1.45, length: 0.06, chamferRadius: 0.02)
                window.firstMaterial = windowMaterial
                let node = SCNNode(geometry: window)
                node.position = SCNVector3(
                    position.x - Float(width / 2) + 3.2 + Float(column) * 3.8,
                    Float(floor) * 3.5,
                    position.z + Float(depth / 2) + 0.05
                )
                scene.rootNode.addChildNode(node)
            }
        }
    }

    private func buildPalm(at position: SCNVector3) {
        let trunkGeometry = SCNCylinder(radius: 0.22, height: 5.8)
        trunkGeometry.firstMaterial = material(UIColor(red: 0.30, green: 0.19, blue: 0.12, alpha: 1))
        let trunk = SCNNode(geometry: trunkGeometry)
        trunk.position = SCNVector3(position.x, 2.9, position.z)
        scene.rootNode.addChildNode(trunk)

        let crownGeometry = SCNSphere(radius: 1.9)
        crownGeometry.firstMaterial = material(UIColor(red: 0.10, green: 0.29, blue: 0.15, alpha: 1))
        let crown = SCNNode(geometry: crownGeometry)
        crown.scale = SCNVector3(1.5, 0.35, 1.5)
        crown.position = SCNVector3(position.x, 5.8, position.z)
        scene.rootNode.addChildNode(crown)
    }

    private func buildStreetLamp(at position: SCNVector3) {
        let postGeometry = SCNCylinder(radius: 0.09, height: 6)
        postGeometry.firstMaterial = material(UIColor(white: 0.16, alpha: 1), roughness: 0.55, metalness: 0.5)
        let post = SCNNode(geometry: postGeometry)
        post.position = SCNVector3(position.x, 3, position.z)
        scene.rootNode.addChildNode(post)

        let lampGeometry = SCNBox(width: 0.7, height: 0.16, length: 0.34, chamferRadius: 0.04)
        lampGeometry.firstMaterial = material(UIColor(red: 1, green: 0.78, blue: 0.42, alpha: 1), roughness: 0.3)
        let lamp = SCNNode(geometry: lampGeometry)
        lamp.position = SCNVector3(position.x, 6.1, position.z)
        scene.rootNode.addChildNode(lamp)
    }

    private func buildPlayer() {
        let capsule = SCNCapsule(capRadius: 0.34, height: 1.8)
        capsule.firstMaterial = material(UIColor(red: 0.10, green: 0.22, blue: 0.42, alpha: 1))
        playerNode = SCNNode(geometry: capsule)
        playerNode.name = "Karo test character"
        playerNode.position = SCNVector3(4, 1.0, 2)

        let body = SCNPhysicsBody(type: .dynamic, shape: SCNPhysicsShape(geometry: capsule, options: nil))
        body.mass = 75
        body.categoryBitMask = TrafficManager.playerCategory
        body.collisionBitMask = ~0
        body.contactTestBitMask = TrafficManager.trafficCategory
        body.angularVelocityFactor = SCNVector3Zero
        body.friction = 0.8
        body.damping = 0.12
        body.angularDamping = 0.95
        playerNode.physicsBody = body
        scene.rootNode.addChildNode(playerNode)
    }

    private func buildGidiCruiser() {
        let chassisGeometry = SCNBox(width: 2.15, height: 1.08, length: 4.65, chamferRadius: 0.18)
        chassisGeometry.firstMaterial = material(
            UIColor(red: 0.035, green: 0.04, blue: 0.05, alpha: 1),
            roughness: 0.58,
            metalness: 0.12
        )

        chassisNode = SCNNode(geometry: chassisGeometry)
        chassisNode.name = "Gidi Cruiser chassis"
        chassisNode.position = SCNVector3(0, 1.2, 0)

        let body = SCNPhysicsBody(type: .dynamic, shape: SCNPhysicsShape(geometry: chassisGeometry, options: nil))
        body.mass = 2600
        body.categoryBitMask = TrafficManager.playerVehicleCategory
        body.collisionBitMask = ~0
        body.contactTestBitMask = TrafficManager.trafficCategory
        body.friction = 0.72
        body.restitution = 0.04
        body.damping = 0.10
        body.angularDamping = 0.28
        chassisNode.physicsBody = body
        scene.rootNode.addChildNode(chassisNode)

        // Original SUV cabin, glazing and exterior accents.
        box(
            "Gidi Cruiser cabin",
            size: SCNVector3(1.82, 0.88, 2.22),
            position: SCNVector3(0, 0.86, -0.26),
            color: UIColor(red: 0.045, green: 0.055, blue: 0.07, alpha: 1),
            parent: chassisNode
        )

        box(
            "Gidi Cruiser windscreen",
            size: SCNVector3(1.58, 0.58, 0.055),
            position: SCNVector3(0, 0.94, -1.39),
            color: UIColor(red: 0.10, green: 0.22, blue: 0.28, alpha: 1),
            parent: chassisNode,
            roughness: 0.18
        )

        box(
            "Gidi Cruiser rear glass",
            size: SCNVector3(1.58, 0.58, 0.055),
            position: SCNVector3(0, 0.94, 0.92),
            color: UIColor(red: 0.10, green: 0.22, blue: 0.28, alpha: 1),
            parent: chassisNode,
            roughness: 0.18
        )

        box(
            "Gidi Cruiser grille",
            size: SCNVector3(1.0, 0.27, 0.08),
            position: SCNVector3(0, 0.04, -2.34),
            color: UIColor(white: 0.18, alpha: 1),
            parent: chassisNode,
            roughness: 0.35
        )

        for x: Float in [-0.78, 0.78] {
            box(
                "Gidi Cruiser LED headlamp",
                size: SCNVector3(0.42, 0.16, 0.06),
                position: SCNVector3(x, 0.27, -2.35),
                color: UIColor(red: 1, green: 0.88, blue: 0.62, alpha: 1),
                parent: chassisNode,
                roughness: 0.22
            )
        }

        let wheelOffsets: [SCNVector3] = [
            SCNVector3(-1.12, -0.34, -1.48),
            SCNVector3( 1.12, -0.34, -1.48),
            SCNVector3(-1.12, -0.34,  1.48),
            SCNVector3( 1.12, -0.34,  1.48)
        ]

        let wheels: [SCNPhysicsVehicleWheel] = wheelOffsets.map { offset in
            let wheelGeometry = SCNCylinder(radius: 0.46, height: 0.34)
            wheelGeometry.firstMaterial = material(UIColor(white: 0.055, alpha: 1), roughness: 0.94)
            let wheelNode = SCNNode(geometry: wheelGeometry)
            wheelNode.name = "Gidi Cruiser wheel"
            wheelNode.eulerAngles.z = .pi / 2
            scene.rootNode.addChildNode(wheelNode)

            let wheel = SCNPhysicsVehicleWheel(node: wheelNode)
            wheel.connectionPosition = offset
            wheel.suspensionRestLength = 0.58
            wheel.suspensionStiffness = 34
            wheel.suspensionDamping = 4.2
            wheel.frictionSlip = 2.25
            return wheel
        }

        physicsVehicle = SCNPhysicsVehicle(chassisBody: body, wheels: wheels)
        scene.physicsWorld.addBehavior(physicsVehicle)
    }

    func toggleVehicle() {
        if mode == .onFoot && canEnterVehicle {
            mode = .inVehicle
            inputGas = false
            inputBrake = false
            playerNode.physicsBody?.velocity = SCNVector3Zero
            playerNode.physicsBody?.type = .kinematic
            playerNode.isHidden = true
        } else if mode == .inVehicle {
            let exitPosition = chassisNode.convertPosition(SCNVector3(2.8, 0.4, 0), to: nil)
            mode = .onFoot
            inputGas = false
            inputBrake = false
            inputLeft = false
            inputRight = false

            playerNode.isHidden = false
            playerNode.physicsBody?.type = .dynamic
            playerNode.position = exitPosition
            playerNode.physicsBody?.velocity = SCNVector3Zero

            for wheelIndex in 0..<4 {
                physicsVehicle.applyEngineForce(0, forWheelAt: wheelIndex)
            }
        }
    }

    func jump() {
        guard mode == .onFoot else { return }
        playerNode.physicsBody?.applyForce(SCNVector3(0, 420, 0), asImpulse: true)
    }

    func startLoop() {
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    func stopLoop() {
        timer?.invalidate()
        timer = nil
        inputGas = false
        inputBrake = false
        inputLeft = false
        inputRight = false
    }

    private func tick() {
        let carPosition = chassisNode.presentation.position
        let playerPosition = playerNode.presentation.position
        let activePosition = mode == .inVehicle ? carPosition : playerPosition

        sectorStreamer?.update(playerPosition: activePosition)
        trafficManager?.update(
            deltaTime: Float(1.0 / 60.0),
            playerPosition: activePosition
        )
        let trafficCount = trafficManager?.activeVehicleCount ?? 0
        let physicsTrafficCount = trafficManager?.physicsVehicleCount ?? 0
        if activeTrafficVehicles != trafficCount {
            activeTrafficVehicles = trafficCount
        }
        if physicsTrafficVehicles != physicsTrafficCount {
            physicsTrafficVehicles = physicsTrafficCount
        }

        let currentSectorIDs = sectorStreamer?.loadedSectorIDs ?? []
        if loadedSectors != currentSectorIDs {
            loadedSectors = currentSectorIDs
        }

        let dx = playerPosition.x - carPosition.x
        let dz = playerPosition.z - carPosition.z
        canEnterVehicle = mode == .onFoot && sqrt(dx * dx + dz * dz) < 5.4

        if mode == .inVehicle {
            let engineForce: CGFloat =
                (inputGas ? 9200 : 0) * driveMode.engineMultiplier
            let steeringAngle: CGFloat =
                ((inputLeft ? -1 : 0) + (inputRight ? 1 : 0))
                * 0.38 * driveMode.steerScale
            let brakingForce: CGFloat = inputBrake ? 520 : 0

            // Positive engine force drives forward; negative force is reverse.
            physicsVehicle.applyEngineForce(engineForce, forWheelAt: 2)
            physicsVehicle.applyEngineForce(engineForce, forWheelAt: 3)
            physicsVehicle.setSteeringAngle(steeringAngle, forWheelAt: 0)
            physicsVehicle.setSteeringAngle(steeringAngle, forWheelAt: 1)

            for wheelIndex in 0..<4 {
                physicsVehicle.applyBrakingForce(brakingForce, forWheelAt: wheelIndex)
            }

            speedKmh = Double(abs(physicsVehicle.speedInKilometersPerHour))

            updateVehicleCamera(smoothing: 0.12)
        } else {
            speedKmh = 0

            if inputLeft { playerYaw += 0.045 }
            if inputRight { playerYaw -= 0.045 }
            playerNode.eulerAngles.y = playerYaw

            if let body = playerNode.physicsBody {
                if inputGas {
                    let walkSpeed: Float = 3.0
                    body.velocity = SCNVector3(
                        -sin(playerYaw) * walkSpeed,
                        body.velocity.y,
                        -cos(playerYaw) * walkSpeed
                    )
                } else {
                    body.velocity = SCNVector3(
                        body.velocity.x * 0.18,
                        body.velocity.y,
                        body.velocity.z * 0.18
                    )
                }
            }

            let cameraTarget = playerNode.convertPosition(SCNVector3(0, 3.3, 8.8), to: nil)
            cameraNode.position = lerp(from: cameraNode.position, to: cameraTarget, t: 0.15)
            cameraNode.look(at: SCNVector3(playerPosition.x, playerPosition.y + 0.7, playerPosition.z))
        }
    }

    func applyCameraSettings() {
        guard let camera = cameraNode.camera else { return }
        let baseFOV = driveMode.fov
        switch cameraPreset {
        case .chase:
            camera.fieldOfView = baseFOV
        case .hood:
            camera.fieldOfView = max(58, baseFOV - 2)
        case .cockpit:
            camera.fieldOfView = min(78, baseFOV + 3)
        }
    }

    private func updateVehicleCamera(smoothing: Float) {
        let cameraOffset: SCNVector3
        let lookOffset: SCNVector3

        switch cameraPreset {
        case .chase:
            cameraOffset = SCNVector3(0, 4.7, 11.8)
            lookOffset = SCNVector3(0, 0.85, -0.2)
        case .hood:
            cameraOffset = SCNVector3(0, 2.05, -2.0)
            lookOffset = SCNVector3(0, 1.8, -18)
        case .cockpit:
            cameraOffset = SCNVector3(0.48, 1.42, -0.12)
            lookOffset = SCNVector3(0.48, 1.35, -24)
        }

        let targetPosition = chassisNode.convertPosition(cameraOffset, to: nil)
        let targetLook = chassisNode.convertPosition(lookOffset, to: nil)
        cameraNode.position = lerp(
            from: cameraNode.position,
            to: targetPosition,
            t: smoothing
        )
        cameraNode.look(at: targetLook)
    }

    private func setupTraffic() {
        let manager = TrafficManager(
            rootNode: scene.rootNode,
            lanes: LagosTrafficLanes.makeBridgeAndCMSLanes(),
            maxActiveVehicles: 8
        )
        manager.spawnInitialTraffic()
        trafficManager = manager

        let relay = TrafficContactRelay(trafficManager: manager)
        relay.onTrafficImpact = { [weak self] trafficNode, impulse in
            self?.onTrafficImpact?(trafficNode, impulse)
        }
        trafficContactRelay = relay
        scene.physicsWorld.contactDelegate = relay
    }

    private func setupSectorStreaming() {
        guard let manager = try? ContentPackManager() else { return }
        contentPackManager = manager

        Task { [weak self] in
            let packRootURL = await manager.rootDirectoryURL()
            guard let self else { return }

            let sectors = self.makeLagosSectors()
            self.sectorStreamer = SectorStreamer(
                rootNode: self.scene.rootNode,
                packRootURL: packRootURL,
                sectors: sectors
            )

            let initialPosition = self.mode == .inVehicle
                ? self.chassisNode.presentation.position
                : self.playerNode.presentation.position
            self.sectorStreamer?.update(playerPosition: initialPosition)
            self.refreshInstalledPackStorage()
        }
    }

    /// Call after a content pack finishes installing to refresh the debug HUD.
    func refreshInstalledPackStorage() {
        guard let manager = contentPackManager else { return }

        Task { [weak self] in
            let bytes = (try? await manager.totalInstalledBytes()) ?? 0
            guard let self else { return }
            self.installedPackBytes = bytes
        }
    }

    private func makeLagosSectors() -> [WorldSector] {
        [
            WorldSector(
                id: "cms_core",
                packID: "lagos_cms_pack_v1",
                center: SCNVector3(0, 0, 0),
                loadRadius: 240,
                unloadRadius: 320,
                buildNode: { packDirectory in
                    if let packed = SectorAssetLoader.loadScene(
                        from: packDirectory,
                        candidates: ["cms_block.scn", "cms_block.usdz"]
                    ) {
                        return packed
                    }

                    let node = SCNNode()
                    node.name = "CMS streamed fallback details"

                    let lowRise = SCNBox(width: 24, height: 12, length: 22, chamferRadius: 0.12)
                    lowRise.firstMaterial?.diffuse.contents = UIColor(
                        red: 0.45, green: 0.40, blue: 0.34, alpha: 1
                    )
                    let building = SCNNode(geometry: lowRise)
                    building.position = SCNVector3(35, 6, -18)
                    node.addChildNode(building)

                    let annex = SCNBox(width: 17, height: 9, length: 18, chamferRadius: 0.1)
                    annex.firstMaterial?.diffuse.contents = UIColor(
                        red: 0.31, green: 0.36, blue: 0.39, alpha: 1
                    )
                    let annexNode = SCNNode(geometry: annex)
                    annexNode.position = SCNVector3(-55, 4.5, -72)
                    node.addChildNode(annexNode)

                    return node
                }
            ),
            WorldSector(
                id: "lekki_ikoyi_span",
                packID: "bridge_arteries_v1",
                center: SCNVector3(0, 6, -175),
                loadRadius: 260,
                unloadRadius: 350,
                buildNode: { packDirectory in
                    if let packed = SectorAssetLoader.loadScene(
                        from: packDirectory,
                        candidates: [
                            "lekki_ikoyi_bridge.scn",
                            "lekki_ikoyi_bridge.usdz"
                        ]
                    ) {
                        packed.position = SCNVector3(0, 6, -175)
                        packed.eulerAngles.x = -0.07
                        return packed
                    }

                    let bridge = LagosBridgeBuilder.makeBridgeSpan()
                    bridge.position = SCNVector3(0, 6, -175)
                    bridge.eulerAngles.x = -0.07
                    return bridge
                }
            ),
            WorldSector(
                id: "third_mainland_interchange",
                packID: "third_mainland_pack_v1",
                center: SCNVector3(0, 12, -430),
                loadRadius: 320,
                unloadRadius: 420,
                buildNode: { packDirectory in
                    if let packed = SectorAssetLoader.loadScene(
                        from: packDirectory,
                        candidates: [
                            "third_mainland_interchange.scn",
                            "third_mainland_interchange.usdz"
                        ]
                    ) {
                        packed.position = SCNVector3(0, 12, -430)
                        return packed
                    }

                    let interchange = ThirdMainlandInterchangeBuilder.makeInterchange()
                    interchange.position = SCNVector3(0, 12, -430)
                    return interchange
                }
            )
        ]
    }

    private func lerp(from: SCNVector3, to: SCNVector3, t: Float) -> SCNVector3 {
        SCNVector3(
            from.x + (to.x - from.x) * t,
            from.y + (to.y - from.y) * t,
            from.z + (to.z - from.z) * t
        )
    }
}
