import SwiftUI

/// One unified sheet enum per screen — stacking multiple `.sheet(item:)` or
/// `.alert(...)` modifiers on the same view is a known SwiftUI bug (only the
/// last-declared one reliably fires). Route every sheet through this enum.
enum SayingSheetMode: Identifiable {
    case add
    case edit(SayingEntry)
    case paywall

    var id: String {
        switch self {
        case .add: return "add"
        case .edit(let saying): return saying.id.uuidString
        case .paywall: return "paywall"
        }
    }
}

struct SayingEditSheet: View {
    let mode: SayingSheetMode
    let onSave: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text: String

    init(mode: SayingSheetMode, onSave: @escaping (String) -> Void) {
        self.mode = mode
        self.onSave = onSave
        switch mode {
        case .edit(let saying):
            _text = State(initialValue: saying.text)
        default:
            _text = State(initialValue: "")
        }
    }

    private var title: String {
        if case .edit = mode { return "Edit Phrase" }
        return "New Phrase"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Phrase") {
                    TextField("What did you say? (e.g. \"As I mentioned before\")", text: $text)
                        .accessibilityIdentifier("sayingTextField")
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(text)
                        dismiss()
                    }
                    .accessibilityIdentifier("sayingSaveButton")
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .dismissKeyboardOnTap()
    }
}
