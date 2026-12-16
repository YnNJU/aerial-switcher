import Foundation

/// Locations of the macOS wallpaper files this app reads and writes.
/// Injectable so tests can point everything at a temporary directory.
public struct Paths: Sendable {
    /// The Aerial manifest bundled inside macOS (read directly on macOS 27+,
    /// where macOS no longer writes a copy to the user's Application Support).
    public static let bundledManifest = URL(
        fileURLWithPath: "/System/Library/ExtensionKit/Extensions/WallpaperAerialsExtension.appex/Contents/Resources/entries.json"
    )

    public var manifests: [URL]
    public var store: URL
    public var videos: URL
    public var appSupport: URL

    public init(manifests: [URL], store: URL, videos: URL, appSupport: URL) {
        self.manifests = manifests
        self.store = store
        self.videos = videos
        self.appSupport = appSupport
    }

    public init(home: URL, bundledManifest: URL? = nil) {
        let wallpaper = home.appendingPathComponent("Library/Application Support/com.apple.wallpaper")
        self.init(
            manifests: [wallpaper.appendingPathComponent("aerials/manifest/entries.json")] + (bundledManifest.map { [$0] } ?? []),
            store: wallpaper.appendingPathComponent("Store/Index.plist"),
            videos: wallpaper.appendingPathComponent("aerials/videos"),
            appSupport: home.appendingPathComponent("Library/Application Support/AerialSwitcher")
        )
    }

    public static let live = Paths(
        home: FileManager.default.homeDirectoryForCurrentUser,
        bundledManifest: bundledManifest
    )

    public var config: URL { appSupport.appendingPathComponent("config.json") }
    public var storeBackup: URL { appSupport.appendingPathComponent("Index.original.plist") }
    /// The Aerial this app last put on screen, to tell its own change from the user's.
    public var lastSet: URL { appSupport.appendingPathComponent("LastSet.txt") }
    /// Videos being downloaded, moved into `videos` once complete.
    public var partialDownloads: URL { appSupport.appendingPathComponent("Downloads") }
}

public struct AerialError: LocalizedError, Equatable {
    public let message: String
    public init(_ message: String) { self.message = message }
    public var errorDescription: String? { message }
}
