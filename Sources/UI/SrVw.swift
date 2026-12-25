import UIKit
private let cyn = UIColor.systemCyan
private let nfm: NumberFormatter = {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    return f
}()
private func num(_ n: Int) -> String { nfm.string(from: NSNumber(value: n)) ?? "\(n)" }
final class SrCel: UITableViewCell {
    let aL = UILabel()
    let vL = UILabel()
    let tL = UILabel()
    let fB = UIButton(type: .system)
    let kB = UIButton(type: .system)
    var ofz: (() -> Void)?
    var obk: (() -> Void)?
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear; contentView.backgroundColor = .clear
        let sel = UIView(); sel.backgroundColor = Thm.fill
        selectedBackgroundView = sel
        aL.font = .monospacedSystemFont(ofSize: 12, weight: .regular); aL.textColor = Thm.sec
        aL.lineBreakMode = .byTruncatingMiddle
        vL.font = .monospacedSystemFont(ofSize: 15, weight: .semibold); vL.textColor = Thm.txt
        vL.lineBreakMode = .byTruncatingTail
        tL.font = .systemFont(ofSize: 11); tL.textColor = Thm.ter
        tL.lineBreakMode = .byTruncatingMiddle
        let tx = UIStackView(arrangedSubviews: [aL, vL, tL])
        tx.axis = .vertical; tx.spacing = 2
        for b in [fB, kB] {
            b.widthAnchor.constraint(equalToConstant: 34).isActive = true
            b.heightAnchor.constraint(equalToConstant: 34).isActive = true
            b.setContentHuggingPriority(.required, for: .horizontal)
        }
        fB.addAction(UIAction { [weak self] _ in Hpt.tap(); self?.ofz?() }, for: .touchUpInside)
        kB.addAction(UIAction { [weak self] _ in Hpt.tap(); self?.obk?() }, for: .touchUpInside)
        fB.accessibilityLabel = "Freeze"
        kB.accessibilityLabel = "Bookmark"
        let row = UIStackView(arrangedSubviews: [tx, fB, kB])
        row.axis = .horizontal; row.spacing = 4; row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
        separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 0)
    }
    required init?(coder: NSCoder) { fatalError() }
    func ico(_ fz: Bool, _ bk: Bool) {
        fB.setImage(sym("snowflake", 16, .semibold), for: .normal)
        fB.tintColor = fz ? cyn : Thm.ter
        kB.setImage(sym(bk ? "star.fill" : "star", 16, .semibold), for: .normal)
        kB.tintColor = bk ? UIColor.systemYellow : Thm.ter
    }
    func conf(_ r: SrRes, _ fz: Bool, _ bk: Bool) {
        aL.text = MsEn.hex(r.adr)
        vL.text = r.val
        var t = r.typ.sht
        if let l = MsEn.loc(r.adr) { t += "  " + (l.0 as NSString).lastPathComponent + "+" + MsEn.hex(l.1) }
        tL.text = t
        ico(fz, bk)
    }
}
extension BAsk {
    func sact(_ adr: UInt64, _ typ: SrTp, _ ln: Int?, _ src: UIView?, _ chg: @escaping () -> Void) {
        let en = MsEn.sh
        let a = UIAlertController(title: MsEn.hex(adr), message: "\(typ.nam)  \(en.rd(adr, typ, ln))", preferredStyle: .actionSheet)
        a.overrideUserInterfaceStyle = .dark
        a.addAction(UIAlertAction(title: "Read", style: .default) { [weak self] _ in
            self?.msg("Value", "\(MsEn.hex(adr))\n\(typ.nam)\n\(MsEn.sh.rd(adr, typ, ln))")
            chg()
        })
        a.addAction(UIAlertAction(title: "Write", style: .default) { [weak self] _ in
            self?.ask("Write value", en.rd(adr, typ, ln), "Write") { v in
                if !en.wr(addr: adr, val: v, typ: typ) { self?.msg("Write failed", en.err) }
                chg()
            }
        })
        let fz = en.isFz(adr)
        a.addAction(UIAlertAction(title: fz ? "Unfreeze" : "Freeze", style: .default) { [weak self] _ in
            if fz { en.ufrz(addr: adr) } else if !en.frzCur(addr: adr, typ: typ, ln: ln) { self?.msg("Freeze failed", en.err) }
            chg()
        })
        let bk = SrBS.sh.has(adr)
        a.addAction(UIAlertAction(title: bk ? "Remove bookmark" : "Bookmark", style: .default) { _ in
            if bk { SrBS.sh.del(adr) } else { SrBS.sh.add(adr, typ) }
            chg()
        })
        a.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        OvMg.sh.prst(a, sourceView: src)
    }
}
final class SrVC: BAsk, UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate {
    private let tf = UITextField()
    private let tyB = UIButton(type: .system)
    private let seg = UISegmentedControl(items: ["Exact", "Nearby 5%"])
    private let schB = UIButton(type: .system)
    private let refB = UIButton(type: .system)
    private let canB = UIButton(type: .system)
    private let stt = UILabel()
    private let tbl = UITableView(frame: .zero, style: .plain)
    private let mre = UIButton(type: .system)
    private var rows = [SrRes]()
    private var ty = SrTp.aut
    private var pt: Timer?
    private var lt: Timer?
    private var op = ""
    private var wk = false
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Search"
        tf.attributedPlaceholder = NSAttributedString(string: "Value", attributes: [.foregroundColor: Thm.ter])
        tf.textColor = Thm.txt; tf.font = .monospacedSystemFont(ofSize: 15, weight: .regular)
        tf.autocapitalizationType = .none; tf.autocorrectionType = .no; tf.spellCheckingType = .no
        tf.returnKeyType = .search; tf.clearButtonMode = .whileEditing
        tf.keyboardType = .numbersAndPunctuation
        tf.backgroundColor = UIColor(white: 1, alpha: 0.08)
        tf.layer.cornerRadius = 10; tf.layer.cornerCurve = .continuous
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 1)); tf.leftViewMode = .always
        tf.heightAnchor.constraint(equalToConstant: 38).isActive = true
        tf.delegate = self
        tyB.widthAnchor.constraint(equalToConstant: 118).isActive = true
        tyB.heightAnchor.constraint(equalToConstant: 38).isActive = true
        sty()
        seg.selectedSegmentIndex = 0
        seg.selectedSegmentTintColor = UIColor(white: 1, alpha: 0.25)
        seg.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
        seg.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        pbtn(schB, "Search", "magnifyingglass", true)
        pbtn(refB, "Refine", "line.3.horizontal.decrease", false)
        pbtn(canB, "Cancel", "xmark", false)
        schB.addAction(UIAction { [weak self] _ in Hpt.tap(); self?.go(false) }, for: .touchUpInside)
        refB.addAction(UIAction { [weak self] _ in Hpt.tap(); self?.go(true) }, for: .touchUpInside)
        canB.addAction(UIAction { _ in Hpt.tap(.medium); MsEn.sh.stp() }, for: .touchUpInside)
        canB.isHidden = true
        stt.font = .monospacedSystemFont(ofSize: 11, weight: .medium)
        stt.textColor = Thm.sec; stt.numberOfLines = 2
        stt.text = "Enter a value and tap Search"
        let r1 = UIStackView(arrangedSubviews: [tf, tyB]); r1.axis = .horizontal; r1.spacing = 8
        let r3 = UIStackView(arrangedSubviews: [schB, refB, canB]); r3.axis = .horizontal; r3.spacing = 8; r3.distribution = .fillEqually
        let hd = UIStackView(arrangedSubviews: [r1, seg, r3, stt]); hd.axis = .vertical; hd.spacing = 8
        hd.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hd)
        tbl.backgroundColor = .clear
        tbl.separatorColor = Thm.sep
        tbl.delaysContentTouches = false
        tbl.dataSource = self; tbl.delegate = self
        tbl.keyboardDismissMode = .onDrag
        tbl.register(SrCel.self, forCellReuseIdentifier: "c")
        tbl.rowHeight = UITableView.automaticDimension
        tbl.estimatedRowHeight = 66
        tbl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tbl)
        NSLayoutConstraint.activate([
            hd.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 4),
            hd.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            hd.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tbl.topAnchor.constraint(equalTo: hd.bottomAnchor, constant: 6),
            tbl.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tbl.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tbl.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        var mc = UIButton.Configuration.plain()
        mc.title = "Show more"
        mc.baseForegroundColor = Thm.sec
        mre.configuration = mc
        mre.frame = CGRect(x: 0, y: 0, width: 100, height: 44)
        mre.addAction(UIAction { [weak self] _ in self?.more() }, for: .touchUpInside)
        let mn = UIMenu(children: [
            UIAction(title: "Write all", image: sym("pencil")) { [weak self] _ in self?.wal() },
            UIAction(title: "Freeze all", image: sym("snowflake")) { [weak self] _ in self?.fal() },
            UIAction(title: "Unfreeze all", image: sym("snowflake.slash")) { [weak self] _ in MsEn.sh.ufrzAll(); self?.upd() },
            UIAction(title: "Clear results", image: sym("trash"), attributes: .destructive) { [weak self] _ in self?.cls() }
        ])
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(image: sym("ellipsis.circle"), menu: mn),
            UIBarButtonItem(image: sym("star"), style: .plain, target: self, action: #selector(bks))
        ]
        navigationItem.rightBarButtonItems?.first?.accessibilityLabel = "Batch"
        navigationItem.rightBarButtonItems?.last?.accessibilityLabel = "Bookmarks"
        NotificationCenter.default.addObserver(self, selector: #selector(frc), name: .frz, object: nil)
        if MsEn.sh.has {
            rows = MsEn.sh.pag(0, 100)
            ty = SrTp(rawValue: Int(mse_sty())) ?? .aut
            sty()
        }
        upd()
    }
    deinit {
        pt?.invalidate()
        lt?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        lt?.invalidate()
        lt = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in self?.live() }
        if MsEn.sh.busy { wtc() }
        tbl.reloadData()
        upd()
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        lt?.invalidate(); lt = nil
        pt?.invalidate(); pt = nil
    }
    private func pbtn(_ b: UIButton, _ t: String, _ ic: String, _ pri: Bool) {
        var c = pri ? UIButton.Configuration.filled() : UIButton.Configuration.gray()
        c.title = t; c.image = sym(ic, 13, .semibold); c.imagePadding = 6
        c.cornerStyle = .capsule
        if pri { c.baseBackgroundColor = .white; c.baseForegroundColor = .black } else { c.baseForegroundColor = Thm.txt }
        c.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { var a = $0; a.font = .systemFont(ofSize: 14, weight: .semibold); return a }
        b.configuration = c
        b.heightAnchor.constraint(equalToConstant: 38).isActive = true
    }
    private func sty() {
        var c = UIButton.Configuration.gray()
        c.title = ty.nam
        c.image = sym("chevron.down", 10, .bold)
        c.imagePlacement = .trailing; c.imagePadding = 6
        c.baseForegroundColor = Thm.txt
        c.cornerStyle = .medium
        c.titleLineBreakMode = .byTruncatingTail
        c.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { var a = $0; a.font = .systemFont(ofSize: 13, weight: .semibold); return a }
        tyB.configuration = c
        tyB.menu = UIMenu(title: "Value type", children: SrTp.allCases.map { t in
            UIAction(title: t.nam, state: t == ty ? .on : .off) { [weak self] _ in
                guard let self = self else { return }
                Hpt.tap(.soft)
                self.ty = t
                self.sty()
            }
        })
        tyB.showsMenuAsPrimaryAction = true
        tyB.accessibilityLabel = "Value type"
        tf.keyboardType = ty.num ? .numbersAndPunctuation : .default
        if tf.isFirstResponder { tf.reloadInputViews() }
        tf.attributedPlaceholder = NSAttributedString(string: ty == .str ? "Text to find" : ty == .byt ? "FF 00 ?? 1A" : "Value", attributes: [.foregroundColor: Thm.ter])
    }
    private func upd() {
        let en = MsEn.sh
        let has = en.has
        let b = en.busy
        schB.isEnabled = !b
        schB.alpha = b ? 0.4 : 1
        refB.isEnabled = has && !b
        refB.alpha = has && !b ? 1 : 0.4
        refB.isHidden = b
        schB.isHidden = b
        canB.isHidden = !b
        if b { return }
        var t = ""
        if has {
            t = "Found: \(num(Int(en.cnt))) matches"
            if en.trc == 1 { t += " (capped at 10,000,000)" } else if en.trc == 2 { t += " (stopped, low memory)" }
            if en.cnt > UInt64(rows.count) { t += "\nShowing first \(rows.count)" }
        } else if wk {
            t = ""
        } else {
            let e = en.err
            t = e.isEmpty ? (mse_sty() >= 0 ? "Found: 0 matches" : "Enter a value and tap Search") : e
        }
        let f = en.fzc
        if f > 0 { t += (t.isEmpty ? "" : "\n") + "\(f) frozen" }
        stt.text = t
        stt.textColor = en.err.isEmpty || has ? Thm.sec : Thm.red
        tbl.tableFooterView = rows.count < Int(min(en.cnt, UInt64(Int.max))) && has ? mre : UIView(frame: .zero)
    }
    private func go(_ ref: Bool) {
        let en = MsEn.sh
        guard !en.busy else { return }
        let v = (tf.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !v.isEmpty else { stt.text = "Enter a value first"; stt.textColor = Thm.red; return }
        view.endEditing(true)
        op = ref ? "Refining" : "Scanning"
        let t = ty, m: SrMd = seg.selectedSegmentIndex == 1 ? .nby : .ext
        wk = true
        upd()
        wtc()
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let r = ref ? en.ref(val: v, mod: m) : en.scn(val: v, typ: t, mod: m)
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.wk = false
                self.pt?.invalidate(); self.pt = nil
                self.rows = r
                if !ref { self.sty() }
                self.tbl.reloadData()
                self.upd()
                Hpt.suc()
            }
        }
    }
    private func wtc() {
        pt?.invalidate()
        pt = Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { [weak self] _ in self?.prg() }
        prg()
    }
    private func prg() {
        let (p, a, b, f) = MsEn.sh.prg()
        stt.textColor = Thm.sec
        if op == "Scanning" {
            stt.text = "Scanning... \(Int(p * 100))% (region \(a)/\(b))\n\(num(Int(f))) found"
        } else if op == "Writing" {
            stt.text = "Writing... \(Int(p * 100))%"
        } else {
            stt.text = "Refining... \(Int(p * 100))%"
        }
    }
    private func more() {
        let n = MsEn.sh.pag(rows.count, 100)
        guard !n.isEmpty else { return }
        rows += n
        tbl.reloadData()
        upd()
    }
    private func cls() {
        MsEn.sh.ufrzAll()
        MsEn.sh.clr()
        rows = []
        MsEn.sh.err = ""
        tbl.reloadData()
        upd()
    }
    private func wal() {
        let en = MsEn.sh
        guard en.has, !en.busy else { msg("Write all", "Search first."); return }
        ask("Write to all \(num(Int(en.cnt))) results", "", "Write") { [weak self] v in
            self?.op = "Writing"
            self?.wk = true
            self?.upd()
            self?.wtc()
            DispatchQueue.global(qos: .userInitiated).async {
                let n = en.wal(v)
                DispatchQueue.main.async {
                    guard let self = self else { return }
                    self.wk = false
                    self.pt?.invalidate(); self.pt = nil
                    self.live()
                    self.upd()
                    self.msg("Write all", n == 0 ? (en.err.isEmpty ? "Nothing written" : en.err) : "Wrote \(num(Int(n))) addresses")
                }
            }
        }
    }
    private func fal() {
        let en = MsEn.sh
        guard en.has, !en.busy else { msg("Freeze all", "Search first."); return }
        let c = en.cnt
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let n = en.frzRes(max: MsEn.mxf)
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.upd()
                self.tbl.reloadData()
                self.msg("Freeze all", "Froze \(n) of \(num(Int(c))) results" + (c > UInt64(MsEn.mxf) ? " (limit \(MsEn.mxf))" : "") + ". Freezes stop after 5 minutes.")
            }
        }
    }
    @objc private func bks() { navigationController?.pushViewController(SrBkVC(), animated: true) }
    @objc private func frc() {
        DispatchQueue.main.async { [weak self] in
            self?.live()
            self?.upd()
        }
    }
    private func live() {
        guard !MsEn.sh.busy, !wk else { return }
        for ip in tbl.indexPathsForVisibleRows ?? [] where ip.row < rows.count {
            let r = rows[ip.row]
            let v = MsEn.sh.rd(r.adr, r.typ)
            rows[ip.row].val = v
            if let c = tbl.cellForRow(at: ip) as? SrCel { c.vL.text = v; c.ico(MsEn.sh.isFz(r.adr), SrBS.sh.has(r.adr)) }
        }
    }
    func textFieldShouldReturn(_ t: UITextField) -> Bool {
        t.resignFirstResponder()
        go(false)
        return true
    }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { rows.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        guard let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as? SrCel, ip.row < rows.count else { return UITableViewCell() }
        let r = rows[ip.row]
        c.conf(r, MsEn.sh.isFz(r.adr), SrBS.sh.has(r.adr))
        c.ofz = { [weak self, weak c] in
            guard let self = self, ip.row < self.rows.count else { return }
            let x = self.rows[ip.row]
            let en = MsEn.sh
            if en.isFz(x.adr) { en.ufrz(addr: x.adr) } else if !en.frzCur(addr: x.adr, typ: x.typ) { self.msg("Freeze failed", en.err) }
            c?.ico(en.isFz(x.adr), SrBS.sh.has(x.adr))
            self.upd()
        }
        c.obk = { [weak self, weak c] in
            guard let self = self, ip.row < self.rows.count else { return }
            let x = self.rows[ip.row]
            if SrBS.sh.has(x.adr) { SrBS.sh.del(x.adr) } else { SrBS.sh.add(x.adr, x.typ) }
            c?.ico(MsEn.sh.isFz(x.adr), SrBS.sh.has(x.adr))
        }
        return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        guard ip.row < rows.count else { return }
        Hpt.tap()
        let r = rows[ip.row]
        sact(r.adr, r.typ, nil, t.cellForRow(at: ip)) { [weak self] in
            DispatchQueue.main.async { self?.live(); self?.upd() }
        }
    }
}
final class SrBkVC: BAsk, UITableViewDataSource, UITableViewDelegate {
    private let tbl = UITableView(frame: .zero, style: .plain)
    private let eml = UILabel()
    private var lt: Timer?
    private var l = [SrBk]()
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Bookmarks"
        tbl.backgroundColor = .clear
        tbl.separatorColor = Thm.sep
        tbl.delaysContentTouches = false
        tbl.dataSource = self; tbl.delegate = self
        tbl.register(SrCel.self, forCellReuseIdentifier: "c")
        tbl.rowHeight = UITableView.automaticDimension
        tbl.estimatedRowHeight = 66
        tbl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tbl)
        eml.text = "No bookmarks yet.\nTap the star on a result."
        eml.numberOfLines = 0; eml.textAlignment = .center
        eml.textColor = Thm.ter; eml.font = .systemFont(ofSize: 14)
        eml.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(eml)
        NSLayoutConstraint.activate([
            tbl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tbl.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tbl.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tbl.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            eml.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            eml.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(image: sym("square.and.arrow.up"), style: .plain, target: self, action: #selector(xp)),
            UIBarButtonItem(image: sym("snowflake.slash"), style: .plain, target: self, action: #selector(uf))
        ]
        navigationItem.rightBarButtonItems?.first?.accessibilityLabel = "Export JSON"
        navigationItem.rightBarButtonItems?.last?.accessibilityLabel = "Unfreeze all"
        NotificationCenter.default.addObserver(self, selector: #selector(rl), name: .frz, object: nil)
    }
    deinit {
        lt?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        rl()
        lt?.invalidate()
        lt = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in self?.live() }
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        lt?.invalidate(); lt = nil
    }
    @objc private func rl() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.l = SrBS.sh.all
            self.eml.isHidden = !self.l.isEmpty
            self.tbl.reloadData()
        }
    }
    private func live() {
        for ip in tbl.indexPathsForVisibleRows ?? [] where ip.row < l.count {
            let b = l[ip.row]
            if let c = tbl.cellForRow(at: ip) as? SrCel { c.vL.text = MsEn.sh.rd(b.adr, b.ty, b.len); c.ico(MsEn.sh.isFz(b.adr), true) }
        }
    }
    @objc private func xp() {
        guard !l.isEmpty, let u = SrBS.sh.exp() else { msg("Export", "No bookmarks to export."); return }
        FlMg.sh.shre(u)
    }
    @objc private func uf() { MsEn.sh.ufrzAll(); rl() }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { l.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        guard let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as? SrCel, ip.row < l.count else { return UITableViewCell() }
        let b = l[ip.row]
        c.aL.text = b.lbl
        c.aL.textColor = Thm.txt
        c.vL.text = MsEn.sh.rd(b.adr, b.ty, b.len)
        var s = MsEn.hex(b.adr) + "  " + b.ty.sht
        if let i = b.img, let o = b.off { s += "  " + (i as NSString).lastPathComponent + "+" + MsEn.hex(o) }
        c.tL.text = s
        c.ico(MsEn.sh.isFz(b.adr), true)
        c.ofz = { [weak self, weak c] in
            guard let self = self, ip.row < self.l.count else { return }
            let x = self.l[ip.row]
            let en = MsEn.sh
            if en.isFz(x.adr) { en.ufrz(addr: x.adr) } else if !en.frzCur(addr: x.adr, typ: x.ty, ln: x.len) { self.msg("Freeze failed", en.err) }
            c?.ico(en.isFz(x.adr), true)
        }
        c.obk = { [weak self] in
            guard let self = self, ip.row < self.l.count else { return }
            SrBS.sh.del(self.l[ip.row].adr)
            self.rl()
        }
        return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        guard ip.row < l.count else { return }
        Hpt.tap()
        let b = l[ip.row]
        sact(b.adr, b.ty, b.len, t.cellForRow(at: ip)) { [weak self] in self?.rl() }
    }
    func tableView(_ t: UITableView, trailingSwipeActionsConfigurationForRowAt ip: IndexPath) -> UISwipeActionsConfiguration? {
        let del = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in
            guard let self = self, ip.row < self.l.count else { return done(false) }
            let b = self.l[ip.row]
            MsEn.sh.ufrz(addr: b.adr)
            SrBS.sh.del(b.adr)
            self.l.remove(at: ip.row)
            t.deleteRows(at: [ip], with: .automatic)
            self.eml.isHidden = !self.l.isEmpty
            Hpt.tap(.medium)
            done(true)
        }
        del.image = UIImage(systemName: "trash")
        let ren = UIContextualAction(style: .normal, title: "Rename") { [weak self] _, _, done in
            guard let self = self, ip.row < self.l.count else { return done(false) }
            let b = self.l[ip.row]
            self.ask("Label", b.lbl, "Save") { s in SrBS.sh.ren(b.adr, s); self.rl() }
            done(true)
        }
        ren.backgroundColor = UIColor.systemGray
        return UISwipeActionsConfiguration(actions: [del, ren])
    }
}
