import SwiftUI
import Charts

/// A labelled data point for `OSChart`.
@objc(OSChartDatum)
public final class OSChartDatum: NSObject, @unchecked Sendable {
    /// The category label.
    @objc public let label: String
    /// The numeric value.
    @objc public let value: Double

    /// Creates a data point.
    @objc public init(label: String, value: Double) {
        self.label = label
        self.value = value
        super.init()
    }

    /// Creates a data point.
    @objc(datumWithLabel:value:)
    public static func datum(label: String, value: Double) -> OSChartDatum {
        OSChartDatum(label: label, value: value)
    }
}

/// A named series of values for multi-series charts (e.g. stacked area).
///
/// Values are assumed to be evenly spaced in time, one sample per `interval`
/// second by default; the chart's X axis counts back from "now".
@objc(OSChartSeries)
public final class OSChartSeries: NSObject, @unchecked Sendable {
    /// Series name (shown in legends/labels).
    @objc public let name: String
    /// The values in chronological order.
    @objc public let values: [Double]
    /// Optional series color.
    @objc public let color: OSColor?

    /// Creates a series.
    @objc public init(name: String, values: [Double], color: OSColor?) {
        self.name = name
        self.values = values
        self.color = color
        super.init()
    }

    /// Creates a series with a default palette color.
    @objc(seriesWithName:values:)
    public static func series(_ name: String, values: [Double]) -> OSChartSeries {
        OSChartSeries(name: name, values: values, color: nil)
    }

    /// Creates a series with an explicit color.
    @objc(seriesWithName:values:color:)
    public static func series(_ name: String, values: [Double], color: OSColor) -> OSChartSeries {
        OSChartSeries(name: name, values: values, color: color)
    }
}

/// The Objective-C face of Swift Charts.
@objc(OSChart)
public final class OSChart: OSView {
    /// Creates a bar chart from `data`.
    @available(macOS 13.0, iOS 16.0, *)
    @objc(barChart:)
    public static func barChart(_ data: [OSChartDatum]) -> OSChart {
        OSChart(render: {
            AnyView(
                Chart(data, id: \.label) { datum in
                    BarMark(
                        x: .value("Label", datum.label),
                        y: .value("Value", datum.value)
                    )
                }
            )
        })
    }

    /// Creates a stacked area chart from one or more named series, one sample
    /// per second. The X axis counts back from "now" (`-45s`, `-30s`, `-15s`,
    /// `now`) and the Y axis is labelled with `valueLabel`.
    @available(macOS 13.0, iOS 16.0, *)
    @objc(stackedAreaChart:valueLabel:)
    public static func stackedAreaChart(_ series: [OSChartSeries], valueLabel: String) -> OSChart {
        stackedAreaChart(series, valueLabel: valueLabel, interval: 1.0)
    }

    /// Creates a stacked area chart from one or more named series with an
    /// explicit interval between samples (seconds).
    @available(macOS 13.0, iOS 16.0, *)
    @objc(stackedAreaChart:valueLabel:interval:)
    public static func stackedAreaChart(
        _ series: [OSChartSeries],
        valueLabel: String,
        interval: Double
    ) -> OSChart {
        let safeInterval = interval > 0 ? interval : 1.0
        let count = series.map(\.values.count).max() ?? 0
        let span = Double(max(count - 1, 1)) * safeInterval
        let palette: [Color] = [.blue, .orange, .green, .purple, .red]

        // Pick a readable time-axis stride.
        let step: Double
        if span > 30 * safeInterval {
            step = 15 * safeInterval
        } else if span > 10 * safeInterval {
            step = 5 * safeInterval
        } else {
            step = safeInterval
        }
        let ticks = stride(from: -(floor(span / step) * step), through: 0, by: step).map { $0 }

        return OSChart(render: {
            AnyView(
                Chart {
                    ForEach(Array(series.enumerated()), id: \.offset) { seriesIndex, item in
                        ForEach(Array(item.values.enumerated()), id: \.offset) { index, value in
                            AreaMark(
                                x: .value("Time", (Double(index) - Double(count - 1)) * safeInterval),
                                y: .value("Value", value),
                                stacking: .standard
                            )
                            .foregroundStyle(item.color?.color ?? palette[seriesIndex % palette.count])
                        }
                    }
                }
                .chartXScale(domain: [-span - safeInterval * 0.5, safeInterval * 0.5])
                .chartXAxis {
                    AxisMarks(values: ticks) { value in
                        AxisGridLine()
                        AxisTick()
                        AxisValueLabel {
                            if let seconds = value.as(Double.self) {
                                Text(seconds == 0 ? "now" : "\(Int(seconds))s")
                            }
                        }
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .trailing) { _ in
                        AxisGridLine()
                        AxisTick()
                        AxisValueLabel()
                    }
                }
                .chartYAxisLabel(valueLabel)
            )
        })
    }
}
