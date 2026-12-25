import UIKit
final class TrOu: UITextView {
    init(_ h: CGFloat) {
        super.init(frame: .zero, textContainer: nil)
        backgroundColor = Thm.fill
        textColor = Thm.txt
        font = Thm.mono
        isEditable = false
        layer.cornerRadius = 10
        textContainerInset = UIEdgeInsets(top: 8, left: 6, bottom: 8, right: 6)
        translatesAutoresizingMaskIntoConstraints = false
        heightAnchor.constraint(equalToConstant: h).isActive = true
    }
    required init?(coder: NSCoder) { fatalError() }
    func put(_ s: String) { if text != s { text = s } }
}
class TPg: Sub {
    let stk = UIStackView()
    private var tmr: Timer?
    override func viewDidLoad() {
        super.viewDidLoad()
        let scr = Scl()
        scr.translatesAutoresizingMaskIntoConstraints = false
        stk.axis = .vertical; stk.spacing = 10
        stk.isLayoutMarginsRelativeArrangement = true
        stk.layoutMargins = UIEdgeInsets(top: 8, left: 16, bottom: 24, right: 16)
        stk.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scr)
        scr.addSubview(stk)
        NSLayoutConstraint.activate([
            scr.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scr.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scr.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scr.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stk.topAnchor.constraint(equalTo: scr.contentLayoutGuide.topAnchor),
            stk.bottomAnchor.constraint(equalTo: scr.contentLayoutGuide.bottomAnchor),
            stk.leadingAnchor.constraint(equalTo: scr.contentLayoutGuide.leadingAnchor),
            stk.trailingAnchor.constraint(equalTo: scr.contentLayoutGuide.trailingAnchor),
            stk.widthAnchor.constraint(equalTo: scr.frameLayoutGuide.widthAnchor)
        ])
        bld()
    }
    func bld() {}
    func tick() {}
    override func viewWillAppear(_ a: Bool) {
        super.viewWillAppear(a)
        tick()
        tmr = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in self?.tick() }
    }
    override func viewWillDisappear(_ a: Bool) {
        super.viewWillDisappear(a)
        tmr?.invalidate(); tmr = nil
    }
    func hd(_ t: String) -> UILabel {
        let l = UILabel()
        l.text = t.uppercased()
        l.font = .systemFont(ofSize: 11, weight: .semibold)
        l.textColor = Thm.ter
        return l
    }
    func nt(_ t: String) -> UILabel {
        let l = UILabel()
        l.text = t
        l.font = .systemFont(ofSize: 12)
        l.textColor = Thm.sec
        l.numberOfLines = 0
        return l
    }
    func bt(_ t: String, _ f: @escaping () -> Void) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(t, for: .normal)
        b.setTitleColor(Thm.txt, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        b.titleLabel?.adjustsFontSizeToFitWidth = true
        b.backgroundColor = Thm.fill
        b.layer.cornerRadius = 10
        b.heightAnchor.constraint(equalToConstant: 40).isActive = true
        b.addAction(UIAction { _ in Hpt.tap(); f() }, for: .touchUpInside)
        ptr(b)
        return b
    }
    func fl(_ ph: String, _ kb: UIKeyboardType = .asciiCapable) -> UITextField {
        let f = UITextField()
        f.attributedPlaceholder = NSAttributedString(string: ph, attributes: [.foregroundColor: Thm.ter])
        f.textColor = Thm.txt
        f.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        f.backgroundColor = Thm.fill
        f.layer.cornerRadius = 10
        f.autocapitalizationType = .none
        f.autocorrectionType = .no
        f.keyboardType = kb
        f.keyboardAppearance = .dark
        f.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 1))
        f.leftViewMode = .always
        f.heightAnchor.constraint(equalToConstant: 40).isActive = true
        return f
    }
    func sg(_ it: [String]) -> UISegmentedControl {
        let s = UISegmentedControl(items: it)
        s.selectedSegmentIndex = 0
        s.selectedSegmentTintColor = UIColor(white: 1, alpha: 0.28)
        s.setTitleTextAttributes([.foregroundColor: Thm.txt], for: .normal)
        s.setTitleTextAttributes([.foregroundColor: Thm.txt], for: .selected)
        return s
    }
    func rw(_ v: [UIView]) -> UIStackView {
        let s = UIStackView(arrangedSubviews: v)
        s.axis = .horizontal; s.spacing = 8; s.distribution = .fillEqually
        return s
    }
    func hx(_ s: String?) -> UInt? {
        var t = (s ?? "").trimmingCharacters(in: .whitespaces).lowercased()
        if t.hasPrefix("0x") { t = String(t.dropFirst(2)) }
        return t.isEmpty ? nil : UInt(t, radix: 16)
    }
    func shr(_ u: URL?) { if let u = u { FlMg.sh.shre(u) } }
}
final class TrVC: TPg {
    private let stt = UILabel()
    override func bld() {
        title = "Trace"
        stt.font = .monospacedSystemFont(ofSize: 11, weight: .medium)
        stt.textColor = Thm.sec
        stt.textAlignment = .center
        let rows: [(String, String, String, () -> UIViewController)] = [
            ("point.topleft.down.curvedto.point.bottomright.up", "Hooks", "Trace calls by RVA, args, return, stack", { HkVC() }),
            ("eye", "Memory Watch", "Watch addresses, see who changed them", { WtVC() }),
            ("heart", "HP Finder", "Find health, catch the damage function", { FnVC("hp") }),
            ("timer", "Cooldown Finder", "Find falling timers after an ability", { FnVC("cd") }),
            ("bitcoinsign.circle", "Gold Finder", "Find currency changed by the shop", { FnVC("gold") }),
            ("location", "Position Finder", "Find coordinates by moving and standing", { FnVC("pos") }),
            ("arrow.triangle.branch", "Pointer Walker", "Follow pointer chains and tag values", { PwVC(nil, []) }),
            ("chart.bar.xaxis", "Call Frequency", "Sampler, phases, hot functions", { FqVC() }),
            ("list.bullet.rectangle", "Trace Log", "Live hook and watch events", { LgVC() })
        ]
        for r in rows {
            let c = GCrd(icon: r.0, ttl: r.1, sub: r.2)
            c.otp = { [weak self] in self?.navigationController?.pushViewController(r.3(), animated: true) }
            stk.addArrangedSubview(c)
        }
        stk.addArrangedSubview(rw([bt("Export trace JSON") { [weak self] in self?.shr(TrIn.sh.exp()) }, bt("Reset all") { TrIn.sh.rst() }]))
        stk.addArrangedSubview(stt)
    }
    override func tick() {
        let h = TrIn.sh.hks_()
        stt.text = "\(h.filter { $0.3 }.count) hooks  \(TrIn.sh.wls().count) watches  \(trs_run() != 0 ? "sampler on" : "sampler off")"
    }
}
final class HkVC: TPg {
    private let rf = UITextField()
    private let ty = UISegmentedControl()
    private var ou: TrOu!
    private let ms = UILabel()
    override func bld() {
        title = "Hooks"
        let f = fl("RVA, e.g. 0x4e9b28")
        let s = sg(["int return", "float return"])
        let o = TrOu(300)
        ou = o
        ms.font = .systemFont(ofSize: 12); ms.textColor = Thm.sec; ms.numberOfLines = 0
        let hk: () -> Void = { [weak self, weak f, weak s] in
            guard let self = self, let r = self.hx(f?.text) else { self?.ms.text = "Enter a hex RVA"; return }
            self.ms.text = TrIn.sh.hok(r, Int32(s?.selectedSegmentIndex ?? 0)) ?? "Hooked \(Ut.hex(r))"
        }
        stk.addArrangedSubview(hd("Hook by RVA"))
        stk.addArrangedSubview(f)
        stk.addArrangedSubview(s)
        stk.addArrangedSubview(rw([bt("Hook", hk), bt("Unhook") { [weak self, weak f] in
            if let r = self?.hx(f?.text) { TrIn.sh.unh(r); self?.ms.text = "Unhooked \(Ut.hex(r))" }
        }]))
        stk.addArrangedSubview(rw([bt("Pick ObjC method") { [weak self, weak s] in
            self?.navigationController?.pushViewController(QkVC(s?.selectedSegmentIndex ?? 0), animated: true)
        }, bt("Unhook all") { TrIn.sh.una() }]))
        stk.addArrangedSubview(ms)
        stk.addArrangedSubview(hd("Active hooks"))
        stk.addArrangedSubview(o)
    }
    override func tick() {
        let h = TrIn.sh.hks_()
        ou.put(h.isEmpty ? "No hooks yet." : h.map { "\($0.3 ? "ON " : "off") \(Ut.hex($0.0))  \($0.4)  \($0.2)" }.joined(separator: "\n"))
    }
}
final class QkVC: Sub, UITableViewDataSource, UITableViewDelegate {
    private let tbl = UITableView(frame: .zero, style: .plain)
    private let ff = UITextField()
    private let ms = UILabel()
    private var all = [(String, UInt)]()
    private var shw = [(String, UInt)]()
    private let ty: Int32
    init(_ ty: Int) { self.ty = Int32(ty); super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "ObjC methods"
        ff.attributedPlaceholder = NSAttributedString(string: "Filter", attributes: [.foregroundColor: Thm.ter])
        ff.textColor = Thm.txt; ff.backgroundColor = Thm.fill; ff.layer.cornerRadius = 10
        ff.autocapitalizationType = .none; ff.autocorrectionType = .no; ff.keyboardAppearance = .dark
        ff.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 1)); ff.leftViewMode = .always
        ff.addAction(UIAction { [weak self] _ in self?.flt() }, for: .editingChanged)
        ms.font = .systemFont(ofSize: 12); ms.textColor = Thm.sec; ms.textAlignment = .center
        tbl.backgroundColor = .clear; tbl.separatorStyle = .none
        tbl.dataSource = self; tbl.delegate = self
        tbl.register(GCel.self, forCellReuseIdentifier: "c")
        for v in [ff, ms, tbl] as [UIView] { v.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(v) }
        NSLayoutConstraint.activate([
            ff.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 6),
            ff.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            ff.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            ff.heightAnchor.constraint(equalToConstant: 38),
            ms.topAnchor.constraint(equalTo: ff.bottomAnchor, constant: 4),
            ms.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            ms.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tbl.topAnchor.constraint(equalTo: ms.bottomAnchor, constant: 4),
            tbl.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tbl.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tbl.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        ms.text = "Loading"
        DispatchQueue.global(qos: .userInitiated).async {
            let m = TrIn.sh.mth()
            DispatchQueue.main.async { self.all = m; self.flt() }
        }
    }
    private func flt() {
        let q = (ff.text ?? "").lowercased()
        shw = q.isEmpty ? Array(all.prefix(400)) : Array(all.filter { $0.0.lowercased().contains(q) }.prefix(400))
        ms.text = "\(all.count) methods, tap to hook"
        tbl.reloadData()
    }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { shw.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as! GCel
        let m = shw[ip.row]
        c.bLbl.text = ""; c.tLbl.text = m.0; c.sLbl.text = Ut.hex(m.1)
        c.bLbl.textColor = Thm.grn
        c.bLbl.text = TrIn.sh.hks_().contains { $0.0 == m.1 && $0.3 } ? "ON" : ""
        return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        let m = shw[ip.row]
        ms.text = TrIn.sh.hok(m.1, ty, m.0) ?? "Hooked \(m.0)"
        t.reloadRows(at: [ip], with: .none)
    }
}
final class WtVC: TPg {
    private var ou: TrOu!
    override func bld() {
        title = "Memory Watch"
        let f = fl("Address, e.g. 0x16f1c2a40")
        let s = sg(TrIn.tyn)
        let o = TrOu(380)
        ou = o
        let ms = nt("Polls every 4 ms. Each change records the hook calls and sampler frames seen just before it.")
        stk.addArrangedSubview(hd("Add watch"))
        stk.addArrangedSubview(f)
        stk.addArrangedSubview(s)
        stk.addArrangedSubview(rw([bt("Add") { [weak self, weak f, weak s] in
            guard let a = self?.hx(f?.text) else { return }
            ms.text = TrIn.sh.wad(a, Int32(s?.selectedSegmentIndex ?? 0)) ? "Watching \(Ut.hex(a))" : "Duplicate or limit (64)"
        }, bt("Clear all") { TrIn.sh.wcl() }]))
        stk.addArrangedSubview(ms)
        stk.addArrangedSubview(hd("Watches"))
        stk.addArrangedSubview(o)
    }
    override func tick() {
        let w = TrIn.sh.wls()
        if w.isEmpty { ou.put("No watches."); return }
        ou.put(w.map { x in
            let l = TrIn.sh.wch(x).last
            let ch = l.map { "  last \($0["old"] ?? "") -> \($0["new"] ?? "") @\($0["t"] ?? "")" } ?? ""
            return "\(Ut.hex(x.a)) \(TrIn.tyn[Int(x.ty)]) = \(x.ok ? TrIn.sh.fm(x.ty, x.raw) : "?")  x\(x.n)\(ch)"
        }.joined(separator: "\n"))
    }
}
final class FnVC: TPg {
    private let kd: String
    private var ou: TrOu!
    private var tf: UISegmentedControl!
    private var vf: UITextField!
    private var tl: UITextField!
    private var st = ""
    private var bz = false
    init(_ k: String) { kd = k; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { fatalError() }
    private var ty: Int32 {
        let i = tf.selectedSegmentIndex
        switch kd {
        case "hp": return i == 0 ? 0 : 2
        case "gold": return [2, 3, 0][i]
        case "cd": return i == 0 ? 0 : 1
        default: return i == 0 ? 0 : 1
        }
    }
    private func run(_ s: String, _ f: @escaping (@escaping (UInt64) -> Void) -> Void) {
        guard !bz else { return }
        bz = true; st = s
        f { [weak self] n in self?.bz = false; self?.st = "\(n) candidates" }
    }
    private func vl() -> Double? { Double((vf.text ?? "").replacingOccurrences(of: ",", with: ".")) }
    private func tol() -> Double { Double(tl.text ?? "") ?? (ty == 0 || ty == 1 ? 0.51 : 0) }
    override func bld() {
        let names = ["hp": "HP Finder", "cd": "Cooldown Finder", "gold": "Gold Finder", "pos": "Position Finder"]
        title = names[kd]
        let tys: [String: [String]] = ["hp": ["float", "int"], "gold": ["int32", "int64", "float"], "cd": ["float", "double"], "pos": ["float", "double"]]
        let guide: [String: String] = [
            "hp": "1. Enter your current HP and tap First scan.\n2. Take damage, enter the new HP, tap Equals. Repeat until few remain.\n3. Tap Watch top 32, then take damage again: the Trace Log and dump list the functions running at the change.",
            "cd": "Use an ability so its cooldown is running, then tap Auto cooldown find. It keeps floats that fall on every 250 ms step. Then Watch top 32 and use the ability again to catch the reset.",
            "gold": "Enter current gold and First scan. Buy or sell an item, enter the new gold, tap Equals. Repeat, then Watch top 32.",
            "pos": "Tap First scan (leave value empty to take all floats in range, or enter a known coordinate). Move your hero and tap Changed, stand still and tap Unchanged. Repeat until few remain."
        ]
        tf = sg(tys[kd] ?? ["float"])
        vf = fl(kd == "pos" ? "Value (optional)" : "Current value", .decimalPad)
        tl = fl("Tolerance (blank = auto)", .decimalPad)
        let o = TrOu(340)
        ou = o
        stk.addArrangedSubview(nt(guide[kd] ?? ""))
        stk.addArrangedSubview(hd("Type"))
        stk.addArrangedSubview(tf)
        stk.addArrangedSubview(rw([vf, tl]))
        let sk = kd
        stk.addArrangedSubview(rw([bt("First scan") { [weak self] in
            guard let s = self else { return }
            let v = s.vl()
            var m: Int32 = 0, a = v ?? 0, b = s.tol()
            if v == nil {
                if sk == "cd" { m = 1; a = 0.05; b = 120 } else if sk == "pos" { m = 1; a = -20000; b = 20000 } else { s.st = "Enter a value"; return }
            }
            s.run("scanning memory") { d in TrIn.sh.fst(s.ty, m, a, b, sk, d) }
        }, bt("Clear") { [weak self] in trm_clr(); self?.st = "cleared" }]))
        stk.addArrangedSubview(rw([bt("Equals value") { [weak self] in
            guard let s = self, let v = s.vl() else { return }
            s.run("filtering") { d in TrIn.sh.nxt(0, v, s.tol(), sk, d) }
        }, bt("Changed") { [weak self] in self?.run("filtering") { d in TrIn.sh.nxt(2, 0, 0, sk, d) } }]))
        stk.addArrangedSubview(rw([bt("Unchanged") { [weak self] in self?.run("filtering") { d in TrIn.sh.nxt(3, 0, 0, sk, d) } },
                                   bt("Increased") { [weak self] in self?.run("filtering") { d in TrIn.sh.nxt(4, 0, 0, sk, d) } }]))
        stk.addArrangedSubview(rw([bt("Decreased") { [weak self] in self?.run("filtering") { d in TrIn.sh.nxt(5, 0, 0, sk, d) } },
                                   bt("Changed by value") { [weak self] in
            guard let s = self, let v = s.vl() else { return }
            s.run("filtering") { d in TrIn.sh.nxt(6, v, max(s.tol(), 0.01), sk, d) }
        }]))
        var last: [UIView] = [bt("Watch top 32") { [weak self] in
            guard let s = self else { return }
            let t = TrIn.sh.sty_()
            var n = 0
            for c in TrIn.sh.top(32) where TrIn.sh.wad(c.0, t) { n += 1 }
            s.st = "watching \(n) addresses"
        }]
        if kd == "cd" {
            last.insert(bt("Auto cooldown find") { [weak self] in
                guard let s = self, !s.bz else { return }
                s.bz = true
                TrIn.sh.cda({ s.st = $0 }, { n in s.bz = false; s.st = "\(n) candidates" })
            }, at: 0)
        }
        stk.addArrangedSubview(rw(last))
        stk.addArrangedSubview(hd("Candidates"))
        stk.addArrangedSubview(o)
    }
    override func tick() {
        let n = trm_cnt()
        var s = "\(st.isEmpty ? "idle" : st)\ncandidates: \(n)\(trm_trunc() != 0 ? " (truncated)" : "")  watches: \(TrIn.sh.wls().count)\n\n"
        if trm_busy() == 0 { s += TrIn.sh.top(40).map { "\(Ut.hex($0.0))  \($0.1) -> \($0.2)" }.joined(separator: "\n") }
        ou.put(s)
    }
}
final class PwVC: Sub, UITableViewDataSource, UITableViewDelegate {
    private let tbl = UITableView(frame: .zero, style: .plain)
    private let ff = UITextField()
    private let ms = UILabel()
    private var rs = [TrR]()
    private var base: UInt?
    private let path: [Int]
    init(_ b: UInt?, _ p: [Int]) { base = b; path = p; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad()
        title = path.isEmpty ? "Pointer Walker" : "+" + path.map { String($0, radix: 16) }.joined(separator: " > ")
        ff.attributedPlaceholder = NSAttributedString(string: "Base address (hex)", attributes: [.foregroundColor: Thm.ter])
        ff.textColor = Thm.txt; ff.backgroundColor = Thm.fill; ff.layer.cornerRadius = 10
        ff.autocapitalizationType = .none; ff.autocorrectionType = .no; ff.keyboardAppearance = .dark
        ff.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        ff.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 1)); ff.leftViewMode = .always
        ff.text = base.map { Ut.hex($0) }
        func b(_ t: String, _ f: @escaping () -> Void) -> UIButton {
            let x = UIButton(type: .system)
            x.setTitle(t, for: .normal); x.setTitleColor(Thm.txt, for: .normal)
            x.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
            x.backgroundColor = Thm.fill; x.layer.cornerRadius = 10
            x.addAction(UIAction { _ in Hpt.tap(); f() }, for: .touchUpInside)
            return x
        }
        let go = b("Go") { [weak self] in
            var t = (self?.ff.text ?? "").lowercased()
            if t.hasPrefix("0x") { t = String(t.dropFirst(2)) }
            if let a = UInt(t, radix: 16) { self?.base = a; self?.ld() }
        }
        let ap = b("AppController") { [weak self] in
            if let a = TrIn.sh.app() { self?.base = a; self?.ff.text = Ut.hex(a); self?.ld() } else { self?.ms.text = "AppController not found in view controllers" }
        }
        let tr = b("Auto tree") { [weak self] in
            guard let a = self?.base else { return }
            self?.ms.text = "walking"
            DispatchQueue.global(qos: .userInitiated).async {
                let r = TrIn.sh.atr(a, 3)
                DispatchQueue.main.async { self?.ms.text = "tree saved: \(r["nodes"] ?? 0) nodes (in dump)" }
            }
        }
        let row = UIStackView(arrangedSubviews: [ff, go, ap, tr])
        row.axis = .horizontal; row.spacing = 6
        ff.setContentHuggingPriority(.defaultLow, for: .horizontal)
        ms.font = .systemFont(ofSize: 12); ms.textColor = Thm.sec; ms.textAlignment = .center
        tbl.backgroundColor = .clear; tbl.separatorStyle = .none
        tbl.dataSource = self; tbl.delegate = self
        tbl.register(GCel.self, forCellReuseIdentifier: "c")
        for v in [row, ms, tbl] as [UIView] { v.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(v) }
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 6),
            row.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            row.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            row.heightAnchor.constraint(equalToConstant: 38),
            go.widthAnchor.constraint(equalToConstant: 40),
            ap.widthAnchor.constraint(equalToConstant: 104),
            tr.widthAnchor.constraint(equalToConstant: 76),
            ms.topAnchor.constraint(equalTo: row.bottomAnchor, constant: 4),
            ms.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            ms.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tbl.topAnchor.constraint(equalTo: ms.bottomAnchor, constant: 4),
            tbl.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tbl.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tbl.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        ld()
    }
    private func ld() {
        guard let a = base else { ms.text = "Enter an address or tap AppController"; return }
        TrIn.sh.pwp(path, a)
        if let r = TrIn.sh.pwr(a) { rs = r; ms.text = "\(Ut.hex(a))  \(r.count) values" } else { rs = []; ms.text = "\(Ut.hex(a)) unreadable" }
        tbl.reloadData()
    }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { rs.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as! GCel
        let r = rs[ip.row]
        c.bLbl.text = r.k.uppercased()
        c.bLbl.textColor = r.k == "obj" ? Thm.grn : (r.k == "ptr" ? .systemBlue : (r.k == "img" ? .systemOrange : Thm.txt))
        c.tLbl.text = "+0x" + String(r.off, radix: 16) + "   " + r.v
        c.sLbl.text = r.k == "obj" ? "vtable " + r.vt : (r.k == "ptr" ? "heap pointer, tap to follow" : (r.k == "img" ? "image rva" : ""))
        return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        let r = rs[ip.row]
        if r.p != 0 { navigationController?.pushViewController(PwVC(r.p, path + [r.off]), animated: true) }
        else if let b = base, r.k == "f32" || r.k == "i32" {
            let ty: Int32 = r.k == "f32" ? 0 : 2
            ms.text = TrIn.sh.wad(b + UInt(r.off), ty) ? "watching \(Ut.hex(b + UInt(r.off)))" : "already watched"
        }
    }
}
final class LgVC: Sub {
    private let tv = TrOu(10)
    private var tmr: Timer?
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Trace Log"
        tv.removeConstraints(tv.constraints)
        view.addSubview(tv)
        NSLayoutConstraint.activate([
            tv.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 6),
            tv.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -8),
            tv.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            tv.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -10)
        ])
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(image: sym("square.and.arrow.up"), style: .plain, target: self, action: #selector(exp)),
            UIBarButtonItem(image: sym("trash"), style: .plain, target: self, action: #selector(clr))
        ]
        tmr = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in self?.upd() }
        upd()
    }
    deinit { tmr?.invalidate() }
    private func upd() {
        let l = TrIn.sh.lgl(250)
        tv.put(l.isEmpty ? "No events. Hook a function or add a watch." : l.joined(separator: "\n"))
    }
    @objc private func clr() { TrIn.sh.lgc(); upd() }
    @objc private func exp() { if let u = TrIn.sh.exp() { FlMg.sh.shre(u) } }
}
final class FqVC: TPg {
    private var ou: TrOu!
    private var lb = [UIButton]()
    private var hz: UISegmentedControl!
    override func bld() {
        title = "Call Frequency"
        let hzs = [50, 100, 250, 500]
        hz = sg(hzs.map { "\($0) Hz" })
        hz.selectedSegmentIndex = 1
        let o = TrOu(420)
        ou = o
        stk.addArrangedSubview(nt("The sampler reads the PC and call stack of every running thread. Mark the phase before each action: functions that dominate a phase but not idle are the ones tied to it."))
        stk.addArrangedSubview(hd("Sampler"))
        stk.addArrangedSubview(hz)
        stk.addArrangedSubview(rw([bt("Start / stop") { [weak self] in
            if trs_run() != 0 { TrIn.sh.sst() } else { _ = TrIn.sh.sgo(UInt32(hzs[self?.hz.selectedSegmentIndex ?? 1])) }
        }, bt("Clear") { trs_clr() }]))
        stk.addArrangedSubview(hd("Phase"))
        for r in 0..<2 {
            let bs = (0..<4).map { i -> UIButton in
                let l = r * 4 + i
                let b = bt(TrIn.lbn[l]) { [weak self] in trs_lab(UInt32(l)); self?.tick() }
                lb.append(b)
                return b
            }
            stk.addArrangedSubview(rw(bs))
        }
        stk.addArrangedSubview(hd("Result"))
        stk.addArrangedSubview(o)
    }
    private func bar(_ v: Double, _ m: Double) -> String { String(repeating: "#", count: max(1, Int(v / max(m, 0.000001) * 18))) }
    override func tick() {
        let c = Int(trs_cur())
        for (i, b) in lb.enumerated() { b.backgroundColor = i == c ? UIColor(white: 1, alpha: 0.32) : Thm.fill }
        var s = "sampler \(trs_run() != 0 ? "ON" : "off")  samples \(trs_cnt())  phase \(TrIn.lbn[c])\n"
        let h = TrIn.sh.hks_().filter { $0.4 > 0 }
        if !h.isEmpty {
            s += "\nHOOK CALLS\n"
            let m = Double(h.first?.4 ?? 1)
            for x in h.prefix(12) { s += "\(Ut.hex(x.0)) \(bar(Double(x.4), m)) \(x.4) \(x.2)\n" }
        }
        let t = TrIn.sh.hot(14)
        if !t.isEmpty {
            s += "\nHOT (self samples)\n"
            let m = Double(t.first?.1 ?? 1)
            for x in t { s += "\(Ut.hex(x.0)) \(bar(Double(x.1), m)) \(x.1) \(TrIn.sh.nmf(x.0) ?? "")\n" }
        }
        if c > 0 {
            let d = TrIn.sh.dif(c, 14)
            s += "\nSPIKES in \(TrIn.lbn[c]) vs idle\n"
            if d.isEmpty { s += "need 20+ samples in this phase and idle\n" }
            let m = d.first.map { $0.1 - $0.2 } ?? 1
            for x in d { s += "\(Ut.hex(x.0)) \(bar(x.1 - x.2, m)) +\(Int((x.1 - x.2) * 100))% \(TrIn.sh.nmf(x.0) ?? "")\n" }
        }
        ou.put(s)
    }
}
