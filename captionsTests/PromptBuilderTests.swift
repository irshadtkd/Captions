import Testing
@testable import captions

struct PromptBuilderTests {
    @Test func promptIncludesLanguage() {
        let prompt = PromptBuilder.combinedGenerationPrompt(
            language: .malayalam,
            transcript: "test transcript",
            frameCount: 5
        )
        #expect(prompt.contains("Malayalam"))
        #expect(prompt.contains("test transcript"))
        #expect(prompt.contains("5"))
        #expect(prompt.contains("EXACTLY \(AppConstants.titleCount) options"))
        #expect(prompt.contains("VIDEO TITLE"))
        #expect(prompt.contains("\"captions\": []"))
        #expect(prompt.contains("ALL hashtags in ENGLISH only"))
        #expect(prompt.contains("shorts, viral, trending"))
    }

    @Test func jsonParserExtractsObject() throws {
        let raw = """
        Here is JSON:
        ```json
        {"analysis":{"summary":"s","mainTopic":"t","targetAudience":"a","emotionalTone":"e","viralHooks":[],"keywords":[]},"titles":["t1"],"captions":["c1"],"description":"d","hashtags":["shorts"]}
        ```
        """
        let payload = try JSONResponseParser.decodeAIResponse(from: raw)
        #expect(payload.titles.count == 1)
        #expect(payload.hashtags.first == "shorts")
    }
}
