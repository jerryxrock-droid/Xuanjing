import Foundation

// MARK: - Timing Semantic Analyzer
final class TimingSemanticAnalyzer {

    // MARK: - Analyze
    func analyze(_ question: String, category: TimingCategory) -> SemanticResult {
        let normalizedText = question.lowercased()

        // 1. Extract keywords
        let matchedKeywords = matchKeywords(normalizedText, category: category)

        // 2. Analyze sentiment
        let sentiment = analyzeSentiment(normalizedText)

        // 3. Calculate dimension weights
        let dimensionWeights = aggregateDimensionWeights(matchedKeywords)

        // 4. Calculate urgency level
        let urgencyLevel = calculateUrgency(normalizedText, matchedKeywords: matchedKeywords)

        // 5. Generate targeted advice
        let advice = generateSemanticAdvice(question: question, sentiment: sentiment, matchedKeywords: matchedKeywords, urgencyLevel: urgencyLevel)

        return SemanticResult(
            extractedKeywords: matchedKeywords.map { $0.keyword },
            sentiment: sentiment,
            dimensionWeights: dimensionWeights,
            urgencyLevel: urgencyLevel,
            advice: advice
        )
    }

    // MARK: - Adjust Scores
    func adjustScores(_ baseScores: [Int], using result: SemanticResult, seed: Int) -> [Int] {
        // Dimension order: [overall, love, career, wealth, action]
        let dimensions: [TimingDimension] = [.overall, .love, .career, .wealth, .action]

        var adjusted = baseScores

        for (index, dimension) in dimensions.enumerated() {
            guard index < adjusted.count else { break }

            let weight = result.weight(for: dimension)

            // Apply weight with non-linear scaling (diminishing returns at extremes)
            var adjustment = weight

            // If weight is beyond ±15, apply diminishing returns
            if abs(weight) > 15 {
                adjustment = weight > 0 ? 15 + (weight - 15) / 2 : -15 + (weight + 15) / 2
            }

            // Apply urgency bonus for positive/negative adjustments
            if result.urgencyLevel >= 8 && adjustment > 0 {
                adjustment += 3
            } else if result.urgencyLevel <= 3 && adjustment < 0 {
                adjustment -= 3
            }

            adjusted[index] = max(30, min(98, adjusted[index] + adjustment))
        }

        // Overall score should be average of dimensions but influenced by semantic result
        let dimensionAvg = (adjusted[1] + adjusted[2] + adjusted[3] + adjusted[4]) / 4
        let overallWeight = result.weight(for: .overall)
        adjusted[0] = max(30, min(98, (dimensionAvg + adjusted[0]) / 2 + overallWeight / 2))

        return adjusted
    }

    // MARK: - Keyword Matching
    private func matchKeywords(_ text: String, category: TimingCategory) -> [KeywordMapping] {
        let categoryKeywords = KeywordLibrary.keywords(for: category)
        return categoryKeywords.filter { text.contains($0.keyword) }
    }

    // MARK: - Sentiment Analysis
    private func analyzeSentiment(_ text: String) -> Sentiment {
        let positiveCount = KeywordLibrary.positiveKeywords.filter { text.contains($0) }.count
        let negativeCount = KeywordLibrary.negativeKeywords.filter { text.contains($0) }.count

        if positiveCount > negativeCount {
            return .positive
        } else if negativeCount > positiveCount {
            return .negative
        }
        return .neutral
    }

    // MARK: - Dimension Weights Aggregation
    private func aggregateDimensionWeights(_ matches: [KeywordMapping]) -> [TimingDimension: Int] {
        var weights: [TimingDimension: Int] = [:]

        for match in matches {
            let currentWeight = weights[match.dimension] ?? 0
            weights[match.dimension] = currentWeight + match.weight
        }

        // Clamp weights to ±20
        for (dim, weight) in weights {
            weights[dim] = max(-20, min(20, weight))
        }

        return weights
    }

    // MARK: - Urgency Calculation
    private func calculateUrgency(_ text: String, matchedKeywords: [KeywordMapping]) -> Int {
        var urgency = 5 // Default neutral

        // Check urgency keywords
        let urgentCount = KeywordLibrary.urgentKeywords.filter { text.contains($0) }.count
        let delayCount = KeywordLibrary.delayKeywords.filter { text.contains($0) }.count

        urgency += urgentCount * 2
        urgency -= delayCount * 2

        // Add urgency bonus from matched keywords
        let keywordUrgency = matchedKeywords.reduce(0) { $0 + $1.urgencyBonus }
        urgency += keywordUrgency / 3

        return max(0, min(10, urgency))
    }

    // MARK: - Semantic Advice Generation
    private func generateSemanticAdvice(question: String, sentiment: Sentiment, matchedKeywords: [KeywordMapping], urgencyLevel: Int) -> String {
        var advice = ""

        // Based on sentiment
        switch sentiment {
        case .positive:
            if urgencyLevel >= 7 {
                advice = "时机成熟，宜果断行动"
            } else {
                advice = "能量正面，可积极推进"
            }
        case .negative:
            if urgencyLevel >= 7 {
                advice = "虽有顾虑，但事态紧迫仍需行动"
            } else {
                advice = "建议先调整心态，谨慎行事"
            }
        case .neutral:
            if urgencyLevel >= 8 {
                advice = "时机稍纵即逝，建议尽快行动"
            } else {
                advice = "时机平稳，可按计划推进"
            }
        }

        // Add keyword-specific advice
        if let firstMatch = matchedKeywords.first {
            let w = firstMatch.weight
            if w >= 15 {
                advice = "「\(firstMatch.keyword)」相关事宜运势旺盛"
            } else if w <= -15 {
                advice = "「\(firstMatch.keyword)」相关事宜需格外谨慎"
            }
        }

        return advice
    }

    // MARK: - Cross-Dimension Influence
    func calculateCrossDimensionInfluence(_ result: SemanticResult, seed: Int) -> [TimingDimension: Int] {
        var influences: [TimingDimension: Int] = [:]

        // Love decisions often affect career
        if result.extractedKeywords.contains("表白") || result.extractedKeywords.contains("求婚") {
            influences[.career] = (result.weight(for: .love) > 0) ? 5 : -5
        }

        // Wealth decisions affect overall stress
        if result.extractedKeywords.contains("投资") || result.extractedKeywords.contains("亏损") {
            let wealthWeight = result.weight(for: .wealth)
            influences[.action] = wealthWeight / 2
            influences[.overall] = wealthWeight / 3
        }

        // Career stress affects love life
        if result.extractedKeywords.contains("跳槽") || result.extractedKeywords.contains("辞职") {
            influences[.love] = -3
        }

        return influences
    }
}