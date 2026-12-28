import UIKit
final class StVC: Sub, UITextFieldDelegate {
    enum Pg: CaseIterable {
        case scan, rec, dyn, net, out
        var ttl: String {
            switch self {
            case .scan: return "Scanning"
            case .rec: return "Recording"
            case .dyn: return "Dynamic tools"
            case .net: return "Network"
            case .out: return "Output and privacy"
            }
        }
        var ico: String {
            switch self {
            case .scan: return "magnifyingglass"
            case .rec: return "waveform"
            case .dyn: return "wrench.and.screwdriver.fill"
            case .net: return "network"
            case .out: return "square.and.arrow.up.fill"
            }
        }
    }
    private let pg: Pg?
    private let stk = UIStackView()
    private let s = Cfg.sh
    private let ivls: [Double] = [0.05, 0.1, 0.25, 0.5, 1.0]
    private let asis = [5, 10, 15, 30, 60]
    private let eng = UILabel()
    init(_ p: Pg? = nil) {
        pg = p
        super.init(nibName: nil, bundle: nil)
        title = p?.ttl ?? "Settings"
    }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad()
        let scv = Scl()
        scv.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scv)
        stk.axis = .vertical; stk.spacing = 10
        stk.translatesAutoresizingMaskIntoConstraints = false
        scv.addSubview(stk)
        NSLayoutConstraint.activate([
            scv.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scv.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scv.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scv.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stk.topAnchor.constraint(equalTo: scv.contentLayoutGuide.topAnchor, constant: 8),
            stk.bottomAnchor.constraint(equalTo: scv.contentLayoutGuide.bottomAnchor, constant: -16),
            stk.leadingAnchor.constraint(equalTo: scv.frameLayoutGuide.leadingAnchor, constant: 14),
            stk.trailingAnchor.constraint(equalTo: scv.frameLayoutGuide.trailingAnchor, constant: -14)
        ])
        bld()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard pg == nil else { return }
        det()
        Eng.sh.warm { [weak self] in self?.det() }
    }
    private func bld() {
        stk.arrangedSubviews.forEach { $0.removeFromSuperview() }
        switch pg {
        case nil:
            let dv = GCrd(icon: "person.crop.circle.fill", ttl: "Developer", sub: "x6x3")
            dv.otp = { [weak self] in self?.navigationController?.pushViewController(DvVC(), animated: true) }
            grp([dv])
            grp([app()])
            grp(Pg.allCases.map { nav($0) })
            stk.addArrangedSubview(rst())
        case .scan:
            grp([
                swr("Full scan", "Run every engine", s.full) { [weak self, s] in s.full = $0 },
                swr("System classes", "Include Apple frameworks", s.sysC) { [s] in s.sysC = $0 },
                swr("JavaScript calls", "Needs a relaunch", s.jhk) { [s] in s.jhk = $0 }
            ])
        case .rec:
            stk.addArrangedSubview(hdr("Capture"))
            grp([
                swr("Auto-trace", "Find HP, gold and cooldowns", s.atr) { [s] in s.atr = $0 },
                swr("Start snapshot", "Add a class dump to the zip", s.ast) { [s] in s.ast = $0 },
                swr("Auto-hooks", "Hook busy functions", s.ahk) { [s] in s.ahk = $0 },
                swr("Auto-start", "Record on launch", s.aRec) { [s] in s.aRec = $0 },
                swr("Method hooks", "Log method calls", s.hook) { [s] in s.hook = $0 },
                swr("Deep scan", "Scan new classes", s.deep) { [s] in s.deep = $0 }
            ])
            stk.addArrangedSubview(hdr("Sampling"))
            grp([
                sgr("Interval", "Time between samples", ivls.map { "\($0)s" },
                    ivls.firstIndex(of: s.ivl) ?? 1) { [s, ivls] in s.ivl = ivls[$0] },
                swr("Lite mode", "Less load on the app", s.lit) { [s] in s.lit = $0 },
                swr("Auto-save", "Save while recording", s.asv) { [s] in s.asv = $0 },
                sgr("Save interval", "", asis.map { "\($0)s" },
                    asis.firstIndex(of: s.asi) ?? 1) { [s, asis] in s.asi = asis[$0] }
            ])
        case .dyn:
            stk.addArrangedSubview(hdr("Tools"))
            grp([
                swr("Method trace", "Log game method calls", s.dMt) { [s] in s.dMt = $0 },
                swr("Field watch", "Track what changes values", s.dFw) { [s] in s.dFw = $0 },
                swr("Pointer walk", "Map object chains", s.dPw) { [s] in s.dPw = $0 },
                swr("RPC inspector", "Photon calls and events", s.dRp) { [s] in s.dRp = $0 },
                swr("Live recorder", "Log field changes", s.dLr) { [s] in s.dLr = $0 },
                swr("Deobfuscation", "Name hidden symbols", s.dDo) { [s] in s.dDo = $0 },
                swr("Class graph", "Map class links", s.dCg) { [s] in s.dCg = $0 },
                swr("Hook generator", "Write hook templates", s.dHg) { [s] in s.dHg = $0 },
                swr("Readable dump", "Text dump with notes", s.dRd) { [s] in s.dRd = $0 },
                swr("Field access", "Count reads and writes", s.dFa) { [s] in s.dFa = $0 },
                swr("Code slices", "Addresses and code bytes", s.dXt) { [s] in s.dXt = $0 }
            ])
            stk.addArrangedSubview(hdr("Targets"))
            grp([
                sgr("Performance", "Live recording load", ["Light", "Full"], IlLv.sh.lt ? 0 : 1) { $0 == 0 ? (IlLv.sh.lt = true) : (IlLv.sh.lt = false) },
                tfc("Trace classes", "Comma-separated", "e.g. Player_move_c", s.tcm) { [s] in s.tcm = $0 },
                tfc("Local player path", "Class.field", "WeaponManager.myPlayerMoveC", s.lcp) { [s] in s.lcp = $0 }
            ])
        case .net:
            grp([
                swr("Capture requests", "URLSession traffic", s.non) { [s] in s.non = $0 },
                swr("Socket", "DNS, TCP, UDP. Needs a relaunch", s.skt) { [s] in s.skt = $0 },
                swr("Proxy", "Full bodies. Needs a relaunch", s.prx) { [s] in s.prx = $0 }
            ])
            stk.addArrangedSubview(hdr("Export"))
            grp([
                xpr()
            ])
        case .out:
            grp([
                sgr("Format", "Dump files", ["JSON", "Text"], s.fmt == .json ? 0 : 1) { [s] in s.fmt = $0 == 0 ? .json : .text },
                flr(),
                tfc("Invoke trace filter", "Classes, comma-separated", "e.g. Player_move_c", s.tcf) { [s] in s.tcf = $0 },
                tfc("Snapshot classes", "Dump their live objects", "e.g. Player_move_c", s.snc) { [s] in s.snc = $0 }
            ])
            stk.addArrangedSubview(hdr("Privacy"))
            grp([
                swr("Hide on record", "During screen recording", s.hrc) { [s] in s.hrc = $0 }
            ])
        }
    }
    private func det() {
        let ev = Eng.sh.peek()
        let l = Eng.rows.filter { ev?[$0.key] != nil }.map { $0.lbl }
        eng.text = ev == nil ? "Scanning engines..." : (l.isEmpty ? "No engine detected" : l.joined(separator: ", "))
    }
    private func grp(_ rows: [UIView]) {
        let v = UIStackView()
        v.axis = .vertical
        for (i, r) in rows.enumerated() {
            if i > 0 {
                let w = UIView(), ln = UIView()
                ln.backgroundColor = Thm.sep
                ln.translatesAutoresizingMaskIntoConstraints = false
                w.addSubview(ln)
                NSLayoutConstraint.activate([
                    w.heightAnchor.constraint(equalToConstant: 0.5),
                    ln.topAnchor.constraint(equalTo: w.topAnchor),
                    ln.bottomAnchor.constraint(equalTo: w.bottomAnchor),
                    ln.leadingAnchor.constraint(equalTo: w.leadingAnchor, constant: 14),
                    ln.trailingAnchor.constraint(equalTo: w.trailingAnchor)
                ])
                v.addArrangedSubview(w)
            }
            v.addArrangedSubview(r)
        }
        let box = UIView()
        box.backgroundColor = UIColor(white: 1, alpha: 0.07)
        box.layer.cornerRadius = 18
        box.layer.cornerCurve = .continuous
        box.clipsToBounds = true
        pin(v, box, 0, 0)
        stk.addArrangedSubview(box)
    }
    private func pin(_ v: UIView, _ p: UIView, _ x: CGFloat, _ y: CGFloat) {
        v.translatesAutoresizingMaskIntoConstraints = false
        p.addSubview(v)
        NSLayoutConstraint.activate([
            v.topAnchor.constraint(equalTo: p.topAnchor, constant: y),
            v.bottomAnchor.constraint(equalTo: p.bottomAnchor, constant: -y),
            v.leadingAnchor.constraint(equalTo: p.leadingAnchor, constant: x),
            v.trailingAnchor.constraint(equalTo: p.trailingAnchor, constant: -x)
        ])
    }
    private func app() -> UIView {
        let bi = Bundle.main.infoDictionary ?? [:]
        let nm = (bi["CFBundleDisplayName"] ?? bi["CFBundleName"]) as? String ?? ProcessInfo.processInfo.processName
        let dv = UIDevice.current
        eng.font = .systemFont(ofSize: 12, weight: .medium); eng.textColor = Thm.grn; eng.numberOfLines = 0
        let v = card(nm, "\(Bundle.main.bundleIdentifier ?? "?")\n\(bi["CFBundleShortVersionString"] as? String ?? "?"), \(dv.systemName) \(dv.systemVersion)", acy: eng, vert: true)
        return v
    }
    private func nav(_ p: Pg) -> UIView {
        let r = GCrd(icon: p.ico, ttl: p.ttl, sub: "")
        r.sLbl.isHidden = true
        r.otp = { [weak self] in self?.navigationController?.pushViewController(StVC(p), animated: true) }
        return r
    }
    private func hdr(_ t: String) -> UILabel {
        let l = UILabel(); l.text = "   " + t; l.font = .systemFont(ofSize: 13, weight: .semibold); l.textColor = Thm.sec
        return l
    }
    private func btn(_ t: String, _ ic: String, _ f: @escaping () -> Void) -> UIButton {
        var c = UIButton.Configuration.gray()
        c.title = t; c.image = sym(ic, 13, .medium); c.imagePadding = 6
        c.baseForegroundColor = Thm.txt; c.cornerStyle = .capsule
        c.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { var a = $0; a.font = .systemFont(ofSize: 13, weight: .medium); return a }
        let b = UIButton(configuration: c)
        b.addAction(UIAction { _ in Hpt.tap(); f() }, for: .touchUpInside)
        return b
    }
    private func xpr() -> UIView {
        let fmt = s.fmt
        let a = btn("HAR", "shippingbox") {
            if let u = FlMg.sh.save(pfx: "network", cont: Rndr.js(NLog.sh.har()), ext: "har") { FlMg.sh.shre(u) }
        }
        let b = btn("JSON", "curlybraces") {
            let d = NLog.sh.exp()
            if let u = FlMg.sh.save(pfx: "network", cont: fmt == .json ? Rndr.js(d) : Rndr.txt(d), ext: fmt.ext) { FlMg.sh.shre(u) }
        }
        let c = btn("Clear", "trash") { NLog.sh.wipe() }
        let r1 = UIStackView(arrangedSubviews: [a, b, c]); r1.axis = .horizontal; r1.spacing = 8; r1.distribution = .fillEqually
        return card("\(NLog.sh.ents.count) requests", "", acy: r1, vert: true)
    }
    private func rst() -> UIView {
        let r = btn("Reset settings", "arrow.counterclockwise") { [weak self] in Cfg.sh.rst(); self?.navigationController?.popViewController(animated: true) }
        let l = UILabel()
        l.text = "Hexiar \(Cfg.ver)"; l.font = .systemFont(ofSize: 12); l.textColor = Thm.ter; l.textAlignment = .center
        let v = UIStackView(arrangedSubviews: [r, l])
        v.axis = .vertical; v.spacing = 8
        return v
    }
    private func card(_ ttl: String, _ sub: String, acy: UIView, vert: Bool = false) -> UIView {
        let g = UIView()
        let t = UILabel(); t.text = ttl; t.font = .systemFont(ofSize: 15, weight: .semibold); t.textColor = Thm.txt
        let st = UILabel(); st.text = sub; st.font = .systemFont(ofSize: 12); st.textColor = Thm.sec; st.numberOfLines = 0
        st.isHidden = sub.isEmpty
        let txts = UIStackView(arrangedSubviews: [t, st]); txts.axis = .vertical; txts.spacing = 2
        let row = UIStackView(arrangedSubviews: [txts, acy])
        row.axis = vert ? .vertical : .horizontal
        row.spacing = vert ? 10 : 12
        row.alignment = vert ? .fill : .center
        row.translatesAutoresizingMaskIntoConstraints = false
        g.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: g.topAnchor, constant: 12),
            row.bottomAnchor.constraint(equalTo: g.bottomAnchor, constant: -12),
            row.leadingAnchor.constraint(equalTo: g.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: g.trailingAnchor, constant: -16)
        ])
        return g
    }
    private func swr(_ ttl: String, _ sub: String, _ on: Bool, _ chg: @escaping (Bool) -> Void) -> UIView {
        let b = UISwitch()
        b.isOn = on
        b.accessibilityLabel = ttl
        b.addAction(UIAction { [weak b] _ in Hpt.tap(); chg(b?.isOn ?? false) }, for: .valueChanged)
        b.setContentHuggingPriority(.required, for: .horizontal)
        b.setContentCompressionResistancePriority(.required, for: .horizontal)
        return card(ttl, sub, acy: b)
    }
    private func sgr(_ ttl: String, _ sub: String, _ itms: [String], _ sel: Int, _ chg: @escaping (Int) -> Void) -> UIView {
        let seg = UISegmentedControl(items: itms)
        seg.selectedSegmentIndex = sel
        seg.selectedSegmentTintColor = UIColor(white: 1, alpha: 0.25)
        seg.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
        seg.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        seg.addAction(UIAction { _ in Hpt.tap(.soft); chg(seg.selectedSegmentIndex) }, for: .valueChanged)
        return card(ttl, sub, acy: seg, vert: true)
    }
    private func tfc(_ ttl: String, _ sub: String, _ ph: String, _ cur: String, _ set: @escaping (String) -> Void) -> UIView {
        let tf = UITextField()
        tf.text = cur
        tf.attributedPlaceholder = NSAttributedString(string: ph, attributes: [.foregroundColor: Thm.ter])
        tf.textColor = Thm.txt; tf.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        tf.autocapitalizationType = .none; tf.autocorrectionType = .no
        tf.returnKeyType = .done; tf.clearButtonMode = .whileEditing
        tf.backgroundColor = UIColor(white: 1, alpha: 0.08)
        tf.layer.cornerRadius = 10; tf.layer.cornerCurve = .continuous
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 1)); tf.leftViewMode = .always
        tf.heightAnchor.constraint(equalToConstant: 38).isActive = true
        tf.delegate = self
        tf.addAction(UIAction { _ in set(tf.text ?? "") }, for: .editingChanged)
        return card(ttl, sub, acy: tf, vert: true)
    }
    private func flr() -> UIView {
        let tf = UITextField()
        tf.text = s.cFil
        tf.attributedPlaceholder = NSAttributedString(string: "e.g. MyApp, AF, UIKit", attributes: [.foregroundColor: Thm.ter])
        tf.textColor = Thm.txt; tf.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        tf.autocapitalizationType = .none; tf.autocorrectionType = .no
        tf.returnKeyType = .done; tf.clearButtonMode = .whileEditing
        tf.backgroundColor = UIColor(white: 1, alpha: 0.08)
        tf.layer.cornerRadius = 10; tf.layer.cornerCurve = .continuous
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 1)); tf.leftViewMode = .always
        tf.heightAnchor.constraint(equalToConstant: 38).isActive = true
        tf.delegate = self
        tf.addAction(UIAction { [s] _ in s.cFil = tf.text ?? "" }, for: .editingChanged)
        return card("Class filter", "Prefixes, comma-separated", acy: tf, vert: true)
    }
    func textFieldShouldReturn(_ tf: UITextField) -> Bool { tf.resignFirstResponder() }
}
