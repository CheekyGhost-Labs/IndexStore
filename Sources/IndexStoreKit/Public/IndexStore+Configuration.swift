//
//  Configuration.swift
//  IndexStore
//
//  Copyright (c) CheekyGhost Labs 2023. All Rights Reserved.
//

import Foundation

public extension IndexStore {
    /// Struct holding configuration values that can override any resolvable defaults.
    struct Configuration: Equatable, Decodable {
        // MARK: - Supplementary

        typealias XcodeDetails = (path: String, version: String)

        // MARK: - Properties

        /// The  root project directory path.
        public let projectDirectory: String

        /// The project index storePath path.
        public let indexStorePath: String

        /// The project index database path.
        public let indexDatabasePath: String

        /// The path to the libIndexStore dylib.
        public let libIndexStorePath: String

        /// Internal flag indicating whether or not the process is running with an `XCTestConfigurationFilePath`.
        /// **Note: ** This is derived from the active `ProcessInfo`. It does not support overriding at the moment.
        public let isRunningUnitTests: Bool

        /// Whether the underlying IndexStoreDB instance should watch for out-of-date file changes.
        ///
        /// When `true`, the index store will detect units whose source files have been modified since
        /// the last indexing pass and report them via ``IndexStoreDelegate/indexStore(_:didDetectOutOfDateUnit:)``.
        ///
        /// Defaults to `true`.
        public let enableOutOfDateFileWatching: Bool
        
        /// Whether the underlying `IndexStoreDB` instance should listen to unit events.
        ///
        /// When `true`, the index store actively monitors the index store directory for new or
        /// updated compilation units (`.o` files and their associated index data) and automatically
        /// incorporates changes into the index database. This enables real-time index updates as
        /// source files are compiled, without needing to manually call ``Workspace/pollForChangesAndWait(isInitialScan:)``.
        ///
        /// When `false`, the index store will **not** automatically detect or process unit changes.
        /// You must explicitly call ``Workspace/pollForChangesAndWait(isInitialScan:)`` to refresh
        /// the index with any new data. This is primarily useful during unit testing, where
        /// deterministic control over index state is needed.
        ///
        /// - Note: Only `true` is supported outside unit tests. This value will be as provided, or the default `true`.
        /// However, if ``isRunningUnitTests`` is `true` it will not be honored internally on the IndexStoreDB instance.
        ///
        ///   - Note: Defaults to true
        public let listenToUnitEvents: Bool

        // MARK: - Codable

        enum CodingKeys: CodingKey {
            case projectDirectory
            case indexStorePath
            case indexDatabasePath
            case libIndexStorePath
            case enableOutOfDateFileWatching
            case listenToUnitEvents
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            projectDirectory = try container.decode(String.self, forKey: .projectDirectory)
            // Optionals
            let storePath = try container.decodeIfPresent(String.self, forKey: .indexStorePath)
            let databasePath = try container.decodeIfPresent(String.self, forKey: .indexDatabasePath)
            let libIndexPath = try container.decodeIfPresent(String.self, forKey: .libIndexStorePath)
            let listenToEvents = try container.decodeIfPresent(Bool.self, forKey: .listenToUnitEvents)
            // Assign using provided as defaults
            let xcodeDetails = try Self.resolveXcodeDetails()
            indexDatabasePath = Self.resolveIndexDatabasePath(provided: databasePath)
            indexStorePath = try Self.resolveIndexStorePath(provided: storePath, xcodeDetails: xcodeDetails)
            libIndexStorePath = try Self.resolveLibIndexStorePath(provided: libIndexPath, xcodeDetails: xcodeDetails)
            isRunningUnitTests = Self.resolveIsRunningTests()
            enableOutOfDateFileWatching = try container.decodeIfPresent(Bool.self, forKey: .enableOutOfDateFileWatching) ?? true
            listenToUnitEvents = listenToEvents ?? true // Defaults to true
        }

        /// Will attempt to decode a configuration instance from the file at the given path.
        /// - Parameter path: The path of the file to decode from.
        /// - Returns: `Configuration`
        public static func fromJson(at path: String) throws -> Configuration {
            let configUrl = URL(fileURLWithPath: path)
            let data = try Data(contentsOf: configUrl)
            return try JSONDecoder().decode(Configuration.self, from: data)
        }

        // MARK: - Lifecycle

        /// Will initialize a new configuration instance with the given details.
        /// - Parameters:
        ///   - projectDirectory: The root project directory the kit will be working in. This is used when looking up symbols by source file path.
        ///   - indexStorePath: The project index store directory path. A default path derived from the build directory will by assigned if left as `nil`.
        ///   - indexDatabasePath: The project index database path. A default path within the temporary directory will be assigned if left as `nil`.
        ///   - libIndexStorePath: The path to the libIndexStore dylib. `xcode-select -p` command will be used to build the path if left as `nil`.
        ///   - enableOutOfDateFileWatching: Whether to enable out-of-date file watching on the underlying IndexStoreDB. Defaults to `true`.
        ///   - listenToUnitEvents: Whether the underlying `IndexStoreDB` instance should listen to unit events. Defaults to `true`.
        public init(
            projectDirectory: String,
            indexStorePath: String? = nil,
            indexDatabasePath: String? = nil,
            libIndexStorePath: String? = nil,
            enableOutOfDateFileWatching: Bool = true,
            listenToUnitEvents: Bool = true
        ) throws {
            let xcodeDetails = try Self.resolveXcodeDetails()
            self.projectDirectory = projectDirectory
            self.indexDatabasePath = Self.resolveIndexDatabasePath(provided: indexDatabasePath)
            self.libIndexStorePath = try Self.resolveLibIndexStorePath(provided: libIndexStorePath, xcodeDetails: xcodeDetails)
            self.indexStorePath = try Self.resolveIndexStorePath(provided: indexStorePath, xcodeDetails: xcodeDetails)
            isRunningUnitTests = Self.resolveIsRunningTests()
            self.enableOutOfDateFileWatching = enableOutOfDateFileWatching
            self.listenToUnitEvents = listenToUnitEvents
        }

        /// Internal init for testing purposes (allows mutating the `isRunningUnitTests`)
        init(
            projectDirectory: String,
            indexStorePath: String? = nil,
            indexDatabasePath: String? = nil,
            libIndexStorePath: String? = nil,
            enableOutOfDateFileWatching: Bool = true,
            listenToUnitEvents: Bool,
            isRunningUnitTests: Bool? = nil
        ) throws {
            let xcodeDetails = try Self.resolveXcodeDetails()
            self.projectDirectory = projectDirectory
            self.indexDatabasePath = Self.resolveIndexDatabasePath(provided: indexDatabasePath)
            self.libIndexStorePath = try Self.resolveLibIndexStorePath(provided: libIndexStorePath, xcodeDetails: xcodeDetails)
            self.indexStorePath = try Self.resolveIndexStorePath(provided: indexStorePath, xcodeDetails: xcodeDetails)
            self.isRunningUnitTests = isRunningUnitTests ?? Self.resolveIsRunningTests()
            self.enableOutOfDateFileWatching = enableOutOfDateFileWatching
            self.listenToUnitEvents = listenToUnitEvents
        }

        // MARK: Defaults Helpers

        /// Will return the provided value if not `nil`, otherwise will return a path within the temporary directory.
        /// - Parameter provided: The provided value to assess.
        /// - Returns: `String`
        static func resolveIndexDatabasePath(provided: String?) -> String {
            if let provided = provided { return provided }
            return "\(NSTemporaryDirectory())index_\(getpid())"
        }

        /// Will return the provided value if not `nil`, otherwise will return a path within the temporary directory.
        /// - Parameter provided: The provided value to assess.
        /// - Returns: `String`
        static func resolveIsRunningTests() -> Bool {
            let processInfo = ProcessInfo()
            return EnvironmentKeys.testRunIndicators.contains(where: processInfo.environment.keys.contains)
        }

        /// Will return the provided value if not `nil`, otherwise will return the ideal build products value from the provided process info instance.
        /// - Parameter provided: The provided value to assess.
        /// - Returns: `String`
        static func resolveIndexStorePath(provided: String?, xcodeDetails: XcodeDetails) throws -> String {
            if let provided = provided { return provided }
            // Resolve index store db path from active process
            let processInfo = ProcessInfo()
            let isXcode = processInfo.environment.keys.contains(EnvironmentKeys.xcodeBuiltProducts)
            if isXcode {
                return try xcodeIndexStorePath(processInfo: processInfo, xcodeDetails: xcodeDetails)
            }
            return try swiftIndexStorePath(processInfo: processInfo)
        }

        /// Will return the ideal xcode build products value from the provided process info instance.
        /// - Parameter processInfo: The current process info.
        /// - Returns: `String`
        static func xcodeIndexStorePath(processInfo: ProcessInfo, xcodeDetails: XcodeDetails) throws -> String {
            let buildRoot = try processInfo.environmentVariable(name: EnvironmentKeys.xcodeBuiltProducts)
            let derivedDataFolder = URL(filePath: buildRoot).standardized
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .deletingLastPathComponent()
            let indexDirectory = xcodeDetails.version.starts(with: "13") ? "Index" : "Index.noindex"
            let dataStorePath = "\(indexDirectory)/DataStore"
            let candidate = derivedDataFolder.appending(path: dataStorePath)
            if containsIndexUnits(candidate) {
                return candidate.path(percentEncoded: false)
            }
            // Xcode can place build products and the index in separate DerivedData folders that share the same
            // workspace hash (e.g. `IndexStore-<hash>` and `IndexStoreKit-<hash>` when a package's name differs from its
            // directory name). Fall back to the most recently updated sibling that contains index units.
            let sibling = siblingDerivedDataFolders(of: derivedDataFolder)
                .map { $0.appending(path: dataStorePath) }
                .filter(containsIndexUnits)
                .max { unitsModificationDate($0) < unitsModificationDate($1) }
            return (sibling ?? candidate).path(percentEncoded: false)
        }

        /// Will return any DerivedData folders sharing the same workspace hash suffix as the given folder.
        /// - Parameter derivedDataFolder: The DerivedData folder, named `<name>-<hash>`.
        /// - Returns: `[URL]`
        static func siblingDerivedDataFolders(of derivedDataFolder: URL) -> [URL] {
            let folderName = derivedDataFolder.lastPathComponent
            guard let separator = folderName.lastIndex(of: "-") else { return [] }
            let hashSuffix = folderName[separator...]
            let parent = derivedDataFolder.deletingLastPathComponent()
            let contents = (try? FileManager.default.contentsOfDirectory(at: parent, includingPropertiesForKeys: nil)) ?? []
            return contents.filter {
                $0.lastPathComponent != folderName && $0.lastPathComponent.hasSuffix(hashSuffix)
            }
        }

        /// Will return `true` when the given index store path contains index units.
        /// - Parameter indexStorePath: The index store path to assess.
        /// - Returns: `Bool`
        static func containsIndexUnits(_ indexStorePath: URL) -> Bool {
            let unitsPath = indexStorePath.appending(path: "v5/units").path(percentEncoded: false)
            let units = (try? FileManager.default.contentsOfDirectory(atPath: unitsPath)) ?? []
            return !units.isEmpty
        }

        /// Will return the modification date of the units directory within the given index store path.
        /// - Parameter indexStorePath: The index store path to assess.
        /// - Returns: `Date`
        static func unitsModificationDate(_ indexStorePath: URL) -> Date {
            let unitsPath = indexStorePath.appending(path: "v5/units").path(percentEncoded: false)
            let attributes = try? FileManager.default.attributesOfItem(atPath: unitsPath)
            return attributes?[.modificationDate] as? Date ?? .distantPast
        }

        /// Will return the ideal value from the provided process info instance.
        /// - Parameter processInfo: The current process info.
        /// - Returns: `String`
        static func swiftIndexStorePath(processInfo: ProcessInfo) throws -> String {
            let projectDirectory = try processInfo.environmentVariable(name: EnvironmentKeys.PWD)
            let buildDirectory = URL(filePath: projectDirectory).appending(path: ".build")
            // The swift-build build system (Swift 6.4+) writes the index store to `.build/out`, while the native build
            // system writes it to `.build/debug/index/store`. Prefer whichever contains index units.
            let candidates = [
                buildDirectory.appending(path: "out"),
                buildDirectory.appending(path: "debug/index/store"),
            ]
            let resolved = candidates.first(where: containsIndexUnits) ?? candidates[1]
            return resolved.standardized.path(percentEncoded: false)
        }

        /// Will return the provided value if not `nil`, otherwise will run the `xcode-select -p` command to get the xcode path.
        /// - Parameter provided: The provided value to assess
        /// - Returns: `String`
        static func resolveLibIndexStorePath(provided: String?, xcodeDetails: XcodeDetails) throws -> String {
            guard let provided = provided else {
                return "\(xcodeDetails.path)/Toolchains/XcodeDefault.xctoolchain/usr/lib/libIndexStore.dylib"
            }
            return provided
        }

        static func resolveXcodeDetails() throws -> XcodeDetails {
            let path = try shell("xcode-select -p")
            let contentsDir = URL(fileURLWithPath: path).deletingLastPathComponent()
            let version = try shell("/usr/libexec/PlistBuddy -c \"Print CFBundleShortVersionString\" \(contentsDir.path)/Info.plist")
            return (path, version)
        }
    }
}
