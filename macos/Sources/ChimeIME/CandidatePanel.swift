import AppKit
import QuartzCore

// Raw pointers keep these calls off the MainActor sendability checker. They run
// synchronously on the main thread; AppKit's glass view is only touched there.
@_silgen_name("objc_msgSend")
private func chime_msgSendCGFloat(_ receiver: UnsafeMutableRawPointer, _ selector: Selector, _ value: CGFloat)

@_silgen_name("objc_msgSend")
private func chime_msgSendView(_ receiver: UnsafeMutableRawPointer, _ selector: Selector, _ value: UnsafeMutableRawPointer)

/// Subtle, low-saturation color palettes for Chime's floating candidate bar and status HUD,
/// each adapting smoothly to both macOS Light Mode and Dark Mode.
public enum CandidateThemePalette: String, CaseIterable, Sendable {
    case system = "system"
    case appleNative = "apple_native"
    case mistBlue = "mist_blue"
    case celadon = "celadon"
    case ricePaper = "rice_paper"
    case sakuraMist = "sakura_mist"
    case inkSlate = "ink_slate"

    public static func resolve(_ raw: String) -> CandidateThemePalette {
        CandidateThemePalette(rawValue: raw) ?? .system
    }

    public var displayName: String {
        switch self {
        case .system: return "跟随系统"
        case .appleNative: return "苹果原生"
        case .mistBlue: return "雾蓝晴空"
        case .celadon: return "淡青玉竹"
        case .ricePaper: return "宣纸暖白"
        case .sakuraMist: return "浅樱烟霞"
        case .inkSlate: return "墨玉素灰"
        }
    }

    public var subtitle: String {
        switch self {
        case .system: return "原生毛玻璃"
        case .appleNative: return "系统拼音 · 毛玻璃"
        case .mistBlue: return "清透浅蓝"
        case .celadon: return "素雅青绿"
        case .ricePaper: return "温润米白"
        case .sakuraMist: return "淡雅烟粉"
        case .inkSlate: return "极简素灰"
        }
    }

    private static func dynamic(light: (CGFloat, CGFloat, CGFloat, CGFloat), dark: (CGFloat, CGFloat, CGFloat, CGFloat)) -> NSColor {
        NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let c = isDark ? dark : light
            return NSColor(srgbRed: c.0, green: c.1, blue: c.2, alpha: c.3)
        }
    }

    /// Subtle translucent tint drawn over `NSVisualEffectView` (`.clear` for native system look).
    public var panelTint: NSColor {
        switch self {
        case .system, .appleNative:
            return .clear
        case .mistBlue:
            return Self.dynamic(light: (0.945, 0.969, 0.992, 0.84), dark: (0.102, 0.137, 0.184, 0.84))
        case .celadon:
            return Self.dynamic(light: (0.945, 0.973, 0.961, 0.84), dark: (0.102, 0.149, 0.133, 0.84))
        case .ricePaper:
            return Self.dynamic(light: (0.980, 0.965, 0.933, 0.88), dark: (0.153, 0.141, 0.122, 0.86))
        case .sakuraMist:
            return Self.dynamic(light: (0.992, 0.957, 0.965, 0.85), dark: (0.165, 0.118, 0.137, 0.85))
        case .inkSlate:
            return Self.dynamic(light: (0.965, 0.969, 0.973, 0.88), dark: (0.122, 0.125, 0.137, 0.88))
        }
    }

    public var borderColor: NSColor {
        switch self {
        case .system:
            return NSColor.separatorColor.withAlphaComponent(0.35)
        case .appleNative:
            // Hairline only. The fill is menu vibrancy / Liquid Glass, not a stroked toolbar.
            return NSColor.separatorColor.withAlphaComponent(0.50)
        case .mistBlue:
            return Self.dynamic(light: (0.690, 0.800, 0.902, 0.65), dark: (0.310, 0.455, 0.608, 0.50))
        case .celadon:
            return Self.dynamic(light: (0.686, 0.824, 0.761, 0.65), dark: (0.298, 0.486, 0.412, 0.50))
        case .ricePaper:
            return Self.dynamic(light: (0.855, 0.808, 0.725, 0.72), dark: (0.431, 0.376, 0.306, 0.52))
        case .sakuraMist:
            return Self.dynamic(light: (0.906, 0.769, 0.804, 0.65), dark: (0.518, 0.341, 0.396, 0.50))
        case .inkSlate:
            return Self.dynamic(light: (0.800, 0.816, 0.835, 0.70), dark: (0.325, 0.341, 0.369, 0.55))
        }
    }

    public var accentColor: NSColor {
        switch self {
        case .system, .appleNative:
            return NSColor.controlAccentColor
        case .mistBlue:
            return Self.dynamic(light: (0.220, 0.482, 0.745, 1.0), dark: (0.478, 0.725, 0.957, 1.0))
        case .celadon:
            return Self.dynamic(light: (0.208, 0.522, 0.412, 1.0), dark: (0.443, 0.773, 0.655, 1.0))
        case .ricePaper:
            return Self.dynamic(light: (0.635, 0.400, 0.212, 1.0), dark: (0.847, 0.635, 0.435, 1.0))
        case .sakuraMist:
            return Self.dynamic(light: (0.745, 0.376, 0.471, 1.0), dark: (0.910, 0.588, 0.671, 1.0))
        case .inkSlate:
            return Self.dynamic(light: (0.310, 0.341, 0.392, 1.0), dark: (0.678, 0.710, 0.761, 1.0))
        }
    }

    public var selectedBackground: NSColor {
        switch self {
        case .system:
            return NSColor.controlAccentColor.withAlphaComponent(0.20)
        case .appleNative:
            // Semantic selection color used by AppKit lists and the system Pinyin chip.
            // `controlAccentColor` is the brighter button/focus blue and reads as a neon sticker
            // when painted as a tall candidate pill.
            return NSColor.selectedContentBackgroundColor
        default:
            return accentColor.withAlphaComponent(0.17)
        }
    }

    public var selectedHoverBackground: NSColor {
        switch self {
        case .system:
            return NSColor.controlAccentColor.withAlphaComponent(0.28)
        case .appleNative:
            return NSColor(name: nil) { _ in
                let base = NSColor.selectedContentBackgroundColor
                return base.blended(withFraction: 0.10, of: .black) ?? base
            }
        default:
            return accentColor.withAlphaComponent(0.25)
        }
    }

    public var normalBackground: NSColor {
        switch self {
        case .system:
            return NSColor.quaternaryLabelColor.withAlphaComponent(0.05)
        case .appleNative:
            return .clear
        default:
            return accentColor.withAlphaComponent(0.04)
        }
    }

    public var normalHoverBackground: NSColor {
        switch self {
        case .appleNative:
            return NSColor.quaternaryLabelColor.withAlphaComponent(0.10)
        case .system:
            return NSColor.quaternaryLabelColor.withAlphaComponent(0.16)
        default:
            return accentColor.withAlphaComponent(0.11)
        }
    }

    public var primaryText: NSColor {
        switch self {
        case .system, .appleNative:
            return NSColor.labelColor
        case .ricePaper:
            return Self.dynamic(light: (0.196, 0.165, 0.133, 1.0), dark: (0.941, 0.914, 0.867, 1.0))
        default:
            return Self.dynamic(light: (0.125, 0.145, 0.173, 1.0), dark: (0.933, 0.945, 0.961, 1.0))
        }
    }

    public var selectedPrimaryText: NSColor {
        switch self {
        case .appleNative:
            // White on colorful accents, dark on Graphite — the system pairing for a selection chip.
            return NSColor.alternateSelectedControlTextColor
        default:
            return primaryText
        }
    }

    public var selectedIndexText: NSColor {
        switch self {
        case .appleNative:
            return selectedPrimaryText
        default:
            return accentColor
        }
    }

    public var secondaryText: NSColor {
        switch self {
        case .system, .appleNative:
            return NSColor.secondaryLabelColor
        default:
            return primaryText.withAlphaComponent(0.62)
        }
    }

    public var tertiaryText: NSColor {
        switch self {
        case .system, .appleNative:
            return NSColor.tertiaryLabelColor
        default:
            return primaryText.withAlphaComponent(0.45)
        }
    }

    /// Geometry for one candidate-bar layout. Other themes keep the historical metrics;
    /// `appleNative` tracks the compact system Pinyin strip.
    public func barMetrics(fontSize: CGFloat, layout: CandidateBarLayout) -> CandidateBarMetrics {
        let fontSize = max(1, fontSize)
        if self == .appleNative {
            let cellHeight = ceil(fontSize + 7)
            let capsule = layout == .compactHorizontal || layout == .ghost
            if capsule {
                let verticalInset: CGFloat = fontSize >= 22 ? 4 : 3
                let radius = (cellHeight + verticalInset * 2) / 2
                let dy = radius - verticalInset
                let clearance = radius - sqrt(max(0, radius * radius - dy * dy))
                let side = max(7, ceil(clearance + 1))
                return CandidateBarMetrics(
                    topInset: verticalInset,
                    leftInset: side,
                    bottomInset: verticalInset,
                    rightInset: side,
                    stackSpacing: 4,
                    barSpacing: 2,
                    cellCornerRadius: cellHeight / 2,
                    cellHeight: cellHeight,
                    horizontalInset: max(6, round(fontSize * 0.32)),
                    fixedPanelCornerRadius: nil,
                    usesBareChevron: true,
                    borderWidth: 0.5
                )
            }
            return CandidateBarMetrics(
                topInset: 6,
                leftInset: 8,
                bottomInset: 6,
                rightInset: 8,
                stackSpacing: 4,
                barSpacing: layout == .grid ? 4 : 2,
                cellCornerRadius: 5,
                cellHeight: cellHeight,
                horizontalInset: max(6, round(fontSize * 0.32)),
                fixedPanelCornerRadius: layout == .compactVertical ? 10 : 12,
                usesBareChevron: true,
                borderWidth: 0.5
            )
        }

        let cellHeight = ceil(fontSize * 1.48) + 8
        return CandidateBarMetrics(
            topInset: 7,
            leftInset: 10,
            bottomInset: 7,
            rightInset: 10,
            stackSpacing: 6,
            barSpacing: 6,
            cellCornerRadius: 6,
            cellHeight: cellHeight,
            horizontalInset: max(7, round(fontSize * 0.45)),
            fixedPanelCornerRadius: 11,
            usesBareChevron: false,
            borderWidth: 0.75
        )
    }
}

public enum CandidateBarLayout: Sendable, Equatable {
    case compactHorizontal
    case compactVertical
    case grid
    case ghost
}

public struct CandidateBarMetrics: Sendable, Equatable {
    public var topInset: CGFloat
    public var leftInset: CGFloat
    public var bottomInset: CGFloat
    public var rightInset: CGFloat
    public var stackSpacing: CGFloat
    public var barSpacing: CGFloat
    public var cellCornerRadius: CGFloat
    public var cellHeight: CGFloat
    public var horizontalInset: CGFloat
    /// `nil` means the panel is a capsule: corner radius is half the fitted height,
    /// which stays concentric with `cellCornerRadius` when the vertical insets match.
    public var fixedPanelCornerRadius: CGFloat?
    public var usesBareChevron: Bool
    public var borderWidth: CGFloat
}

/// Interactive borderless, non-activating 120Hz candidate panel supporting:
/// 1. Compact `1x5` horizontal/vertical candidate bar with `[中/英]` & `[中。/英.]` toggles + `⌄` expand;
/// 2. Doubao-style `5x5` 2D candidate grid (`↓` key) with phrases + single characters;
/// 3. Copilot-style `⇥` contextual ghost completion pill (`一路 Tab` for poetry, idioms & habits).
///
/// Anchoring stability guarantees:
/// - Locks a vertical baseline + above/below orientation for the entire active composition session
///   so per-keystroke `lineHeightRectangle` jitter (1-14pt) NEVER causes vertical jumping or
///   above/below flip-flopping;
/// - Enforces a constant row height across every compact-bar frame regardless of English descenders,
///   typo underlines, `⇥` badges, or `⌄` button presence;
/// - Supports `preservePosition: true` for asynchronous Route A upgrades so background candidate
///   updates never shift the panel even 1px.
@MainActor
public final class CandidatePanel: NSPanel {
    public static let shared = CandidatePanel()

    public var onSelectCandidate: ((Int) -> Void)?
    public var onToggleGrid: (() -> Void)?
    public var onTogglePunctuation: (() -> Void)?
    public var onToggleEnglish: (() -> Void)?

    private let vibrancy = NSVisualEffectView()
    private let tintOverlay = NSView()
    private let hairline = RoundedHairlineView()
    private let appleContentHost = NSView()
    private let rootStack = NSStackView()
    private var theme: CandidateThemePalette = .system
    private var glassView: NSView?
    private var stackPins: [NSLayoutConstraint] = []
    private var panelCornerRadius: CGFloat = 11

    // Composition-session anchor state (cleared on `hide()`)
    private var sessionAnchorCaret: NSRect?
    private var sessionPlacedAbove: Bool?
    private var lastAnchorScreenFrame: NSRect?

    private struct RenderedSnapshot: Equatable {
        let candidateKeys: [String]
        let highlightedIndex: Int
        let pageIndex: Int
        let totalPages: Int
        let gridExpanded: Bool
        let ghostText: String
        let inlineEnglishMode: Bool
        let chinesePunctuation: Bool
        let candidateLayout: String
        let candidateFontSize: Int
        let theme: CandidateThemePalette
    }
    private var lastRenderedSnapshot: RenderedSnapshot?

    /// Returns the currently locked composition caret anchor if the panel is visible.
    public var activeAnchorCaret: NSRect? {
        isVisible ? sessionAnchorCaret : nil
    }

    /// Updates the floating candidate panel's color theme immediately.
    public func applyTheme(id: String) {
        self.theme = CandidateThemePalette.resolve(id)
        self.lastRenderedSnapshot = nil
        syncChrome()
    }

    private func refreshChromeColors() {
        let appearance = self.effectiveAppearance
        appearance.performAsCurrentDrawingAppearance {
            if theme == .appleNative {
                // A layer border on the visual-effect view is square and fights the rounded mask.
                vibrancy.layer?.borderWidth = 0
                hairline.lineColor = theme.borderColor
                hairline.needsDisplay = true
                tintOverlay.layer?.backgroundColor = NSColor.clear.cgColor
            } else {
                vibrancy.layer?.borderColor = theme.borderColor.cgColor
                tintOverlay.layer?.backgroundColor = theme.panelTint.cgColor
            }
        }
    }

    /// `apple_native` uses real menu vibrancy (Liquid Glass on macOS 26+).
    /// `layer.masksToBounds` on `NSVisualEffectView` drops the backdrop filter and leaves
    /// the flat gray slab the system Pinyin bar does not have. Rounded corners therefore
    /// go through `maskImage`, which also shapes the window shadow.
    private func syncChrome() {
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true

        if theme == .appleNative, let glass = ensureGlassView() {
            tintOverlay.isHidden = true
            hairline.isHidden = true
            // Liquid Glass draws its own rim and shadow. A window shadow here is a
            // rectangle behind the capsule and brings back the slab outline.
            hasShadow = false
            if contentView !== glass {
                embedStack(in: appleContentHost)
                Self.embedInGlass(appleContentHost, glass: glass)
                contentView = glass
            }
            applyPanelShape()
            refreshChromeColors()
            return
        }

        if contentView !== vibrancy {
            embedStack(in: vibrancy)
            contentView = vibrancy
        }

        if theme == .appleNative {
            vibrancy.material = .menu
            vibrancy.blendingMode = .behindWindow
            vibrancy.state = .active
            vibrancy.wantsLayer = true
            vibrancy.layer?.masksToBounds = false
            vibrancy.layer?.cornerRadius = 0
            vibrancy.layer?.borderWidth = 0
            tintOverlay.isHidden = true
            hairline.isHidden = false
            applyPanelShape()
        } else {
            vibrancy.material = .popover
            vibrancy.blendingMode = .behindWindow
            vibrancy.state = .active
            vibrancy.maskImage = nil
            vibrancy.wantsLayer = true
            vibrancy.layer?.masksToBounds = true
            vibrancy.layer?.cornerRadius = 11
            vibrancy.layer?.borderWidth = 0.75
            tintOverlay.isHidden = false
            hairline.isHidden = true
            invalidateShadow()
        }
        refreshChromeColors()
    }

    private func applyPanelShape() {
        let radius = max(panelCornerRadius, 1)
        hairline.radius = radius
        hairline.lineWidth = 0.5
        if let glass = glassView, contentView === glass {
            Self.setGlassCornerRadius(radius, on: glass)
            invalidateShadow()
            return
        }
        guard theme == .appleNative else { return }
        vibrancy.maskImage = Self.roundedMask(radius: radius)
        hairline.needsDisplay = true
        invalidateShadow()
    }

    private func embedStack(in host: NSView) {
        NSLayoutConstraint.deactivate(stackPins)
        stackPins.removeAll()
        if rootStack.superview !== host {
            rootStack.removeFromSuperview()
            host.addSubview(rootStack)
        }
        stackPins = [
            rootStack.leadingAnchor.constraint(equalTo: host.leadingAnchor),
            rootStack.trailingAnchor.constraint(equalTo: host.trailingAnchor),
            rootStack.topAnchor.constraint(equalTo: host.topAnchor),
            rootStack.bottomAnchor.constraint(equalTo: host.bottomAnchor)
        ]
        NSLayoutConstraint.activate(stackPins)
    }

    private func candidateLayout(for response: ChimeResponse) -> CandidateBarLayout {
        if response.candidates.isEmpty && !response.ghost_text.isEmpty {
            return .ghost
        }
        if response.grid_expanded {
            return .grid
        }
        if response.candidate_layout == "vertical" {
            return .compactVertical
        }
        return .compactHorizontal
    }

    private func ensureGlassView() -> NSView? {
        if let glassView { return glassView }
        guard let created = Self.makeSystemGlassView() else { return nil }
        glassView = created
        return created
    }

    /// Resolve `NSGlassEffectView` at runtime. Referencing the type directly would fail
    /// the macOS 15 CI SDK, which does not ship the macOS 26 AppKit symbol.
    private static func makeSystemGlassView() -> NSView? {
        guard #available(macOS 26.0, *),
              let cls = NSClassFromString("NSGlassEffectView") as? NSView.Type
        else { return nil }
        let view = cls.init(frame: .zero)
        let style = NSSelectorFromString("setStyle:")
        if view.responds(to: style) {
            // `NSGlassEffectView.Style.regular` is 0. Chime ships Apple Silicon only,
            // where a CGFloat 0 and an NSInteger 0 share the same register value.
            chime_msgSendCGFloat(Unmanaged.passUnretained(view).toOpaque(), style, 0)
        }
        return view
    }

    private static func setGlassCornerRadius(_ radius: CGFloat, on view: NSView) {
        let sel = NSSelectorFromString("setCornerRadius:")
        guard view.responds(to: sel) else { return }
        chime_msgSendCGFloat(Unmanaged.passUnretained(view).toOpaque(), sel, radius)
    }

    private static func embedInGlass(_ content: NSView, glass: NSView) {
        let sel = NSSelectorFromString("setContentView:")
        if glass.responds(to: sel) {
            chime_msgSendView(
                Unmanaged.passUnretained(glass).toOpaque(),
                sel,
                Unmanaged.passUnretained(content).toOpaque()
            )
            return
        }
        guard content.superview !== glass else { return }
        content.translatesAutoresizingMaskIntoConstraints = false
        glass.addSubview(content)
        NSLayoutConstraint.activate([
            content.leadingAnchor.constraint(equalTo: glass.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: glass.trailingAnchor),
            content.topAnchor.constraint(equalTo: glass.topAnchor),
            content.bottomAnchor.constraint(equalTo: glass.bottomAnchor)
        ])
    }

    private static var maskCache: [Int: NSImage] = [:]

    private static func roundedMask(radius: CGFloat) -> NSImage {
        let radius = max(1, radius)
        let key = Int(round(radius * 4))
        if let cached = maskCache[key] { return cached }
        let side = radius * 2 + 2
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        maskCache[key] = image
        return image
    }

    private init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 40),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: true
        )
        self.level = .popUpMenu
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = true
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        vibrancy.material = .popover
        vibrancy.blendingMode = .behindWindow
        vibrancy.state = .active
        vibrancy.wantsLayer = true
        vibrancy.layer?.cornerRadius = 11.0
        vibrancy.layer?.masksToBounds = true
        vibrancy.layer?.borderWidth = 0.75
        vibrancy.layer?.borderColor = theme.borderColor.cgColor

        tintOverlay.wantsLayer = true
        tintOverlay.layer?.backgroundColor = theme.panelTint.cgColor
        tintOverlay.translatesAutoresizingMaskIntoConstraints = false

        appleContentHost.translatesAutoresizingMaskIntoConstraints = false

        rootStack.orientation = .vertical
        rootStack.alignment = .leading
        rootStack.spacing = 6
        rootStack.edgeInsets = NSEdgeInsets(top: 7, left: 10, bottom: 7, right: 10)
        rootStack.translatesAutoresizingMaskIntoConstraints = false

        vibrancy.addSubview(tintOverlay)
        NSLayoutConstraint.activate([
            tintOverlay.leadingAnchor.constraint(equalTo: vibrancy.leadingAnchor),
            tintOverlay.trailingAnchor.constraint(equalTo: vibrancy.trailingAnchor),
            tintOverlay.topAnchor.constraint(equalTo: vibrancy.topAnchor),
            tintOverlay.bottomAnchor.constraint(equalTo: vibrancy.bottomAnchor)
        ])
        vibrancy.addSubview(hairline)
        NSLayoutConstraint.activate([
            hairline.leadingAnchor.constraint(equalTo: vibrancy.leadingAnchor),
            hairline.trailingAnchor.constraint(equalTo: vibrancy.trailingAnchor),
            hairline.topAnchor.constraint(equalTo: vibrancy.topAnchor),
            hairline.bottomAnchor.constraint(equalTo: vibrancy.bottomAnchor)
        ])
        hairline.isHidden = true
        embedStack(in: vibrancy)
        self.contentView = vibrancy
        syncChrome()
    }

    override public var canBecomeKey: Bool { false }
    override public var canBecomeMain: Bool { false }

    public func update(response: ChimeResponse, caretRect: NSRect, preservePosition: Bool = false) {
        let candidates = response.candidates
        if candidates.isEmpty && response.ghost_text.isEmpty {
            hide()
            return
        }
        // Dismiss any lingering mode-switch HUD pill the moment candidates appear so they never overlap!
        StatusToastPanel.shared.hide()

        let wasVisible = self.isVisible
        let previousFrame = self.frame
        let snapshot = RenderedSnapshot(
            candidateKeys: candidates.map { "\($0.text)\u{001F}\($0.kind)" },
            highlightedIndex: response.highlighted_index,
            pageIndex: response.page_index,
            totalPages: response.total_pages,
            gridExpanded: response.grid_expanded,
            ghostText: response.ghost_text,
            inlineEnglishMode: response.inline_english_mode,
            chinesePunctuation: response.chinese_punctuation,
            candidateLayout: response.candidate_layout,
            candidateFontSize: response.candidate_font_size,
            theme: self.theme
        )
        if wasVisible && preservePosition && snapshot == lastRenderedSnapshot {
            return
        }
        lastRenderedSnapshot = snapshot

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }

        refreshChromeColors()
        rootStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let fontSize = CGFloat(max(13, min(28, response.candidate_font_size)))
        let layout = candidateLayout(for: response)
        let metrics = theme.barMetrics(fontSize: fontSize, layout: layout)
        rootStack.edgeInsets = NSEdgeInsets(
            top: metrics.topInset,
            left: metrics.leftInset,
            bottom: metrics.bottomInset,
            right: metrics.rightInset
        )
        rootStack.spacing = metrics.stackSpacing

        if candidates.isEmpty && !response.ghost_text.isEmpty {
            rootStack.addArrangedSubview(
                buildGhostCompletionPill(ghostText: response.ghost_text, fontSize: fontSize, cellHeight: metrics.cellHeight)
            )
        } else if response.grid_expanded {
            buildExpandedGrid(response: response, metrics: metrics, fontSize: fontSize)
        } else {
            buildCompactBar(response: response, metrics: metrics, fontSize: fontSize)
        }

        // Measure the stack from its content. Edge pins to the chrome host must not
        // collapse `fittingSize` when that host is not yet the window's content view.
        NSLayoutConstraint.deactivate(stackPins)
        rootStack.layoutSubtreeIfNeeded()
        let rawFitting = rootStack.fittingSize
        NSLayoutConstraint.activate(stackPins)
        let fitting = NSSize(width: ceil(rawFitting.width), height: ceil(rawFitting.height))
        if theme == .appleNative {
            panelCornerRadius = metrics.fixedPanelCornerRadius ?? max(8, fitting.height / 2)
            applyPanelShape()
        }

        let origin: NSPoint
        if preservePosition && wasVisible, let lockedAnchor = sessionAnchorCaret {
            // Async Route A refresh: keep the exact vertical anchor & top-left horizontal origin
            // (only nudge left if the expanded width would clip the right screen edge).
            let screen = Self.screen(for: lockedAnchor.origin)
            let visible = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
            let placedAbove = sessionPlacedAbove ?? false
            var x = previousFrame.origin.x
            if x + fitting.width > visible.maxX - 8.0 {
                x = max(visible.minX + 8.0, visible.maxX - fitting.width - 8.0)
            }
            if x < visible.minX + 8.0 {
                x = visible.minX + 8.0
            }
            let y: CGFloat = if placedAbove {
                min(visible.maxY - fitting.height - 6.0, lockedAnchor.maxY + 6.0)
            } else {
                max(visible.minY + 6.0, lockedAnchor.minY - fitting.height - 6.0)
            }
            origin = NSPoint(x: round(x), y: round(y))
        } else {
            let effectiveAnchor = resolveSessionAnchor(incomingCaret: caretRect, wasVisible: wasVisible)
            let (computedOrigin, placedAbove) = Self.anchoredOrigin(
                size: fitting,
                caretRect: effectiveAnchor,
                lockedPlacedAbove: wasVisible ? sessionPlacedAbove : nil
            )
            sessionAnchorCaret = effectiveAnchor
            sessionPlacedAbove = placedAbove
            lastAnchorScreenFrame = Self.screen(for: effectiveAnchor.origin)?.frame
            origin = computedOrigin
        }

        let targetFrame = NSRect(origin: origin, size: fitting)
        if !wasVisible || abs(previousFrame.origin.x - targetFrame.origin.x) > 0.5
            || abs(previousFrame.origin.y - targetFrame.origin.y) > 0.5
            || abs(previousFrame.size.width - targetFrame.size.width) > 0.5
            || abs(previousFrame.size.height - targetFrame.size.height) > 0.5
        {
            self.setFrame(targetFrame, display: true)
        } else {
            self.contentView?.needsDisplay = true
        }
        if !wasVisible {
            self.orderFrontRegardless()
        }
    }

    public func hide() {
        sessionAnchorCaret = nil
        sessionPlacedAbove = nil
        lastAnchorScreenFrame = nil
        lastRenderedSnapshot = nil
        if self.isVisible {
            self.orderOut(nil)
        }
    }

    /// Stabilizes the vertical caret anchor across consecutive keystrokes within the same
    /// composition session so 1-14pt client `lineHeightRectangle` jitter never makes the panel hop.
    private func resolveSessionAnchor(incomingCaret: NSRect, wasVisible: Bool) -> NSRect {
        guard wasVisible, let locked = sessionAnchorCaret else {
            return incomingCaret
        }
        let incomingScreenFrame = Self.screen(for: incomingCaret.origin)?.frame
        if let prevScreen = lastAnchorScreenFrame, let newScreen = incomingScreenFrame, prevScreen != newScreen {
            // User moved across monitors: adopt the new monitor's caret.
            sessionPlacedAbove = nil
            return incomingCaret
        }
        let dy = abs(incomingCaret.minY - locked.minY)
        let dx = abs(incomingCaret.minX - locked.minX)
        // True line wrap or focus jump (> 16pt vertically or > 260pt horizontally — including
        // Google Docs moving its hidden composition iframe from browser top-left onto the canvas
        // caret, GitHub #45): re-anchor smoothly and recompute above/below placement.
        if dy > 16.0 || dx > 260.0 {
            sessionPlacedAbove = nil
            return incomingCaret
        }
        // Same composition line: keep locked vertical baseline (`minY` & `height`) rock-steady and
        // keep horizontal anchor left-pinned to the start of the active preedit.
        return locked
    }

    // MARK: - 1. Ghost Completion Pill (`一路 Tab`)

    private func buildGhostCompletionPill(ghostText: String, fontSize: CGFloat, cellHeight: CGFloat) -> NSView {
        let container = ClickableActionView(hoverEnabled: true) { [weak self] in
            self?.onSelectCandidate?(0)
        }
        let row = NSStackView()
        row.orientation = .horizontal
        row.alignment = .centerY
        row.spacing = 8
        row.translatesAutoresizingMaskIntoConstraints = false

        let iconBadge = makeTagBadge(text: "⇥ 联想", accent: true)
        let textLabel = NSTextField(labelWithString: ghostText)
        textLabel.font = NSFont.systemFont(ofSize: fontSize, weight: .medium)
        textLabel.textColor = theme.primaryText

        let hintLabel = NSTextField(labelWithString: "Tab 补全 · Esc 忽略")
        hintLabel.font = NSFont.systemFont(ofSize: 11, weight: .regular)
        hintLabel.textColor = theme.tertiaryText

        row.addArrangedSubview(iconBadge)
        row.addArrangedSubview(textLabel)
        row.addArrangedSubview(hintLabel)

        container.addSubview(row)
        NSLayoutConstraint.activate([
            container.heightAnchor.constraint(equalToConstant: cellHeight),
            row.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 4),
            row.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -4),
            row.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        return container
    }

    // MARK: - 2. Compact 1x5 Candidate Bar

    private func buildCompactBar(response: ChimeResponse, metrics: CandidateBarMetrics, fontSize: CGFloat) {
        let isVertical = response.candidate_layout == "vertical"
        let bar = NSStackView()
        bar.orientation = isVertical ? .vertical : .horizontal
        bar.alignment = isVertical ? .leading : .centerY
        bar.spacing = metrics.barSpacing

        for (idx, item) in response.candidates.enumerated() {
            let isSelected = idx == response.highlighted_index
            let pill = buildCandidateCell(
                clickIndex: idx,
                displayNumber: idx + 1,
                item: item,
                isSelected: isSelected,
                fontSize: fontSize,
                fixedWidth: nil,
                fixedHeight: metrics.cellHeight,
                cornerRadius: metrics.cellCornerRadius,
                horizontalInset: metrics.horizontalInset
            )
            bar.addArrangedSubview(pill)
        }

        if response.total_pages > 1 {
            let expandBtn = buildExpandControl(metrics: metrics)
            bar.addArrangedSubview(expandBtn)
        }
        rootStack.addArrangedSubview(bar)
    }

    // MARK: - 3. Doubao-style 5x5 Expanded Grid

    private func buildExpandedGrid(response: ChimeResponse, metrics: CandidateBarMetrics, fontSize: CGFloat) {
        let header = NSStackView()
        header.orientation = .horizontal
        header.alignment = .centerY
        header.spacing = theme == .appleNative ? 6 : 8

        let preeditLabel = NSTextField(labelWithString: response.preedit_text)
        preeditLabel.font = NSFont.monospacedSystemFont(ofSize: min(16, max(12, fontSize - 3)), weight: .medium)
        preeditLabel.textColor = theme.secondaryText
        header.addArrangedSubview(preeditLabel)

        let spacer = NSView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        header.addArrangedSubview(spacer)

        if response.total_pages > 1 {
            let pageText = "\(response.page_index + 1)/\(response.total_pages)  (-/= 翻页)"
            let pageBadge = NSTextField(labelWithString: pageText)
            pageBadge.font = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular)
            pageBadge.textColor = theme.tertiaryText
            header.addArrangedSubview(pageBadge)
        }

        let modeBtn = buildSmallButton(
            title: response.inline_english_mode ? "英" : "中",
            tooltip: "点击或按 Shift 切换中英文输入模式"
        ) { [weak self] in
            self?.onToggleEnglish?()
        }
        header.addArrangedSubview(modeBtn)

        let punctBtn = buildSmallButton(
            title: response.chinese_punctuation ? "中。" : "英.",
            tooltip: "点击或按 Ctrl+. 切换中英文标点"
        ) { [weak self] in
            self?.onTogglePunctuation?()
        }
        header.addArrangedSubview(punctBtn)

        let collapseBtn = buildSmallButton(
            title: "⌃ 收起",
            tooltip: "按上键 ↑ 或 Esc 收起面板"
        ) { [weak self] in
            self?.onToggleGrid?()
        }
        header.addArrangedSubview(collapseBtn)

        rootStack.addArrangedSubview(header)

        let candidates = response.candidates
        let activeRow = response.highlighted_index / 5
        let totalRows = (candidates.count + 4) / 5
        let gridCellMinWidth = max(96.0, ceil(fontSize * 6.0))

        for r in 0..<min(5, totalRows) {
            let rowStack = NSStackView()
            rowStack.orientation = .horizontal
            rowStack.alignment = .centerY
            rowStack.distribution = .fillEqually
            rowStack.spacing = metrics.barSpacing

            for c in 0..<5 {
                let idx = r * 5 + c
                if idx < candidates.count {
                    let isSelected = idx == response.highlighted_index
                    let numberBadge: Int? = (r == activeRow) ? (c + 1) : nil
                    let cell = buildCandidateCell(
                        clickIndex: idx,
                        displayNumber: numberBadge,
                        item: candidates[idx],
                        isSelected: isSelected,
                        fontSize: fontSize,
                        fixedWidth: gridCellMinWidth,
                        fixedHeight: metrics.cellHeight,
                        cornerRadius: metrics.cellCornerRadius,
                        horizontalInset: metrics.horizontalInset
                    )
                    rowStack.addArrangedSubview(cell)
                } else {
                    let empty = NSView()
                    empty.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        empty.widthAnchor.constraint(greaterThanOrEqualToConstant: gridCellMinWidth),
                        empty.heightAnchor.constraint(equalToConstant: metrics.cellHeight)
                    ])
                    rowStack.addArrangedSubview(empty)
                }
            }
            rootStack.addArrangedSubview(rowStack)
        }
    }

    // MARK: - Helpers

    private func buildCandidateCell(
        clickIndex: Int,
        displayNumber: Int?,
        item: ChimeCandidate,
        isSelected: Bool,
        fontSize: CGFloat,
        fixedWidth: CGFloat?,
        fixedHeight: CGFloat,
        cornerRadius: CGFloat,
        horizontalInset: CGFloat
    ) -> NSView {
        let baseBg = isSelected ? theme.selectedBackground : theme.normalBackground
        let hoverBg = isSelected ? theme.selectedHoverBackground : theme.normalHoverBackground
        let container = ClickableCandidateView(
            candidateIndex: clickIndex,
            normalColor: baseBg,
            hoverColor: hoverBg
        ) { [weak self] clickedIdx in
            self?.onSelectCandidate?(clickedIdx)
        }
        container.wantsLayer = true
        container.layer?.cornerRadius = cornerRadius
        if theme == .appleNative {
            container.layer?.cornerCurve = .continuous
        }
        self.effectiveAppearance.performAsCurrentDrawingAppearance {
            container.layer?.backgroundColor = baseBg.cgColor
        }

        let label = NSTextField(
            labelWithAttributedString: formatCandidate(
                displayNumber: displayNumber,
                item: item,
                isSelected: isSelected,
                fontSize: fontSize
            )
        )
        label.lineBreakMode = .byTruncatingTail
        label.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(label)

        var constraints = [
            container.heightAnchor.constraint(equalToConstant: fixedHeight),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: horizontalInset),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -horizontalInset),
            label.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ]
        if let fixedWidth {
            constraints.append(container.widthAnchor.constraint(greaterThanOrEqualToConstant: fixedWidth))
        }
        NSLayoutConstraint.activate(constraints)
        return container
    }

    private func formatCandidate(
        displayNumber: Int?,
        item: ChimeCandidate,
        isSelected: Bool,
        fontSize: CGFloat
    ) -> NSAttributedString {
        let result = NSMutableAttributedString()
        let apple = theme == .appleNative
        let idxSize = max(11, round(fontSize * (apple ? 0.78 : 0.82)))
        if let num = displayNumber {
            let indexFont: NSFont = apple
                ? NSFont.systemFont(ofSize: idxSize, weight: .regular)
                : NSFont.monospacedDigitSystemFont(ofSize: idxSize, weight: .medium)
            let indexAttrs: [NSAttributedString.Key: Any] = [
                .font: indexFont,
                .foregroundColor: isSelected ? theme.selectedIndexText : theme.secondaryText
            ]
            // Thin space matches the system Pinyin "1.是的" rhythm; other themes keep a full space.
            let indexText = apple ? "\(num).\u{2009}" : "\(num). "
            result.append(NSAttributedString(string: indexText, attributes: indexAttrs))
        }

        let wordWeight: NSFont.Weight = if apple {
            .regular
        } else {
            isSelected ? .semibold : .regular
        }
        var wordAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: fontSize, weight: wordWeight),
            .foregroundColor: isSelected ? theme.selectedPrimaryText : theme.primaryText
        ]
        if item.kind == "TypoCorrected" {
            wordAttrs[.underlineStyle] = NSUnderlineStyle.patternDot.rawValue | NSUnderlineStyle.single.rawValue
            wordAttrs[.underlineColor] = NSColor.systemOrange
        }
        result.append(NSAttributedString(string: item.text, attributes: wordAttrs))

        if item.kind == "Completion" {
            let tabAttrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: max(11, round(fontSize * 0.72)), weight: .medium),
                .foregroundColor: isSelected ? theme.selectedIndexText : theme.accentColor
            ]
            result.append(NSAttributedString(string: " ⇥", attributes: tabAttrs))
        }
        return result
    }

    private func makeTagBadge(text: String, accent: Bool) -> NSView {
        let box = NSView()
        box.wantsLayer = true
        box.layer?.cornerRadius = 5.0
        let badgeColor = accent ? theme.accentColor : theme.secondaryText
        self.effectiveAppearance.performAsCurrentDrawingAppearance {
            box.layer?.backgroundColor = badgeColor.withAlphaComponent(0.16).cgColor
        }
        box.translatesAutoresizingMaskIntoConstraints = false

        let lbl = NSTextField(labelWithString: text)
        lbl.font = NSFont.systemFont(ofSize: 11, weight: .semibold)
        lbl.textColor = badgeColor
        lbl.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(lbl)
        NSLayoutConstraint.activate([
            lbl.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 5),
            lbl.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -5),
            lbl.topAnchor.constraint(equalTo: box.topAnchor, constant: 2),
            lbl.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -2)
        ])
        return box
    }

    private func buildExpandControl(metrics: CandidateBarMetrics) -> NSView {
        if metrics.usesBareChevron,
           let symbol = NSImage(systemSymbolName: "chevron.down", accessibilityDescription: "展开候选")?
            .withSymbolConfiguration(.init(pointSize: 9, weight: .medium))
        {
            let btn = ClickableActionView(
                hoverEnabled: true,
                restingColor: .clear,
                hoverColor: theme.normalHoverBackground
            ) { [weak self] in
                self?.onToggleGrid?()
            }
            btn.toolTip = "按下键 ↓ 展开 5×5 候选面板"
            btn.wantsLayer = true
            btn.layer?.cornerRadius = 4
            btn.layer?.backgroundColor = NSColor.clear.cgColor

            let icon = NSImageView()
            icon.image = symbol
            icon.contentTintColor = theme.tertiaryText
            icon.translatesAutoresizingMaskIntoConstraints = false
            btn.addSubview(icon)
            NSLayoutConstraint.activate([
                btn.widthAnchor.constraint(equalToConstant: 16),
                btn.heightAnchor.constraint(equalToConstant: metrics.cellHeight),
                icon.centerXAnchor.constraint(equalTo: btn.centerXAnchor),
                icon.centerYAnchor.constraint(equalTo: btn.centerYAnchor)
            ])
            return btn
        }

        let host = NSStackView()
        host.orientation = .horizontal
        host.alignment = .centerY
        host.translatesAutoresizingMaskIntoConstraints = false
        host.heightAnchor.constraint(equalToConstant: metrics.cellHeight).isActive = true
        host.addArrangedSubview(buildSmallButton(
            title: "⌄",
            tooltip: "按下键 ↓ 展开 5×5 候选面板"
        ) { [weak self] in
            self?.onToggleGrid?()
        })
        return host
    }

    private func buildSmallButton(
        title: String,
        tooltip: String,
        action: @escaping () -> Void
    ) -> NSView {
        let chromeless = theme == .appleNative
        let btn = ClickableActionView(
            hoverEnabled: true,
            restingColor: chromeless ? .clear : NSColor.quaternaryLabelColor.withAlphaComponent(0.18),
            hoverColor: chromeless ? theme.normalHoverBackground : NSColor.quaternaryLabelColor.withAlphaComponent(0.32),
            onClick: action
        )
        btn.toolTip = tooltip
        btn.wantsLayer = true
        btn.layer?.cornerRadius = chromeless ? 4 : 5
        if !chromeless {
            self.effectiveAppearance.performAsCurrentDrawingAppearance {
                btn.layer?.backgroundColor = theme.normalHoverBackground.cgColor
            }
        } else {
            btn.layer?.backgroundColor = NSColor.clear.cgColor
        }

        let lbl = NSTextField(labelWithString: title)
        lbl.font = NSFont.systemFont(ofSize: 11, weight: .medium)
        lbl.textColor = theme.secondaryText
        lbl.translatesAutoresizingMaskIntoConstraints = false
        btn.addSubview(lbl)
        NSLayoutConstraint.activate([
            lbl.leadingAnchor.constraint(equalTo: btn.leadingAnchor, constant: 6),
            lbl.trailingAnchor.constraint(equalTo: btn.trailingAnchor, constant: -6),
            lbl.topAnchor.constraint(equalTo: btn.topAnchor, constant: 3),
            lbl.bottomAnchor.constraint(equalTo: btn.bottomAnchor, constant: -3)
        ])
        return btn
    }

    fileprivate static func screen(for point: NSPoint) -> NSScreen? {
        NSScreen.screens.first(where: { NSMouseInRect(point, $0.frame, false) }) ?? NSScreen.main
    }

    fileprivate static func anchoredOrigin(
        size: NSSize,
        caretRect: NSRect,
        lockedPlacedAbove: Bool?
    ) -> (NSPoint, Bool) {
        let screen = screen(for: caretRect.origin)
        let visible = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)

        var x = caretRect.minX
        if x + size.width > visible.maxX - 8.0 {
            x = visible.maxX - size.width - 8.0
        }
        if x < visible.minX + 8.0 {
            x = visible.minX + 8.0
        }

        let belowY = caretRect.minY - size.height - 6.0
        let aboveY = caretRect.maxY + 6.0

        let placedAbove: Bool
        if let locked = lockedPlacedAbove {
            // Respect locked orientation unless the panel would physically clip off-screen
            // (e.g. expanding from compact bar to 5x5 grid near the bottom edge).
            if locked {
                placedAbove = (aboveY + size.height <= visible.maxY - 4.0) || (belowY < visible.minY + 4.0)
            } else {
                placedAbove = belowY < visible.minY + 4.0 && (aboveY + size.height <= visible.maxY - 4.0)
            }
        } else {
            placedAbove = belowY < visible.minY + 4.0
        }

        var y = placedAbove ? aboveY : belowY
        if y + size.height > visible.maxY - 4.0 {
            y = visible.maxY - size.height - 4.0
        }
        if y < visible.minY + 4.0 {
            y = visible.minY + 4.0
        }
        return (NSPoint(x: round(x), y: round(y)), placedAbove)
    }

    fileprivate static func clampedOrigin(size: NSSize, caretRect: NSRect) -> NSPoint {
        anchoredOrigin(size: size, caretRect: caretRect, lockedPlacedAbove: nil).0
    }
}

/// Non-activating Sogou/Doubao-style status HUD pill (`中` / `En` / `中。` / `英.`) shown briefly
/// near the caret when switching mode via `Shift` or `Ctrl+.`.
///
/// Guarantees single-instance, zero-jump presentation: if a toast is already visible and a rapid
/// follow-up toggle arrives, it updates in place without jumping to a second screen location.
@MainActor
public final class StatusToastPanel: NSPanel {
    public static let shared = StatusToastPanel()

    private let vibrancy = NSVisualEffectView()
    private let tintOverlay = NSView()
    private let label = NSTextField(labelWithString: "中")
    private var dismissTask: Task<Void, Never>?
    private var theme: CandidateThemePalette = .system

    public func applyTheme(id: String) {
        self.theme = CandidateThemePalette.resolve(id)
        refreshChromeColors()
    }

    private func refreshChromeColors() {
        self.effectiveAppearance.performAsCurrentDrawingAppearance {
            vibrancy.layer?.borderColor = theme.borderColor.cgColor
            tintOverlay.layer?.backgroundColor = theme.panelTint.cgColor
        }
        label.textColor = theme.primaryText
    }

    private init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 46, height: 32),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: true
        )
        self.level = .popUpMenu
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = true
        self.ignoresMouseEvents = true
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        vibrancy.material = .hudWindow
        vibrancy.blendingMode = .behindWindow
        vibrancy.state = .active
        vibrancy.wantsLayer = true
        vibrancy.layer?.cornerRadius = 8.0
        vibrancy.layer?.masksToBounds = true
        vibrancy.layer?.borderWidth = 0.75
        vibrancy.layer?.borderColor = theme.borderColor.cgColor

        tintOverlay.wantsLayer = true
        tintOverlay.layer?.backgroundColor = theme.panelTint.cgColor
        tintOverlay.translatesAutoresizingMaskIntoConstraints = false

        label.font = NSFont.systemFont(ofSize: 14, weight: .semibold)
        label.textColor = theme.primaryText
        label.alignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        vibrancy.addSubview(tintOverlay)
        vibrancy.addSubview(label)

        NSLayoutConstraint.activate([
            tintOverlay.leadingAnchor.constraint(equalTo: vibrancy.leadingAnchor),
            tintOverlay.trailingAnchor.constraint(equalTo: vibrancy.trailingAnchor),
            tintOverlay.topAnchor.constraint(equalTo: vibrancy.topAnchor),
            tintOverlay.bottomAnchor.constraint(equalTo: vibrancy.bottomAnchor),
            label.leadingAnchor.constraint(equalTo: vibrancy.leadingAnchor, constant: 10),
            label.trailingAnchor.constraint(equalTo: vibrancy.trailingAnchor, constant: -10),
            label.topAnchor.constraint(equalTo: vibrancy.topAnchor, constant: 6),
            label.bottomAnchor.constraint(equalTo: vibrancy.bottomAnchor, constant: -6)
        ])
        self.contentView = vibrancy
    }

    override public var canBecomeKey: Bool { false }
    override public var canBecomeMain: Bool { false }

    public func show(badge: String, caretRect: NSRect) {
        dismissTask?.cancel()

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        refreshChromeColors()
        label.stringValue = badge
        self.contentView?.layoutSubtreeIfNeeded()
        let rawFitting = self.contentView?.fittingSize ?? NSSize(width: 44, height: 30)
        let fitting = NSSize(width: ceil(rawFitting.width), height: ceil(rawFitting.height))
        let origin = CandidatePanel.clampedOrigin(size: fitting, caretRect: caretRect)
        self.alphaValue = 1.0
        self.setFrame(NSRect(origin: origin, size: fitting), display: true)
        self.orderFrontRegardless()
        CATransaction.commit()

        dismissTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled, let self else { return }
            NSAnimationContext.runAnimationGroup({ ctx in
                ctx.duration = 0.14
                self.animator().alphaValue = 0.0
            }, completionHandler: { [weak self] in
                Task { @MainActor [weak self] in
                    guard let self, self.alphaValue < 0.05 else { return }
                    self.orderOut(nil)
                }
            })
        }
    }

    public func hide() {
        dismissTask?.cancel()
        if self.isVisible {
            self.orderOut(nil)
        }
    }
}

@MainActor
private final class ClickableCandidateView: NSView {
    private let candidateIndex: Int
    private let normalColor: NSColor
    private let hoverColor: NSColor
    private let onClick: (Int) -> Void

    init(
        candidateIndex: Int,
        normalColor: NSColor,
        hoverColor: NSColor,
        onClick: @escaping (Int) -> Void
    ) {
        self.candidateIndex = candidateIndex
        self.normalColor = normalColor
        self.hoverColor = hoverColor
        self.onClick = onClick
        super.init(frame: .zero)
        self.translatesAutoresizingMaskIntoConstraints = false
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        for area in trackingAreas {
            removeTrackingArea(area)
        }
        addTrackingArea(NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        ))
    }

    override func mouseEntered(with event: NSEvent) {
        effectiveAppearance.performAsCurrentDrawingAppearance {
            layer?.backgroundColor = hoverColor.cgColor
        }
    }

    override func mouseExited(with event: NSEvent) {
        effectiveAppearance.performAsCurrentDrawingAppearance {
            layer?.backgroundColor = normalColor.cgColor
        }
    }

    override func mouseDown(with event: NSEvent) {
        onClick(candidateIndex)
    }
}

@MainActor
private final class ClickableActionView: NSView {
    private let hoverEnabled: Bool
    private let restingColor: NSColor
    private let hoverColor: NSColor
    private let onClick: () -> Void

    init(
        hoverEnabled: Bool = false,
        restingColor: NSColor = NSColor.quaternaryLabelColor.withAlphaComponent(0.18),
        hoverColor: NSColor = NSColor.quaternaryLabelColor.withAlphaComponent(0.32),
        onClick: @escaping () -> Void
    ) {
        self.hoverEnabled = hoverEnabled
        self.restingColor = restingColor
        self.hoverColor = hoverColor
        self.onClick = onClick
        super.init(frame: .zero)
        self.translatesAutoresizingMaskIntoConstraints = false
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        guard hoverEnabled else { return }
        for area in trackingAreas {
            removeTrackingArea(area)
        }
        addTrackingArea(NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        ))
    }

    override func mouseEntered(with event: NSEvent) {
        guard hoverEnabled else { return }
        effectiveAppearance.performAsCurrentDrawingAppearance {
            layer?.backgroundColor = hoverColor.cgColor
        }
    }

    override func mouseExited(with event: NSEvent) {
        guard hoverEnabled else { return }
        effectiveAppearance.performAsCurrentDrawingAppearance {
            layer?.backgroundColor = restingColor.cgColor
        }
    }

    override func mouseDown(with event: NSEvent) {
        onClick()
    }
}

/// Non-opaque stroke used by `apple_native` so the menu material keeps a hairline
/// without a layer border (which ignores `maskImage` and draws a square).
private final class RoundedHairlineView: NSView {
    var radius: CGFloat = 8
    var lineColor: NSColor = .separatorColor
    var lineWidth: CGFloat = 0.5

    override var isOpaque: Bool { false }
    override var allowsVibrancy: Bool { false }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        translatesAutoresizingMaskIntoConstraints = false
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func draw(_ dirtyRect: NSRect) {
        guard lineWidth > 0, radius > 0 else { return }
        lineColor.setStroke()
        let inset = lineWidth / 2
        let rect = bounds.insetBy(dx: inset, dy: inset)
        let curve = max(0, radius - inset)
        let path = NSBezierPath(roundedRect: rect, xRadius: curve, yRadius: curve)
        path.lineWidth = lineWidth
        path.stroke()
    }
}
