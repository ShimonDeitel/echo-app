import SwiftUI

struct SayingListView: View {
    @EnvironmentObject private var store: EchoStore
    @EnvironmentObject private var purchases: PurchaseManager

    @State private var sheetMode: SayingSheetMode?
    @State private var deletingSaying: SayingEntry?
    @State private var loggedAgainText: String?

    private var sortedSayings: [SayingEntry] {
        store.sayings.sorted { $0.lastSaid > $1.lastSaid }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ECTheme.backdrop.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack {
                            Text("Echo")
                                .font(ECTheme.titleFont)
                                .foregroundStyle(ECTheme.ink)
                            Spacer()
                            Button {
                                if store.canAddSaying(isPro: purchases.isPro) {
                                    sheetMode = .add
                                } else {
                                    sheetMode = .paywall
                                }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundStyle(ECTheme.gold)
                            }
                            .accessibilityIdentifier("addSayingButton")
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 8)

                        if store.sayings.isEmpty {
                            emptyState
                        } else {
                            VStack(spacing: 12) {
                                ForEach(sortedSayings) { saying in
                                    SayingRow(saying: saying) {
                                        Haptics.success()
                                        store.logAgain(saying.id)
                                        loggedAgainText = saying.text
                                        Task {
                                            try? await Task.sleep(nanoseconds: 1_800_000_000)
                                            if loggedAgainText == saying.text { loggedAgainText = nil }
                                        }
                                    } onEdit: {
                                        sheetMode = .edit(saying)
                                    } onDelete: {
                                        Haptics.warning()
                                        deletingSaying = saying
                                    }
                                }
                            }
                            .padding(.horizontal, 18)
                            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: store.sayings)

                            if !purchases.isPro {
                                Text("Free plan: \(store.sayings.count)/\(EchoStore.freeSayingLimit) phrases logged")
                                    .font(.caption)
                                    .foregroundStyle(ECTheme.inkFaded)
                                    .padding(.horizontal, 18)
                            }
                        }
                    }
                    .padding(.bottom, 24)
                }

                if let text = loggedAgainText {
                    VStack {
                        Spacer()
                        Text("Said it again! \"\(text)\"")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(ECTheme.backdrop)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(ECTheme.goldBright)
                            .clipShape(Capsule())
                            .padding(.bottom, 20)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    .allowsHitTesting(false)
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $sheetMode) { mode in
                switch mode {
                case .paywall:
                    PaywallView().environmentObject(purchases)
                case .add, .edit:
                    SayingEditSheet(mode: mode) { text in
                        switch mode {
                        case .add:
                            store.addSaying(text: text, isPro: purchases.isPro)
                        case .edit(let saying):
                            store.updateSaying(saying.id, text: text)
                        case .paywall:
                            break
                        }
                    }
                }
            }
            .confirmationDialog(
                "Remove this phrase?",
                isPresented: Binding(
                    get: { deletingSaying != nil },
                    set: { if !$0 { deletingSaying = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Remove", role: .destructive) {
                    if let deletingSaying {
                        store.deleteSaying(deletingSaying.id)
                    }
                    deletingSaying = nil
                }
                Button("Cancel", role: .cancel) { deletingSaying = nil }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "quote.bubble")
                .font(.system(size: 34))
                .foregroundStyle(ECTheme.inkFaded)
            Text("Nothing logged yet. Tap + when you catch yourself repeating a phrase.")
                .font(.subheadline)
                .foregroundStyle(ECTheme.inkFaded)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}

/// The quirky signature feature: each phrase glows hotter (violet -> gold)
/// the more times it has been logged as said again, with a big tappable
/// "Said it again" button that both increments the count and re-triggers
/// the glow animation instantly.
private struct SayingRow: View {
    let saying: SayingEntry
    let onLogAgain: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    private var heatColor: Color { ECTheme.heatColor(count: saying.count) }
    private var glowRadius: CGFloat { ECTheme.heatGlowRadius(count: saying.count) }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(ECTheme.surfaceRaised)
                Text("\(saying.count)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(heatColor)
                    .shadow(color: heatColor.opacity(0.8), radius: glowRadius)
            }
            .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 3) {
                Text(saying.text)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ECTheme.ink)
                    .lineLimit(2)
                Text("Said \(saying.count) time\(saying.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(ECTheme.inkFaded)
            }

            Spacer()

            Button(action: onLogAgain) {
                Text("Again")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(ECTheme.backdrop)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(heatColor))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("logAgainButton_\(saying.text)")

            Menu {
                Button(action: onEdit) {
                    Label("Edit Phrase", systemImage: "pencil")
                }
                Button(role: .destructive, action: onDelete) {
                    Label("Remove Phrase", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundStyle(ECTheme.inkFaded)
                    .padding(8)
            }
            .accessibilityIdentifier("sayingMenu_\(saying.text)")
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(ECTheme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(heatColor.opacity(0.4), lineWidth: 1.5)
        )
        .animation(.easeInOut(duration: 0.4), value: saying.count)
    }
}

#Preview {
    SayingListView()
        .environmentObject(EchoStore())
        .environmentObject(PurchaseManager())
}
