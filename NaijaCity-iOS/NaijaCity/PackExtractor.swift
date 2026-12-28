import Foundation
import CryptoKit

struct PackFileEntry: Codable, Sendable {
    let relativePath: String
    let remoteURL: URL
    let expectedBytes: Int64
    let sha256: String?

    init(
        relativePath: String,
        remoteURL: URL,
        expectedBytes: Int64,
        sha256: String? = nil
    ) {
        self.relativePath = relativePath
        self.remoteURL = remoteURL
        self.expectedBytes = expectedBytes
        self.sha256 = sha256
    }
}

struct PackManifest: Codable, Sendable {
    let packID: String
    let version: Int
    let files: [PackFileEntry]
}

enum PackManifestError: LocalizedError {
    case emptyManifest
    case invalidRelativePath(String)
    case insecureURL(String)
    case badHTTPResponse(String)
    case httpStatus(String, Int)
    case fileSizeMismatch(String, expected: Int64, actual: Int64)
    case checksumMismatch(String)
    case duplicatePath(String)

    var errorDescription: String? {
        switch self {
        case .emptyManifest:
            return "The content manifest contains no files."
        case .invalidRelativePath(let path):
            return "The manifest contains an unsafe relative path: \(path)"
        case .insecureURL(let path):
            return "The file URL must use HTTPS: \(path)"
        case .badHTTPResponse(let path):
            return "The server returned an invalid response for \(path)."
        case .httpStatus(let path, let status):
            return "The server returned HTTP \(status) for \(path)."
        case .fileSizeMismatch(let path, let expected, let actual):
            return "File \(path) is \(actual) bytes; expected \(expected) bytes."
        case .checksumMismatch(let path):
            return "SHA-256 verification failed for \(path)."
        case .duplicatePath(let path):
            return "The manifest lists the same destination more than once: \(path)"
        }
    }
}

/// Installs individual files listed in a manifest. This is not a ZIP extractor;
/// the manifest points to each .scn, .usdz, texture, audio or other file directly.
extension ContentPackManager {
    func installManifest(
        _ manifest: PackManifest,
        onProgress: @escaping @Sendable (Double, Int64) -> Void = { _, _ in }
    ) async throws {
        guard !manifest.files.isEmpty else {
            throw PackManifestError.emptyManifest
        }

        // Validate the pack ID through the manager before touching any paths.
        let finalPackDirectory = try localPackURL(for: manifest.packID)
        let parentDirectory = finalPackDirectory.deletingLastPathComponent()
        let stagingDirectory = parentDirectory.appendingPathComponent(
            ".\(manifest.packID).manifest-staging-\(UUID().uuidString)",
            isDirectory: true
        )
        let backupDirectory = parentDirectory.appendingPathComponent(
            ".\(manifest.packID).manifest-backup-\(UUID().uuidString)",
            isDirectory: true
        )

        var seenPaths = Set<String>()
        for entry in manifest.files {
            _ = try PackManifestPath.components(for: entry.relativePath)
            guard entry.relativePath != "installed-manifest.json" else {
                throw PackManifestError.invalidRelativePath(entry.relativePath)
            }
            guard seenPaths.insert(entry.relativePath).inserted else {
                throw PackManifestError.duplicatePath(entry.relativePath)
            }
            guard entry.remoteURL.scheme?.lowercased() == "https" else {
                throw PackManifestError.insecureURL(entry.relativePath)
            }
            guard entry.expectedBytes >= 0 else {
                throw PackManifestError.fileSizeMismatch(
                    entry.relativePath,
                    expected: 0,
                    actual: entry.expectedBytes
                )
            }
        }

        let fileManager = FileManager.default
        try fileManager.createDirectory(
            at: stagingDirectory,
            withIntermediateDirectories: true
        )

        var totalExpected: Int64 = 0
        for entry in manifest.files {
            let addition = totalExpected.addingReportingOverflow(max(0, entry.expectedBytes))
            guard !addition.overflow else {
                throw PackManifestError.fileSizeMismatch(
                    entry.relativePath,
                    expected: Int64.max,
                    actual: entry.expectedBytes
                )
            }
            totalExpected = addition.partialValue
        }
        var installedBytes: Int64 = 0

        do {
            for entry in manifest.files {
                let components = try PackManifestPath.components(for: entry.relativePath)
                let destination = components.reduce(stagingDirectory) {
                    $0.appendingPathComponent($1, isDirectory: false)
                }

                try fileManager.createDirectory(
                    at: destination.deletingLastPathComponent(),
                    withIntermediateDirectories: true
                )

                let (temporaryURL, response) = try await URLSession.shared.download(
                    from: entry.remoteURL
                )

                guard let http = response as? HTTPURLResponse else {
                    throw PackManifestError.badHTTPResponse(entry.relativePath)
                }
                guard (200...299).contains(http.statusCode) else {
                    throw PackManifestError.httpStatus(entry.relativePath, http.statusCode)
                }

                let fileValues = try temporaryURL.resourceValues(forKeys: [.fileSizeKey])
                let actualBytes = Int64(fileValues.fileSize ?? 0)
                if entry.expectedBytes > 0 && actualBytes != entry.expectedBytes {
                    throw PackManifestError.fileSizeMismatch(
                        entry.relativePath,
                        expected: entry.expectedBytes,
                        actual: actualBytes
                    )
                }

                if let expectedHash = entry.sha256?.lowercased(), !expectedHash.isEmpty {
                    let actualHash = try PackManifestChecksum.sha256(of: temporaryURL)
                    guard actualHash == expectedHash else {
                        throw PackManifestError.checksumMismatch(entry.relativePath)
                    }
                }

                try fileManager.moveItem(at: temporaryURL, to: destination)
                installedBytes += actualBytes
                let fraction = totalExpected > 0
                    ? min(0.99, Double(installedBytes) / Double(totalExpected))
                    : 0
                onProgress(fraction, installedBytes)
            }

            let versionData = try JSONSerialization.data(
                withJSONObject: [
                    "packID": manifest.packID,
                    "version": manifest.version,
                    "installedAt": ISO8601DateFormatter().string(from: Date())
                ],
                options: [.prettyPrinted, .sortedKeys]
            )
            try versionData.write(
                to: stagingDirectory.appendingPathComponent("installed-manifest.json"),
                options: .atomic
            )

            let hadPreviousPack = fileManager.fileExists(atPath: finalPackDirectory.path)
            if hadPreviousPack {
                try fileManager.moveItem(at: finalPackDirectory, to: backupDirectory)
            }

            do {
                try fileManager.moveItem(at: stagingDirectory, to: finalPackDirectory)
                if hadPreviousPack {
                    try? fileManager.removeItem(at: backupDirectory)
                }
            } catch {
                if hadPreviousPack,
                   fileManager.fileExists(atPath: backupDirectory.path),
                   !fileManager.fileExists(atPath: finalPackDirectory.path) {
                    try? fileManager.moveItem(at: backupDirectory, to: finalPackDirectory)
                }
                throw error
            }

            onProgress(1, installedBytes)
        } catch {
            try? fileManager.removeItem(at: stagingDirectory)
            throw error
        }
    }
}

private enum PackManifestPath {
    static func components(for path: String) throws -> [String] {
        let normalized = path.replacingOccurrences(of: "\\", with: "/")
        let components = normalized
            .split(separator: "/", omittingEmptySubsequences: false)
            .map(String.init)

        let isSafe = !normalized.isEmpty
            && !normalized.hasPrefix("/")
            && !normalized.hasPrefix("\\")
            && components.allSatisfy {
                !$0.isEmpty
                    && $0 != "."
                    && $0 != ".."
                    && !$0.contains(":")
            }

        guard isSafe else {
            throw PackManifestError.invalidRelativePath(path)
        }
        return components
    }
}

private enum PackManifestChecksum {
    static func sha256(of fileURL: URL) throws -> String {
        let handle = try FileHandle(forReadingFrom: fileURL)
        defer { try? handle.close() }

        var hasher = SHA256()
        while let data = try handle.read(upToCount: 1_048_576), !data.isEmpty {
            hasher.update(data: data)
        }

        return hasher.finalize()
            .map { String(format: "%02x", $0) }
            .joined()
    }
}
