import SwiftUI

@main
struct NaijaCityApp: App {
    var body: some Scene {
        WindowGroup {
            MainMenuView()
                .preferredColorScheme(.dark)
        }
    }
}

struct MainMenuView: View {
    @State private var showGame = false
    @State private var showWorld = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.025, green: 0.08, blue: 0.07),
                                    Color(red: 0.02, green: 0.025, blue: 0.045)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            VStack(alignment: .leading, spacing: 22) {
                Spacer()
                Text("NAIJA")
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .tracking(3)
                Text("CITY")
                    .font(.system(size: 64, weight: .black, design: .rounded))
                    .foregroundStyle(Color.green)
                    .tracking(2)
                Text("NIGERIA'S OPEN WORLD")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .tracking(3)
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
                Button { showGame = true } label: {
                    Label("START EXPLORING", systemImage: "play.fill")
                        .font(.headline.bold())
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green, in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.black)
                }
                Button { showWorld = true } label: {
                    Label("NATIONAL WORLD MAP", systemImage: "map.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)
                }
                Text("FIRST REGION: LAGOS")
                    .font(.caption.bold())
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.55))
            }
            .padding(26)
        }
        .fullScreenCover(isPresented: $showGame) { LagosGameView() }
        .sheet(isPresented: $showWorld) { NigeriaWorldView() }
    }
}

struct NigeriaState: Identifiable {
    let name: String
    let capital: String
    let zone: String
    var id: String { name }
}

enum NigeriaData {
    static let states: [NigeriaState] = [
        .init(name:"Abia",capital:"Umuahia",zone:"South East"),
        .init(name:"Adamawa",capital:"Yola",zone:"North East"),
        .init(name:"Akwa Ibom",capital:"Uyo",zone:"South South"),
        .init(name:"Anambra",capital:"Awka",zone:"South East"),
        .init(name:"Bauchi",capital:"Bauchi",zone:"North East"),
        .init(name:"Bayelsa",capital:"Yenagoa",zone:"South South"),
        .init(name:"Benue",capital:"Makurdi",zone:"North Central"),
        .init(name:"Borno",capital:"Maiduguri",zone:"North East"),
        .init(name:"Cross River",capital:"Calabar",zone:"South South"),
        .init(name:"Delta",capital:"Asaba",zone:"South South"),
        .init(name:"Ebonyi",capital:"Abakaliki",zone:"South East"),
        .init(name:"Edo",capital:"Benin City",zone:"South South"),
        .init(name:"Ekiti",capital:"Ado-Ekiti",zone:"South West"),
        .init(name:"Enugu",capital:"Enugu",zone:"South East"),
        .init(name:"Gombe",capital:"Gombe",zone:"North East"),
        .init(name:"Imo",capital:"Owerri",zone:"South East"),
        .init(name:"Jigawa",capital:"Dutse",zone:"North West"),
        .init(name:"Kaduna",capital:"Kaduna",zone:"North West"),
        .init(name:"Kano",capital:"Kano",zone:"North West"),
        .init(name:"Katsina",capital:"Katsina",zone:"North West"),
        .init(name:"Kebbi",capital:"Birnin Kebbi",zone:"North West"),
        .init(name:"Kogi",capital:"Lokoja",zone:"North Central"),
        .init(name:"Kwara",capital:"Ilorin",zone:"North Central"),
        .init(name:"Lagos",capital:"Ikeja",zone:"South West"),
        .init(name:"Nasarawa",capital:"Lafia",zone:"North Central"),
        .init(name:"Niger",capital:"Minna",zone:"North Central"),
        .init(name:"Ogun",capital:"Abeokuta",zone:"South West"),
        .init(name:"Ondo",capital:"Akure",zone:"South West"),
        .init(name:"Osun",capital:"Osogbo",zone:"South West"),
        .init(name:"Oyo",capital:"Ibadan",zone:"South West"),
        .init(name:"Plateau",capital:"Jos",zone:"North Central"),
        .init(name:"Rivers",capital:"Port Harcourt",zone:"South South"),
        .init(name:"Sokoto",capital:"Sokoto",zone:"North West"),
        .init(name:"Taraba",capital:"Jalingo",zone:"North East"),
        .init(name:"Yobe",capital:"Damaturu",zone:"North East"),
        .init(name:"Zamfara",capital:"Gusau",zone:"North West")
    ]
}

struct NigeriaWorldView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""
    @State private var zone = "All"
    private let zones = ["All","North Central","North East","North West","South East","South South","South West"]
    private var filtered: [NigeriaState] {
        NigeriaData.states.filter {
            (zone == "All" || $0.zone == zone) &&
            (search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) ||
             $0.capital.localizedCaseInsensitiveContains(search))
        }
    }
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label("Abuja — Federal Capital Territory", systemImage: "building.2.fill")
                    Text("FCT is separate from the 36 states.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Section("Geopolitical zones") {
                    Picker("Zone", selection: $zone) {
                        ForEach(zones, id: \.self) { Text($0).tag($0) }
                    }
                }
                Section("36 states and capitals") {
                    ForEach(filtered) { state in
                        VStack(alignment: .leading, spacing: 3) {
                            HStack {
                                Text(state.name).font(.headline)
                                Spacer()
                                if state.name == "Lagos" {
                                    Text("FIRST PLAYABLE").font(.system(size: 9, weight: .black))
                                        .padding(5).background(.green.opacity(0.2), in: Capsule())
                                }
                            }
                            Text("\(state.capital) · \(state.zone)")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 3)
                    }
                }
            }
            .navigationTitle("Nigeria World")
            .searchable(text: $search, prompt: "Search state or capital")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Close") { dismiss() } } }
        }
    }
}

struct LagosGameView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var moveX: Float = 0
    @State private var moveZ: Float = 0
    @State private var scene = SCNScene()
    @State private var ready = false

    var body: some View {
        ZStack(alignment: .bottom) {
            SceneView(scene: scene, pointOfView: nil, options: [.allowsCameraControl, .rendersContinuously])
                .ignoresSafeArea()
                .onAppear { if !ready { buildScene(); ready = true } }
            VStack {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left").padding(12)
                            .background(.black.opacity(0.55), in: Circle())
                    }
                    Spacer()
                    Text("LAGOS • FREE ROAM").font(.caption.bold()).tracking(1)
                        .padding(12).background(.black.opacity(0.55), in: Capsule())
                }
                Spacer()
                HStack(alignment: .bottom) {
                    VStack(spacing: 8) {
                        control("arrow.up", x: 0, z: -1)
                        HStack(spacing: 8) {
                            control("arrow.left", x: -1, z: 0)
                            control("arrow.down", x: 0, z: 1)
                            control("arrow.right", x: 1, z: 0)
                        }
                    }
                    Spacer()
                    Text("Prototype controls\nTouch arrows to move")
                        .font(.caption2).multilineTextAlignment(.trailing)
                        .padding(10).background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))
                }
                .padding()
            }
            .foregroundStyle(.white)
        }
        .statusBarHidden()
    }

    private func control(_ symbol: String, x: Float, z: Float) -> some View {
        Button {
            moveX += x * 1.2
            moveZ += z * 1.2
            let player = scene.rootNode.childNode(withName: "player", recursively: true)
            SCNTransaction.begin()
            SCNTransaction.animationDuration = 0.18
            player?.position = SCNVector3(moveX, 0.9, moveZ)
            player?.look(at: SCNVector3(moveX - x, 0.9, moveZ - z))
            SCNTransaction.commit()
        } label: {
            Image(systemName: symbol).font(.headline.bold())
                .frame(width: 48, height: 48)
                .background(.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func buildScene() {
        scene.background.contents = UIColor(red: 0.48, green: 0.70, blue: 0.88, alpha: 1)
        scene.lightingEnvironment.intensity = 1
        let root = scene.rootNode

        let ground = SCNNode(geometry: SCNBox(width: 100, height: 0.2, length: 100, chamferRadius: 0))
        ground.position = SCNVector3(0, -0.12, 0)
        ground.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.18, green: 0.28, blue: 0.20, alpha: 1)
        root.addChildNode(ground)

        let road = SCNNode(geometry: SCNBox(width: 12, height: 0.08, length: 100, chamferRadius: 0))
        road.position = SCNVector3(0, 0.01, 0)
        road.geometry?.firstMaterial?.diffuse.contents = UIColor.darkGray
        root.addChildNode(road)

        for z in stride(from: -42.0, through: 42.0, by: 8.0) {
            let line = SCNNode(geometry: SCNBox(width: 0.18, height: 0.03, length: 3.0, chamferRadius: 0))
            line.position = SCNVector3(0, 0.07, z)
            line.geometry?.firstMaterial?.diffuse.contents = UIColor.systemYellow
            root.addChildNode(line)
        }

        for i in 0..<26 {
            let side: Float = i % 2 == 0 ? -1 : 1
            let row = Float(i / 2)
            let height = Float(3 + (i % 5) * 2)
            let width = Float(4 + (i % 3))
            let building = SCNNode(geometry: SCNBox(width: CGFloat(width), height: CGFloat(height),
                                                     length: 5, chamferRadius: 0.12))
            building.position = SCNVector3(side * (10 + Float(i % 3) * 3), height / 2, -42 + row * 7)
            building.geometry?.firstMaterial?.diffuse.contents = [
                UIColor(red:0.68,green:0.55,blue:0.39,alpha:1),
                UIColor(red:0.48,green:0.53,blue:0.56,alpha:1),
                UIColor(red:0.72,green:0.69,blue:0.58,alpha:1)
            ][i % 3]
            root.addChildNode(building)
        }

        let player = SCNNode(geometry: SCNCapsule(capRadius: 0.38, height: 1.8))
        player.name = "player"
        player.position = SCNVector3(0, 0.9, 8)
        player.geometry?.firstMaterial?.diffuse.contents = UIColor.systemGreen
        root.addChildNode(player)

        let camera = SCNNode()
        camera.camera = SCNCamera()
        camera.position = SCNVector3(0, 8, 15)
        camera.eulerAngles = SCNVector3(-0.35, 0, 0)
        root.addChildNode(camera)
        let light = SCNNode()
        light.light = SCNLight()
        light.light?.type = .omni
        light.position = SCNVector3(0, 25, 10)
        root.addChildNode(light)
    }
}
