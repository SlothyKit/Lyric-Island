import SwiftUI

struct IslandPillView: View {
    @ObservedObject var store: LyricsStore

    var body: some View {
        VStack(spacing: 2) {
            if store.visibleLines.count == 3 {
                lineText(store.visibleLines[0], style: .context)
                lineText(store.visibleLines[1], style: .current)
                    .id("current-\(store.currentLineIndex)")
                lineText(store.visibleLines[2], style: .context)
            } else if store.isPlaying {
                Text("\(store.title) — \(store.artist)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .frame(width: 300)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.black.opacity(0.001))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .environment(\.colorScheme, .dark)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .opacity(store.isPlaying ? 1 : 0)
        .animation(.easeInOut(duration: 0.25), value: store.isPlaying)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: store.currentLineIndex)
    }

    private enum LineStyle { case current, context }

    @ViewBuilder
    private func lineText(_ text: String, style: LineStyle) -> some View {
        Text(text.isEmpty ? " " : text)
            .font(.system(size: style == .current ? 14 : 11, weight: style == .current ? .semibold : .regular))
            .foregroundStyle(style == .current ? .white : .white.opacity(0.4))
            .lineLimit(1)
            .truncationMode(.tail)
            .transition(.opacity.combined(with: .move(edge: .bottom)))
    }
}
