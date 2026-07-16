import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: EchoStore
    @EnvironmentObject private var purchases: PurchaseManager
    @AppStorage("echo_haptics_enabled") private var hapticsEnabled: Bool = true

    @State private var showingDeleteConfirm = false
    @State private var sheetMode: SayingSheetMode?

    var body: some View {
        NavigationStack {
            ZStack {
                ECTheme.backdrop.ignoresSafeArea()

                Form {
                    Section {
                        if purchases.isPro {
                            HStack {
                                Image(systemName: "checkmark.seal.fill").foregroundStyle(ECTheme.gold)
                                Text("Echo Pro unlocked")
                                    .foregroundStyle(ECTheme.ink)
                            }
                        } else {
                            Button {
                                sheetMode = .paywall
                            } label: {
                                HStack {
                                    Image(systemName: "star.fill").foregroundStyle(ECTheme.gold)
                                    Text("Unlock Echo Pro")
                                        .foregroundStyle(ECTheme.ink)
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(ECTheme.inkFaded)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .listRowBackground(ECTheme.surface)

                    Section("Phrases") {
                        ForEach(store.sayings) { saying in
                            HStack {
                                Text(saying.text).foregroundStyle(ECTheme.ink).lineLimit(1)
                                Spacer()
                                Text("\(saying.count)x")
                                    .font(.caption)
                                    .foregroundStyle(ECTheme.inkFaded)
                                Button {
                                    sheetMode = .edit(saying)
                                } label: {
                                    Image(systemName: "pencil.circle").foregroundStyle(ECTheme.inkFaded)
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("editSaying_\(saying.text)")
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    store.deleteSaying(saying.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .accessibilityIdentifier("deleteSayingSwipe_\(saying.text)")
                            }
                        }
                        .onMove { source, destination in
                            store.moveSayings(from: source, to: destination)
                        }

                        Button {
                            if store.canAddSaying(isPro: purchases.isPro) {
                                sheetMode = .add
                            } else {
                                sheetMode = .paywall
                            }
                        } label: {
                            Label("Add Phrase", systemImage: "plus.circle")
                                .foregroundStyle(ECTheme.gold)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("settingsAddSayingButton")

                        if !purchases.isPro {
                            Text("\(store.sayings.count)/\(EchoStore.freeSayingLimit) free phrases used")
                                .font(.caption)
                                .foregroundStyle(ECTheme.inkFaded)
                        }
                    }
                    .listRowBackground(ECTheme.surface)

                    Section("Preferences") {
                        Toggle(isOn: $hapticsEnabled) {
                            Label("Haptics", systemImage: "hand.tap.fill")
                                .foregroundStyle(ECTheme.ink)
                        }
                        .tint(ECTheme.gold)
                        .onChange(of: hapticsEnabled) { _, newValue in
                            Haptics.enabled = newValue
                        }

                        Button {
                            Task { await purchases.restore() }
                        } label: {
                            Label("Restore Purchases", systemImage: "arrow.clockwise")
                                .foregroundStyle(ECTheme.ink)
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowBackground(ECTheme.surface)

                    Section("About") {
                        Link(destination: URL(string: "https://shimondeitel.github.io/echo-site/privacy.html")!) {
                            Label("Privacy Policy", systemImage: "hand.raised.fill")
                                .foregroundStyle(ECTheme.ink)
                        }
                        Link(destination: URL(string: "https://shimondeitel.github.io/echo-site/support.html")!) {
                            Label("Support", systemImage: "questionmark.circle")
                                .foregroundStyle(ECTheme.ink)
                        }
                        Link(destination: URL(string: "mailto:s0533495227@gmail.com")!) {
                            Label("Contact Support", systemImage: "envelope.fill")
                                .foregroundStyle(ECTheme.ink)
                        }
                        HStack {
                            Text("Version").foregroundStyle(ECTheme.ink)
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                                .foregroundStyle(ECTheme.inkFaded)
                        }
                    }
                    .listRowBackground(ECTheme.surface)

                    Section {
                        Button(role: .destructive) {
                            showingDeleteConfirm = true
                        } label: {
                            Label("Delete All Data", systemImage: "trash.fill")
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowBackground(ECTheme.surface)
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .toolbarBackground(ECTheme.backdrop, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar { EditButton() }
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
            .alert("Delete All Data?", isPresented: $showingDeleteConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Delete Everything", role: .destructive) {
                    store.deleteAllData()
                }
            } message: {
                Text("This permanently removes every logged phrase. This cannot be undone.")
            }
        }
        .dismissKeyboardOnTap()
    }
}

#Preview {
    SettingsView()
        .environmentObject(EchoStore())
        .environmentObject(PurchaseManager())
}
