import Foundation

struct HistoryStorageService {
    private let key = "generation_history"

    func save(_ result: GenerationResult) {
        var items = loadAll()
        items.insert(result, at: 0)
        if items.count > AppConstants.maxHistoryItems {
            items = Array(items.prefix(AppConstants.maxHistoryItems))
        }
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func loadAll() -> [GenerationResult] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let items = try? JSONDecoder().decode([GenerationResult].self, from: data) else { return [] }
        return items
    }
}
