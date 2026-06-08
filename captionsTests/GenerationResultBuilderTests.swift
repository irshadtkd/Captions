import Testing
@testable import captions

struct GenerationResultBuilderTests {
    @Test func buildsExactlyTenTitlesOnly() throws {
        let payload = AIResponsePayload(
            analysis: VideoAnalysis(
                summary: "s",
                mainTopic: "t",
                targetAudience: "a",
                emotionalTone: "e",
                viralHooks: [],
                keywords: []
            ),
            titles: (1 ... 15).map { "Title \($0)" },
            captions: (1 ... 12).map { "Should be ignored \($0)" },
            description: "desc",
            hashtags: ["malayalamvlog", "shorts"]
        )

        let result = GenerationResultBuilder.build(
            from: payload,
            language: .malayalam,
            provider: .gemini,
            classification: .unknown
        )
        #expect(result.titles.count == 10)
        #expect(result.titles.first == "Title 1")
        #expect(result.captions.isEmpty)
        #expect(result.description.isEmpty)
    }

    @Test func hashtagsIncludeTrendingEnglishTags() throws {
        let payload = AIResponsePayload(
            analysis: VideoAnalysis(
                summary: "s",
                mainTopic: "t",
                targetAudience: "a",
                emotionalTone: "e",
                viralHooks: [],
                keywords: []
            ),
            titles: ["t1"],
            captions: ["c1"],
            description: "d",
            hashtags: ["cooking", "foodie"]
        )

        let result = GenerationResultBuilder.build(
            from: payload,
            language: .hindi,
            provider: .groq,
            classification: ContentClassification(
                category: .islamicNasheedMadheena,
                confidence: 0.9,
                subcategory: "Madheena",
                contentSummary: "Islamic song",
                primaryTheme: "Devotion",
                audioSignals: [],
                visualSignals: [],
                avoidMisclassification: ["nature"],
                keywords: ["madheena"],
                source: "test"
            )
        )
        #expect(result.hashtags.contains("shorts"))
        #expect(result.hashtags.contains("viral"))
        #expect(result.hashtags.contains("trending"))
        #expect(result.hashtags.contains("cooking"))
        #expect(result.hashtags.count <= AppConstants.hashtagCount)
    }
}
