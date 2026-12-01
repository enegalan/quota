import Core
import Platform
import SwiftUI

/// Rename an existing quota.
///
/// Reads as the title until the pencil is pressed; only then does the name
/// become a field, with a tick to keep the draft and a cross to discard it.
/// Keeping the draft off-screen until asked means a stray keystroke cannot
/// rewrite the label the list and the menu bar are already showing.
struct NameEditor: View {
    let presentation: QuotaPresentation
    let model: AppModel

    @State private var name: String
    @State private var isEditing = false
    @State private var isSaving = false
    @FocusState private var isFocused: Bool

    init(presentation: QuotaPresentation, model: AppModel) {
        self.presentation = presentation
        self.model = model
        _name = State(initialValue: presentation.summary.quota.name)
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: LayoutMetrics.actionSpacing) {
            if isEditing {
                TextField("Quota name", text: $name)
                    .font(.title2.weight(.semibold))
                    .textFieldStyle(.roundedBorder)
                    .focused($isFocused)
                    .disabled(isSaving)
                    .onSubmit { Task { await save() } }
            } else {
                Text(presentation.summary.quota.name)
                    .font(.title2.weight(.semibold))
            }
            if isEditing {
                Button {
                    Task { await save() }
                } label: {
                    Image(systemName: "checkmark")
                }
                .buttonStyle(.borderless)
                .disabled(isSaving || !canSave)
                .help("Save name")
                Button {
                    cancel()
                } label: {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.borderless)
                .disabled(isSaving)
                .help("Cancel")
            } else {
                Button {
                    beginEditing()
                } label: {
                    Image(systemName: "pencil")
                }
                .buttonStyle(.borderless)
                .help("Rename")
            }
        }
        .onChange(of: presentation.summary.quota.name) { _, newValue in
            if !isEditing {
                name = newValue
            }
        }
    }

    /// Whether the draft is a real rename rather than the same label again.
    private var canSave: Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed != presentation.summary.quota.name
    }

    /// Starts a rename from the name on screen, and moves focus to the field.
    private func beginEditing() {
        name = presentation.summary.quota.name
        isEditing = true
        isFocused = true
    }

    /// Drops the draft and leaves the stored name in place.
    private func cancel() {
        name = presentation.summary.quota.name
        isEditing = false
        isFocused = false
    }

    /// Writes the draft when it is a real rename, then leaves the field.
    private func save() async {
        guard canSave else { return }
        isSaving = true
        await model.renameQuota(presentation.id, to: name)
        isSaving = false
        isEditing = false
        isFocused = false
    }
}

/// Edit the allocation policy for an existing quota.
struct PolicySection: View {
    let presentation: QuotaPresentation
    let calendar: Calendar
    let reference: Date
    let model: AppModel

    @State private var policy: AllocationPolicy
    @State private var isSaving = false

    init(presentation: QuotaPresentation, calendar: Calendar, reference: Date, model: AppModel) {
        self.presentation = presentation
        self.calendar = calendar
        self.reference = reference
        self.model = model
        _policy = State(initialValue: presentation.summary.quota.policy)
    }

    var body: some View {
        SectionCard("Policy") {
            VStack(alignment: .leading, spacing: LayoutMetrics.rowSpacing) {
                PolicyEditor(
                    policy: $policy,
                    period: presentation.summary.quota.period,
                    calendar: calendar,
                    reference: reference
                )
                HStack {
                    Caption(text: policyCaption)
                    Spacer(minLength: 0)
                    Button(isSaving ? "Saving…" : "Save Policy") {
                        isSaving = true
                        Task {
                            await model.updatePolicy(quotaID: presentation.id, policy: policy)
                            isSaving = false
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isSaving || policy == presentation.summary.quota.policy)
                }
            }
        }
        .onChange(of: presentation.summary.quota.policy) { _, newValue in
            policy = newValue
        }
    }

    /// What the policy will do, in one line, so the segmented control's choice is
    /// not the only thing the user has to go on.
    private var policyCaption: String {
        policy.summary
    }
}
