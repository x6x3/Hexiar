import UIKit
final class StVC: Sub, UITextFieldDelegate {
    private let stk = UIStackView()
    private let s = Cfg.sh
    private let ivls: [Double] = [0.05, 0.1, 0.25, 0.5, 1.0]
    private let asis = [5, 10, 15, 30, 60]
    private let enc = UIStackView()
    private let egr = UIStackView()
    private let inf = UILabel()
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Settings"
        let scv = Scl()
        scv.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scv)
        stk.axis = .vertical; stk.spacing = 12
        stk.translatesAutoresizingMaskIntoConstraints = false
        scv.addSubview(stk)
        NSLayoutConstraint.activate([
            scv.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scv.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scv.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scv.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stk.topAnchor.constraint(equalTo: scv.contentLayoutGuide.topAnchor, constant: 8),
            stk.bottomAnchor.constraint(equalTo: scv.contentLayoutGuide.bottomAnchor, constant: -24),
            stk.leadingAnchor.constraint(equalTo: scv.frameLayoutGuide.leadingAnchor, constant: 16),
            stk.trailingAnchor.constraint(equalTo: scv.frameLayoutGuide.trailingAnchor, constant: -16)
        ])
        stk.addArrangedSubview(hdr("Runs on"))
        stk.addArrangedSubview(enc)
        stk.addArrangedSubview(hdr("Scanning"))
        stk.addArrangedSubview(swr("Full scan", "All engines, even undetected", s.full) { [weak self, s] in s.full = $0; self?.rfe() })
        stk.addArrangedSubview(swr("System classes", "Include Apple frameworks", s.sysC) { [s] in s.sysC = $0 })
        stk.addArrangedSubview(swr("JSC hook", "Capture JSC calls (relaunch)", s.jhk) { [s] in s.jhk = $0 })
        stk.addArrangedSubview(hdr("Recording"))
        stk.addArrangedSubview(swr("Auto-trace", "Find HP, gold, cooldowns while recording", s.atr) { [s] in s.atr = $0 })
        stk.addArrangedSubview(swr("Static at start", "Snapshot in zip at launch", s.ast) { [s] in s.ast = $0 })
        stk.addArrangedSubview(swr("Auto-hooks", "Hook hot functions while tracing", s.ahk) { [s] in s.ahk = $0 })
        stk.addArrangedSubview(swr("Auto-start", "Record on launch", s.aRec) { [s] in s.aRec = $0 })
        stk.addArrangedSubview(swr("Method hooks", "Hook methods while recording", s.hook) { [s] in s.hook = $0 })
        stk.addArrangedSubview(swr("Deep scan", "Scan classes while recording", s.deep) { [s] in s.deep = $0 })
        stk.addArrangedSubview(sgr("Interval", "Sample rate", ivls.map { "\($0)s" },
                                            ivls.firstIndex(of: s.ivl) ?? 1) { [s, ivls] in s.ivl = ivls[$0] })
        stk.addArrangedSubview(swr("Lite mode", "Fewer scans, lower overhead", s.lit) { [s] in s.lit = $0 })
        stk.addArrangedSubview(swr("Auto-save", "Write to disk while recording", s.asv) { [s] in s.asv = $0 })
        stk.addArrangedSubview(sgr("Save interval", "Between saves", asis.map { "\($0)s" },
                                   asis.firstIndex(of: s.asi) ?? 1) { [s, asis] in s.asi = asis[$0] })
        stk.addArrangedSubview(hdr("Dynamic tools"))
        stk.addArrangedSubview(swr("Method trace", "Hook game methods", s.dMt) { [s] in s.dMt = $0 })
        stk.addArrangedSubview(swr("Field watch", "Poll key fields for writers", s.dFw) { [s] in s.dFw = $0 })
        stk.addArrangedSubview(swr("Pointer walk", "Object chains to pointers.json", s.dPw) { [s] in s.dPw = $0 })
        stk.addArrangedSubview(swr("RPC inspector", "Photon RPC and events to rpc.json", s.dRp) { [s] in s.dRp = $0 })
        stk.addArrangedSubview(swr("Live recorder", "Field changes to fields.jsonl", s.dLr) { [s] in s.dLr = $0 })
        stk.addArrangedSubview(swr("Deobfuscation", "Name map and confidence", s.dDo) { [s] in s.dDo = $0 })
        stk.addArrangedSubview(swr("Class graph", "Relations to graph.json", s.dCg) { [s] in s.dCg = $0 })
        stk.addArrangedSubview(swr("Hook generator", "Hook templates in hooks folder", s.dHg) { [s] in s.dHg = $0 })
        stk.addArrangedSubview(swr("Readable dump", "Annotated dump.txt", s.dRd) { [s] in s.dRd = $0 })
        stk.addArrangedSubview(swr("Field access", "Accessor read and write counts with threads", s.dFa) { [s] in s.dFa = $0 })
        stk.addArrangedSubview(swr("Code slices", "Virtual addresses, slots and code bytes in dumps", s.dXt) { [s] in s.dXt = $0 })
        stk.addArrangedSubview(sgr("Performance", "Live sampling load", ["Light", "Full"], IlLv.sh.lt ? 0 : 1) { $0 == 0 ? (IlLv.sh.lt = true) : (IlLv.sh.lt = false) })
        stk.addArrangedSubview(tfc("Trace classes", "Methods to hook, comma-separated", "e.g. Player_move_c", s.tcm) { [s] in s.tcm = $0 })
        stk.addArrangedSubview(tfc("Local player path", "Class.field for local player", "WeaponManager.myPlayerMoveC", s.lcp) { [s] in s.lcp = $0 })
        stk.addArrangedSubview(hdr("Network"))
        stk.addArrangedSubview(swr("Network", "URLSession traffic", s.non) { [s] in s.non = $0 })
        stk.addArrangedSubview(swr("Socket", "DNS and TCP/UDP (relaunch)", s.skt) { [s] in s.skt = $0 })
        stk.addArrangedSubview(swr("Proxy", "Full bodies via URLProtocol (relaunch)", s.prx) { [s] in s.prx = $0 })
        stk.addArrangedSubview(hdr("Output"))
        stk.addArrangedSubview(sgr("Format", "Dump file format", ["JSON", "Text"], s.fmt == .json ? 0 : 1) { [s] in s.fmt = $0 == 0 ? .json : .text })
        stk.addArrangedSubview(flr())
        stk.addArrangedSubview(tfc("Invoke trace filter", "il2cpp_runtime_invoke target class, comma-separated", "e.g. Player_move_c", s.tcf) { [s] in s.tcf = $0 })
        stk.addArrangedSubview(tfc("Snapshot classes", "Deep dump live instances of these classes", "e.g. Player_move_c", s.snc) { [s] in s.snc = $0 })
        stk.addArrangedSubview(hdr("Privacy"))
        stk.addArrangedSubview(swr("Hide on record", "Hide overlay during screen recording", s.hrc) { [s] in s.hrc = $0 })
        stk.addArrangedSubview(hdr("Export"))
        stk.addArrangedSubview(xpr())
        stk.addArrangedSubview(hdr("About"))
        stk.addArrangedSubview(abt())
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        rfe()
    }
    private func ecl() -> Gls {
        let g = Gls(mat: .ult, rad: 14)
        let t = UILabel(); t.text = "Engines"; t.font = .systemFont(ofSize: 15, weight: .semibold); t.textColor = Thm.txt
        let st = UILabel(); st.text = "Runs when detected"; st.font = .systemFont(ofSize: 12); st.textColor = Thm.sec; st.numberOfLines = 0
        egr.axis = .vertical; egr.spacing = 8
        inf.font = .monospacedSystemFont(ofSize: 11, weight: .regular); inf.textColor = Thm.sec; inf.numberOfLines = 0
        let bi = Bundle.main.infoDictionary ?? [:]
        let nm = (bi["CFBundleDisplayName"] ?? bi["CFBundleName"]) as? String ?? ProcessInfo.processInfo.processName
        let dv = UIDevice.current
        inf.text = "\(nm) \(bi["CFBundleShortVersionString"] as? String ?? "?") (\(bi["CFBundleVersion"] as? String ?? "?"))\n\(Bundle.main.bundleIdentifier ?? "?")\n\(dv.systemName) \(dv.systemVersion)  \(dv.userInterfaceIdiom == .pad ? "iPad" : "iPhone")"
        let col = UIStackView(arrangedSubviews: [t, inf, st, egr])
        col.axis = .vertical; col.spacing = 8
        col.translatesAutoresizingMaskIntoConstraints = false
        g.cv.addSubview(col)
        NSLayoutConstraint.activate([
            col.topAnchor.constraint(equalTo: g.cv.topAnchor, constant: 14),
            col.bottomAnchor.constraint(equalTo: g.cv.bottomAnchor, constant: -14),
            col.leadingAnchor.constraint(equalTo: g.cv.leadingAnchor, constant: 16),
            col.trailingAnchor.constraint(equalTo: g.cv.trailingAnchor, constant: -16)
        ])
        return g
    }
    private func rfe() {
        if enc.arrangedSubviews.isEmpty { enc.addArrangedSubview(ecl()) }
        Eng.sh.warm { [weak self] in self?.bld() }
        bld()
    }
    private func hdr(_ t: String) -> UILabel {
        let l = UILabel(); l.text = t.uppercased(); l.font = .systemFont(ofSize: 11, weight: .semibold); l.textColor = Thm.ter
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
        let b = btn("Network", "network") {
            let d = NLog.sh.exp()
            if let u = FlMg.sh.save(pfx: "network", cont: fmt == .json ? Rndr.js(d) : Rndr.txt(d), ext: fmt.ext) { FlMg.sh.shre(u) }
        }
        let c = btn("Clear", "trash") { NLog.sh.wipe() }
        let r1 = UIStackView(arrangedSubviews: [a, b, c]); r1.axis = .horizontal; r1.spacing = 8; r1.distribution = .fillEqually
        return card("Export", "\(NLog.sh.ents.count) requests", acy: r1, vert: true)
    }
    private func abt() -> UIView {
        let v = Cfg.ver
        let r = btn("Reset settings", "arrow.counterclockwise") { [weak self] in Cfg.sh.rst(); self?.navigationController?.popViewController(animated: true) }
        return card("Hexiar \(v)", "iOS runtime inspector", acy: r, vert: true)
    }
    private func bld() {
        egr.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let ev = Eng.sh.peek() ?? [:]
        let det = Eng.rows.filter { ev[$0.key] != nil }.map { $0.lbl }
        inf.text = (inf.text ?? "").components(separatedBy: "\nRuns:").first.map { $0 + "\nRuns: " + (det.isEmpty ? "scanning..." : det.joined(separator: ", ")) }
        let full = s.full
        let rows = Eng.rows
        var i = 0
        while i < rows.count {
            let h = UIStackView()
            h.axis = .horizontal; h.distribution = .fillEqually; h.spacing = 8
            for r in rows[i..<min(i + 2, rows.count)] {
                let on = ev[r.key] != nil
                let iv = UIImageView(image: sym(on ? "checkmark.circle.fill" : (full ? "circle.dashed" : "circle"), 15, .medium))
                iv.tintColor = on ? Thm.grn : (full ? UIColor.systemOrange : Thm.ter)
                iv.setContentHuggingPriority(.required, for: .horizontal)
                let l = UILabel(); l.text = r.lbl; l.font = .systemFont(ofSize: 13, weight: .medium)
                l.textColor = on || full ? Thm.txt : Thm.sec
                let c = UIStackView(arrangedSubviews: [iv, l]); c.axis = .horizontal; c.spacing = 6; c.alignment = .center
                h.addArrangedSubview(c)
            }
            if h.arrangedSubviews.count < 2 { h.addArrangedSubview(UIView()) }
            egr.addArrangedSubview(h)
            i += 2
        }
    }
    private func card(_ ttl: String, _ sub: String, acy: UIView, vert: Bool = false) -> Gls {
        let g = Gls(mat: .ult, rad: 14)
        let t = UILabel(); t.text = ttl; t.font = .systemFont(ofSize: 15, weight: .semibold); t.textColor = Thm.txt
        let st = UILabel(); st.text = sub; st.font = .systemFont(ofSize: 12); st.textColor = Thm.sec; st.numberOfLines = 0
        let txts = UIStackView(arrangedSubviews: [t, st]); txts.axis = .vertical; txts.spacing = 2
        let row = UIStackView(arrangedSubviews: [txts, acy])
        row.axis = vert ? .vertical : .horizontal
        row.spacing = vert ? 10 : 12
        row.alignment = vert ? .fill : .center
        row.translatesAutoresizingMaskIntoConstraints = false
        g.cv.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: g.cv.topAnchor, constant: 14),
            row.bottomAnchor.constraint(equalTo: g.cv.bottomAnchor, constant: -14),
            row.leadingAnchor.constraint(equalTo: g.cv.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: g.cv.trailingAnchor, constant: -16)
        ])
        return g
    }
    private func swr(_ ttl: String, _ sub: String, _ on: Bool, _ chg: @escaping (Bool) -> Void) -> UIView {
        let b = PBtn()
        var st = on
        b.kind = on ? .pause : .play
        b.addAction(UIAction { _ in st.toggle(); b.kind = st ? .pause : .play; Hpt.tap(); chg(st) }, for: .touchUpInside)
        b.setContentHuggingPriority(.required, for: .horizontal)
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
        return card("Class filter", "Prefixes or modules, comma-separated", acy: tf, vert: true)
    }
    func textFieldShouldReturn(_ tf: UITextField) -> Bool { tf.resignFirstResponder() }
}
