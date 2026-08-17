# LyricIsland

A tiny scrolling, karaoke-style Spotify lyrics widget that floats just below [BoringNotch](https://github.com/TheBoredTeam/boring.notch)'s notch pill — no clash, no config on BoringNotch's side beyond what's already there.

![LyricIsland screenshot](assets/screenshot.png)

## What it does

- Polls the Spotify app every second (via AppleScript) for the current track, artist, and playback position.
- Fetches time-synced lyrics from [LRCLIB](https://lrclib.net) — free, public, no login or API key required.
- Shows a rounded, translucent pill with the current lyric line bold and the line before/after dimmed above and below it, scrolling smoothly in sync with playback.
- Fades out completely when nothing is playing.
- Sits at a lower window level than BoringNotch, positioned directly under its pill — if BoringNotch's panel expands, it draws over LyricIsland instead of fighting for the same space.

## Requirements

- macOS 13 (Ventura) or later
- [Spotify](https://www.spotify.com/download/mac/) desktop app
- [BoringNotch](https://github.com/TheBoredTeam/boring.notch) (or just run LyricIsland on its own — it doesn't require BoringNotch to function, it's just designed to complement it)
- Swift toolchain (Xcode or Command Line Tools) to build

## Build & run

```bash
git clone https://github.com/kittzenkim/LyricIsland.git
cd LyricIsland
swift build -c release
.build/release/LyricIsland
```

It runs as a background accessory app (menu bar icon only, no Dock icon). On first run, macOS will ask for permission to let it control Spotify — approve that so it can read the current track.

## Run automatically at login

Create `~/Library/LaunchAgents/com.yourname.lyricisland.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.yourname.lyricisland</string>
    <key>ProgramArguments</key>
    <array>
        <string>/absolute/path/to/LyricIsland/.build/release/LyricIsland</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <false/>
    <key>ProcessType</key>
    <string>Interactive</string>
</dict>
</plist>
```

Then load it:

```bash
launchctl load ~/Library/LaunchAgents/com.yourname.lyricisland.plist
```

## Why not just use BoringNotch's built-in lyrics?

BoringNotch already has a lyrics toggle (Settings → "Show lyrics below artist name"), but it only shows a single current line, and only while the panel is expanded. LyricIsland shows a persistent multi-line scroll at all times, similar to the [Boring Notch Lyrics](https://github.com/AusafMo/boring.notch) fork, but as a lightweight standalone tool that doesn't replace your existing BoringNotch install.

## How it's positioned

LyricIsland reads `NSScreen.safeAreaInsets.top` to find the physical notch height and places its window just beneath it, horizontally centered. Its `NSWindow.Level` is set to `.floating`, which is lower than the level BoringNotch's own panel runs at — so if BoringNotch expands downward, it renders on top of LyricIsland rather than overlapping messily.

## License

MIT
