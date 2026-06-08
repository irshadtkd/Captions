import Foundation

enum PromptBuilder {
    // MARK: - Classification

    static func classificationPrompt(
        language: AppLanguage,
        transcript: String,
        frameCount: Int,
        heuristicHint: ContentClassification?
    ) -> String {
        let hintBlock: String
        if let hint = heuristicHint, hint.confidence > 0.3 {
            hintBlock = """
            Heuristic pre-scan (use as a clue, verify with audio/frames):
            - Suggested category: \(hint.category.rawValue) (\(hint.category.displayName))
            - Confidence: \(hint.confidence)
            - Theme: \(hint.primaryTheme)
            - Summary: \(hint.contentSummary)
            """
        } else {
            hintBlock = "Heuristic pre-scan: inconclusive."
        }

        return """
        You are an expert classifier for YouTube vlog and Shorts videos.

        Classify the ACTUAL content for a YouTube vlogger who needs accurate video titles.
        Prioritize AUDIO and speech over misleading B-roll (e.g. nature backgrounds during a talking vlog or Islamic song).

        Transcript / speech (may be partial):
        \(transcript.isEmpty ? "(No transcript — rely on audio + \(frameCount) frames)" : transcript)

        Visual frames provided: \(frameCount)

        \(hintBlock)

        Choose category from EXACTLY one of these raw values:
        islamic_nasheed_madheena, islamic_quran_recitation, islamic_lecture_dua, islamic_general,
        music_song, education_tutorial, comedy_entertainment, lifestyle_vlog, nature_environment,
        food_cooking, sports_fitness, news_information, gaming, other

        Respond ONLY with valid JSON:
        {
          "classification": {
            "category": "lifestyle_vlog",
            "confidence": 0.95,
            "subcategory": "Travel vlog",
            "contentSummary": "What the video is actually about in 2-3 sentences",
            "primaryTheme": "Core theme in a few words",
            "audioSignals": ["what you hear"],
            "visualSignals": ["what you see"],
            "avoidMisclassification": ["topics to avoid in titles"],
            "keywords": ["relevant", "terms"]
          }
        }
        """
    }

    // MARK: - Generation (titles + hashtags only)

    static func generationPrompt(
        language: AppLanguage,
        transcript: String,
        frameCount: Int,
        classification: ContentClassification
    ) -> String {
        """
        You are an elite YouTube title strategist for vloggers and Shorts creators.
        Your ONLY job is headline-style VIDEO TITLES that maximize click-through rate (CTR).

        TARGET USER: YouTube vlogger uploading this exact video.

        LOCKED CONTENT CLASSIFICATION (titles MUST match this — no topic drift):
        - Category: \(classification.category.displayName) (\(classification.category.rawValue))
        - Confidence: \(classification.confidence)
        - Subcategory: \(classification.subcategory)
        - Actual content: \(classification.contentSummary)
        - Primary theme: \(classification.primaryTheme)
        - Audio signals: \(classification.audioSignals.joined(separator: "; "))
        - Visual signals: \(classification.visualSignals.joined(separator: "; "))
        - NEVER write titles about: \(classification.avoidMisclassification.joined(separator: ", "))
        - Use these concepts where accurate: \(classification.keywords.joined(separator: ", "))

        \(categorySpecificGuidance(classification.category))

        Transcript / vlog speech:
        \(transcript.isEmpty ? "(No transcript — use classification and frames; stay accurate)" : transcript)

        Visual frames: \(frameCount)

        TITLE RULES (strict):
        - Generate EXACTLY \(AppConstants.titleCount) options in \(language.displayName) only.
        - Each output is a YouTube VIDEO TITLE (headline), NOT a subtitle, caption line, or transcript excerpt.
        - Length: ideally 40–70 characters; never exceed 100 characters.
        - Styles to mix: curiosity gap, benefit-driven, emotional hook, question, number/list, "How I…", "Why…", surprise, story tease.
        - Must be catchy, specific to THIS video, and honest (no false clickbait).
        - Every title must be distinct in angle and wording.
        - Optimize for CTR while staying truthful to the video content.
        - Do NOT generate description text, subtitle lines, or social post captions.

        HASHTAG RULES (unchanged — English only):
        \(hashtagRules(classification: classification))

        Respond ONLY with valid JSON:
        {
          "analysis": {
            "summary": "Brief content summary for the creator",
            "mainTopic": "...",
            "targetAudience": "YouTube viewers interested in ...",
            "emotionalTone": "...",
            "viralHooks": ["hook ideas used in titles"],
            "keywords": ["..."]
          },
          "titles": ["Title 1", "Title 2", "Title 3", "Title 4", "Title 5", "Title 6", "Title 7", "Title 8", "Title 9", "Title 10"],
          "captions": [],
          "description": "",
          "hashtags": ["shorts", "viral", "topicTag"]
        }

        The "titles" array MUST contain exactly \(AppConstants.titleCount) strings.
        The "captions" array MUST be empty [].
        The "description" MUST be an empty string "".
        The "hashtags" array MUST contain exactly \(AppConstants.hashtagCount) English strings without # prefix.
        """
    }

    static func combinedGenerationPrompt(language: AppLanguage, transcript: String, frameCount: Int) -> String {
        generationPrompt(
            language: language,
            transcript: transcript,
            frameCount: frameCount,
            classification: ContentClassification.unknown
        )
    }

    static func groqGenerationPrompt(
        language: AppLanguage,
        transcript: String,
        frameCount: Int,
        classification: ContentClassification
    ) -> String {
        generationPrompt(
            language: language,
            transcript: transcript,
            frameCount: frameCount,
            classification: classification
        )
    }

    // MARK: - Category guidance

    private static func categorySpecificGuidance(_ category: ContentCategory) -> String {
        switch category {
        case .lifestyleVlog:
            return """
            VLOG TITLE GUIDANCE:
            - Personal story, day-in-life, travel, routine, opinion, reaction, behind-the-scenes.
            - Hooks: "I tried…", "What happened when…", "Nobody talks about…", "The truth about…".
            """
        case .islamicNasheedMadheena:
            return """
            ISLAMIC NASHEED / MADHEENA TITLE GUIDANCE:
            - Spiritual, peaceful, devotional; reference Madheena, faith, blessings, Prophet, heart-touching.
            - Avoid nature/travel vlog titles unless central to the video.
            """
        case .islamicQuranRecitation:
            return """
            QURAN TITLE GUIDANCE: Reverent, tilawat, surah, reflection, Ramadan, peace.
            """
        case .islamicLectureDua, .islamicGeneral:
            return """
            ISLAMIC TITLE GUIDANCE: Faith, reminder, guidance, dua, community — respectful tone.
            """
        case .educationTutorial:
            return """
            TUTORIAL TITLE GUIDANCE: How-to, step-by-step, tips, mistakes, beginners, results.
            """
        case .comedyEntertainment:
            return """
            COMEDY TITLE GUIDANCE: Humor, relatable, unexpected twist, funny moment tease.
            """
        case .musicSong:
            return """
            MUSIC TITLE GUIDANCE: Song mood, emotion, lyrics theme — not unrelated topics.
            """
        case .natureEnvironment:
            return """
            NATURE TITLE GUIDANCE: Only if video is truly about scenery, wildlife, outdoors.
            """
        default:
            return """
            Stay strictly aligned with: \(category.displayName). Titles must reflect real video content.
            """
        }
    }

    private static func hashtagRules(classification: ContentClassification) -> String {
        if classification.category.isIslamic {
            return """
            - Include trending Shorts tags: shorts, viral, trending, youtube, explore, fyp
            - Add Islamic English tags where relevant: islam, muslim, nasheed, madheena, madina, quran, islamic, spiritual, peace, faith
            - Match subcategory. No non-English hashtags. No duplicates.
            """
        }
        return """
        - Include trending Shorts tags: shorts, viral, trending, youtube, explore, fyp, youtubeshorts
        - Add 8–12 niche English tags matching \(classification.category.displayName) and video topic
        - No non-English hashtags. No duplicates.
        """
    }
}
