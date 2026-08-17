import Foundation
import Combine

@MainActor
final class LyricsStore: ObservableObject {
    @Published private(set) var visibleLines: [String] = []
    @Published private(set) var currentLineIndex: Int = 0
    @Published private(set) var hasLyrics: Bool = false
    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var title: String = ""
    @Published private(set) var artist: String = ""

    private let poller = SpotifyPoller()
    private var cancellable: AnyCancellable?
    private var lines: [LyricLine] = []
    private var loadedTrackID: String?
    private var loadingTrackID: String?

    func start() {
        cancellable = poller.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                self?.handle(state)
            }
        poller.start()
    }

    private func handle(_ state: PlaybackState) {
        isPlaying = state.isPlaying
        title = state.title
        artist = state.artist

        guard !state.trackID.isEmpty else {
            lines = []
            visibleLines = []
            hasLyrics = false
            loadedTrackID = nil
            return
        }

        if state.trackID != loadedTrackID, state.trackID != loadingTrackID {
            loadingTrackID = state.trackID
            let capturedID = state.trackID
            Task {
                let fetched = await LyricsFetcher.fetch(
                    title: state.title,
                    artist: state.artist,
                    durationSeconds: state.durationSeconds
                )
                await MainActor.run {
                    guard self.loadingTrackID == capturedID else { return }
                    self.loadedTrackID = capturedID
                    self.loadingTrackID = nil
                    self.lines = fetched ?? []
                    self.hasLyrics = !self.lines.isEmpty
                    self.updateWindow(position: state.positionSeconds)
                }
            }
        }

        updateWindow(position: state.positionSeconds)
    }

    private func updateWindow(position: Double) {
        guard !lines.isEmpty else {
            visibleLines = []
            return
        }
        var idx = 0
        for (i, line) in lines.enumerated() {
            if line.time <= position {
                idx = i
            } else {
                break
            }
        }
        currentLineIndex = idx

        let before = idx > 0 ? lines[idx - 1].text : ""
        let current = lines[idx].text
        let after = idx + 1 < lines.count ? lines[idx + 1].text : ""
        visibleLines = [before, current, after]
    }
}
