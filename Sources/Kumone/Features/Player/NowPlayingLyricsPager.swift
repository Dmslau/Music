import SwiftUI

private struct LyricsTapSuppressionKey: EnvironmentKey {
    static let defaultValue: () -> Bool = { false }
}

extension EnvironmentValues {
    var isLyricsTapSuppressed: () -> Bool {
        get { self[LyricsTapSuppressionKey.self] }
        set { self[LyricsTapSuppressionKey.self] = newValue }
    }
}

#if os(iOS)
/// The iPhone now-playing lyrics container. Keeps the lyrics environment
/// suppression hook, but attaches no drag gesture of its own: horizontal drags
/// must reach the system interactive dismissal (zoom transition) unclaimed.
struct NowPlayingLyricsPager<Lyrics: View>: View {
    let isShown: Bool
    let horizontalInset: CGFloat
    @Binding var suppressLyricsTapUntil: Date
    private let lyrics: Lyrics

    init(
        isShown: Bool,
        horizontalInset: CGFloat,
        suppressLyricsTapUntil: Binding<Date> = .constant(.distantPast),
        @ViewBuilder lyrics: () -> Lyrics
    ) {
        self.isShown = isShown
        self.horizontalInset = horizontalInset
        self._suppressLyricsTapUntil = suppressLyricsTapUntil
        self.lyrics = lyrics()
    }

    var body: some View {
        lyrics
            .environment(\.isLyricsTapSuppressed, { Date() < suppressLyricsTapUntil })
    }
}
#endif
