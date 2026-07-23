import SwiftUI
import Charts

struct StatisticsView: View {
    @EnvironmentObject private var store: AppStore

    private var weekDays: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<7).compactMap { offset in
            calendar.date(byAdding: .day, value: offset - 6, to: today)
        }
    }

    private var weeklyPoints: [WeeklyPoint] {
        weekDays.map { day in
            let snippets = store.snippets.filter { Calendar.current.isDate($0.createdAt, inSameDayAs: day) }.count
            let captions = store.captions.filter { Calendar.current.isDate($0.createdAt, inSameDayAs: day) }.count
            return WeeklyPoint(date: day, snippets: snippets, captions: captions)
        }
    }

    private var totals: [TotalSlice] {
        [
            TotalSlice(label: "Snippets", value: store.stats.itemsAdded, color: Color("AppPrimary")),
            TotalSlice(label: "Captions", value: store.stats.entriesWritten, color: Color("AppAccent")),
            TotalSlice(label: "Favorites", value: store.stats.favouritesCount, color: Color("AppTextSecondary"))
        ]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    overviewRow

                    chartCard(title: "Last 7 Days") {
                        if weeklyPoints.allSatisfy({ $0.snippets == 0 && $0.captions == 0 }) {
                            emptyChartHint("Create snippets or captions to see activity.")
                        } else {
                            Chart {
                                ForEach(weeklyPoints) { point in
                                    BarMark(
                                        x: .value("Day", point.date, unit: .day),
                                        y: .value("Snippets", point.snippets)
                                    )
                                    .foregroundStyle(Color("AppPrimary"))
                                    .position(by: .value("Type", "Snippets"))

                                    BarMark(
                                        x: .value("Day", point.date, unit: .day),
                                        y: .value("Captions", point.captions)
                                    )
                                    .foregroundStyle(Color("AppAccent"))
                                    .position(by: .value("Type", "Captions"))
                                }
                            }
                            .chartXAxis {
                                AxisMarks(values: .stride(by: .day)) { _ in
                                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.4))
                                    AxisValueLabel(format: .dateTime.weekday(.narrow))
                                }
                            }
                            .chartYAxis {
                                AxisMarks(position: .leading)
                            }
                            .frame(height: 200)
                        }
                    }

                    chartCard(title: "Content Mix") {
                        if totals.allSatisfy({ $0.value == 0 }) {
                            emptyChartHint("Totals appear once you add content.")
                        } else {
                            Chart(totals) { slice in
                                BarMark(
                                    x: .value("Count", slice.value),
                                    y: .value("Type", slice.label)
                                )
                                .foregroundStyle(slice.color)
                                .cornerRadius(6)
                            }
                            .chartXAxis {
                                AxisMarks(position: .bottom)
                            }
                            .frame(height: 160)
                        }
                    }

                    chartCard(title: "Streak") {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("\(store.stats.streakDays) day\(store.stats.streakDays == 1 ? "" : "s")")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(Color("AppTextPrimary"))
                            ProgressView(value: min(Double(store.stats.streakDays) / 7.0, 1.0))
                                .tint(Color("AppPrimary"))
                            Text("Progress toward a 7-day weekly flame")
                                .font(.system(size: 13, design: .rounded))
                                .foregroundColor(Color("AppTextSecondary"))
                        }
                    }
                }
                .padding(16)
                .padding(.bottom, 24)
            }
            .safeBackground()
            .navigationTitle("Statistics")
        }
    }

    private var overviewRow: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                overviewTile(title: "Snippets", value: "\(store.stats.itemsAdded)")
                overviewTile(title: "Captions", value: "\(store.stats.entriesWritten)")
                overviewTile(title: "Favorites", value: "\(store.stats.favouritesCount)")
            }
            HStack(spacing: 10) {
                overviewTile(title: "Streak", value: "\(store.stats.streakDays)d")
                overviewTile(title: "Focus", value: "\(store.stats.focusSessionsCompleted)")
                overviewTile(
                    title: "Prompt",
                    value: store.isTodaysPromptCompleted ? "Done" : "Open"
                )
            }
        }
    }

    private func overviewTile(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(Color("AppTextPrimary"))
            Text(title)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color("AppSurface").opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func chartCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundColor(Color("AppTextPrimary"))
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color("AppSurface").opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func emptyChartHint(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 14, design: .rounded))
            .foregroundColor(Color("AppTextSecondary"))
            .frame(maxWidth: .infinity, minHeight: 120)
            .multilineTextAlignment(.center)
    }
}

private struct WeeklyPoint: Identifiable {
    var id: Date { date }
    let date: Date
    let snippets: Int
    let captions: Int
}

private struct TotalSlice: Identifiable {
    var id: String { label }
    let label: String
    let value: Int
    let color: Color
}
