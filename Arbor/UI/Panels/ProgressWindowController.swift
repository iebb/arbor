import AppKit

/// Explorer's file-operation progress dialog.
///
///     Moving 1,204 items from Downloads to Documents
///     34% complete                                   ⏸  ✕
///     [██████████░░░░░░░░░░░░░░░░░]   (a speed graph with More details)
///     Name: IMG_0412.jpg
///     Time remaining: About 2 minutes
///     Items remaining: 812 (1.9 GB)
///     ⌄ More details / ⌃ Fewer details
///
/// It appears only when an operation takes a while. With no `OperationProgress` (archive tools,
/// which can't report progress) it shows an indeterminate bar, and Cancel only when given `onCancel`.
final class ProgressWindowController: NSWindowController {
    private static let detailsKey = "ProgressShowsDetails"

    private let progress: OperationProgress?
    /// Cancel for work without an `OperationProgress` (archive tools).
    private let onCancel: (() -> Void)?
    private var cancelRequested = false
    private let headerLabel = NSTextField.label("", size: 12, color: .secondaryLabelColor)
    private let percentLabel = NSTextField.label("", size: 17, weight: .regular)
    private let graph = TransferGraphView()
    private let indeterminateBar = NSProgressIndicator()
    private let nameLabel = NSTextField.label("", size: 12)
    private let timeLabel = NSTextField.label("", size: 12)
    private let itemsLabel = NSTextField.label("", size: 12)
    private let detailsStack = NSStackView()
    private let detailsButton = NSButton()
    private let detailsTitle = NSButton()
    private var pauseButton: NSButton!
    private var cancelButton: NSButton!
    private var graphHeight: NSLayoutConstraint!
    /// "More details" sits under the details when they're shown, under the bar when they're not.
    private var togglerBelowDetails: NSLayoutConstraint!
    private var togglerBelowBar: NSLayoutConstraint!
    private var timer: Timer?
    private var pendingShow: DispatchWorkItem?
    private var finished = false
    private var samples: [(time: Date, bytes: Int64)] = []
    private var smoothedSpeed: Double = 0
    private var showsDetails: Bool

    private static let timeFormatter: DateComponentsFormatter = {
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .full
        formatter.maximumUnitCount = 1
        formatter.includesApproximationPhrase = true
        formatter.allowedUnits = [.hour, .minute, .second]
        return formatter
    }()

    init(title: String, highlights: [String] = [], progress: OperationProgress?, onCancel: (() -> Void)? = nil) {
        self.progress = progress
        self.onCancel = onCancel
        showsDetails = UserDefaults.standard.bool(forKey: Self.detailsKey)
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 460, height: 160),
            styleMask: [.titled, .miniaturizable],
            backing: .buffered,
            defer: true
        )
        panel.title = progress == nil ? title : String(localized: "Calculating…")
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false  // stays up while you work in other apps, like Explorer's
        super.init(window: panel)
        pauseButton = Self.roundButton(symbol: "pause.fill", target: self, action: #selector(pauseResume))
        cancelButton = Self.roundButton(symbol: "xmark", target: self, action: #selector(cancelPressed))

        headerLabel.attributedStringValue = Self.highlighted(title, highlights)
        headerLabel.lineBreakMode = .byTruncatingMiddle
        headerLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        percentLabel.stringValue = progress == nil ? "" : String(localized: "Calculating…")

        indeterminateBar.translatesAutoresizingMaskIntoConstraints = false
        indeterminateBar.isIndeterminate = true
        indeterminateBar.style = .bar
        graph.translatesAutoresizingMaskIntoConstraints = false

        for label in [nameLabel, timeLabel, itemsLabel] {
            label.lineBreakMode = .byTruncatingMiddle
            label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        }
        detailsStack.orientation = .vertical
        detailsStack.alignment = .leading
        detailsStack.spacing = 4
        detailsStack.translatesAutoresizingMaskIntoConstraints = false
        [nameLabel, timeLabel, itemsLabel].forEach(detailsStack.addArrangedSubview)

        detailsButton.bezelStyle = .disclosure
        detailsButton.setButtonType(.pushOnPushOff)
        detailsButton.title = ""
        detailsButton.target = self
        detailsButton.action = #selector(toggleDetails)
        detailsButton.translatesAutoresizingMaskIntoConstraints = false
        detailsTitle.isBordered = false
        detailsTitle.font = .systemFont(ofSize: 12)
        detailsTitle.target = self
        detailsTitle.action = #selector(toggleDetails)
        detailsTitle.translatesAutoresizingMaskIntoConstraints = false
        pauseButton.setAccessibilityLabel(String(localized: "Pause"))
        pauseButton.toolTip = String(localized: "Pause")
        cancelButton.setAccessibilityLabel(String(localized: "Cancel"))
        cancelButton.toolTip = String(localized: "Cancel")
        cancelButton.keyEquivalent = "\u{1b}"

        let content = WindowBackgroundView()
        content.translatesAutoresizingMaskIntoConstraints = false
        let bar: NSView = progress == nil ? indeterminateBar : graph
        [headerLabel, percentLabel, pauseButton, cancelButton, bar, detailsStack, detailsButton, detailsTitle].forEach(content.addSubview)
        graphHeight = graph.heightAnchor.constraint(equalToConstant: 14)
        let barToDetails = detailsStack.topAnchor.constraint(equalTo: bar.bottomAnchor, constant: 10)
        NSLayoutConstraint.activate([
            content.widthAnchor.constraint(equalToConstant: 460),
            headerLabel.topAnchor.constraint(equalTo: content.topAnchor, constant: 16),
            headerLabel.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            headerLabel.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            percentLabel.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 8),
            percentLabel.leadingAnchor.constraint(equalTo: headerLabel.leadingAnchor),
            percentLabel.trailingAnchor.constraint(lessThanOrEqualTo: pauseButton.leadingAnchor, constant: -8),
            cancelButton.trailingAnchor.constraint(equalTo: headerLabel.trailingAnchor),
            cancelButton.centerYAnchor.constraint(equalTo: percentLabel.centerYAnchor),
            pauseButton.trailingAnchor.constraint(equalTo: cancelButton.leadingAnchor, constant: -6),
            pauseButton.centerYAnchor.constraint(equalTo: percentLabel.centerYAnchor),
            bar.topAnchor.constraint(equalTo: percentLabel.bottomAnchor, constant: 12),
            bar.leadingAnchor.constraint(equalTo: headerLabel.leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: headerLabel.trailingAnchor),
            barToDetails,
            detailsStack.leadingAnchor.constraint(equalTo: headerLabel.leadingAnchor),
            detailsStack.trailingAnchor.constraint(equalTo: headerLabel.trailingAnchor),
            detailsButton.leadingAnchor.constraint(equalTo: headerLabel.leadingAnchor, constant: -2),
            detailsButton.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -14),
            detailsTitle.leadingAnchor.constraint(equalTo: detailsButton.trailingAnchor, constant: 2),
            detailsTitle.centerYAnchor.constraint(equalTo: detailsButton.centerYAnchor),
        ])
        togglerBelowDetails = detailsButton.topAnchor.constraint(equalTo: detailsStack.bottomAnchor, constant: 10)
        togglerBelowBar = detailsButton.topAnchor.constraint(equalTo: bar.bottomAnchor, constant: 12)
        if progress == nil {
            [pauseButton, detailsButton, detailsTitle, detailsStack].forEach { $0?.isHidden = true }
            cancelButton.isHidden = onCancel == nil
            detailsButton.removeFromSuperview()
            detailsTitle.removeFromSuperview()
            detailsStack.removeFromSuperview()
            indeterminateBar.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -18).isActive = true
        } else {
            graphHeight.isActive = true
        }
        panel.contentView = content
        applyDetails(animate: false)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    /// The header with the from/to folder names in the accent colour, like Explorer's links.
    private static func highlighted(_ text: String, _ highlights: [String]) -> NSAttributedString {
        let result = NSMutableAttributedString(string: text, attributes: [.font: NSFont.systemFont(ofSize: 12), .foregroundColor: NSColor.secondaryLabelColor])
        var searchStart = text.startIndex
        for word in highlights where !word.isEmpty {
            guard let range = text.range(of: word, range: searchStart..<text.endIndex) else { continue }
            result.addAttribute(.foregroundColor, value: NSColor.controlAccentColor, range: NSRange(range, in: text))
            searchStart = range.upperBound
        }
        return result
    }

    private static func roundButton(symbol: String, target: AnyObject, action: Selector) -> NSButton {
        let button = NSButton(image: NSImage.symbol(symbol, size: 11, weight: .semibold) ?? NSImage(), target: target, action: action)
        button.bezelStyle = .circular
        button.translatesAutoresizingMaskIntoConstraints = false
        button.widthAnchor.constraint(equalToConstant: 28).isActive = true
        button.heightAnchor.constraint(equalToConstant: 28).isActive = true
        return button
    }

    private func applyDetails(animate: Bool) {
        guard progress != nil else { fitWindow(animate: false); return }
        detailsButton.state = showsDetails ? .on : .off
        detailsStack.isHidden = !showsDetails
        togglerBelowDetails.isActive = showsDetails
        togglerBelowBar.isActive = !showsDetails
        graph.showsSpeed = showsDetails
        graphHeight.constant = showsDetails ? 78 : 14
        detailsTitle.title = showsDetails ? String(localized: "Fewer details") : String(localized: "More details")
        fitWindow(animate: animate)
    }

    private func fitWindow(animate: Bool) {
        guard let window, let content = window.contentView else { return }
        content.layoutSubtreeIfNeeded()
        var frame = window.frameRect(forContentRect: NSRect(origin: .zero, size: content.fittingSize))
        frame.origin = NSPoint(x: window.frame.minX, y: window.frame.maxY - frame.height)
        window.setFrame(frame, display: true, animate: animate)
    }

    func scheduleShow(after delay: TimeInterval, over parent: NSWindow?) {
        let work = DispatchWorkItem { [weak self, weak parent] in
            guard let self, !self.finished, let window = self.window else { return }
            if let parent {
                let frame = parent.frame
                window.setFrameOrigin(NSPoint(x: frame.midX - window.frame.width / 2, y: frame.midY - window.frame.height / 2))
            } else {
                window.center()
            }
            self.showWindow(nil)
            self.indeterminateBar.startAnimation(nil)
            self.timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in self?.refresh() }
            self.refresh()
        }
        pendingShow = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    private func refresh() {
        guard let progress else { return }
        let snapshot = progress.snapshot
        let now = Date()

        // Speed over the last few seconds, smoothed so the graph and time estimate don't jitter.
        if !snapshot.isPaused, snapshot.phase == .working {
            samples.append((now, snapshot.bytesDone))
            samples.removeAll { now.timeIntervalSince($0.time) > 3 }
            if let first = samples.first, let last = samples.last, last.time.timeIntervalSince(first.time) > 0.4 {
                let speed = Double(last.bytes - first.bytes) / last.time.timeIntervalSince(first.time)
                smoothedSpeed = smoothedSpeed == 0 ? speed : smoothedSpeed * 0.7 + speed * 0.3
            }
        } else {
            samples.removeAll()
        }

        let percent = Int((snapshot.fraction * 100).rounded(.down))
        let state: TransferGraphView.State = snapshot.isCancelled ? .cancelling : (snapshot.isPaused ? .paused : .running)
        graph.update(fraction: snapshot.fraction, speed: snapshot.bytesTotal > 0 ? smoothedSpeed : nil, state: state)

        let status: String
        if snapshot.isCancelled {
            status = String(localized: "Cancelling…")
        } else if snapshot.phase == .calculating {
            status = String(localized: "Calculating…")
        } else if snapshot.isPaused {
            status = String(localized: "Paused - \(percent)% complete")
        } else {
            status = String(localized: "\(percent)% complete")
        }
        percentLabel.stringValue = status
        window?.title = status

        pauseButton.image = NSImage.symbol(snapshot.isPaused ? "play.fill" : "pause.fill", size: 11, weight: .semibold)
        let pauseTitle = snapshot.isPaused ? String(localized: "Resume") : String(localized: "Pause")
        pauseButton.toolTip = pauseTitle
        pauseButton.setAccessibilityLabel(pauseTitle)
        pauseButton.isEnabled = !snapshot.isCancelled

        nameLabel.stringValue = String(localized: "Name: \(snapshot.currentName)")
        if snapshot.phase == .calculating || smoothedSpeed <= 0 || snapshot.bytesTotal == 0 {
            timeLabel.stringValue = String(localized: "Time remaining: \(String(localized: "Calculating…"))")
        } else {
            let seconds = max(Double(snapshot.bytesRemaining) / smoothedSpeed, 1)
            let text = Self.timeFormatter.string(from: seconds) ?? ""
            timeLabel.stringValue = String(localized: "Time remaining: \(text)")
        }
        let items = Format.number(Int64(snapshot.itemsRemaining))
        itemsLabel.stringValue = snapshot.bytesTotal > 0
            ? String(localized: "Items remaining: \(items) (\(Format.bytes(snapshot.bytesRemaining)))")
            : String(localized: "Items remaining: \(items)")
    }

    @objc private func pauseResume() {
        guard let progress else { return }
        if progress.snapshot.isPaused { progress.resume() } else { progress.pause() }
        refresh()
    }

    @objc private func cancelPressed() {
        if progress == nil, let onCancel, !cancelRequested {
            cancelRequested = true
            cancelButton.isEnabled = false
            percentLabel.stringValue = String(localized: "Cancelling…")
            onCancel()
            return
        }
        progress?.cancel()
        refresh()
    }

    @objc private func toggleDetails() {
        showsDetails.toggle()
        UserDefaults.standard.set(showsDetails, forKey: Self.detailsKey)
        applyDetails(animate: window?.isVisible == true)
    }

    func finish() {
        finished = true
        pendingShow?.cancel()
        timer?.invalidate()
        timer = nil
        close()
    }
}

/// Explorer's progress bar, which grows into a transfer-speed graph under More details.
/// Green while running, yellow when paused, red while cancelling.
final class TransferGraphView: NSView {
    enum State { case running, paused, cancelling }

    var showsSpeed = false { didSet { needsDisplay = true } }
    private var fraction: Double = 0
    private var speed: Double?
    private var state: State = .running
    /// Speed samples by progress position (0…1), drawn as the graph.
    private var points: [(fraction: Double, speed: Double)] = []

    func update(fraction: Double, speed: Double?, state: State) {
        self.fraction = fraction
        self.speed = speed
        self.state = state
        if let speed, speed > 0, state == .running {
            if let last = points.last, fraction - last.fraction < 0.002 {
                points[points.count - 1] = (last.fraction, speed)
            } else {
                points.append((fraction, speed))
            }
        }
        needsDisplay = true
        setAccessibilityValue("\(Int(fraction * 100))%")
    }

    override func accessibilityRole() -> NSAccessibility.Role? { .progressIndicator }
    override func isAccessibilityElement() -> Bool { true }

    private var tint: NSColor {
        switch state {
        case .running: return .systemGreen
        case .paused: return .systemYellow
        case .cancelling: return .systemRed
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        let isDark = effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        let track = NSBezierPath(roundedRect: bounds, xRadius: 1.5, yRadius: 1.5)
        (isDark ? NSColor(white: 1, alpha: 0.08) : NSColor(white: 0, alpha: 0.06)).setFill()
        track.fill()
        NSGraphicsContext.saveGraphicsState()
        track.addClip()

        let doneWidth = bounds.width * fraction
        if !showsSpeed || points.count < 2 {
            tint.setFill()
            NSRect(x: 0, y: 0, width: doneWidth, height: bounds.height).fill()
        } else {
            // The completed part, faintly filled, with the speed curve drawn over it.
            tint.withAlphaComponent(0.18).setFill()
            NSRect(x: 0, y: 0, width: doneWidth, height: bounds.height).fill()
            let peak = max(points.map(\.speed).max() ?? 1, 1) * 1.25
            let area = NSBezierPath()
            // Measuring starts a moment in; carry the first reading back to the left edge.
            area.move(to: NSPoint(x: 0, y: 0))
            area.line(to: NSPoint(x: 0, y: bounds.height * (points.first?.speed ?? 0) / peak))
            for point in points {
                area.line(to: NSPoint(x: bounds.width * point.fraction, y: bounds.height * point.speed / peak))
            }
            area.line(to: NSPoint(x: bounds.width * (points.last?.fraction ?? 0), y: 0))
            area.close()
            tint.withAlphaComponent(0.6).setFill()
            area.fill()

            if let speed, speed > 0 {
                let y = bounds.height * min(speed / peak, 1)
                NSColor.labelColor.withAlphaComponent(0.55).setFill()
                NSRect(x: 0, y: y, width: bounds.width, height: 1).fill()
                let text = String(localized: "Speed: \(Format.bytes(Int64(speed)))/s") as NSString
                let attributes: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11), .foregroundColor: NSColor.labelColor]
                let size = text.size(withAttributes: attributes)
                let labelY = min(y + 2, bounds.height - size.height - 2)
                text.draw(at: NSPoint(x: bounds.width - size.width - 6, y: labelY), withAttributes: attributes)
            }
        }
        NSGraphicsContext.restoreGraphicsState()
        (isDark ? NSColor(white: 1, alpha: 0.13) : NSColor(white: 0, alpha: 0.13)).setStroke()
        let border = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: 1.5, yRadius: 1.5)
        border.lineWidth = 1
        border.stroke()
    }
}
