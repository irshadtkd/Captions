import Foundation

/// Fast on-device signals before / alongside AI classification.
enum ContentClassificationHeuristics {
    private static let islamicStrong: [String] = [
        "allah", "muhammad", "mohammed", "quran", "qur'an", "koran", "islam", "islamic",
        "nasheed", "naat", "madheena", "madina", "medina", "makkah", "mecca", "madinah",
        "ramadan", "ramzan", "eid", "salawat", "salat", "salah", "dua", "duaa", "hadith",
        "sunnah", "prophet", "nabi", "rasool", "masjid", "mosque", "imam", "takbir",
        "subhanallah", "alhamdulillah", "allahu akbar", "bismillah", "inshallah", "mashallah",
        "surah", "ayat", "tilawat", "recitation", "mawlid", "milad", "hijra", "umrah", "hajj",
        "മദീന", "മദീനാ", "ഇസ്ലാം", "അല്ലാഹ്", "നബി", "ഖുർആൻ", "മസ്ജിദ്",
        "மதீனா", "இஸ்லாம்", "அல்லாஹ்", "குர்ஆன்",
        "मदीना", "इस्लाम", "अल्लाह", "कुरान"
    ]

    private static let musicSong: [String] = [
        "song", "lyrics", "chorus", "verse", "melody", "singer", "album", "track", "music video"
    ]

    private static let natureEnvironment: [String] = [
        "nature", "forest", "mountain", "ocean", "beach", "sunset", "environment", "wildlife", "garden"
    ]

    static func classify(transcript: String, frameCount: Int) -> ContentClassification {
        let text = transcript.lowercased()
        var scores: [ContentCategory: Double] = [:]

        let islamicHits = matchCount(text: text, keywords: islamicStrong)
        if islamicHits > 0 {
            let score = min(0.45 + Double(islamicHits) * 0.12, 0.98)
            if text.contains(anyOf: ["madheena", "madina", "medina", "madinah", "മദീന", "மதீன"]) {
                scores[.islamicNasheedMadheena] = score
            } else if text.contains(anyOf: ["quran", "surah", "ayat", "tilawat", "recitation", "ഖുർആൻ", "குர்ஆன்"]) {
                scores[.islamicQuranRecitation] = score
            } else if text.contains(anyOf: ["lecture", "bayan", "khutbah", "dua", "hadith"]) {
                scores[.islamicLectureDua] = score
            } else if text.contains(anyOf: ["nasheed", "naat", "song", "melody", "vocals"]) {
                scores[.islamicNasheedMadheena] = max(score, scores[.islamicNasheedMadheena, default: 0] + 0.1)
            } else {
                scores[.islamicGeneral] = score
            }
        }

        let musicHits = matchCount(text: text, keywords: musicSong)
        if musicHits > 0, !scores.keys.contains(where: { $0.isIslamic }) {
            scores[.musicSong] = min(0.4 + Double(musicHits) * 0.1, 0.85)
        }

        let natureHits = matchCount(text: text, keywords: natureEnvironment)
        if natureHits > 0, islamicHits == 0 {
            scores[.natureEnvironment] = min(0.35 + Double(natureHits) * 0.1, 0.8)
        }

        guard let best = scores.max(by: { $0.value < $1.value }) else {
            return ContentClassification(
                category: .other,
                confidence: 0.2,
                subcategory: "Unclassified",
                contentSummary: transcript.isEmpty ? "No speech transcript available." : "Heuristic scan inconclusive.",
                primaryTheme: "",
                audioSignals: transcript.isEmpty ? [] : ["Transcript present"],
                visualSignals: frameCount > 0 ? ["\(frameCount) video frames"] : [],
                avoidMisclassification: islamicHits > 0 ? ["nature", "environment", "travel vlog"] : [],
                keywords: [],
                source: "heuristic"
            )
        }

        return ContentClassification(
            category: best.key,
            confidence: best.value,
            subcategory: best.key.displayName,
            contentSummary: buildSummary(category: best.key, transcript: transcript),
            primaryTheme: best.key.displayName,
            audioSignals: islamicHits > 0 ? ["Islamic keywords in transcript (\(islamicHits) matches)"] : ["Transcript keywords"],
            visualSignals: ["\(frameCount) frames — verify against audio, not scenery alone"],
            avoidMisclassification: best.key.isIslamic
                ? ["nature", "environment", "generic travel", "wildlife"]
                : [],
            keywords: extractMatchedKeywords(text: text, pool: islamicStrong + musicSong),
            source: "heuristic"
        )
    }

    private static func matchCount(text: String, keywords: [String]) -> Int {
        keywords.filter { text.contains($0) }.count
    }

    private static func extractMatchedKeywords(text: String, pool: [String]) -> [String] {
        Array(Set(pool.filter { text.contains($0) })).prefix(12).map { $0 }
    }

    private static func buildSummary(category: ContentCategory, transcript: String) -> String {
        let snippet = String(transcript.prefix(200))
        if snippet.isEmpty {
            return "Likely \(category.displayName) (audio/lyrics may be instrumental or unclear in transcript)."
        }
        return "Heuristic suggests \(category.displayName). Transcript excerpt: \(snippet)"
    }
}

private extension String {
    func contains(anyOf terms: [String]) -> Bool {
        let lower = self.lowercased()
        return terms.contains { lower.contains($0) }
    }
}
