import UIKit
enum Thm {
    static let red = UIColor.systemRed
    static let grn = UIColor.systemGreen
    static let txt = UIColor.white
    static let sec = UIColor(white: 1.0, alpha: 0.6)
    static let ter = UIColor(white: 1.0, alpha: 0.38)
    static let sep = UIColor(white: 1.0, alpha: 0.1)
    static let fill = UIColor(white: 1.0, alpha: 0.1)
    static let mono = UIFont.monospacedSystemFont(ofSize: 11, weight: .regular)
    static func nbr(_ nav: UINavigationController) {
        let a = UINavigationBarAppearance()
        a.configureWithTransparentBackground()
        a.titleTextAttributes = [.foregroundColor: txt, .font: UIFont.systemFont(ofSize: 17, weight: .semibold)]
        nav.navigationBar.standardAppearance = a
        nav.navigationBar.scrollEdgeAppearance = a
        nav.navigationBar.compactAppearance = a
        nav.navigationBar.tintColor = txt
        nav.navigationBar.prefersLargeTitles = false
        nav.view.backgroundColor = .clear
    }
}
enum Hpt {
    static func tap(_ st: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        UIImpactFeedbackGenerator(style: st).impactOccurred()
    }
    static func suc() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}
func sym(_ n: String, _ pt: CGFloat = 16, _ w: UIImage.SymbolWeight = .medium) -> UIImage? {
    UIImage(systemName: n, withConfiguration: UIImage.SymbolConfiguration(pointSize: pt, weight: w))
}
final class Ptr: NSObject, UIPointerInteractionDelegate {
    static let sh = Ptr()
    func pointerInteraction(_ i: UIPointerInteraction, styleFor r: UIPointerRegion) -> UIPointerStyle? {
        guard let v = i.view else { return nil }
        return UIPointerStyle(effect: .highlight(UITargetedPreview(view: v)))
    }
}
func ptr(_ v: UIView) { v.addInteraction(UIPointerInteraction(delegate: Ptr.sh)) }
class Sub: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        navigationItem.hidesBackButton = true
        navigationItem.leftBarButtonItem = UIBarButtonItem(image: sym("chevron.left", 17, .semibold), style: .plain, target: self, action: #selector(back))
        navigationItem.leftBarButtonItem?.accessibilityLabel = "Back"
    }
    @objc func back() { Hpt.tap(); navigationController?.popViewController(animated: true) }
}
final class Scl: UIScrollView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        canCancelContentTouches = true
        delaysContentTouches = false
        showsVerticalScrollIndicator = true
        alwaysBounceVertical = true
        keyboardDismissMode = .interactive
    }
    required init?(coder: NSCoder) { fatalError() }
    override func touchesShouldCancel(in v: UIView) -> Bool { true }
}
final class Gls: UIView {
    enum Mat { case ult, thin, reg }
    let efx: UIVisualEffectView
    var rad: CGFloat { didSet { setNeedsLayout() } }
    var cv: UIView { efx.contentView }
    init(mat: Mat = .thin, rad: CGFloat = 20) {
        self.rad = rad
        var fx: UIVisualEffect
        if #available(iOS 26.0, *) {
            fx = UIGlassEffect()
        } else {
            let sty: UIBlurEffect.Style = mat == .ult ? .systemUltraThinMaterialDark
                : mat == .thin ? .systemThinMaterialDark : .systemMaterialDark
            fx = UIBlurEffect(style: sty)
        }
        efx = UIVisualEffectView(effect: fx)
        super.init(frame: .zero)
        layer.cornerCurve = .continuous
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.25
        layer.shadowRadius = 16
        layer.shadowOffset = CGSize(width: 0, height: 6)
        efx.clipsToBounds = true
        efx.layer.cornerCurve = .continuous
        efx.translatesAutoresizingMaskIntoConstraints = false
        addSubview(efx)
        NSLayoutConstraint.activate([
            efx.topAnchor.constraint(equalTo: topAnchor),
            efx.bottomAnchor.constraint(equalTo: bottomAnchor),
            efx.leadingAnchor.constraint(equalTo: leadingAnchor),
            efx.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = rad
        efx.layer.cornerRadius = rad
        layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: rad).cgPath
    }
}
func gcf(_ on: Bool = false, _ tint: UIColor = .white) -> UIButton.Configuration {
    var c: UIButton.Configuration
    if #available(iOS 26.0, *) { c = on ? .prominentGlass() : .glass() } else { c = on ? .filled() : .gray() }
    c.cornerStyle = .capsule
    c.baseForegroundColor = on ? (tint == .white ? .black : .white) : Thm.txt
    if on { c.baseBackgroundColor = tint }
    return c
}
func gfn(_ n: CGFloat, _ w: UIFont.Weight = .semibold, mono: Bool = false) -> UIConfigurationTextAttributesTransformer {
    UIConfigurationTextAttributesTransformer { var a = $0; a.font = mono ? .monospacedSystemFont(ofSize: n, weight: w) : .systemFont(ofSize: n, weight: w); return a }
}
final class PBtn: UIButton {
    enum Kind { case play, halt }
    var kind: Kind = .play { didSet { upd() } }
    init() {
        super.init(frame: CGRect(x: 0, y: 0, width: 44, height: 40))
        configuration = gcf()
        widthAnchor.constraint(equalToConstant: 44).isActive = true
        heightAnchor.constraint(equalToConstant: 40).isActive = true
        isPointerInteractionEnabled = true
        upd()
    }
    required init?(coder: NSCoder) { fatalError() }
    private func upd() {
        configuration?.image = sym(kind == .play ? "play.fill" : "pause.fill", 15, .bold)
        accessibilityLabel = kind == .play ? "Start recording" : "Stop and save"
    }
}
final class GCrd: UIControl {
    let ico = UIImageView()
    let tLbl = UILabel()
    let sLbl = UILabel()
    let acc = UIStackView()
    var otp: (() -> Void)?
    init(icon: String, ttl: String, sub: String) {
        super.init(frame: .zero)
        ico.image = UIImage(systemName: icon, withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .medium))
        ico.tintColor = Thm.txt
        ico.contentMode = .scaleAspectFit
        tLbl.text = ttl
        tLbl.font = .systemFont(ofSize: 16, weight: .medium)
        tLbl.textColor = Thm.txt
        sLbl.text = sub
        sLbl.font = .systemFont(ofSize: 13)
        sLbl.textColor = Thm.sec
        acc.axis = .horizontal
        let txts = UIStackView(arrangedSubviews: [tLbl, sLbl])
        txts.axis = .vertical; txts.spacing = 1
        let row = UIStackView(arrangedSubviews: [ico, txts, acc])
        row.axis = .horizontal; row.spacing = 12; row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)
        ico.widthAnchor.constraint(equalToConstant: 24).isActive = true
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 50),
            row.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            row.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        addTarget(self, action: #selector(dwn), for: [.touchDown, .touchDragEnter])
        addTarget(self, action: #selector(up), for: [.touchUpInside, .touchUpOutside, .touchCancel, .touchDragExit])
        addTarget(self, action: #selector(tpd), for: .touchUpInside)
        ptr(self)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func hitTest(_ pt: CGPoint, with event: UIEvent?) -> UIView? {
        guard isUserInteractionEnabled, !isHidden, alpha > 0.01 else { return nil }
        for sv in acc.subviews {
            let p = sv.convert(pt, from: self)
            if let h = sv.hitTest(p, with: event) { return h }
        }
        return bounds.contains(pt) ? self : nil
    }
    @objc private func dwn() { backgroundColor = Thm.fill }
    @objc private func up() { UIView.animate(withDuration: 0.12) { self.backgroundColor = .clear } }
    @objc private func tpd() { Hpt.tap(); otp?() }
}
class GCel: UITableViewCell {
    let tLbl = UILabel()
    let sLbl = UILabel()
    let bLbl = UILabel()
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear; contentView.backgroundColor = .clear
        let sel = UIView(); sel.backgroundColor = Thm.fill
        selectedBackgroundView = sel
        tLbl.font = .systemFont(ofSize: 15, weight: .medium); tLbl.textColor = Thm.txt
        tLbl.lineBreakMode = .byTruncatingMiddle
        sLbl.font = .systemFont(ofSize: 12); sLbl.textColor = Thm.sec
        bLbl.font = .monospacedSystemFont(ofSize: 12, weight: .bold)
        bLbl.setContentHuggingPriority(.required, for: .horizontal)
        bLbl.setContentCompressionResistancePriority(.required, for: .horizontal)
        let txts = UIStackView(arrangedSubviews: [tLbl, sLbl])
        txts.axis = .vertical; txts.spacing = 2
        let row = UIStackView(arrangedSubviews: [bLbl, txts])
        row.axis = .horizontal; row.spacing = 10; row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])
        separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 0)
    }
    required init?(coder: NSCoder) { fatalError() }
}
final class OvWn: UIWindow {
    override var isHidden: Bool {
        didSet { if isHidden && !oldValue { MsEn.sh.ufza() } }
    }
    override func hitTest(_ pt: CGPoint, with event: UIEvent?) -> UIView? {
        let v = super.hitTest(pt, with: event)
        if v === self || v === rootViewController?.view { return nil }
        return v
    }
}
final class OvMg {
    static let sh = OvMg()
    private(set) var window: OvWn?
    private weak var pKey: UIWindow?
    private var trs = 0
    var root: OvRt? { window?.rootViewController as? OvRt }
    private var hid = false
    private init() {
        let nc = NotificationCenter.default
        for n in [UIScene.didActivateNotification, UIScene.willEnterForegroundNotification, UIScene.didDisconnectNotification] {
            nc.addObserver(self, selector: #selector(syn), name: n, object: nil)
        }
        nc.addObserver(self, selector: #selector(cpt), name: UIScreen.capturedDidChangeNotification, object: nil)
        nc.addObserver(self, selector: #selector(sst), name: UIApplication.userDidTakeScreenshotNotification, object: nil)
    }
    @objc private func cpt() {
        guard Cfg.sh.hrc, let w = window else { return }
        if UIScreen.main.isCaptured { hid = true; w.isHidden = true }
        else { hid = false; w.isHidden = false }
    }
    @objc private func sst() {
        guard Cfg.sh.hrc, let w = window else { return }
        w.isHidden = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if !self.hid { w.isHidden = false }
        }
    }
    private func scn() -> UIWindowScene? {
        let scs = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return scs.first(where: { $0.activationState == .foregroundActive })
            ?? scs.first(where: { $0.activationState == .foregroundInactive })
    }
    func beg() {
        guard window == nil else { return }
        let scs = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        if let scn = scn() ?? (trs > 20 ? scs.first : nil) {
            att(OvWn(windowScene: scn))
        } else if trs > 20, scs.isEmpty {
            att(OvWn(frame: UIScreen.main.bounds))
        } else {
            trs += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self.beg() }
        }
    }
    private func att(_ w: OvWn) {
        w.windowLevel = UIWindow.Level.alert + 100
        w.backgroundColor = .clear
        w.rootViewController = OvRt()
        w.isHidden = false
        window = w
        Kbd.ins()
    }
    @objc func syn() {
        DispatchQueue.main.async {
            guard let w = self.window, let s = self.scn() else { return }
            if w.windowScene !== s, w.windowScene?.activationState != .foregroundActive { w.windowScene = s }
            self.root?.fit()
        }
    }
    func skk(_ on: Bool) {
        if on {
            pKey = VwDm.wins().first(where: { $0.isKeyWindow })
            window?.makeKey()
        } else {
            pKey?.makeKey()
        }
    }
    func prst(_ vc: UIViewController, sourceView: UIView?) {
        guard let root = root else { return }
        var host: UIViewController = root
        while let p = host.presentedViewController { host = p }
        if let pop = vc.popoverPresentationController {
            let src = sourceView ?? root.view!
            pop.sourceView = src
            pop.sourceRect = sourceView == nil ? CGRect(x: src.bounds.midX, y: src.bounds.midY, width: 1, height: 1) : src.bounds
        }
        host.present(vc, animated: true)
    }
}
enum Kbd {
    static let cmds: [(String, String, Selector)] = [
        ("d", "Dump", #selector(UIApplication.hxD)), ("r", "Record", #selector(UIApplication.hxR)),
        ("n", "Network", #selector(UIApplication.hxN)), ("f", "FLEX", #selector(UIApplication.hxF)),
        ("b", "Browse", #selector(UIApplication.hxB)), (",", "Settings", #selector(UIApplication.hxS)),
        ("o", "Toggle", #selector(UIApplication.hxO)), ("w", "Close", #selector(UIApplication.hxW))
    ]
    static func ins() {
        guard Eng.sh.once("kbd") else { return }
        Swzl.hk(UIApplication.self, #selector(getter: UIResponder.keyCommands)) { o in
            typealias C = @convention(c) (AnyObject, Selector) -> NSArray?
            typealias B = @convention(block) (AnyObject) -> NSArray?
            let f = unsafeBitCast(o, to: C.self)
            let sl = #selector(getter: UIResponder.keyCommands)
            let mine: [UIKeyCommand] = cmds.map { k in
                let c = UIKeyCommand(input: k.0, modifierFlags: .command, action: k.2)
                c.discoverabilityTitle = "Hexiar: " + k.1
                return c
            }
            let b: B = { me in
                let base = f(me, sl)
                return ((base as? [UIKeyCommand] ?? []) + mine) as NSArray
            }
            return b
        }
    }
}
extension UIApplication {
    @objc func hxD() { OvMg.sh.root?.act("d") }
    @objc func hxR() { OvMg.sh.root?.act("r") }
    @objc func hxN() { OvMg.sh.root?.act("n") }
    @objc func hxF() { OvMg.sh.root?.act("f") }
    @objc func hxB() { OvMg.sh.root?.act("b") }
    @objc func hxS() { OvMg.sh.root?.act(",") }
    @objc func hxO() { OvMg.sh.root?.act("o") }
    @objc func hxW() { OvMg.sh.root?.act("w") }
}
final class Lgo: UIView {
    private let iv = UIImageView()
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        iv.image = Lgo.mark(64).withRenderingMode(.alwaysTemplate)
        iv.tintColor = .white
        iv.contentMode = .scaleAspectFit
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.55
        layer.shadowRadius = 4
        layer.shadowOffset = CGSize(width: 0, height: 1)
        addSubview(iv)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func layoutSubviews() {
        super.layoutSubviews()
        iv.frame = bounds
    }
    static func mark(_ n: CGFloat) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: n, height: n)).image { _ in
            let k = n / 16
            func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * k, y: y * k) }
            let a = UIBezierPath()
            a.move(to: pt(3, 5))
            a.addArc(withCenter: pt(8, 5), radius: 5 * k, startAngle: .pi, endAngle: 2 * .pi, clockwise: true)
            a.addLine(to: pt(11, 5))
            a.addArc(withCenter: pt(8, 5), radius: 3 * k, startAngle: 2 * .pi, endAngle: .pi, clockwise: false)
            a.close()
            for s in [false, true] {
                let f: (CGFloat) -> CGFloat = { s ? 16 - $0 : $0 }
                let q = UIBezierPath()
                q.move(to: pt(f(2), 7))
                q.addLine(to: pt(f(5), 7))
                q.addLine(to: pt(f(5), 9))
                q.addLine(to: pt(f(2.8), 11))
                q.addLine(to: pt(f(5), 13))
                q.addLine(to: pt(f(5), 16))
                q.addLine(to: pt(f(2), 16))
                q.close()
                a.append(q)
            }
            a.append(UIBezierPath(arcCenter: pt(8, 11), radius: 1.3 * k, startAngle: 0, endAngle: 2 * .pi, clockwise: true))
            UIColor.white.setFill()
            a.fill()
        }
    }
    func tint(_ c: UIColor) { iv.tintColor = c }
}
final class Nv: UINavigationController, UINavigationControllerDelegate {
    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
    }
    override func pushViewController(_ v: UIViewController, animated: Bool) {
        if transitionCoordinator != nil || viewControllers.contains(v) { return }
        super.pushViewController(v, animated: animated)
    }
    override func popViewController(animated: Bool) -> UIViewController? {
        if transitionCoordinator != nil { return nil }
        return super.popViewController(animated: animated)
    }
    func navigationController(_ nav: UINavigationController, willShow vc: UIViewController, animated: Bool) {
        guard animated, let tc = nav.transitionCoordinator else { return }
        tc.animate(alongsideTransition: nil) { ctx in
            if ctx.isCancelled { return }
            for v in nav.view.subviews where v !== nav.navigationBar {
                v.layer.removeAllAnimations()
            }
        }
    }
}
final class PgB: UIControl {
    private let g = Gls(mat: .reg, rad: 18)
    private let l = UILabel()
    private let n = UILabel()
    private let ic = UIImageView()
    private let bar = UIProgressView(progressViewStyle: .bar)
    override init(frame: CGRect) {
        super.init(frame: frame)
        g.isUserInteractionEnabled = false
        l.textColor = Thm.txt; l.font = .systemFont(ofSize: 14, weight: .semibold)
        l.adjustsFontSizeToFitWidth = true; l.minimumScaleFactor = 0.8
        n.textColor = Thm.sec; n.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        n.setContentHuggingPriority(.required, for: .horizontal)
        n.setContentCompressionResistancePriority(.required, for: .horizontal)
        ic.setContentHuggingPriority(.required, for: .horizontal)
        ic.setContentCompressionResistancePriority(.required, for: .horizontal)
        bar.trackTintColor = Thm.fill
        bar.progressTintColor = .white
        let r = UIStackView(arrangedSubviews: [ic, l, n])
        r.spacing = 8; r.alignment = .center
        let c = UIStackView(arrangedSubviews: [r, bar])
        c.axis = .vertical; c.spacing = 8
        for (v, p) in [(g as UIView, self as UIView), (c, g.cv)] {
            v.translatesAutoresizingMaskIntoConstraints = false
            p.addSubview(v)
            let m: CGFloat = v === c ? 14 : 0
            NSLayoutConstraint.activate([
                v.leadingAnchor.constraint(equalTo: p.leadingAnchor, constant: m), v.trailingAnchor.constraint(equalTo: p.trailingAnchor, constant: -m),
                v.topAnchor.constraint(equalTo: p.topAnchor, constant: m * 0.85), v.bottomAnchor.constraint(equalTo: p.bottomAnchor, constant: -m * 0.85)
            ])
        }
    }
    required init?(coder: NSCoder) { fatalError() }
    func run(_ s: String, _ f: Double) {
        l.text = s; n.text = "\(Int(f * 100))%"; n.isHidden = false
        ic.isHidden = true; bar.isHidden = false
        bar.setProgress(Float(f), animated: f > 0.03)
    }
    func fin(_ s: String, _ ok: Bool) {
        l.text = s; n.isHidden = true; bar.isHidden = true
        ic.isHidden = false
        ic.image = sym(ok ? "checkmark" : "exclamationmark.triangle.fill", 14, .bold)
        ic.tintColor = ok ? Thm.grn : Thm.red
    }
}
final class OvRt: UIViewController {
    private let bs: CGFloat = 44
    private let btn = Gls(mat: .ult, rad: 13)
    private let lgo = Lgo()
    private let pnl = Gls(mat: .reg, rad: 22)
    private let pan0 = Panl()
    private lazy var nav = Nv(rootViewController: pan0)
    private let grb = UIView()
    private let rsz = UIImageView(image: OvRt.grip())
    private let ftr = UIView()
    private var bnr: Gls?
    private var pgb: PgB?
    private var pgn = 0
    private var ftrH: NSLayoutConstraint!
    private let flx = FxOv()
    private(set) var iop = false
    private var col = false
    private var kbH: CGFloat = 0
    private var rgt = Cfg.sh.bRt
    private var fy = CGFloat(Cfg.sh.bY)
    private var drag = false
    private var cW: CGFloat = CGFloat(Cfg.sh.pnW)
    private var cH: CGFloat = CGFloat(Cfg.sh.pnH)
    private var rDrg = false
    private var pad: Bool { traitCollection.userInterfaceIdiom == .pad }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        VwDm.tvc()?.supportedInterfaceOrientations ?? (pad ? .all : .allButUpsideDown)
    }
    override var shouldAutorotate: Bool { VwDm.tvc()?.shouldAutorotate ?? true }
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        overrideUserInterfaceStyle = .dark
        if fy < 0 || fy > 1 { fy = 0.2 }
        flx.frame = view.bounds
        flx.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        flx.isHidden = true
        flx.opk = { [weak self] in self?.got() }
        view.addSubview(flx)
        btn.frame = CGRect(x: 0, y: 0, width: bs, height: bs)
        lgo.frame = CGRect(x: 10, y: 10, width: bs - 20, height: bs - 20)
        btn.cv.addSubview(lgo)
        view.addSubview(btn)
        ptr(btn)
        btn.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tgl)))
        btn.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(pan(_:))))
        let prs = UILongPressGestureRecognizer(target: self, action: #selector(prsd(_:)))
        prs.minimumPressDuration = 0; prs.cancelsTouchesInView = false; prs.delegate = self
        btn.addGestureRecognizer(prs)
        Thm.nbr(nav)
        nav.view.backgroundColor = .clear
        nav.additionalSafeAreaInsets = UIEdgeInsets(top: 10, left: 0, bottom: 0, right: 0)
        nav.interactivePopGestureRecognizer?.isEnabled = false
        addChild(nav)
        pnl.cv.addSubview(nav.view)
        nav.view.translatesAutoresizingMaskIntoConstraints = false
        ftr.translatesAutoresizingMaskIntoConstraints = false
        ftr.clipsToBounds = true
        pnl.cv.addSubview(ftr)
        ftrH = ftr.heightAnchor.constraint(equalToConstant: 48)
        NSLayoutConstraint.activate([
            ftr.leadingAnchor.constraint(equalTo: pnl.cv.leadingAnchor),
            ftr.trailingAnchor.constraint(equalTo: pnl.cv.trailingAnchor),
            ftr.bottomAnchor.constraint(equalTo: pnl.cv.bottomAnchor),
            ftrH,
            nav.view.topAnchor.constraint(equalTo: pnl.cv.topAnchor),
            nav.view.bottomAnchor.constraint(equalTo: ftr.topAnchor),
            nav.view.leadingAnchor.constraint(equalTo: pnl.cv.leadingAnchor),
            nav.view.trailingAnchor.constraint(equalTo: pnl.cv.trailingAnchor)
        ])
        nav.didMove(toParent: self)
        grb.translatesAutoresizingMaskIntoConstraints = false
        pnl.cv.addSubview(grb)
        let bar = UIView()
        bar.backgroundColor = UIColor(white: 1, alpha: 0.35)
        bar.layer.cornerRadius = 2
        bar.isUserInteractionEnabled = false
        bar.translatesAutoresizingMaskIntoConstraints = false
        grb.addSubview(bar)
        NSLayoutConstraint.activate([
            grb.topAnchor.constraint(equalTo: pnl.cv.topAnchor),
            grb.leadingAnchor.constraint(equalTo: pnl.cv.leadingAnchor),
            grb.trailingAnchor.constraint(equalTo: pnl.cv.trailingAnchor),
            grb.heightAnchor.constraint(equalToConstant: 14),
            bar.centerXAnchor.constraint(equalTo: grb.centerXAnchor),
            bar.topAnchor.constraint(equalTo: grb.topAnchor, constant: 5),
            bar.widthAnchor.constraint(equalToConstant: 36),
            bar.heightAnchor.constraint(equalToConstant: 4)
        ])
        grb.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(swp(_:))))
        grb.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(gtap)))
        nav.navigationBar.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(swp(_:))))
        var mc = gcf()
        mc.image = sym("minus", 16, .bold)
        let minB = UIButton(configuration: mc)
        minB.addAction(UIAction { [weak self] _ in Hpt.tap(); self?.cls() }, for: .touchUpInside)
        minB.accessibilityLabel = "Minimize"
        ptr(minB)
        rsz.tintColor = Thm.sec
        rsz.contentMode = .center
        rsz.isUserInteractionEnabled = true
        rsz.isAccessibilityElement = true
        rsz.accessibilityLabel = "Resize"
        for v in [minB, rsz] as [UIView] {
            v.translatesAutoresizingMaskIntoConstraints = false
            ftr.addSubview(v)
        }
        NSLayoutConstraint.activate([
            minB.leftAnchor.constraint(equalTo: ftr.leftAnchor, constant: 12),
            minB.topAnchor.constraint(equalTo: ftr.topAnchor, constant: 6),
            minB.widthAnchor.constraint(equalToConstant: 52),
            minB.heightAnchor.constraint(equalToConstant: 36),
            rsz.rightAnchor.constraint(equalTo: ftr.rightAnchor, constant: -4),
            rsz.topAnchor.constraint(equalTo: ftr.topAnchor, constant: 2),
            rsz.widthAnchor.constraint(equalToConstant: 44),
            rsz.heightAnchor.constraint(equalToConstant: 44)
        ])
        rsz.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(rszP(_:))))
        pnl.alpha = 0; pnl.isHidden = true
        view.addSubview(pnl)
        UIDevice.current.beginGeneratingDeviceOrientationNotifications()
        let nc = NotificationCenter.default
        nc.addObserver(self, selector: #selector(orc), name: .rcc, object: nil)
        nc.addObserver(self, selector: #selector(kbc(_:)), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        nc.addObserver(self, selector: #selector(kbc(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        nc.addObserver(self, selector: #selector(dvr), name: UIDevice.orientationDidChangeNotification, object: nil)
        nc.addObserver(self, selector: #selector(dvr), name: UIApplication.didBecomeActiveNotification, object: nil)
        orc()
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if !drag { btn.center = ctr() }
        if iop && pnl.transform == .identity { lpn() }
    }
    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        view.setNeedsLayout()
    }
    override func traitCollectionDidChange(_ prev: UITraitCollection?) {
        super.traitCollectionDidChange(prev)
        view.setNeedsLayout()
    }
    override func viewWillTransition(to size: CGSize, with c: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: c)
        drag = false
        c.animate(alongsideTransition: { _ in
            self.view.setNeedsLayout()
            self.view.layoutIfNeeded()
        }, completion: { _ in self.fit() })
    }
    @objc private func dvr() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { self.fit() }
    }
    func fit() {
        guard isViewLoaded else { return }
        view.setNeedsLayout()
        view.layoutIfNeeded()
        flx.setNeedsDisplay()
        Ut.mp(.fxc)
    }
    private func sfr() -> CGRect {
        let b = view.bounds, s = view.safeAreaInsets
        return CGRect(x: s.left, y: s.top, width: max(b.width - s.left - s.right, bs + 20), height: max(b.height - s.top - s.bottom, bs + 20))
    }
    private func ctr() -> CGPoint {
        let r = sfr()
        let x = rgt ? r.maxX - bs / 2 - 10 : r.minX + bs / 2 + 10
        let y = r.minY + bs / 2 + min(max(fy, 0), 1) * (r.height - bs)
        return CGPoint(x: x, y: y)
    }
    private func clp(_ p: CGPoint) -> CGPoint {
        let r = sfr(), h = bs / 2
        return CGPoint(x: min(max(p.x, r.minX + h + 6), r.maxX - h - 6), y: min(max(p.y, r.minY + h), r.maxY - h))
    }
    private func plc() -> (CGRect, CGPoint) {
        let b = view.bounds, s = view.safeAreaInsets, m: CGFloat = 8
        let l = s.left + m, r = b.width - s.right - m
        let top = s.top + m
        let bot = b.height - max(s.bottom, kbH) - m
        let aw = r - l, ah = bot - top
        let c = btn.center
        let bf = CGRect(x: c.x - bs / 2, y: c.y - bs / 2, width: bs, height: bs)
        let land = b.width > b.height
        let dock = land && aw - bs - 3 * m >= 300
        var w: CGFloat, h: CGFloat, x: CGFloat, y: CGFloat
        if dock {
            w = cW > 0 ? min(cW, aw - bs - 3 * m) : min(pad ? 480 : 440, aw - bs - 3 * m)
            h = cH > 0 ? min(cH, ah) : min(pad ? 640 : 520, ah)
            x = c.x > b.midX ? bf.minX - m - w : bf.maxX + m
            y = c.y - h / 2
        } else {
            w = cW > 0 ? min(cW, aw) : min(aw, pad ? 420 : 340)
            let up = c.y > b.midY
            let avl = max(up ? bf.minY - m - top : bot - bf.maxY - m, min(160, ah))
            h = cH > 0 ? min(cH, avl, ah) : min(pad ? 700 : 620, avl, ah)
            x = c.x < b.midX ? bf.minX : bf.maxX - w
            y = up ? bf.minY - m - h : bf.maxY + m
        }
        w = max(280, w); h = col ? 68 : max(300, h)
        if col && !dock { y = c.y > b.midY ? bf.minY - m - h : bf.maxY + m }
        x = min(max(x, l), max(l, r - w))
        y = min(max(y, top), max(top, bot - h))
        let f = CGRect(x: x, y: y, width: w, height: h)
        let ax = min(max((c.x - x) / w, 0), 1), ay = min(max((c.y - y) / h, 0), 1)
        return (f, CGPoint(x: ax, y: ay))
    }
    private func lpn() {
        guard !pnl.isHidden else { return }
        let (f, a) = plc()
        pnl.layer.anchorPoint = a
        pnl.frame = f
    }
    @objc private func prsd(_ g: UILongPressGestureRecognizer) {
        switch g.state {
        case .began:
            UIView.animate(withDuration: 0.15, delay: 0, options: [.allowUserInteraction]) { self.btn.transform = CGAffineTransform(scaleX: 0.92, y: 0.92) }
        case .ended, .cancelled, .failed:
            UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8, options: [.allowUserInteraction]) { self.btn.transform = .identity }
        default: break
        }
    }
    @objc private func pan(_ g: UIPanGestureRecognizer) {
        let t = g.translation(in: view)
        switch g.state {
        case .began:
            drag = true
        case .changed:
            btn.center = clp(CGPoint(x: btn.center.x + t.x, y: btn.center.y + t.y))
            g.setTranslation(.zero, in: view)
            if iop && pnl.transform == .identity { lpn() }
        case .ended, .cancelled:
            drag = false
            let v = g.velocity(in: view)
            let p = clp(CGPoint(x: btn.center.x + v.x * 0.12, y: btn.center.y + v.y * 0.12))
            let r = sfr()
            rgt = p.x >= view.bounds.midX
            fy = min(max((p.y - r.minY - bs / 2) / max(r.height - bs, 1), 0), 1)
            Cfg.sh.bRt = rgt
            Cfg.sh.bY = Double(fy)
            let tgt = ctr()
            let dst = hypot(tgt.x - btn.center.x, tgt.y - btn.center.y)
            let spd = min(hypot(v.x, v.y) / max(dst, 1), 8)
            UIView.animate(withDuration: 0.55, delay: 0, usingSpringWithDamping: 0.78, initialSpringVelocity: spd, options: [.allowUserInteraction]) {
                self.btn.center = tgt
                if self.iop && self.pnl.transform == .identity { self.lpn() }
            }
            Hpt.tap(.soft)
        default: break
        }
    }
    @objc private func swp(_ g: UIPanGestureRecognizer) {
        guard g.state == .ended else { return }
        let t = g.translation(in: view).y, v = g.velocity(in: view).y
        if t > 40 || v > 500 {
            if col { cls() } else { scl(true) }
        } else if t < -40 || v < -500 {
            scl(false)
        }
    }
    @objc private func rszP(_ g: UIPanGestureRecognizer) {
        let t = g.translation(in: view)
        switch g.state {
        case .began: rDrg = true
        case .changed:
            let f = pnl.frame
            var nw = max(280, f.width + t.x)
            var nh = max(300, f.height + t.y)
            let sf = sfr()
            nw = min(nw, sf.width)
            nh = min(nh, sf.height)
            cW = nw; cH = nh
            lpn()
            g.setTranslation(.zero, in: view)
        case .ended, .cancelled:
            rDrg = false
            Cfg.sh.pnW = Double(cW)
            Cfg.sh.pnH = Double(cH)
            Hpt.tap(.soft)
        default: break
        }
    }
    private static func grip() -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 18, height: 18)).image { _ in
            let p = UIBezierPath()
            p.move(to: CGPoint(x: 2, y: 16)); p.addLine(to: CGPoint(x: 16, y: 2))
            p.move(to: CGPoint(x: 10, y: 16)); p.addLine(to: CGPoint(x: 16, y: 10))
            p.lineWidth = 2.2; p.lineCapStyle = .round
            UIColor.white.setStroke(); p.stroke()
        }.withRenderingMode(.alwaysTemplate)
    }
    @objc private func gtap() { if col { scl(false) } }
    private func scl(_ on: Bool) {
        guard iop, col != on else { return }
        col = on
        ftrH.constant = on ? 0 : 48
        Hpt.tap(.soft)
        UIView.animate(withDuration: 0.45, delay: 0, usingSpringWithDamping: 0.82, initialSpringVelocity: 0.4, options: [.allowUserInteraction]) {
            self.lpn()
            self.view.layoutIfNeeded()
        }
    }
    @objc func tgl() {
        Hpt.tap(.medium)
        iop ? cls() : opn()
    }
    private func shk() -> CGAffineTransform { CGAffineTransform(scaleX: 0.3, y: 0.3) }
    func show(_ vc: UIViewController) {
        opn()
        scl(false)
        if nav.viewControllers.count > 1 { nav.popToRootViewController(animated: false) }
        nav.pushViewController(vc, animated: true)
    }
    func act(_ k: String) {
        guard OvMg.sh.window?.isHidden == false else { return }
        switch k {
        case "d": opn(); if nav.viewControllers.count > 1 { nav.popToRootViewController(animated: false) }; pan0.runS()
        case "r": pan0.togR()
        case "n": show(NtVC())
        case "f": pik()
        case "b": show(BrVC(nil))
        case ",": show(StVC())
        case "o": tgl()
        case "w": cls()
        default: break
        }
    }
    private func pgv() -> PgB {
        if let p = pgb { view.bringSubviewToFront(p); return p }
        let p = PgB()
        p.translatesAutoresizingMaskIntoConstraints = false
        p.addAction(UIAction { [weak self] _ in self?.pgx() }, for: .touchUpInside)
        view.addSubview(p)
        let w = p.widthAnchor.constraint(equalToConstant: 290)
        w.priority = .defaultHigh
        NSLayoutConstraint.activate([w, p.centerXAnchor.constraint(equalTo: view.centerXAnchor), p.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, constant: -32),
                                     p.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8)])
        pgb = p
        p.alpha = 0
        view.layoutIfNeeded()
        p.transform = CGAffineTransform(translationX: 0, y: -60)
        spr(0.45, 0.25) { p.alpha = 1; p.transform = .identity }
        return p
    }
    private func pgx() {
        guard let p = pgb else { return }
        pgb = nil
        UIView.animate(withDuration: 0.25, animations: { p.alpha = 0; p.transform = CGAffineTransform(translationX: 0, y: -40) }) { _ in p.removeFromSuperview() }
    }
    func pgs(_ s: String, _ f: Double) {
        pgn += 1
        pgv().run(s, f)
    }
    func pge(_ s: String, _ ok: Bool) {
        pgn += 1
        let k = pgn
        pgv().fin(s, ok)
        ok ? Hpt.suc() : Hpt.tap(.heavy)
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in if self?.pgn == k { self?.pgx() } }
    }
    func pik() {
        guard bnr == nil else { return }
        cls()
        Flex.sh.sel = nil
        Flex.sh.ref = nil
        Flex.sh.on = true
        btn.isHidden = true
        let g = Gls(mat: .reg, rad: 24)
        let l = UILabel()
        l.text = "Tap anything to dump it"; l.textColor = Thm.txt; l.font = .systemFont(ofSize: 15, weight: .semibold)
        var c = gcf()
        c.image = sym("xmark", 12, .bold)
        let x = UIButton(configuration: c)
        x.accessibilityLabel = "Cancel"
        x.addAction(UIAction { [weak self] _ in Hpt.tap(); self?.unp(); self?.opn() }, for: .touchUpInside)
        let r = UIStackView(arrangedSubviews: [l, x])
        r.axis = .horizontal; r.spacing = 12; r.alignment = .center
        r.translatesAutoresizingMaskIntoConstraints = false
        g.translatesAutoresizingMaskIntoConstraints = false
        g.cv.addSubview(r)
        view.addSubview(g)
        NSLayoutConstraint.activate([
            x.widthAnchor.constraint(equalToConstant: 34),
            x.heightAnchor.constraint(equalToConstant: 34),
            r.leadingAnchor.constraint(equalTo: g.cv.leadingAnchor, constant: 18),
            r.trailingAnchor.constraint(equalTo: g.cv.trailingAnchor, constant: -7),
            r.topAnchor.constraint(equalTo: g.cv.topAnchor, constant: 7),
            r.bottomAnchor.constraint(equalTo: g.cv.bottomAnchor, constant: -7),
            g.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            g.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8)
        ])
        bnr = g
        g.alpha = 0
        g.transform = CGAffineTransform(translationX: 0, y: -24).scaledBy(x: 0.8, y: 0.8)
        spr(0.45, 0.3) { g.alpha = 1; g.transform = .identity }
    }
    private func unp() {
        Flex.sh.on = false
        btn.isHidden = false
        guard let g = bnr else { return }
        bnr = nil
        UIView.animate(withDuration: 0.18, animations: { g.alpha = 0; g.transform = CGAffineTransform(translationX: 0, y: -16) }) { _ in g.removeFromSuperview() }
    }
    private func got() {
        guard bnr != nil, let v = Flex.sh.sel else { return }
        unp()
        Hpt.suc()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self, weak v] in
            guard let self = self, let v = v else { return }
            self.show(FxDm.make(v))
            Flex.sh.sel = nil
        }
    }
    func opn() {
        guard !iop else { return }
        iop = true
        col = false
        ftrH.constant = 48
        OvMg.sh.skk(true)
        pnl.layer.removeAllAnimations()
        pnl.transform = .identity
        pnl.isHidden = false
        lpn()
        view.layoutIfNeeded()
        pnl.alpha = 0
        nav.view.alpha = 0
        ftr.alpha = 0
        pnl.transform = shk()
        UIView.animate(withDuration: 0.16, delay: 0, options: [.curveEaseOut, .allowUserInteraction]) { self.pnl.alpha = 1 }
        spr(0.46, 0.26) { self.pnl.transform = .identity }
        UIView.animate(withDuration: 0.24, delay: 0.08, options: [.curveEaseOut, .allowUserInteraction]) {
            self.nav.view.alpha = 1
            self.ftr.alpha = 1
        }
    }
    private func spr(_ d: TimeInterval, _ b: CGFloat, _ a: @escaping () -> Void, _ z: (() -> Void)? = nil) {
        if #available(iOS 17.0, *) {
            UIView.animate(springDuration: d, bounce: b, initialSpringVelocity: 0, delay: 0, options: [.allowUserInteraction], animations: a) { _ in z?() }
        } else {
            UIView.animate(withDuration: d, delay: 0, usingSpringWithDamping: 1 - b, initialSpringVelocity: 0, options: [.allowUserInteraction], animations: a) { _ in z?() }
        }
    }
    func cls() {
        guard iop else { return }
        iop = false
        view.endEditing(true)
        UIView.animate(withDuration: 0.2, delay: 0.06, options: [.curveEaseIn, .allowUserInteraction]) { self.pnl.alpha = 0 }
        spr(0.3, 0, { self.pnl.transform = self.shk() }) {
            if !self.iop { self.pnl.isHidden = true; self.pnl.transform = .identity }
        }
        OvMg.sh.skk(false)
    }
    @objc private func orc() {
        lgo.tint(DyRc.sh.isr ? Thm.red : .white)
    }
    @objc private func kbc(_ n: Notification) {
        if n.name == UIResponder.keyboardWillHideNotification { kbH = 0 }
        else if let f = (n.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            kbH = max(0, view.bounds.height - view.convert(f, from: nil).minY)
        }
        guard iop, pnl.transform == .identity else { return }
        UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseInOut]) {
            self.lpn()
            self.view.layoutIfNeeded()
        }
    }
}
extension OvRt: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
}
