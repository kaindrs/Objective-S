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

/// The Objective-C face of Swift Charts.
@objc(OSChart)
public final class OSChart: OSView {
    /// Creates a bar chart from `data`.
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
}
