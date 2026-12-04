import SwiftUI

// The panel: a search field, then one row per copied text, newest first.
// A click copies the text back and closes the panel.
struct HistoryView: View {
    @ObservedObject var store: HistoryStore

    @State private var query = ""
    @FocusState private var isSearchFocused: Bool
    @Environment(\.dismiss) private var dismiss

    private let rowHeight: CGFloat = 26
    private let visibleRows = 12

    private var results: [Clip] {
        let words = query.split(whereSeparator: \.isWhitespace)
        guard !words.isEmpty else { return store.clips }
        return store.clips.filter { clip in
            words.allSatisfy { clip.text.localizedStandardContains($0) }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            if store.clips.isEmpty {
                emptyState
            } else {
                searchField
                Divider()
                if results.isEmpty {
                    Text("No matches")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                } else {
                    list(results)
                }
                Divider()
                footer
            }
        }
        .frame(width: 340)
        .onAppear {
            query = ""
            isSearchFocused = true
        }
        .onKeyPress(.escape) {
            dismiss()
            return .handled
        }
    }

    // Rows are a fixed height, so the list is exactly as tall as its rows, up to a dozen.
    private func list(_ clips: [Clip]) -> some View {
        ScrollView {
            // The times move on by themselves while the panel stays open.
            TimelineView(.periodic(from: .now, by: 30)) { context in
                LazyVStack(spacing: 0) {
                    ForEach(clips) { clip in
                        ClipRow(clip: clip, now: context.date, height: rowHeight) {
                            select(clip)
                        }
                    }
                }
            }
            .padding(6)
        }
        .frame(height: CGFloat(min(clips.count, visibleRows)) * rowHeight + 12)
    }

    // Typing filters the list at once; Return copies the first match.
    private var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Search", text: $query)
                .textFieldStyle(.plain)
                .focused($isSearchFocused)
                .onSubmit {
                    if let first = results.first { select(first) }
                }
        }
        .font(.system(size: 13))
        .padding(.horizontal, 8)
        .frame(height: 28)
        .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(Color.primary.opacity(0.06)))
        .padding(10)
    }

    private var footer: some View {
        HStack {
            Spacer()
            Button("Clear History") {
                store.clear()
            }
            .buttonStyle(.plain)
            .font(.system(size: 12))
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
    }

    private var emptyState: some View {
        VStack(spacing: 6) {
            Image(systemName: "list.clipboard")
                .font(.system(size: 22))
                .foregroundStyle(.secondary)
            Text("No copied text yet")
                .font(.system(size: 13, weight: .semibold))
            Text("Copy some text and it shows up here.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
    }

    private func select(_ clip: Clip) {
        store.copy(clip)
        dismiss()
    }
}

// One line of text and how long ago it was copied, highlighted under the mouse like a menu item.
private struct ClipRow: View {
    let clip: Clip
    let now: Date
    let height: CGFloat
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(clip.preview)
                    .font(.system(size: 13))
                    .lineLimit(1)
                    .truncationMode(.tail)
                Spacer(minLength: 8)
                Text(RelativeTime.string(for: clip.date, now: now))
                    .font(.system(size: 11))
                    .monospacedDigit()
                    .foregroundStyle(isHovered ? AnyShapeStyle(.white.opacity(0.85)) : AnyShapeStyle(.secondary))
            }
            .foregroundStyle(isHovered ? .white : .primary)
            .padding(.horizontal, 8)
            .frame(height: height)
            .background {
                if isHovered {
                    RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color.accentColor)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        // The full text, or its start, for a text too long for its row.
        .help(String(clip.text.prefix(500)))
    }
}
