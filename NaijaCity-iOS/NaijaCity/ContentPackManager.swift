import Foundation
import CryptoKit

struct ContentPack: Identifiable, Codable, Sendable {
    let id: String
    let title: String
    let expectedBytes: Int64
    let remoteURL: URL
    let sha256: String?

    init(
        id: String,
        title: String,
        expectedBytes: Int64,
        remoteURL: URL,
        sha256: String? = nil
    ) {
        self.id = id
        self.title = title
        self.expectedBytes = expectedBytes
        self.remoteURL = remoteURL
        self.sha256 = sha256
    }
}

enum ContentPackError: LocalizedError {
    case invalidIdentifier
    case insecureURL
    case badHTTPResponse
    case httpStatus(Int)
    case sizeMismatch(expected: Int64, actual: Int64)
    case checksumMismatch
    case archiveMissing

    var errorDescription: String? {
        switch self {
        case .invalidIdentifier:
            return "The content-pack ID may contain only letters, numbers, hyphens and underscores."
        case .insecureURL:
            return "Content packs must be downloaded over HTTPS."
        case .badHTTPResponse:
            return "The content server returned an invalid response."
        case .httpStatus(let status):
            return "The content server returned HTTP status \(status)."
        case .sizeMismatch(let expected, let actual):
            return "The downloaded pack size was \(actual) bytes; expected \(expected) bytes."
        case .checksumMismatch:
            return "The downloaded content pack failed its SHA-256 verification."
        case .archiveMissing:
            return "The downloaded content archive could not be found."
        }
    }
}

/// Downloads optional content archives into Application Support.
/// This stores and verifies ZIP archives; archive extraction and asset registration
/// are intentionally separate steps handled by the game-content loader.
actor ContentPackManager {
    private let fileManager: FileManager
    private let rootDirectory: URL

    init(fileManager: FileManager = .default) throws {
        self.fileManager = fileManager
        let base = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        rootDirectory = base.appendingPathComponent("GamePacks", isDirectory: true)
        try fileManager.createDirectory(
            at: rootDirectory,
            withIntermediateDirectories: true
        )
    }

    func localPackURL(for packID: String) throws -> URL {
        try validateIdentifier(packID)
        return rootDirectory.appendingPathComponent(packID, isDirectory: true)
    }

    /// Root directory used by the sector streamer to resolve installed pack folders.
    func rootDirectoryURL() -> URL {
        rootDirectory
    }

    func totalInstalledBytes() throws -> Int64 {
        guard let enumerator = fileManager.enumerator(
            at: rootDirectory,
            includingPropertiesForKeys: [.fileSizeKey],
            options: [.skipsHiddenFiles]
        ) else {
            return 0
        }

        var total: Int64 = 0
        for case let fileURL as URL in enumerator {
            let values = try fileURL.resourceValues(forKeys: [.fileSizeKey])
            if let size = values.fileSize {
                total += Int64(size)
            }
        }
        return total
    }

    /// Downloads one ZIP archive, validates its HTTP status and expected byte count,
    /// optionally verifies SHA-256, and then moves it into its final pack folder.
    ///
    /// URLSession's download API reports completion rather than incremental byte
    /// progress here, so onProgress is 0 at start and 1 after successful installation.
    func downloadPack(
        _ pack: ContentPack,
        onProgress: @Sendable (Double) -> Void = { _ in }
    ) async throws -> URL {
        try validateIdentifier(pack.id)

        guard pack.remoteURL.scheme?.lowercased() == "https" else {
            throw ContentPackError.insecureURL
        }
        guard pack.expectedBytes >= 0 else {
            throw ContentPackError.sizeMismatch(expected: 0, actual: pack.expectedBytes)
        }

        onProgress(0)

        let (downloadURL, response) = try await URLSession.shared.download(from: pack.remoteURL)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ContentPackError.badHTTPResponse
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            throw ContentPackError.httpStatus(httpResponse.statusCode)
        }

        let values = try downloadURL.resourceValues(forKeys: [.fileSizeKey])
        let actualBytes = Int64(values.fileSize ?? 0)

        if pack.expectedBytes > 0 && actualBytes != pack.expectedBytes {
            throw ContentPackError.sizeMismatch(
                expected: pack.expectedBytes,
                actual: actualBytes
            )
        }

        if let expectedHash = pack.sha256?.lowercased(), !expectedHash.isEmpty {
            let actualHash = try Self.sha256(of: downloadURL)
            guard actualHash == expectedHash else {
                throw ContentPackError.checksumMismatch
            }
        }

        let packDirectory = try localPackURL(for: pack.id)
        let stagingDirectory = rootDirectory.appendingPathComponent(
            ".\(pack.id).staging-\(UUID().uuidString)",
            isDirectory: true
        )
        let stagedArchive = stagingDirectory.appendingPathComponent("pack.zip")
        let finalArchive = packDirectory.appendingPathComponent("pack.zip")

        do {
            try fileManager.createDirectory(
                at: stagingDirectory,
                withIntermediateDirectories: true
            )
            try fileManager.copyItem(at: downloadURL, to: stagedArchive)

            // Replace the previous pack only after the new download has validated.
            let backupDirectory = rootDirectory.appendingPathComponent(
                ".\(pack.id).backup-\(UUID().uuidString)",
                isDirectory: true
            )
            let hadPreviousPack = fileManager.fileExists(atPath: packDirectory.path)

            if hadPreviousPack {
                try fileManager.moveItem(at: packDirectory, to: backupDirectory)
            }

            do {
                try fileManager.moveItem(at: stagingDirectory, to: packDirectory)
                if hadPreviousPack {
                    try? fileManager.removeItem(at: backupDirectory)
                }
            } catch {
                if hadPreviousPack,
                   fileManager.fileExists(atPath: backupDirectory.path),
                   !fileManager.fileExists(atPath: packDirectory.path) {
                    try? fileManager.moveItem(at: backupDirectory, to: packDirectory)
                }
                throw error
            }
        } catch {
            try? fileManager.removeItem(at: stagingDirectory)
            throw error
        }

        guard fileManager.fileExists(atPath: finalArchive.path) else {
            throw ContentPackError.archiveMissing
        }

        onProgress(1)
        return finalArchive
    }

    func removePack(_ packID: String) throws {
        let directory = try localPackURL(for: packID)
        guard fileManager.fileExists(atPath: directory.path) else { return }
        try fileManager.removeItem(at: directory)
    }

    private func validateIdentifier(_ identifier: String) throws {
        guard !identifier.isEmpty,
              identifier.count <= 80,
              identifier.unicodeScalars.allSatisfy({
                  CharacterSet.alphanumerics.contains($0) || $0 == "-" || $0 == "_"
              }) else {
            throw ContentPackError.invalidIdentifier
        }
    }

    private static func sha256(of fileURL: URL) throws -> String {
        let handle = try FileHandle(forReadingFrom: fileURL)
        defer { try? handle.close() }

        var hasher = SHA256()
        while let chunk = try handle.read(upToCount: 1_048_576), !chunk.isEmpty {
            hasher.update(data: chunk)
        }

        return hasher.finalize()
            .map { String(format: "%02x", $0) }
            .joined()
    }
}
