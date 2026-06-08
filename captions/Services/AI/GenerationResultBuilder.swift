import Foundation

enum GenerationResultBuilder {
    private static let trendingEnglishHashtags = [
        "shorts", "viral", "trending", "youtube", "explore", "fyp",
        "youtubeshorts", "viralvideo", "foryou", "reels"
    ]

    private static let islamicEnglishHashtags = [
        "islam", "muslim", "islamic", "nasheed", "madheena", "madina",
        "spiritual", "faith", "peace", "blessings", "quran"
    ]

    static func build(
        from payload: AIResponsePayload,
        language: AppLanguage,
        provider: AIProvider,
        classification: ContentClassification
    ) -> GenerationResult {
        let titles = normalizeTitles(payload.titles)
        let hashtags = normalizeHashtags(payload.hashtags, classification: classification)

        return GenerationResult(
            id: UUID(),
            createdAt: Date(),
            language: language,
            provider: provider,
            contentClassification: classification,
            analysis: payload.analysis,
            titles: titles,
            captions: [],
            description: "",
            hashtags: hashtags
        )
    }

    private static func normalizeTitles(_ items: [String]) -> [String] {
        let cleaned = items
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { String($0.prefix(100)) }
        return Array(cleaned.prefix(AppConstants.titleCount))
    }

    private static func normalizeHashtags(_ raw: [String], classification: ContentClassification) -> [String] {
        var seen = Set<String>()
        var ordered: [String] = []

        func append(_ tag: String) {
            let cleaned = cleanHashtag(tag)
            guard !cleaned.isEmpty, !seen.contains(cleaned) else { return }
            seen.insert(cleaned)
            ordered.append(cleaned)
        }

        for tag in trendingEnglishHashtags {
            append(tag)
            if ordered.count >= AppConstants.hashtagCount { break }
        }

        if classification.category.isIslamic {
            for tag in islamicEnglishHashtags {
                append(tag)
                if ordered.count >= AppConstants.hashtagCount { break }
            }
        }

        for tag in raw {
            append(tag)
            if ordered.count >= AppConstants.hashtagCount { break }
        }

        return Array(ordered.prefix(AppConstants.hashtagCount))
    }

    private static func cleanHashtag(_ tag: String) -> String {
        tag
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
            .lowercased()
            .components(separatedBy: .whitespaces)
            .joined()
    }
}
