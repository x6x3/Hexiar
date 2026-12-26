import UIKit
private struct Rw {
    var t: () -> String
    var s: () -> String
    var b: () -> String
    var a: () -> Void
}
extension UIViewController {
    func ask(_ ttl: String, _ msg: String, _ fs: [(String, String)], _ ok: @escaping ([String]) -> Void) {
        let a = UIAlertController(title: ttl, message: msg, preferredStyle: .alert)
        for f in fs { a.addTextField { $0.placeholder = f.0; $0.text = f.1; $0.autocorrectionType = .no; $0.autocapitalizationType = .none } }
        a.addAction(UIAlertAction(title: "Run", style: .default) { _ in ok((a.textFields ?? []).map { $0.text ?? "" }) })
        a.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(a, animated: true)
    }
    func note(_ t: String, _ m: String) {
        let a = UIAlertController(title: t, message: m, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default))
        present(a, animated: true)
    }
}
final class IlLb: Sub, UITableViewDataSource, UITableViewDelegate {
    private let tbl = UITableView(frame: .zero, style: .plain)
    private let hdr = UILabel()
    private var sec: [(String, [Rw])] = []
    private var tmr: Timer?
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "IL2CPP Lab"
        tbl.backgroundColor = .clear; tbl.separatorStyle = .none
        tbl.dataSource = self; tbl.delegate = self
        tbl.register(GCel.self, forCellReuseIdentifier: "c")
        tbl.rowHeight = UITableView.automaticDimension; tbl.estimatedRowHeight = 60
        tbl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tbl)
        hdr.font = .monospacedSystemFont(ofSize: 11, weight: .medium)
        hdr.textColor = Thm.sec
        hdr.numberOfLines = 3
        hdr.frame = CGRect(x: 16, y: 0, width: 320, height: 48)
        tbl.tableHeaderView = hdr
        NSLayoutConstraint.activate([
            tbl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tbl.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tbl.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tbl.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        bld()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tmr = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in self?.rfs() }
        rfs()
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        tmr?.invalidate(); tmr = nil
    }
    private func rfs() {
        let c = IlLc.sh
        let mem = ByteCountFormatter.string(fromByteCount: Int64(Ut.mem()), countStyle: .memory)
        hdr.frame.size.width = tbl.bounds.width - 32
        hdr.text = "local " + (c.adr == 0 ? "none" : Ut.hex(c.adr) + " " + c.cn) + "\nchanges \(IlLv.sh.chg)  \(String(format: "%.1f", IlLv.sh.cps))/s   events \(IlTc.sh.cnt)  hooks \(IlTc.sh.nh)   mem \(mem)"
        tbl.reloadData()
    }
    private func bld() {
        let tc = IlTc.sh
        let tr = Rw(t: { tc.on ? "Stop trace" : "Method trace" },
                    s: { tc.on ? "\(tc.cnt) events, \(tc.nh) hooks" : "Hook " + Cfg.sh.tcm },
                    b: { tc.on ? "REC" : "" }, a: { [weak self] in self?.tgt() })
        let rp = Rw(t: { "RPC inspector" }, s: { "Photon RPC and RaiseEvent calls" }, b: { "" }, a: { [weak self] in self?.rpc() })
        let ph = Rw(t: { "Phase" }, s: { "Label events: idle, move, attack, ability, damaged, shop, aim, custom" }, b: { TrIn.lbn[tc.lb] }, a: { [weak self] in
            tc.slb((tc.lb + 1) % 8); Hpt.tap(); self?.rfs() })
        let wp = Rw(t: { "Field watch" }, s: { "\(IlWp.sh.all.count) watching, writers attributed from trace" }, b: { "" }, a: { [weak self] in self?.wat() })
        let pw = Rw(t: { "Pointer walk" }, s: { "Object to nested chain, depth 5" }, b: { "" }, a: { [weak self] in self?.pwk() })
        let cb = Rw(t: { "Class browser" }, s: { "Search and bookmarks" }, b: { "\(Cfg.sh.bkm.count)" }, a: { [weak self] in
            self?.navigationController?.pushViewController(IlBw(), animated: true) })
        let fa = Rw(t: { "Full analysis" }, s: { "Readable dump, class graph, deobfuscation, profile" }, b: { "" }, a: { [weak self] in self?.ful() })
        let hg = Rw(t: { "Hook generator" }, s: { "Class or Class.method to .h and .m" }, b: { "" }, a: { [weak self] in self?.hgn() })
        let lc = Rw(t: { "Local player" }, s: { "Resolve now: " + Cfg.sh.lcp }, b: { "" }, a: { [weak self] in IlLc.sh.res(); self?.rfs() })
        let st = Rw(t: { "Trace settings" }, s: { "Classes, local path, hook cap, rate cap" }, b: { "" }, a: { [weak self] in self?.set() })
        let t1 = Rw(t: { "Track all instances" }, s: { "Off follows local player only" }, b: { Cfg.sh.ila ? "ON" : "OFF" }, a: { Cfg.sh.ila.toggle() })
        let t2 = Rw(t: { "Hook runtime_invoke" }, s: { "Reflection and engine calls" }, b: { Cfg.sh.rin ? "ON" : "OFF" }, a: { Cfg.sh.rin.toggle() })
        let t3 = Rw(t: { "Include accessors" }, s: { "get_ and set_ methods" }, b: { Cfg.sh.tga ? "ON" : "OFF" }, a: { Cfg.sh.tga.toggle() })
        sec = [("TRACE", [tr, rp, ph, wp]), ("INSPECT", [pw, cb, lc]), ("ANALYZE", [fa, hg]), ("CONFIG", [st, t1, t2, t3])]
    }
    private func tgt() {
        if IlTc.sh.on {
            let o = IlTc.sh.stp()
            IlTc.sh.una()
            let t = ((o["readable"] as? [String]) ?? []).joined(separator: "\n")
            navigationController?.pushViewController(DpVC(ttl: "Trace summary") { ("events \(o["events"] ?? 0)\n\n" + (t.isEmpty ? "No correlated field changes. Run IL2CPP Live with the trace to correlate." : t) + "\n\n" + Rndr.js(o), nil) }, animated: true)
            return
        }
        let r = IlTc.sh.arm(Cfg.sh.tcm.split(whereSeparator: { $0 == "," || $0 == " " }).map(String.init))
        IlTc.sh.sta()
        Hpt.suc()
        note("Trace started", r)
    }
    private func rpc() {
        let r = IlTc.sh.arm([], true)
        if !IlTc.sh.on { IlTc.sh.sta() }
        Hpt.suc()
        note("RPC hooks", r)
    }
    private func wat() {
        let a = UIAlertController(title: "Field watch", message: "\(IlWp.sh.all.count) active", preferredStyle: .actionSheet)
        a.addAction(UIAlertAction(title: "Add", style: .default) { [weak self] _ in
            self?.ask("Watch field", "Local player instance is used for its class", [("Class", "Player_move_c"), ("Field", "")]) { v in
                self?.note("Watch", IlWp.sh.add(v[0], v[1]))
            }
        })
        a.addAction(UIAlertAction(title: "Export", style: .default) { [weak self] _ in
            if let u = IlWp.sh.fin() { self?.navigationController?.pushViewController(DpVC(ttl: u.lastPathComponent, aShr: false) { (FlMg.sh.prev(u), u) }, animated: true) }
        })
        a.addAction(UIAlertAction(title: "Clear", style: .destructive) { _ in IlWp.sh.clr() })
        a.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        OvMg.sh.prst(a, sourceView: nil)
    }
    private func pwk() {
        ask("Pointer walk", "local, class name or 0xaddress", [("Root", "local"), ("Depth", "5")]) { [weak self] v in
            let d = max(1, min(6, Int(v[1]) ?? 5))
            let vc = DpVC(ttl: "Pointer walk", aShr: false) {
                let r = Ut.onM { IlWk.run(v[0], d) }
                let u = FlMg.sh.save(pfx: "il2walk", cont: Rndr.js(r), ext: "json")
                return (IlWk.txt(r), u)
            }
            vc.hint = "Walking pointers"
            self?.navigationController?.pushViewController(vc, animated: true)
        }
    }
    private func ful() {
        let vc = DpVC(ttl: "Full analysis", aShr: false) {
            let o = IlRn.sh.go { s in DispatchQueue.main.async { NotificationCenter.default.post(name: .vap, object: s) } }
            if let e = o["error"] as? String { return (e, nil) }
            let pf = ((o["profile"] as? [[String: Any]]) ?? []).map { "  \($0["op"] ?? "")  \($0["ms"] ?? 0) ms  \($0["pct"] ?? 0)%" }.joined(separator: "\n")
            let t = "classes \(o["classes"] ?? 0)  fields \(o["fields"] ?? 0)  methods \(o["methods"] ?? 0)\nlabels \(o["labels"] ?? 0)  edges \(o["edges"] ?? 0)  roles \(o["roles"] ?? 0)\ntime \(o["sec"] ?? 0) s  under 5s: \(o["target5s"] ?? false)\n\nprofile\n" + pf + "\n\nfiles in HexiarDumps: il2dump, il2graph, il2roles, il2prof, deobf_conf, deobfuscation_map"
            return (t, FlMg.sh.list().first { $0.url.lastPathComponent.hasPrefix("il2dump_") }?.url)
        }
        vc.hint = "Analyzing classes"
        navigationController?.pushViewController(vc, animated: true)
    }
    private func hgn() {
        ask("Hook generator", "Class or Class.method", [("Target", Cfg.sh.snc.split(separator: ",").first.map(String.init) ?? "")]) { [weak self] v in
            let vc = DpVC(ttl: "Hook generator", aShr: false) {
                let (m, us) = Ut.onM { IlGn.gen(v[0]) }
                var t = m + "\n"
                for u in us { t += "\n" + u.path }
                if let h = us.first, let c = try? String(contentsOf: h, encoding: .utf8) { t += "\n\n" + c }
                if us.count > 1, let c = try? String(contentsOf: us[1], encoding: .utf8) { t += "\n" + c }
                return (t, us.last)
            }
            vc.hint = "Generating"
            self?.navigationController?.pushViewController(vc, animated: true)
        }
    }
    private func set() {
        ask("Trace settings", "Classes comma separated", [("Classes", Cfg.sh.tcm), ("Local path Class.field", Cfg.sh.lcp), ("Hook cap", String(Cfg.sh.tmx)), ("Rate cap per second", String(Cfg.sh.tcp))]) { v in
            Cfg.sh.tcm = v[0]; Cfg.sh.lcp = v[1]
            if let n = Int(v[2]) { Cfg.sh.tmx = n }
            if let n = Int(v[3]) { Cfg.sh.tcp = n }
        }
    }
    func numberOfSections(in t: UITableView) -> Int { sec.count }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { sec[s].1.count }
    func tableView(_ t: UITableView, titleForHeaderInSection s: Int) -> String? { nil }
    func tableView(_ t: UITableView, viewForHeaderInSection s: Int) -> UIView? {
        let l = UILabel()
        l.text = "   " + sec[s].0
        l.font = .systemFont(ofSize: 11, weight: .semibold); l.textColor = Thm.ter
        return l
    }
    func tableView(_ t: UITableView, heightForHeaderInSection s: Int) -> CGFloat { 28 }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        guard let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as? GCel else { return UITableViewCell() }
        let r = sec[ip.section].1[ip.row]
        c.tLbl.text = r.t(); c.sLbl.text = r.s()
        let b = r.b()
        c.bLbl.text = b
        c.bLbl.isHidden = b.isEmpty
        c.bLbl.textColor = b == "REC" ? Thm.red : (b == "ON" ? Thm.grn : Thm.sec)
        return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        Hpt.tap()
        sec[ip.section].1[ip.row].a()
        rfs()
    }
}
final class IlBw: Sub, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {
    private let tbl = UITableView(frame: .zero, style: .plain)
    private let sb = UISearchBar()
    private var res: [String] = []
    private var qy = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Classes"
        sb.placeholder = "Search class"
        sb.searchBarStyle = .minimal
        sb.autocapitalizationType = .none
        sb.autocorrectionType = .no
        sb.delegate = self
        sb.translatesAutoresizingMaskIntoConstraints = false
        tbl.backgroundColor = .clear; tbl.separatorStyle = .none
        tbl.dataSource = self; tbl.delegate = self
        tbl.register(GCel.self, forCellReuseIdentifier: "c")
        tbl.rowHeight = UITableView.automaticDimension; tbl.estimatedRowHeight = 52
        tbl.keyboardDismissMode = .onDrag
        tbl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(sb)
        view.addSubview(tbl)
        NSLayoutConstraint.activate([
            sb.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            sb.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            sb.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            tbl.topAnchor.constraint(equalTo: sb.bottomAnchor),
            tbl.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tbl.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tbl.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        DispatchQueue.global(qos: .userInitiated).async {
            let th = i2at()
            IlCx.sh.idx()
            i2dt(th)
            DispatchQueue.main.async { self.flt() }
        }
    }
    private func flt() {
        let bk = Cfg.sh.bkm
        if qy.isEmpty { res = bk; tbl.reloadData(); return }
        let q = qy.lowercased()
        let m = IlCx.sh.lst().filter { $0.fu.lowercased().contains(q) }.prefix(300).map { $0.fu }
        res = bk.filter { $0.lowercased().contains(q) } + m.filter { !bk.contains($0) }
        tbl.reloadData()
    }
    func searchBar(_ s: UISearchBar, textDidChange t: String) { qy = t; flt() }
    func searchBarSearchButtonClicked(_ s: UISearchBar) { s.resignFirstResponder() }
    func numberOfSections(in t: UITableView) -> Int { 1 }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { res.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        guard let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as? GCel else { return UITableViewCell() }
        let n = res[ip.row]
        let e = IlCx.sh.ent(n)
        c.tLbl.text = n
        c.sLbl.text = e?.am ?? ""
        c.bLbl.text = Cfg.sh.bkm.contains(n) ? "*" : ""
        c.bLbl.isHidden = c.bLbl.text?.isEmpty ?? true
        c.bLbl.textColor = Thm.grn
        return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        Hpt.tap()
        let n = res[ip.row]
        let a = UIAlertController(title: n, message: nil, preferredStyle: .actionSheet)
        a.addAction(UIAlertAction(title: "View", style: .default) { [weak self] _ in self?.vw(n) })
        a.addAction(UIAlertAction(title: Cfg.sh.bkm.contains(n) ? "Remove bookmark" : "Bookmark", style: .default) { [weak self] _ in
            var b = Cfg.sh.bkm
            if let i = b.firstIndex(of: n) { b.remove(at: i) } else { b.append(n) }
            Cfg.sh.bkm = b
            self?.flt()
        })
        a.addAction(UIAlertAction(title: "Trace methods", style: .default) { [weak self] _ in
            Cfg.sh.tcm = n
            let r = IlTc.sh.arm([n])
            if !IlTc.sh.on { IlTc.sh.sta() }
            self?.note("Trace", r)
        })
        a.addAction(UIAlertAction(title: "Hook template", style: .default) { [weak self] _ in
            let vc = DpVC(ttl: "Hook generator", aShr: false) {
                let (m, us) = Ut.onM { IlGn.gen(n) }
                return (m + "\n" + us.map { $0.path }.joined(separator: "\n"), us.last)
            }
            self?.navigationController?.pushViewController(vc, animated: true)
        })
        a.addAction(UIAlertAction(title: "Pointer walk", style: .default) { [weak self] _ in
            let vc = DpVC(ttl: "Pointer walk", aShr: false) {
                let r = Ut.onM { IlWk.run(n, 5) }
                return (IlWk.txt(r), nil)
            }
            self?.navigationController?.pushViewController(vc, animated: true)
        })
        a.addAction(UIAlertAction(title: "Watch field", style: .default) { [weak self] _ in
            self?.ask("Watch field", n, [("Field", "")]) { v in self?.note("Watch", IlWp.sh.add(n, v[0])) }
        })
        a.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        OvMg.sh.prst(a, sourceView: nil)
    }
    private func vw(_ n: String) {
        let vc = DpVC(ttl: n, aShr: false) {
            guard let e = IlCx.sh.ent(n) else { return ("not found", nil) }
            let th = i2at()
            defer { i2dt(th) }
            guard let d = ixcs(e.k, i2bs()) as? [String: Any] else { return ("unreadable", nil) }
            let lm = IlLv.map()[e.nm] ?? [:]
            var s = "class \(e.fu) : \(d["par"] ?? "")  size \(d["sz"] ?? 0)\nassembly \(e.am)\n\nfields\n"
            for f in d["fl"] as? [[Any]] ?? [] {
                guard f.count == 5, let of = f[0] as? Int else { continue }
                s += "  +" + Ut.hex(UInt(of)) + " \(f[2]) \(f[1])" + (lm["+\(of) \(f[1])"].map { "  => " + $0 } ?? "") + "\n"
            }
            s += "\nmethods\n"
            for m in d["ml"] as? [[Any]] ?? [] {
                guard m.count == 5, let rv = m[1] as? Int, let ps = m[3] as? [String] else { continue }
                s += "  " + (rv > 0 ? Ut.hex(UInt(rv)) : "-") + " \(m[2]) \(m[0])(" + ps.joined(separator: ", ") + ")\n"
            }
            return (s, nil)
        }
        navigationController?.pushViewController(vc, animated: true)
    }
}
