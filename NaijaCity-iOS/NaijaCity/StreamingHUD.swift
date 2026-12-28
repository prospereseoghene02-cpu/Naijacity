import SwiftUI

struct StreamingDebugHUD: View {
    let loadedSectors: [String]
    let installedBytes: Int64
    var activeTraffic: Int = 0
    var physicsTraffic: Int = 0
    var targetBytes: Int64 = 16 * 1024 * 1024 * 1024

    private var safeInstalledBytes: Int64 {
        max(0, installedBytes)
    }

    private var progress: Double {
        guard targetBytes > 0 else { return 0 }
        return min(1, Double(safeInstalledBytes) / Double(targetBytes))
    }

    private var formattedInstalledBytes: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: safeInstalledBytes)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("SECTORS  \(loadedSectors.isEmpty ? "none" : loadedSectors.joined(separator: ", "))")
                .font(.caption2.monospaced().weight(.bold))
                .foregroundStyle(.cyan)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text("TRAFFIC  \(activeTraffic) ACTIVE · \(physicsTraffic) PHYSICS")
                .font(.caption2.monospaced())
                .foregroundStyle(.white.opacity(0.92))

            Text("PACKS  \(formattedInstalledBytes) / 16.0 GB")
                .font(.caption2.monospaced())
                .foregroundStyle(.white.opacity(0.92))

            ProgressView(value: progress)
                .tint(.cyan)
                .frame(width: 190)
                .accessibilityLabel("Installed content-pack storage")
                .accessibilityValue("\(Int(progress * 100)) percent of the 16 gigabyte planning budget")
        }
        .padding(9)
        .background(.black.opacity(0.58), in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(.white.opacity(0.13)))
    }
}
