import Testing
@testable import captions

struct ContentClassificationHeuristicsTests {
    @Test func detectsMadheenaFromTranscript() {
        let result = ContentClassificationHeuristics.classify(
            transcript: "Beautiful Madheena song about love for the Prophet peace be upon him",
            frameCount: 8
        )
        #expect(result.category == .islamicNasheedMadheena)
        #expect(result.confidence >= 0.5)
        #expect(result.avoidMisclassification.contains("nature"))
    }

    @Test func doesNotClassifyIslamicAsNatureWhenKeywordsPresent() {
        let result = ContentClassificationHeuristics.classify(
            transcript: "nasheed allah muhammad spiritual peace",
            frameCount: 12
        )
        #expect(result.category.isIslamic)
        #expect(result.category != .natureEnvironment)
    }
}
