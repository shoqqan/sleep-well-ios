import UIKit

/// 24-hour dial from the design: midnight on top, the planned night as a coloured arc,
/// and a dot for "now". Drawn with CAShapeLayers; its size comes from Storyboard constraints.
final class SleepDialView: UIView {

    var schedule: SleepSchedule = .default {
        didSet { setNeedsLayout() }
    }

    /// Orange arc while sleeping, purple while awake.
    var isSleeping = false {
        didSet { setNeedsLayout() }
    }

    private static let minutesPerDay: CGFloat = 24 * 60
    private static let labeledHours = [0, 6, 12, 18]

    private let trackLayer = CAShapeLayer()
    private let ticksLayer = CAShapeLayer()
    private let arcLayer = CAShapeLayer()
    private let bedtimeKnob = CAShapeLayer()
    private let wakeKnob = CAShapeLayer()
    private let nowDot = CAShapeLayer()
    private var hourLabels: [CATextLayer] = []

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUpLayers()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpLayers()
    }

    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()
        let radius = min(bounds.width, bounds.height) / 2
        guard radius > 0 else { return }
        let ringWidth = radius * 0.16
        let ringRadius = radius - ringWidth / 2
        let center = CGPoint(x: bounds.midX, y: bounds.midY)

        trackLayer.lineWidth = ringWidth
        trackLayer.path = UIBezierPath(arcCenter: center, radius: ringRadius, startAngle: 0,
                                       endAngle: .pi * 2, clockwise: true).cgPath

        let start = Self.angle(forMinutes: CGFloat(schedule.bedtimeMinutes))
        var end = Self.angle(forMinutes: CGFloat(schedule.wakeMinutes))
        if end <= start { end += .pi * 2 }
        arcLayer.lineWidth = ringWidth
        arcLayer.strokeColor = arcColor.cgColor
        arcLayer.path = UIBezierPath(arcCenter: center, radius: ringRadius, startAngle: start,
                                     endAngle: end, clockwise: true).cgPath

        layoutKnob(bedtimeKnob, angle: start, center: center, radius: ringRadius, size: ringWidth * 0.8)
        layoutKnob(wakeKnob, angle: end, center: center, radius: ringRadius, size: ringWidth * 0.8)
        wakeKnob.fillColor = UIColor(resource: .orange500).cgColor

        let innerRadius = radius - ringWidth - 10
        hourLabels.forEach { $0.contentsScale = traitCollection.displayScale }
        layoutTicks(center: center, radius: innerRadius)
        layoutHourLabels(center: center, radius: innerRadius - 18)

        let now = Calendar.current.dateComponents([.hour, .minute], from: Date())
        let nowMinutes = CGFloat((now.hour ?? 0) * 60 + (now.minute ?? 0))
        layoutKnob(nowDot, angle: Self.angle(forMinutes: nowMinutes), center: center,
                   radius: innerRadius, size: 8)
    }

    // MARK: - Private

    private var arcColor: UIColor {
        isSleeping ? UIColor(resource: .orange500) : UIColor(resource: .purple500)
    }

    /// 0:00 points up, the dial goes clockwise.
    private static func angle(forMinutes minutes: CGFloat) -> CGFloat {
        minutes / minutesPerDay * .pi * 2 - .pi / 2
    }

    private static func point(center: CGPoint, radius: CGFloat, angle: CGFloat) -> CGPoint {
        CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
    }

    private func setUpLayers() {
        backgroundColor = .clear
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = UIColor.white.withAlphaComponent(0.08).cgColor

        arcLayer.fillColor = UIColor.clear.cgColor
        arcLayer.lineCap = .round

        ticksLayer.strokeColor = UIColor(resource: .gray400).withAlphaComponent(0.6).cgColor
        ticksLayer.lineWidth = 2
        ticksLayer.lineCap = .round

        bedtimeKnob.fillColor = UIColor(resource: .purple400).cgColor
        nowDot.fillColor = UIColor.white.cgColor

        [trackLayer, arcLayer, ticksLayer, bedtimeKnob, wakeKnob, nowDot].forEach(layer.addSublayer)

        hourLabels = Self.labeledHours.map { hour in
            let text = CATextLayer()
            text.string = String(hour)
            text.fontSize = 13
            text.foregroundColor = UIColor(resource: .gray400).cgColor
            text.alignmentMode = .center
            layer.addSublayer(text)
            return text
        }
    }

    private func layoutKnob(_ knob: CAShapeLayer, angle: CGFloat, center: CGPoint, radius: CGFloat, size: CGFloat) {
        let point = Self.point(center: center, radius: radius, angle: angle)
        let rect = CGRect(x: point.x - size / 2, y: point.y - size / 2, width: size, height: size)
        knob.path = UIBezierPath(ovalIn: rect).cgPath
    }

    private func layoutTicks(center: CGPoint, radius: CGFloat) {
        let path = UIBezierPath()
        for hour in 0..<24 {
            let angle = Self.angle(forMinutes: CGFloat(hour * 60))
            let length: CGFloat = hour % 6 == 0 ? 10 : 5
            path.move(to: Self.point(center: center, radius: radius, angle: angle))
            path.addLine(to: Self.point(center: center, radius: radius - length, angle: angle))
        }
        ticksLayer.path = path.cgPath
    }

    private func layoutHourLabels(center: CGPoint, radius: CGFloat) {
        for (index, hour) in Self.labeledHours.enumerated() {
            let point = Self.point(center: center, radius: radius,
                                   angle: Self.angle(forMinutes: CGFloat(hour * 60)))
            hourLabels[index].frame = CGRect(x: point.x - 14, y: point.y - 9, width: 28, height: 18)
        }
    }
}
