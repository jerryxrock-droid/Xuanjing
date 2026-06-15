import SwiftUI

// MARK: - Radar Chart View
struct TimingRadarChart: View {
    let scores: [TimingScore]
    @State private var animationProgress: CGFloat = 0

    private let dimensions = ["总体", "情感", "事业", "财运", "行动力"]
    private let maxValue: CGFloat = 100

    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let center = CGPoint(x: size / 2, y: size / 2)
            let radius = size / 2 - 40

            ZStack {
                // Background pentagon grid
                ForEach(1..<5) { level in
                    PentagonGridShape(level: CGFloat(level) / 4, sides: 5)
                        .stroke(ThemeColors.smokeGray.opacity(0.2), lineWidth: 1)
                        .frame(width: radius * 2, height: radius * 2)
                        .position(center)
                }

                // Axis lines
                ForEach(0..<5) { index in
                    let angle = angleFor(index: index)
                    Path { path in
                        path.move(to: center)
                        path.addLine(to: pointOnCircle(center: center, radius: radius, angle: angle))
                    }
                    .stroke(ThemeColors.smokeGray.opacity(0.3), lineWidth: 1)
                }

                // Score polygon
                PentagonShape(points: scorePoints(center: center, radius: radius))
                    .fill(
                        LinearGradient(
                            colors: [ThemeColors.nebulaPurple.opacity(0.6), ThemeColors.palaceGold.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .scaleEffect(animationProgress, anchor: .center)

                // Score polygon stroke
                PentagonShape(points: scorePoints(center: center, radius: radius))
                    .stroke(ThemeColors.palaceGold, lineWidth: 2)
                    .scaleEffect(animationProgress, anchor: .center)

                // Score points
                ForEach(0..<5) { index in
                    let point = scorePoint(center: center, radius: radius, index: index)
                    Circle()
                        .fill(ThemeColors.palaceGold)
                        .frame(width: 10, height: 10)
                        .position(point)
                        .scaleEffect(animationProgress, anchor: .center)
                }

                // Dimension labels
                ForEach(0..<5) { index in
                    let labelPoint = labelPoint(center: center, radius: radius + 25, index: index)
                    VStack(spacing: 2) {
                        Text(dimensions[index])
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(ThemeColors.moonlightSilver)

                        Text("\(scoreValue(for: index))")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(ThemeColors.palaceGold)
                    }
                    .position(labelPoint)
                    .opacity(Double(animationProgress))
                }

                // Center score
                VStack(spacing: 4) {
                    Text("\(overallScore)")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(ThemeColors.palaceGold)

                    Text("总体评分")
                        .font(.system(size: 12))
                        .foregroundColor(ThemeColors.smokeGray)
                }
                .position(center)
                .opacity(Double(animationProgress))
            }
            .frame(width: size, height: size)
        }
        .aspectRatio(1, contentMode: .fit)
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                animationProgress = 1
            }
        }
    }

    // MARK: - Helpers
    private func angleFor(index: Int) -> CGFloat {
        let anglePerSide = (360.0 / 5) * .pi / 180
        return anglePerSide * CGFloat(index) - .pi / 2
    }

    private func pointOnCircle(center: CGPoint, radius: CGFloat, angle: CGFloat) -> CGPoint {
        CGPoint(
            x: center.x + radius * cos(angle),
            y: center.y + radius * sin(angle)
        )
    }

    private func scorePoint(center: CGPoint, radius: CGFloat, index: Int) -> CGPoint {
        let value = CGFloat(scoreValue(for: index)) / maxValue
        let angle = angleFor(index: index)
        let r = radius * value
        return pointOnCircle(center: center, radius: r, angle: angle)
    }

    private func scorePoints(center: CGPoint, radius: CGFloat) -> [CGPoint] {
        (0..<5).map { scorePoint(center: center, radius: radius, index: $0) }
    }

    private func labelPoint(center: CGPoint, radius: CGFloat, index: Int) -> CGPoint {
        let angle = angleFor(index: index)
        return pointOnCircle(center: center, radius: radius, angle: angle)
    }

    private func scoreValue(for index: Int) -> Int {
        guard index < scores.count else { return 50 }
        return scores[index].score
    }

    private var overallScore: Int {
        scores.first { $0.dimension == "总体" }?.score ?? 0
    }
}

// MARK: - Pentagon Shape
struct PentagonShape: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard !points.isEmpty else { return path }

        path.move(to: points[0])
        for i in 1..<points.count {
            path.addLine(to: points[i])
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Pentagon Grid Shape
struct PentagonGridShape: Shape {
    let level: CGFloat  // 0.0 to 1.0
    let sides: Int

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let maxRadius = min(rect.width, rect.height) / 2
        let radius = maxRadius * level

        var path = Path()
        let anglePerSide = (360.0 / CGFloat(sides)) * .pi / 180
        let startAngle = -CGFloat.pi / 2

        for i in 0..<sides {
            let angle = startAngle + anglePerSide * CGFloat(i)
            let point = CGPoint(
                x: center.x + radius * cos(angle),
                y: center.y + radius * sin(angle)
            )

            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

#Preview {
    TimingRadarChart(scores: [
        TimingScore(dimension: "总体", score: 78, description: ""),
        TimingScore(dimension: "情感", score: 85, description: ""),
        TimingScore(dimension: "事业", score: 72, description: ""),
        TimingScore(dimension: "财运", score: 65, description: ""),
        TimingScore(dimension: "行动力", score: 80, description: "")
    ])
    .frame(width: 300, height: 300)
    .background(ThemeColors.deepBlack)
}