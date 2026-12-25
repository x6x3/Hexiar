import UIKit
private enum NF: Int, CaseIterable {
    case all, api, gql, med, err
    var ttl: String { ["All", "API", "GraphQL", "Media", "Errors"][rawValue] }
    func ok(_ e: NEnt) -> Bool {
        switch self {
        case .all: return true
        case .api: return e.cat == "api"
        case .gql: return e.cat == "graphql"
        case .med: return e.cat == "media"
        case .err: return e.isErr
        }
    }
}
private enum NH {
    static let bg = UIColor.black
    static let row = UIColor.black
    static let dim = UIColor(white: 1, alpha: 0.12)
    static let sub = UIColor(white: 1, alpha: 0.55)
    static let sep = UIColor(white: 1, alpha: 0.12)
    static let red = UIColor(red: 1, green: 0.27, blue: 0.23, alpha: 1)
    static let tf: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()
    static func sz(_ n: Int) -> String { ByteCountFormatter.string(fromByteCount: Int64(n), countStyle: .file) }
    static func st(_ e: NEnt) -> String {
        if let c = e.code { return "\(c)" }
        if e.error != nil { return e.pin ? "PINNED" : "FAILED" }
        return e.fin ? "-" : "PENDING"
    }
    static func sb(_ e: NEnt) -> String {
        var p = [e.mtd, st(e)]
        if !e.host.isEmpty { p.append(e.host) }
        if e.rsSz > 0 { p.append(sz(e.rsSz)) }
        if let d = e.dur { p.append("\(Int((d * 1000).rounded()))ms") }
        p.append(tf.string(from: e.beg))
        return p.joined(separator: " · ")
    }
    static func btn(_ n: String, _ pt: CGFloat = 16) -> UIButton {
        let b = UIButton(type: .system)
        b.setImage(sym(n, pt, .semibold), for: .normal)
        b.tintColor = .white
        b.backgroundColor = dim
        b.layer.cornerRadius = 18
        b.layer.cornerCurve = .continuous
        b.translatesAutoresizingMaskIntoConstraints = false
        b.widthAnchor.constraint(equalToConstant: 36).isActive = true
        b.heightAnchor.constraint(equalToConstant: 36).isActive = true
        return b
    }
}
private final class NRw: UITableViewCell {
    let tl = UILabel()
    let sl = UILabel()
    let ch = UIImageView(image: sym("chevron.right", 12, .semibold))
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = NH.row; contentView.backgroundColor = NH.row
        let sv = UIView(); sv.backgroundColor = NH.dim
        selectedBackgroundView = sv
        tl.font = .systemFont(ofSize: 15, weight: .semibold)
        tl.numberOfLines = 2
        tl.lineBreakMode = .byTruncatingMiddle
        sl.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular)
        sl.numberOfLines = 2
        ch.tintColor = UIColor(white: 1, alpha: 0.3)
        ch.setContentHuggingPriority(.required, for: .horizontal)
        let st = UIStackView(arrangedSubviews: [tl, sl])
        st.axis = .vertical; st.spacing = 3
        let r = UIStackView(arrangedSubviews: [st, ch])
        r.axis = .horizontal; r.spacing = 10; r.alignment = .center
        r.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(r)
        NSLayoutConstraint.activate([
            r.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            r.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            r.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 11),
            r.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -11)
        ])
        separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 0)
    }
    required init?(coder: NSCoder) { fatalError() }
    func conf(_ e: NEnt) {
        tl.text = e.title
        sl.text = NH.sb(e)
        tl.textColor = e.isErr ? NH.red : .white
        sl.textColor = e.isErr ? NH.red : NH.sub
    }
}
final class NtVC: Sub, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {
    private let tbl = UITableView(frame: .zero, style: .plain)
    private let eml = UILabel()
    private let sbr = UISearchBar()
    private let ttl = UILabel()
    private let xb = NH.btn("xmark", 14)
    private let pb = NH.btn("play.fill", 14)
    private let mb = NH.btn("ellipsis", 16)
    private let chp = UIScrollView()
    private var cb = [UIButton]()
    private var itms: [NEnt] = []
    private var flt = NF.all
    private var qry = ""
    private var pend = false
    private var gen = 0
    private var defr = false
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = NH.bg
        ttl.text = "Network"
        ttl.textColor = .white
        ttl.font = .systemFont(ofSize: 17, weight: .semibold)
        ttl.textAlignment = .center
        xb.addTarget(self, action: #selector(back), for: .touchUpInside)
        xb.accessibilityLabel = "Close"
        pb.addTarget(self, action: #selector(togN), for: .touchUpInside)
        mb.showsMenuAsPrimaryAction = true
        mb.accessibilityLabel = "More"
        let tr = UIStackView(arrangedSubviews: [pb, mb])
        tr.axis = .horizontal; tr.spacing = 8
        let bar = UIView()
        for v in [xb, ttl, tr] { v.translatesAutoresizingMaskIntoConstraints = false; bar.addSubview(v) }
        bar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bar)
        chp.showsHorizontalScrollIndicator = false
        chp.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(chp)
        let cs = UIStackView()
        cs.axis = .horizontal; cs.spacing = 8
        cs.translatesAutoresizingMaskIntoConstraints = false
        chp.addSubview(cs)
        for f in NF.allCases {
            let b = UIButton(type: .system)
            b.setTitle(f.ttl, for: .normal)
            b.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
            b.contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
            b.layer.cornerRadius = 17
            b.layer.cornerCurve = .continuous
            b.tag = f.rawValue
            b.addTarget(self, action: #selector(pick(_:)), for: .touchUpInside)
            cs.addArrangedSubview(b)
            cb.append(b)
        }
        tbl.backgroundColor = NH.bg
        tbl.separatorColor = NH.sep
        tbl.dataSource = self; tbl.delegate = self
        tbl.register(NRw.self, forCellReuseIdentifier: "c")
        tbl.rowHeight = UITableView.automaticDimension
        tbl.estimatedRowHeight = 62
        tbl.keyboardDismissMode = .onDrag
        tbl.tableFooterView = UIView()
        tbl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tbl)
        eml.numberOfLines = 0; eml.textAlignment = .center
        eml.textColor = NH.sub; eml.font = .systemFont(ofSize: 14)
        eml.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(eml)
        sbr.searchBarStyle = .minimal
        sbr.placeholder = "Search URL, query or surface"
        sbr.autocapitalizationType = .none
        sbr.autocorrectionType = .no
        sbr.overrideUserInterfaceStyle = .dark
        sbr.delegate = self
        sbr.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(sbr)
        let ln = UIView(); ln.backgroundColor = NH.sep
        ln.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(ln)
        let g = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            bar.topAnchor.constraint(equalTo: g.topAnchor, constant: 6),
            bar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14),
            bar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
            bar.heightAnchor.constraint(equalToConstant: 40),
            xb.leadingAnchor.constraint(equalTo: bar.leadingAnchor),
            xb.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            ttl.centerXAnchor.constraint(equalTo: bar.centerXAnchor),
            ttl.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            tr.trailingAnchor.constraint(equalTo: bar.trailingAnchor),
            tr.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            chp.topAnchor.constraint(equalTo: bar.bottomAnchor, constant: 8),
            chp.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            chp.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            chp.heightAnchor.constraint(equalToConstant: 42),
            cs.leadingAnchor.constraint(equalTo: chp.contentLayoutGuide.leadingAnchor, constant: 14),
            cs.trailingAnchor.constraint(equalTo: chp.contentLayoutGuide.trailingAnchor, constant: -14),
            cs.centerYAnchor.constraint(equalTo: chp.centerYAnchor),
            cs.heightAnchor.constraint(equalToConstant: 34),
            chp.contentLayoutGuide.heightAnchor.constraint(equalTo: chp.frameLayoutGuide.heightAnchor),
            tbl.topAnchor.constraint(equalTo: chp.bottomAnchor, constant: 4),
            tbl.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tbl.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tbl.bottomAnchor.constraint(equalTo: ln.topAnchor),
            ln.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            ln.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            ln.heightAnchor.constraint(equalToConstant: 0.5),
            ln.bottomAnchor.constraint(equalTo: sbr.topAnchor),
            sbr.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            sbr.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            sbr.bottomAnchor.constraint(equalTo: g.bottomAnchor, constant: -2),
            eml.centerXAnchor.constraint(equalTo: tbl.centerXAnchor),
            eml.centerYAnchor.constraint(equalTo: tbl.centerYAnchor),
            eml.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 32)
        ])
        mb.menu = menu()
        NotificationCenter.default.addObserver(self, selector: #selector(chg), name: .ntu, object: nil)
        sty()
        rld()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
        rld()
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isMovingFromParent { navigationController?.setNavigationBarHidden(false, animated: false) }
        view.endEditing(true)
    }
    private func menu() -> UIMenu {
        let ex = UIAction(title: "Export as JSON", image: sym("square.and.arrow.up")) { [weak self] _ in self?.expJ() }
        let cl = UIAction(title: "Clear", image: sym("trash"), attributes: .destructive) { [weak self] _ in
            Hpt.tap(.medium)
            NLog.sh.wipe()
            self?.rld()
        }
        return UIMenu(children: [ex, cl])
    }
    private func sty() {
        for b in cb {
            let s = b.tag == flt.rawValue
            b.backgroundColor = s ? .white : NH.dim
            b.setTitleColor(s ? .black : .white, for: .normal)
        }
        let on = NtIn.sh.on
        pb.setImage(sym(on ? "stop.fill" : "play.fill", 14, .bold), for: .normal)
        pb.tintColor = on ? NH.red : .white
        pb.accessibilityLabel = on ? "Stop recording" : "Start recording"
        eml.text = on ? "No requests yet.\nUse the app and they will appear here." : "Recording is stopped.\nTap play to capture requests."
    }
    @objc private func pick(_ b: UIButton) {
        Hpt.tap()
        flt = NF(rawValue: b.tag) ?? .all
        sty()
        rld()
    }
    @objc private func togN() {
        Cfg.sh.non.toggle()
        if !Cfg.sh.non { NtIn.sh.frc = false }
        Hpt.tap()
        sty()
        NotificationCenter.default.post(name: .ntu, object: nil)
    }
    @objc private func chg() {
        guard !pend else { return }
        pend = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self else { return }
            self.pend = false
            guard self.view.window != nil else { return }
            if self.tbl.contentOffset.y > 8 || self.tbl.isTracking || self.tbl.isDecelerating { self.defr = true; self.sty(); return }
            self.rld()
        }
    }
    func scrollViewDidEndDecelerating(_ s: UIScrollView) { if defr && s.contentOffset.y <= 8 { rld() } }
    func scrollViewDidEndDragging(_ s: UIScrollView, willDecelerate d: Bool) { if !d && defr && s.contentOffset.y <= 8 { rld() } }
    func scrollViewDidScrollToTop(_ s: UIScrollView) { if defr { rld() } }
    private func rld() {
        defr = false
        sty()
        gen += 1
        let g = gen, f = flt, q = qry.trimmingCharacters(in: .whitespaces).lowercased()
        let all = Array(NLog.sh.ents.reversed())
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let r = all.filter { e in
                guard f.ok(e) else { return false }
                if q.isEmpty { return true }
                let h = "\(e.mtd) \(e.url) \(NH.st(e)) \(e.gql ?? "") \(e.did ?? "") \(e.srf ?? "") \(e.mime ?? "")".lowercased()
                if h.contains(q) { return true }
                if let b = e.rqB, b.range(of: q, options: .caseInsensitive) != nil { return true }
                if let b = e.rsB, b.range(of: q, options: .caseInsensitive) != nil { return true }
                return false
            }
            DispatchQueue.main.async {
                guard let self = self, g == self.gen else { return }
                self.itms = r
                self.eml.isHidden = !r.isEmpty
                self.tbl.reloadData()
            }
        }
    }
    func searchBar(_ b: UISearchBar, textDidChange t: String) {
        qry = t
        let g = gen
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            guard let self = self, g == self.gen else { return }
            self.rld()
        }
    }
    func searchBarSearchButtonClicked(_ b: UISearchBar) { b.resignFirstResponder() }
    private func dic(_ e: NEnt) -> [String: Any] {
        var d: [String: Any] = [
            "id": e.id, "start": e.beg.timeIntervalSince1970, "method": e.mtd, "url": e.url, "category": e.cat,
            "status": e.code ?? 0, "duration_ms": Int(((e.dur ?? 0) * 1000).rounded()), "response_bytes": e.rsSz,
            "request_headers": e.rqH, "response_headers": e.rsH
        ]
        if let v = e.gql { d["graphql_name"] = v }
        if let v = e.did { d["graphql_doc_id"] = v }
        if let v = e.srf { d["surface"] = v }
        if let v = e.error { d["error"] = v }
        if let v = e.mime { d["mime"] = v }
        if let v = e.rqB { d["request_body"] = v }
        if let v = e.rsB { d["response_body"] = v }
        if !e.tm.isEmpty { d["timing"] = e.tm }
        if !e.ws.isEmpty { d["messages"] = e.ws }
        return d
    }
    private func expJ() {
        Hpt.tap()
        let l = itms
        guard !l.isEmpty else { return }
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let a = l.reversed().map { self?.dic($0) ?? [:] }
            guard JSONSerialization.isValidJSONObject(a), let d = try? JSONSerialization.data(withJSONObject: a, options: [.prettyPrinted, .withoutEscapingSlashes]),
                  let s = String(data: d, encoding: .utf8), let u = FlMg.sh.save(pfx: "network", cont: s, ext: "json") else { return }
            DispatchQueue.main.async { Hpt.suc(); FlMg.sh.shre(u) }
        }
    }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { itms.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        guard let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as? NRw, ip.row < itms.count else { return UITableViewCell() }
        c.conf(itms[ip.row]); return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        guard ip.row < itms.count else { return }
        Hpt.tap()
        let id = itms[ip.row].id
        navigationController?.pushViewController(NtDV(id), animated: true)
    }
    func tableView(_ t: UITableView, contextMenuConfigurationForRowAt ip: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        guard ip.row < itms.count else { return nil }
        let e = itms[ip.row]
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in
            UIMenu(children: [
                UIAction(title: "Copy cURL", image: sym("doc.on.doc")) { _ in UIPasteboard.general.string = NtDV.curl(e) },
                UIAction(title: "Copy URL", image: sym("link")) { _ in UIPasteboard.general.string = e.url }
            ])
        }
    }
}
final class NtDV: Sub {
    private let tv = UITextView()
    private let id: Int
    private var ent: NEnt?
    private var plain = ""
    init(_ id: Int) {
        self.id = id
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }
    static func q(_ s: String) -> String { "'" + s.replacingOccurrences(of: "'", with: "'\\''") + "'" }
    static func curl(_ e: NEnt) -> String {
        var c = "curl -X \(e.mtd) \(q(e.url))"
        for k in e.rqH.keys.sorted() { c += " \\\n  -H " + q("\(k): \(e.rqH[k] ?? "")") }
        if let b = e.rqB, !b.hasPrefix("<") { c += " \\\n  --data-binary " + q(b) }
        return c
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = NH.bg
        navigationController?.setNavigationBarHidden(true, animated: false)
        let bk = NH.btn("chevron.left", 14)
        bk.addTarget(self, action: #selector(back), for: .touchUpInside)
        let t = UILabel()
        t.textColor = .white
        t.font = .systemFont(ofSize: 17, weight: .semibold)
        t.textAlignment = .center
        t.lineBreakMode = .byTruncatingMiddle
        ent = NLog.sh.ent(id)
        t.text = ent.map { ($0.title as NSString).lastPathComponent } ?? "Request"
        let cp = NH.btn("doc.on.doc", 14)
        cp.showsMenuAsPrimaryAction = true
        cp.menu = UIMenu(children: [
            UIAction(title: "Copy cURL", image: sym("terminal")) { [weak self] _ in if let e = self?.ent { UIPasteboard.general.string = NtDV.curl(e) } },
            UIAction(title: "Copy URL", image: sym("link")) { [weak self] _ in UIPasteboard.general.string = self?.ent?.url },
            UIAction(title: "Copy response", image: sym("text.alignleft")) { [weak self] _ in UIPasteboard.general.string = self?.ent?.rsB },
            UIAction(title: "Copy everything", image: sym("doc.on.doc")) { [weak self] _ in UIPasteboard.general.string = self?.plain }
        ])
        let sh = NH.btn("square.and.arrow.up", 14)
        sh.addTarget(self, action: #selector(shr), for: .touchUpInside)
        let tr = UIStackView(arrangedSubviews: [cp, sh])
        tr.axis = .horizontal; tr.spacing = 8
        let bar = UIView()
        for v in [bk, t, tr] { v.translatesAutoresizingMaskIntoConstraints = false; bar.addSubview(v) }
        bar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bar)
        tv.backgroundColor = NH.bg
        tv.isEditable = false
        tv.alwaysBounceVertical = true
        tv.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 24, right: 12)
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.text = "Loading..."
        tv.textColor = NH.sub
        view.addSubview(tv)
        let g = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            bar.topAnchor.constraint(equalTo: g.topAnchor, constant: 6),
            bar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14),
            bar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
            bar.heightAnchor.constraint(equalToConstant: 40),
            bk.leadingAnchor.constraint(equalTo: bar.leadingAnchor),
            bk.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            t.centerXAnchor.constraint(equalTo: bar.centerXAnchor),
            t.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            t.leadingAnchor.constraint(greaterThanOrEqualTo: bk.trailingAnchor, constant: 8),
            t.trailingAnchor.constraint(lessThanOrEqualTo: tr.leadingAnchor, constant: -8),
            tr.trailingAnchor.constraint(equalTo: bar.trailingAnchor),
            tr.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            tv.topAnchor.constraint(equalTo: bar.bottomAnchor, constant: 6),
            tv.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tv.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tv.bottomAnchor.constraint(equalTo: g.bottomAnchor)
        ])
        bld()
    }
    @objc private func shr() {
        Hpt.tap()
        if let u = FlMg.sh.save(pfx: "request", cont: plain, ext: "txt") { FlMg.sh.shre(u) }
    }
    private func bld() {
        guard let e = ent else { tv.text = "Request no longer available."; return }
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let hf = UIFont.monospacedSystemFont(ofSize: 12, weight: .bold)
            let bf = UIFont.monospacedSystemFont(ofSize: 11, weight: .regular)
            let at = NSMutableAttributedString()
            var pl = ""
            func add(_ s: String, _ f: UIFont, _ c: UIColor) {
                guard !s.isEmpty else { return }
                at.append(NSAttributedString(string: s, attributes: [.font: f, .foregroundColor: c]))
                pl += s
            }
            func sec(_ t: String, _ b: String?) {
                add("\n\(t)\n", hf, .white)
                add((b?.isEmpty == false ? b! : "none") + "\n", bf, NH.sub)
            }
            func hd(_ h: [String: String]) -> String? { h.isEmpty ? nil : h.keys.sorted { $0.lowercased() < $1.lowercased() }.map { "\($0): \(h[$0] ?? "")" }.joined(separator: "\n") }
            add("\(e.mtd) \(e.url)\n", hf, e.isErr ? NH.red : .white)
            var ov = "Status: \(NH.st(e))\n"
            if let d = e.dur { ov += "Duration: \(Int((d * 1000).rounded())) ms\n" }
            ov += "Size: \(NH.sz(e.rsSz))\n"
            if let m = e.mime { ov += "Content-Type: \(m)\n" }
            ov += "Category: \(e.cat)\nStarted: \(NH.tf.string(from: e.beg))\n"
            if let v = e.gql { ov += "GraphQL query: \(v)\n" }
            if let v = e.did { ov += "Document ID: \(v)\n" }
            if let v = e.srf { ov += "Surface: \(v)\n" }
            if let v = e.error { ov += "Error: \(v)\n" }
            if e.pin { ov += "Pinning: blocked by app trust check\n" }
            if let v = e.rdTo { ov += "Redirect to: \(v)\n" }
            add("\n", bf, .white)
            add(ov, bf, NH.sub)
            if !e.tm.isEmpty {
                sec("Timing", e.tm.keys.sorted().map { "\($0): \(e.tm[$0] ?? "")" }.joined(separator: "\n"))
            }
            sec("Request Headers", hd(e.rqH))
            var rq = e.rqB.flatMap { NtU.pty($0, NtEx.hv(e.rqH, "content-type")) ?? $0 }
            if let r = rq, !r.hasPrefix("<"), r.contains("="), !r.hasPrefix("{"), !r.hasPrefix("["), !r.contains("\n") {
                rq = r.split(separator: "&").map { c -> String in
                    let p = c.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
                    let k = String(p[0]).replacingOccurrences(of: "+", with: " ").removingPercentEncoding ?? String(p[0])
                    let v = p.count > 1 ? String(p[1]).replacingOccurrences(of: "+", with: " ").removingPercentEncoding ?? String(p[1]) : ""
                    return "\(k) = \(NtU.pty(v, nil) ?? v)"
                }.joined(separator: "\n")
            }
            sec("Request Body", rq)
            sec("Response Headers", hd(e.rsH))
            var rs = e.rsB.flatMap { NtU.pty($0, e.mime) ?? $0 }
            if rs == nil { rs = e.fin ? (e.rsSz > 0 ? "not captured (\(NH.sz(e.rsSz)))" : "empty") : "waiting for response" }
            sec("Response Body", rs)
            if !e.tls.isEmpty { sec("TLS", e.tls.keys.sorted().map { "\($0): \(e.tls[$0] ?? "")" }.joined(separator: "\n")) }
            if !e.ws.isEmpty { sec("WebSocket Messages", e.ws.suffix(200).map { "\($0["dir"] ?? "") \($0["type"] ?? "") \($0["data"] ?? "")" }.joined(separator: "\n")) }
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.plain = pl
                self.tv.attributedText = at
            }
        }
    }
}
