import Foundation

struct PlaybackState: Equatable {
    var trackID: String
    var title: String
    var artist: String
    var durationSeconds: Double
    var positionSeconds: Double
    var isPlaying: Bool

    static let idle = PlaybackState(trackID: "", title: "", artist: "", durationSeconds: 0, positionSeconds: 0, isPlaying: false)
}

struct LyricLine: Equatable {
    let time: Double
    let text: String
}
