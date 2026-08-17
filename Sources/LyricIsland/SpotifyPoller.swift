import Foundation
import AppKit

@MainActor
final class SpotifyPoller: ObservableObject {
    @Published private(set) var state: PlaybackState = .idle

    private var timer: Timer?

    func start() {
        poll()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.poll() }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func poll() {
        guard Self.isSpotifyRunning() else {
            state = .idle
            return
        }
        guard let raw = Self.runAppleScript(Self.script) else {
            state = .idle
            return
        }
        state = Self.parse(raw) ?? .idle
    }

    private static func isSpotifyRunning() -> Bool {
        let source = """
        tell application "System Events"
            return (name of processes) contains "Spotify"
        end tell
        """
        guard let result = runAppleScript(source) else { return false }
        return result == "true"
    }

    private static let script = """
    tell application "Spotify"
        set curState to player state
        if curState is playing or curState is paused then
            set trackId to id of current track
            set trackName to name of current track
            set artistName to artist of current track
            set trackDuration to duration of current track as string
            set pos to player position as string
            set stateStr to curState as string
            set out to trackId & "|||" & trackName & "|||" & artistName & "|||" & trackDuration & "|||" & pos & "|||" & stateStr
            return out
        else
            return "STOPPED"
        end if
    end tell
    """

    private static func parse(_ raw: String) -> PlaybackState? {
        guard raw != "STOPPED" else { return .idle }
        let parts = raw.components(separatedBy: "|||")
        guard parts.count == 6,
              let durationMs = Double(parts[3]),
              let position = Double(parts[4]) else { return nil }
        return PlaybackState(
            trackID: parts[0],
            title: parts[1],
            artist: parts[2],
            durationSeconds: durationMs / 1000.0,
            positionSeconds: position,
            isPlaying: parts[5] == "playing"
        )
    }

    private static func runAppleScript(_ source: String) -> String? {
        var error: NSDictionary?
        guard let script = NSAppleScript(source: source) else { return nil }
        let result = script.executeAndReturnError(&error)
        if error != nil {
            return nil
        }
        return result.stringValue
    }
}
