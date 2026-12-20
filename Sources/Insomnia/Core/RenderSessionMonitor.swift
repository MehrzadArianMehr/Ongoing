import Foundation

/// Starts a journaled session before the lid closes, then keeps a finite
/// recovery deadline even if Ongoing crashes or is force-quit.
@MainActor
final class RenderSessionMonitor {
    private let manager: SessionManager
    private var lastWorkAt: Date?
    private var lastAttempt = Date.distantPast
    private var wasAutomatic = false
    private var pausedUntilWorkStops = false

    init(manager: SessionManager) { self.manager = manager }

    func run() async {
        while !Task.isCancelled {
            await refresh()
            try? await Task.sleep(for: .seconds(3))
        }
    }

    private func refresh() async {
        guard let work = await RenderWorkload.active(), !Task.isCancelled else { return }
        let now = Date()
        let automatic = manager.session?.renderProtection == true
        if wasAutomatic && !automatic { pausedUntilWorkStops = true }
        wasAutomatic = automatic
        manager.renderWorkloads = RenderWorkload.allCases.filter { work.contains($0) }.map(\.rawValue)

        if !work.isEmpty { lastWorkAt = now }
        let workIsRecent = lastWorkAt.map { now.timeIntervalSince($0) < 30 } ?? false

        if !manager.config.automaticRenderProtection || !workIsRecent {
            if !workIsRecent { pausedUntilWorkStops = false }
            if automatic {
                _ = await manager.end(reason: .renderFinished)
                wasAutomatic = manager.session?.renderProtection == true
            }
            return
        }
        guard !work.isEmpty, !pausedUntilWorkStops else { return }
        let duration = SessionMath.clamp(8 * 3600, maxDuration: manager.config.maxDuration)
        if let session = manager.session {
            guard automatic, session.remaining(at: now) < duration / 4,
                  now.timeIntervalSince(lastAttempt) >= 30 else { return }
            lastAttempt = now
            await manager.extend(by: duration)
        } else if now.timeIntervalSince(lastAttempt) >= 30 {
            lastAttempt = now
            wasAutomatic = await manager.tryStart(duration: duration, renderProtection: true)
        }
    }
}
