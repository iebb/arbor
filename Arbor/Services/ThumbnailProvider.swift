import AppKit
import QuickLookThumbnailing
import UniformTypeIdentifiers

/// Generates Quick Look thumbnails for the larger icon views (photos, videos, PDFs).
///
/// The cache is capped by memory, a request can be cancelled when its cell scrolls away, and a
/// thumbnail already being made isn't requested twice, so fast-scrolling a folder of 10,000 photos
/// doesn't queue 10,000 jobs or keep every result in memory.
final class ThumbnailProvider {
    static let shared = ThumbnailProvider()
    private let cache: NSCache<NSString, NSImage> = {
        let cache = NSCache<NSString, NSImage>()
        cache.totalCostLimit = 256 * 1024 * 1024
        return cache
    }()
    private let badgeCache = NSCache<NSString, NSImage>()
    /// Requests in flight, by cache key, with everyone waiting for the result.
    private var inFlight: [NSString: (request: QLThumbnailGenerator.Request, waiters: [Int: (NSImage) -> Void])] = [:]
    private var nextWaiter = 0
    /// Cache keys made for each file (every size), so `forget(_:)` can drop them. Main thread only.
    private var keysByPath: [String: Set<NSString>] = [:]

    /// Identifies one caller's interest in a thumbnail, for `cancel(_:)`.
    struct Ticket {
        fileprivate let key: NSString
        fileprivate let waiter: Int
    }

    static func wantsThumbnail(_ item: FileItem) -> Bool {
        guard !item.isFolder, let type = item.contentType else { return false }
        return type.conforms(to: .image) || type.conforms(to: .movie) || type.conforms(to: .pdf)
    }

    private func key(_ url: URL, _ size: CGFloat) -> NSString { "\(url.path)#\(Int(size))" as NSString }

    func cachedThumbnail(for url: URL, size: CGFloat) -> NSImage? {
        cache.object(forKey: key(url, size))
    }

    /// The icon of the app that opens this type, drawn on thumbnails. Cached per type.
    func appBadge(for type: UTType?) -> NSImage? {
        guard let type else { return nil }
        let key = type.identifier as NSString
        if let cached = badgeCache.object(forKey: key) { return cached }
        guard let app = NSWorkspace.shared.urlForApplication(toOpen: type) else { return nil }
        let icon = NSWorkspace.shared.icon(forFile: app.path)
        badgeCache.setObject(icon, forKey: key)
        return icon
    }

    /// Main thread only. `completion` runs on the main thread unless the ticket was cancelled first.
    @discardableResult
    func requestThumbnail(for url: URL, size: CGFloat, scale: CGFloat, completion: @escaping (NSImage) -> Void) -> Ticket? {
        let cacheKey = key(url, size)
        if let cached = cache.object(forKey: cacheKey) {
            completion(cached)
            return nil
        }
        nextWaiter += 1
        let waiter = nextWaiter
        if inFlight[cacheKey] != nil {
            inFlight[cacheKey]?.waiters[waiter] = completion
            return Ticket(key: cacheKey, waiter: waiter)
        }
        let request = QLThumbnailGenerator.Request(
            fileAt: url,
            size: CGSize(width: size, height: size),
            scale: scale,
            representationTypes: .thumbnail
        )
        inFlight[cacheKey] = (request, [waiter: completion])
        QLThumbnailGenerator.shared.generateBestRepresentation(for: request) { [weak self] representation, _ in
            let image = representation?.nsImage
            DispatchQueue.main.async {
                guard let self, let entry = self.inFlight.removeValue(forKey: cacheKey) else { return }
                guard let image else { return }
                let pixels = image.representations.first.map { $0.pixelsWide * $0.pixelsHigh } ?? Int(size * size * scale * scale)
                self.cache.setObject(image, forKey: cacheKey, cost: max(pixels, 1) * 4)
                self.keysByPath[url.path, default: []].insert(cacheKey)
                entry.waiters.values.forEach { $0(image) }
            }
        }
        return Ticket(key: cacheKey, waiter: waiter)
    }

    /// Forgets cached thumbnails of files whose picture changed (for example after Rotate).
    func forget(_ urls: [URL]) {
        for url in urls {
            for key in keysByPath.removeValue(forKey: url.path) ?? [] { cache.removeObject(forKey: key) }
        }
    }

    /// Drops one caller's interest; the request itself is cancelled once nobody is waiting for it.
    func cancel(_ ticket: Ticket?) {
        guard let ticket, var entry = inFlight[ticket.key] else { return }
        entry.waiters.removeValue(forKey: ticket.waiter)
        if entry.waiters.isEmpty {
            inFlight.removeValue(forKey: ticket.key)
            QLThumbnailGenerator.shared.cancel(entry.request)
        } else {
            inFlight[ticket.key] = entry
        }
    }
}
