import Speech
import SwiftUI

/// Settings › Dictation: the composer mic's transcription language. The
/// choice rides in UserDefaults (`DictationClient.localeSettingKey`) and the
/// engine reads it per recording, so a change applies from the next one.
/// First use of a language downloads its on-device speech model.
struct DictationSettingsView: View {
  @AppStorage(DictationClient.localeSettingKey) private var savedID = ""
  @State private var locales: [Locale] = []
  @State private var installedIDs: Set<String> = []

  var body: some View {
    List {
      Section {
        row(
          id: "",
          title: "System Language",
          detail: Locale.current.identifier(.bcp47),
          installed: true
        )
        ForEach(locales, id: \.identifier) { locale in
          let id = locale.identifier(.bcp47)
          row(
            id: id,
            title: Locale.current.localizedString(forIdentifier: id) ?? id,
            detail: installedIDs.contains(id) ? "Installed" : "Downloads on first use",
            installed: installedIDs.contains(id)
          )
        }
      } header: {
        Text("Dictation Language")
      } footer: {
        Text(
          "First use of a language downloads its on-device speech model over the internet once. The choice applies to your next dictation."
        )
      }
    }
    .navigationTitle("Dictation")
    .navigationBarTitleDisplayMode(.inline)
    .task { await loadLocales() }
  }

  private func loadLocales() async {
    let supported = await SpeechTranscriber.supportedLocales
    let installed = await SpeechTranscriber.installedLocales
    locales = supported.sorted {
      (Locale.current.localizedString(forIdentifier: $0.identifier) ?? $0.identifier)
        < (Locale.current.localizedString(forIdentifier: $1.identifier) ?? $1.identifier)
    }
    installedIDs = Set(installed.map { $0.identifier(.bcp47) })
  }

  private func row(id: String, title: String, detail: String, installed: Bool) -> some View {
    Button {
      savedID = id
    } label: {
      HStack(spacing: 10) {
        VStack(alignment: .leading, spacing: 2) {
          Text(title)
            .foregroundStyle(Color.primary)
          Text(detail)
            .font(.footnote)
            .foregroundStyle(Color.secondary)
        }
        Spacer(minLength: 4)
        Image(systemName: "checkmark")
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(Color.accentColor)
          .opacity(savedID == id ? 1 : 0)
          .accessibilityHidden(true)
      }
      .frame(maxWidth: .infinity, minHeight: 28, alignment: .leading)
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityElement(children: .combine)
    .accessibilityLabel(title)
    .accessibilityValue(savedID == id ? "Selected" : "")
    .accessibilityIdentifier("dictation-language-\(id.isEmpty ? "system" : id)")
  }
}
