import SwiftUI

struct LanguagePickerView: View {
    @Binding var selection: AppLanguage

    var body: some View {
        Picker("Language", selection: $selection) {
            ForEach(AppLanguage.allCases) { language in
                Text(language.displayName).tag(language)
            }
        }
        .pickerStyle(.segmented)
    }
}
