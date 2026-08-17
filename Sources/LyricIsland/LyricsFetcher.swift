import Foundation

enum LyricsFetcher {
    private struct LRCLIBResult: Decodable {
        let syncedLyrics: String?
        let plainLyrics: String?
    }

    static func fetch(title: String, artist: String, durationSeconds: Double) async -> [LyricLine]? {
        if let lines = await fetchExact(title: title, artist: artist, durationSeconds: durationSeconds) {
            return lines
        }
        return await fetchViaSearch(title: title, artist: artist)
    }

    private static func fetchExact(title: String, artist: String, durationSeconds: Double) async -> [LyricLine]? {
        var components = URLComponents(string: "https://lrclib.net/api/get")!
        components.queryItems = [
            URLQueryItem(name: "track_name", value: title),
            URLQueryItem(name: "artist_name", value: artist),
            URLQueryItem(name: "duration", value: String(Int(durationSeconds.rounded())))
        ]
        guard let url = components.url else { return nil }
        return await request(url)
    }

    private static func fetchViaSearch(title: String, artist: String) async -> [LyricLine]? {
        var components = URLComponents(string: "https://lrclib.net/api/search")!
        components.queryItems = [
            URLQueryItem(name: "track_name", value: title),
            URLQueryItem(name: "artist_name", value: artist)
        ]
        guard let url = components.url else { return nil }
        do {
            var req = URLRequest(url: url)
            req.setValue("LyricIsland (personal use)", forHTTPHeaderField: "User-Agent")
            let (data, _) = try await URLSession.shared.data(for: req)
            let results = try JSONDecoder().decode([LRCLIBResult].self, from: data)
            for result in results {
                if let synced = result.syncedLyrics {
                    let parsed = parseLRC(synced)
                    if !parsed.isEmpty {
                        return parsed
                    }
                }
            }
        } catch {
            return nil
        }
        return nil
    }

    private static func request(_ url: URL) async -> [LyricLine]? {
        do {
            var req = URLRequest(url: url)
            req.setValue("LyricIsland (personal use)", forHTTPHeaderField: "User-Agent")
            let (data, response) = try await URLSession.shared.data(for: req)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { return nil }
            let result = try JSONDecoder().decode(LRCLIBResult.self, from: data)
            guard let synced = result.syncedLyrics else { return nil }
            return parseLRC(synced)
        } catch {
            return nil
        }
    }

    private static func parseLRC(_ text: String) -> [LyricLine] {
        var lines: [LyricLine] = []
        let pattern = #"\[(\d+):(\d+(?:\.\d+)?)\]\s*(.*)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        for rawLine in text.components(separatedBy: .newlines) {
            let range = NSRange(rawLine.startIndex..<rawLine.endIndex, in: rawLine)
            guard let match = regex.firstMatch(in: rawLine, range: range) else { continue }
            guard let minR = Range(match.range(at: 1), in: rawLine),
                  let secR = Range(match.range(at: 2), in: rawLine),
                  let textR = Range(match.range(at: 3), in: rawLine),
                  let minutes = Double(rawLine[minR]),
                  let seconds = Double(rawLine[secR]) else { continue }
            let time = minutes * 60 + seconds
            let text = String(rawLine[textR]).trimmingCharacters(in: .whitespaces)
            lines.append(LyricLine(time: time, text: text.isEmpty ? "♪" : text))
        }
        return lines.sorted { $0.time < $1.time }
    }
}
