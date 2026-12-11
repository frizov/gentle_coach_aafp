//
//  MoveAnalyticsView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import SwiftUI
import Charts

struct MoveAnalyticsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(MoveViewModel.self) private var viewModel

    @State private var timeframe: AnalyticsTimeframe = .thirtyDays
    @State private var barMetric: BarChartMetric = .calories
    @State private var barGrouping: BarChartGrouping = .daily
    @State private var trendMetric: PerformanceTrendMetric = .zenGrade
    @State private var pieMode: PieBreakdownMode = .category

    private var scopedActivities: [PhysicalActivityResponseDTO] {
        viewModel.activities(in: timeframe)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                headerBar

                Picker("Timeframe", selection: $timeframe) {
                    ForEach(AnalyticsTimeframe.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)

                MoveChartsSection(
                    timeframe: timeframe,
                    barMetric: $barMetric,
                    barGrouping: $barGrouping,
                    trendMetric: $trendMetric,
                    pieMode: $pieMode
                )
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .coachTopBanner()
        .bhutaneseOcherBackground()
        .toolbar(.hidden, for: .navigationBar)
    }

    private var headerBar: some View {
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.accentSaffron)
                    .padding(10)
                    .glassEffect(.regular, in: .circle)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text("Movement Insights")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.primaryText)

                Text("\(scopedActivities.count) session\(scopedActivities.count == 1 ? "" : "s") in period")
                    .font(.caption)
                    .foregroundStyle(Color.primaryText.opacity(0.65))
            }

            Spacer()
        }
    }
}

// MARK: - Reusable Move Charts Section

struct MoveChartsSection: View {
    @Environment(MoveViewModel.self) private var viewModel

    let timeframe: AnalyticsTimeframe
    @Binding var barMetric: BarChartMetric
    @Binding var barGrouping: BarChartGrouping
    @Binding var trendMetric: PerformanceTrendMetric
    @Binding var pieMode: PieBreakdownMode

    private var scopedActivities: [PhysicalActivityResponseDTO] {
        viewModel.activities(in: timeframe)
    }

    private var barPoints: [ActivityBarPoint] {
        viewModel.barChartPoints(timeframe: timeframe, grouping: barGrouping, metric: barMetric)
    }

    private var trendPoints: [PerformanceTrendPoint] {
        viewModel.performanceTrendPoints(timeframe: timeframe, metric: trendMetric)
    }

    private var pieSlices: [ActivityShareSlice] {
        viewModel.activityDistribution(timeframe: timeframe, mode: pieMode)
    }

    var body: some View {
        if scopedActivities.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "chart.bar.xaxis")
                    .font(.title)
                    .foregroundStyle(Color.accentSaffron)

                Text("No movement data for this period")
                    .font(.headline)
                    .foregroundStyle(Color.primaryText)

                Text("Switch to a wider timeframe above or log a session on the Move screen.")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.primaryText.opacity(0.65))
            }
            .frame(maxWidth: .infinity)
            .padding(28)
            .glassEffect(.regular, in: .rect(cornerRadius: 24))
        } else {
            VStack(alignment: .leading, spacing: 16) {
                VolumeBarChartCard(
                    points: barPoints,
                    metric: $barMetric,
                    grouping: $barGrouping
                )

                PerformanceLineChartCard(
                    points: trendPoints,
                    metric: $trendMetric
                )

                SessionDistributionPieCard(
                    slices: pieSlices,
                    totalSessions: scopedActivities.count,
                    mode: $pieMode
                )
            }
        }
    }
}

// MARK: - 1. Bar Chart Card

struct VolumeBarChartCard: View {
    let points: [ActivityBarPoint]
    @Binding var metric: BarChartMetric
    @Binding var grouping: BarChartGrouping

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Activity Volume")
                        .font(.headline)
                        .foregroundStyle(Color.primaryText)

                    Text("\(metric.rawValue) (\(metric.unit)) \(grouping.rawValue.lowercased())")
                        .font(.caption)
                        .foregroundStyle(Color.primaryText.opacity(0.65))
                }

                Spacer()

                Picker("Grouping", selection: $grouping) {
                    ForEach(BarChartGrouping.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.menu)
                .tint(Color.accentSaffron)
            }

            Picker("Metric", selection: $metric) {
                ForEach(BarChartMetric.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(.segmented)

            Chart(points) { point in
                BarMark(
                    x: .value("Date", point.label),
                    y: .value(metric.rawValue, point.value)
                )
                .foregroundStyle(Color.accentSaffron.gradient)
                .cornerRadius(6)
            }
            .frame(height: 190)
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3]))
                        .foregroundStyle(Color.primaryText.opacity(0.18))
                    AxisValueLabel()
                        .foregroundStyle(Color.primaryText.opacity(0.65))
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .foregroundStyle(Color.primaryText.opacity(0.65))
                }
            }
        }
        .padding(20)
        .glassEffect(.regular, in: .rect(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.accentSaffron.opacity(0.35), lineWidth: 1)
        }
    }
}

// MARK: - 2. Line Chart Card

struct PerformanceLineChartCard: View {
    let points: [PerformanceTrendPoint]
    @Binding var metric: PerformanceTrendMetric

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Performance Trend")
                        .font(.headline)
                        .foregroundStyle(Color.primaryText)

                    Text("Daily average \(metric.rawValue.lowercased()) (\(metric.unit))")
                        .font(.caption)
                        .foregroundStyle(Color.primaryText.opacity(0.65))
                }

                Spacer()

                Picker("Trend Metric", selection: $metric) {
                    ForEach(PerformanceTrendMetric.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.menu)
                .tint(Color.accentSaffron)
            }

            if points.count < 2 {
                Text("Log activities on at least 2 different days to display a trend line.")
                    .font(.caption)
                    .foregroundStyle(Color.primaryText.opacity(0.65))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 36)
            } else {
                Chart(points) { point in
                    AreaMark(
                        x: .value("Date", point.label),
                        y: .value(metric.rawValue, point.value)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.accentSaffron.opacity(0.32), Color.accentSaffron.opacity(0.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                    LineMark(
                        x: .value("Date", point.label),
                        y: .value(metric.rawValue, point.value)
                    )
                    .interpolationMethod(.catmullRom)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .foregroundStyle(Color.accentSaffron)

                    PointMark(
                        x: .value("Date", point.label),
                        y: .value(metric.rawValue, point.value)
                    )
                    .symbolSize(36)
                    .foregroundStyle(Color.accentSaffron)
                }
                .frame(height: 190)
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3]))
                            .foregroundStyle(Color.primaryText.opacity(0.18))
                        AxisValueLabel()
                            .foregroundStyle(Color.primaryText.opacity(0.65))
                    }
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .foregroundStyle(Color.primaryText.opacity(0.65))
                    }
                }
            }
        }
        .padding(20)
        .glassEffect(.regular, in: .rect(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.accentSaffron.opacity(0.35), lineWidth: 1)
        }
    }
}

// MARK: - 3. Pie / Donut Chart Card

struct SessionDistributionPieCard: View {
    let slices: [ActivityShareSlice]
    let totalSessions: Int
    @Binding var mode: PieBreakdownMode

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Session Breakdown")
                        .font(.headline)
                        .foregroundStyle(Color.primaryText)

                    Text("Completed sessions by \(mode.rawValue.lowercased())")
                        .font(.caption)
                        .foregroundStyle(Color.primaryText.opacity(0.65))
                }

                Spacer()

                Picker("Breakdown", selection: $mode) {
                    ForEach(PieBreakdownMode.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.menu)
                .tint(Color.accentSaffron)
            }

            Chart(slices) { slice in
                SectorMark(
                    angle: .value("Sessions", slice.count),
                    innerRadius: .ratio(0.58),
                    angularInset: 2.0
                )
                .cornerRadius(5)
                .foregroundStyle(slice.color)
            }
            .frame(height: 200)
            .chartBackground { proxy in
                GeometryReader { geo in
                    if let plotFrame = proxy.plotFrame {
                        let frame = geo[plotFrame]
                        VStack(spacing: 2) {
                            Text("\(totalSessions)")
                                .font(.title2.weight(.bold))
                                .foregroundStyle(Color.primaryText)
                            Text(totalSessions == 1 ? "session" : "sessions")
                                .font(.caption2)
                                .foregroundStyle(Color.primaryText.opacity(0.65))
                        }
                        .position(x: frame.midX, y: frame.midY)
                    }
                }
            }

            VStack(spacing: 8) {
                ForEach(slices) { slice in
                    HStack(spacing: 10) {
                        Circle()
                            .fill(slice.color)
                            .frame(width: 10, height: 10)

                        Text(slice.name)
                            .font(.subheadline)
                            .foregroundStyle(Color.primaryText)

                        Spacer()

                        let percentage = totalSessions > 0
                            ? Int((Double(slice.count) / Double(totalSessions) * 100).rounded())
                            : 0

                        Text("\(slice.count) (\(percentage)%)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.primaryText.opacity(0.75))
                    }
                }
            }
            .padding(.top, 4)
        }
        .padding(20)
        .glassEffect(.regular, in: .rect(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.accentSaffron.opacity(0.35), lineWidth: 1)
        }
    }
}

#Preview {
    MoveAnalyticsView()
        .environment(MoveViewModel())
        .preferredColorScheme(.dark)
}
