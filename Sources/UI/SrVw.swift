import UIKit
private let cyn = UIColor.systemCyan
private let nfm: NumberFormatter = {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    return f
}()
private func num(_ n: Int) -> String { nfm.string(from: NSNumber(value: n)) ?? "\(n)" }
func sqc(_ on: Bool = false, _ tint: UIColor = .white) -> UIButton.Configuration {
    var c = gcf(on, tint)
    c.cornerStyle = .fixed
    c.background.cornerRadius = 12
    c.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 6, bottom: 0, trailing: 6)
    c.titleLineBreakMode = .byTruncatingTail
    return c
}
final class TyB: UIButton {
    var msk = SrTp.aum { didSet { upd() } }
    var near = false
    var chg: (() -> Void)?
    private let full: Bool
    init(_ full: Bool) {
        self.full = full
        super.init(frame: .zero)
        showsMenuAsPrimaryAction = true
        widthAnchor.constraint(equalToConstant: 62).isActive = true
        heightAnchor.constraint(equalToConstant: 40).isActive = true
        accessibilityLabel = "Value types"
        upd()
    }
    required init?(coder: NSCoder) { fatalError() }
    private func upd() {
        var c = sqc()
        c.title = SrTp.lbl(msk) + (near ? " \u{00B1}" : "")
        c.titleTextAttributesTransformer = gfn(12)
        configuration = c
        accessibilityValue = SrTp.lbl(msk)
        menu = mnu()
    }
    private func act(_ t: String, _ on: Bool, _ f: @escaping () -> Void) -> UIAction {
        let a = UIAction(title: t, state: on ? .on : .off) { [weak self] _ in
            guard let self = self else { return }
            Hpt.tap(.soft)
            f()
            self.upd()
            self.chg?()
            let m = self.mnu()
            self.contextMenuInteraction?.updateVisibleMenu { _ in m }
        }
        if #available(iOS 16.0, *) { a.attributes = .keepsMenuPresented }
        return a
    }
    private func mnu() -> UIMenu {
        let au = act("Auto", msk == SrTp.aum) { [weak self] in self?.msk = SrTp.aum }
        let ns = SrTp.nms.map { t in
            act(t.nam, msk & t.bit != 0) { [weak self] in
                guard let self = self else { return }
                let m = (self.msk & (SrTp.str.bit | SrTp.byt.bit) != 0 ? 0 : self.msk) ^ t.bit
                self.msk = m == 0 ? SrTp.aum : m
            }
        }
        var l: [UIMenuElement] = [au, UIMenu(options: .displayInline, children: ns)]
        if full {
            l.append(UIMenu(options: .displayInline, children: [SrTp.str, .byt].map { t in
                act(t == .str ? "Text" : "Bytes", msk & t.bit != 0) { [weak self] in self?.msk = t.bit }
            }))
            l.append(UIMenu(title: "Match", options: .displayInline, children: [
                act("Exact", !near) { [weak self] in self?.near = false },
                act("Within 5%", near) { [weak self] in self?.near = true }
            ]))
        }
        return UIMenu(children: l)
    }
}
final class SrFd: UIView {
    let tf = UITextField()
    init(_ ph: String) {
        super.init(frame: .zero)
        tf.textColor = Thm.txt; tf.font = .monospacedSystemFont(ofSize: 16, weight: .medium)
        tf.autocapitalizationType = .none; tf.autocorrectionType = .no; tf.spellCheckingType = .no
        tf.clearButtonMode = .whileEditing
        tf.keyboardType = .numbersAndPunctuation
        hint(ph)
        let g = Gls(mat: .ult, rad: 12)
        g.layer.shadowOpacity = 0
        for (v, p, m) in [(g as UIView, self as UIView, CGFloat(0)), (tf, g.cv, 12)] {
            v.translatesAutoresizingMaskIntoConstraints = false
            p.addSubview(v)
            NSLayoutConstraint.activate([
                v.topAnchor.constraint(equalTo: p.topAnchor), v.bottomAnchor.constraint(equalTo: p.bottomAnchor),
                v.leadingAnchor.constraint(equalTo: p.leadingAnchor, constant: m), v.trailingAnchor.constraint(equalTo: p.trailingAnchor, constant: -m / 2)
            ])
        }
        heightAnchor.constraint(equalToConstant: 40).isActive = true
    }
    required init?(coder: NSCoder) { fatalError() }
    func hint(_ s: String) { tf.attributedPlaceholder = NSAttributedString(string: s, attributes: [.foregroundColor: Thm.ter]) }
}
final class SrTl: UITableView {
    let eml = UILabel()
    init() {
        super.init(frame: .zero, style: .plain)
        backgroundColor = UIColor(white: 0, alpha: 0.2)
        layer.cornerRadius = 12; layer.cornerCurve = .continuous
        separatorColor = Thm.sep
        delaysContentTouches = false
        keyboardDismissMode = .onDrag
        register(SrCel.self, forCellReuseIdentifier: "c")
        rowHeight = 46
        sectionHeaderTopPadding = 0
        eml.textColor = Thm.ter; eml.font = .systemFont(ofSize: 13)
        eml.numberOfLines = 0; eml.textAlignment = .center
        backgroundView = eml
        tableFooterView = UIView()
    }
    required init?(coder: NSCoder) { fatalError() }
    override func touchesShouldCancel(in v: UIView) -> Bool { true }
}
final class SrCel: UITableViewCell {
    let aL = UILabel()
    let vL = UILabel()
    let tL = UILabel()
    let ckB = UIButton(type: .system)
    let fB = UIButton(type: .system)
    var ofz: (() -> Void)?
    var osl: (() -> Void)?
    private var ldg: NSLayoutConstraint!
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear; contentView.backgroundColor = .clear
        let sel = UIView(); sel.backgroundColor = Thm.fill
        selectedBackgroundView = sel
        vL.font = .monospacedSystemFont(ofSize: 15, weight: .semibold); vL.textColor = Thm.txt
        vL.lineBreakMode = .byTruncatingTail
        aL.font = .monospacedSystemFont(ofSize: 11, weight: .regular); aL.textColor = Thm.sec
        aL.lineBreakMode = .byTruncatingMiddle
        tL.font = .monospacedSystemFont(ofSize: 11, weight: .medium); tL.textColor = Thm.ter
        tL.setContentCompressionResistancePriority(.required, for: .horizontal)
        tL.setContentHuggingPriority(.required, for: .horizontal)
        let tx = UIStackView(arrangedSubviews: [vL, aL])
        tx.axis = .vertical; tx.spacing = 1
        for b in [ckB, fB] {
            b.widthAnchor.constraint(equalToConstant: 40).isActive = true
            b.heightAnchor.constraint(equalToConstant: 44).isActive = true
        }
        ckB.addAction(UIAction { [weak self] _ in Hpt.tap(.soft); self?.osl?() }, for: .touchUpInside)
        fB.addAction(UIAction { [weak self] _ in Hpt.tap(); self?.ofz?() }, for: .touchUpInside)
        ckB.accessibilityLabel = "Select"
        fB.accessibilityLabel = "Lock value"
        let row = UIStackView(arrangedSubviews: [ckB, tx, tL, fB])
        row.axis = .horizontal; row.spacing = 2; row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(row)
        ldg = row.leadingAnchor.constraint(equalTo: contentView.leadingAnchor)
        NSLayoutConstraint.activate([
            ldg,
            row.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            row.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
        separatorInset = UIEdgeInsets(top: 0, left: 42, bottom: 0, right: 0)
    }
    required init?(coder: NSCoder) { fatalError() }
    func nosl() {
        ckB.isHidden = true
        ldg.constant = 12
        separatorInset = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 0)
    }
    func ico(_ fz: Bool, _ sl: Bool) {
        fB.setImage(sym(fz ? "lock.fill" : "lock.open.fill", 13, .semibold), for: .normal)
        fB.tintColor = fz ? cyn : Thm.ter
        ckB.setImage(sym(sl ? "checkmark.square.fill" : "square.fill", 16, .medium), for: .normal)
        ckB.tintColor = sl ? Thm.txt : Thm.sep
        ckB.accessibilityValue = sl ? "Selected" : "Not selected"
    }
    func conf(_ r: SrRes, _ fz: Bool, _ sl: Bool) {
        vL.text = r.val
        var t = MsEn.hex(r.adr)
        if let l = MsEn.loc(r.adr) { t += "  " + (l.0 as NSString).lastPathComponent + "+" + MsEn.hex(l.1) }
        aL.text = t
        tL.text = r.typ.sht
        ico(fz, sl)
    }
}
func tbr(_ l: [(UIButton, String, String, () -> Void)]) -> UIStackView {
    for (b, t, ic, f) in l {
        var c = sqc()
        c.title = t; c.image = sym(ic, 11, .semibold)
        c.imagePadding = 4
        c.titleTextAttributesTransformer = gfn(12)
        b.configuration = c
        b.addAction(UIAction { _ in Hpt.tap(); f() }, for: .touchUpInside)
    }
    let s = UIStackView(arrangedSubviews: l.map { $0.0 })
    s.distribution = .fillEqually; s.spacing = 6
    s.heightAnchor.constraint(equalToConstant: 34).isActive = true
    return s
}
func pil(_ v: UIView, _ l: [UIView]) {
    let s = UIStackView(arrangedSubviews: l)
    s.axis = .vertical; s.spacing = 8
    s.translatesAutoresizingMaskIntoConstraints = false
    v.addSubview(s)
    NSLayoutConstraint.activate([
        s.topAnchor.constraint(equalTo: v.safeAreaLayoutGuide.topAnchor, constant: 4),
        s.leadingAnchor.constraint(equalTo: v.leadingAnchor, constant: 12),
        s.trailingAnchor.constraint(equalTo: v.trailingAnchor, constant: -12),
        s.bottomAnchor.constraint(equalTo: v.bottomAnchor, constant: -4)
    ])
}
final class SrHm: Sub {
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Search"
        let a = GCrd(icon: "magnifyingglass", ttl: "Memory Search", sub: "Find a value and edit it")
        let b = GCrd(icon: "eye.fill", ttl: "Memory Watcher", sub: "Finds a value when it changes")
        a.otp = { [weak self] in self?.navigationController?.pushViewController(SrVC(), animated: true) }
        b.otp = { [weak self] in self?.navigationController?.pushViewController(MwVC(), animated: true) }
        let s = UIStackView(arrangedSubviews: [a, b])
        s.axis = .vertical
        s.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(s)
        NSLayoutConstraint.activate([
            s.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 4),
            s.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            s.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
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
        a.addAction(UIAlertAction(title: fz ? "Unlock" : "Lock", style: .default) { [weak self] _ in
            if fz { en.ufrz(addr: adr) } else if !en.fzcr(addr: adr, typ: typ, ln: ln) { self?.msg("Lock failed", en.err) }
            chg()
        })
        let bk = SrBS.sh.has(adr)
        a.addAction(UIAlertAction(title: bk ? "Remove from saved" : "Save", style: .default) { _ in
            if bk { SrBS.sh.del(adr) } else { SrBS.sh.add(adr, typ) }
            chg()
        })
        a.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        OvMg.sh.prst(a, sourceView: src)
    }
}
final class SrVC: BAsk, UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate {
    private let fd = SrFd("Value")
    private var tf: UITextField { fd.tf }
    private let tyB = TyB(true)
    private let goB = UIButton(type: .system)
    private let newB = UIButton(type: .system)
    private var r2: UIStackView!
    private let stt = UILabel()
    private let tbl = SrTl()
    private let mre = UIButton(type: .system)
    private let allB = UIButton(type: .system)
    private let edB = UIButton(type: .system)
    private let lkB = UIButton(type: .system)
    private let svB = UIButton(type: .system)
    private var rows = [SrRes]()
    private var sel = Set<UInt64>()
    private var pt: Timer?
    private var lt: Timer?
    private var op = ""
    private var wk = false
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Memory Search"
        tf.returnKeyType = .search
        tf.delegate = self
        goB.widthAnchor.constraint(equalToConstant: 44).isActive = true
        goB.addAction(UIAction { [weak self] _ in
            Hpt.tap()
            guard let self = self else { return }
            if MsEn.sh.busy { MsEn.sh.stp() } else { self.go(MsEn.sh.has) }
        }, for: .touchUpInside)
        tyB.chg = { [weak self] in self?.sty() }
        stt.font = .monospacedDigitSystemFont(ofSize: 12, weight: .medium)
        stt.textColor = Thm.sec
        stt.adjustsFontSizeToFitWidth = true; stt.minimumScaleFactor = 0.7
        var nc = sqc()
        nc.title = "New"
        nc.titleTextAttributesTransformer = gfn(12)
        nc.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12)
        newB.configuration = nc
        newB.accessibilityLabel = "New search"
        newB.setContentHuggingPriority(.required, for: .horizontal)
        newB.setContentCompressionResistancePriority(.required, for: .horizontal)
        newB.heightAnchor.constraint(equalToConstant: 28).isActive = true
        newB.addAction(UIAction { [weak self] _ in Hpt.tap(); self?.cls() }, for: .touchUpInside)
        tbl.dataSource = self; tbl.delegate = self
        let r1 = UIStackView(arrangedSubviews: [tyB, fd, goB]); r1.spacing = 6
        r2 = UIStackView(arrangedSubviews: [stt, newB]); r2.spacing = 8; r2.alignment = .center
        r2.heightAnchor.constraint(equalToConstant: 28).isActive = true
        let bar = tbr([
            (allB, "All", "checklist", { [weak self] in self?.pall() }),
            (edB, "Edit", "pencil", { [weak self] in self?.pedt() }),
            (lkB, "Lock", "lock.fill", { [weak self] in self?.plck() }),
            (svB, "Save", "bookmark.fill", { [weak self] in self?.psav() })
        ])
        pil(view, [r1, r2, tbl, bar])
        var mc = UIButton.Configuration.plain()
        mc.title = "Show more"
        mc.baseForegroundColor = Thm.sec
        mre.configuration = mc
        mre.frame = CGRect(x: 0, y: 0, width: 100, height: 44)
        mre.addAction(UIAction { [weak self] _ in self?.more() }, for: .touchUpInside)
        let bm = UIBarButtonItem(image: sym("bookmark.fill"), style: .plain, target: self, action: #selector(bks))
        bm.accessibilityLabel = "Saved addresses"
        let ul = UIBarButtonItem(image: sym("lock.open.fill"), style: .plain, target: self, action: #selector(ulk))
        ul.accessibilityLabel = "Unlock all"
        navigationItem.rightBarButtonItems = [bm, ul]
        NotificationCenter.default.addObserver(self, selector: #selector(frc), name: .frz, object: nil)
        if MsEn.sh.has {
            rows = MsEn.sh.pag(0, 100)
            tyB.msk = mmsk()
        }
        sty()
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
    private func gst(_ busy: Bool) {
        var c = sqc(true, busy ? Thm.red : .white)
        c.image = sym(busy ? "stop.fill" : "magnifyingglass", 15, .bold)
        goB.configuration = c
        goB.accessibilityLabel = busy ? "Stop" : (MsEn.sh.has ? "Refine results" : "Search")
    }
    private func sty() {
        let m = tyB.msk
        let k: UIKeyboardType = m == SrTp.str.bit || m == SrTp.byt.bit ? .default : .numbersAndPunctuation
        if tf.keyboardType != k { tf.keyboardType = k; if tf.isFirstResponder { tf.reloadInputViews() } }
        fd.hint(m == SrTp.str.bit ? "Text" : m == SrTp.byt.bit ? "FF 00 ?? 1A" : MsEn.sh.has ? "New value" : "Value")
    }
    private func upd() {
        let en = MsEn.sh
        let has = en.has
        let b = en.busy
        gst(b)
        tyB.isEnabled = !b
        newB.isHidden = !has || b
        tbl.eml.text = rows.isEmpty && !b && !wk ? (msty() >= 0 ? "No results" : "Enter a value and tap the lens") : ""
        allB.isEnabled = !rows.isEmpty && !b
        for x in [edB, lkB] { x.isEnabled = has && !b }
        svB.isEnabled = !sel.isEmpty && !b
        sty()
        if b { return }
        var t = ""
        if has {
            t = "\(num(Int(en.cnt))) results"
            if en.trc == 1 { t += " (max)" } else if en.trc == 2 { t += " (low memory)" }
        } else if !wk {
            t = en.err
        }
        if !sel.isEmpty { t += ", \(sel.count) selected" }
        let f = en.fzc
        if f > 0 { t += (t.isEmpty ? "" : ", ") + "\(f) locked" }
        stt.text = t
        r2.isHidden = t.isEmpty && !has
        stt.textColor = en.err.isEmpty || has ? Thm.sec : Thm.red
        tbl.tableFooterView = rows.count < Int(min(en.cnt, UInt64(Int.max))) && has ? mre : UIView(frame: .zero)
    }
    private func go(_ ref: Bool) {
        let en = MsEn.sh
        guard !en.busy else { return }
        let v = (tf.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !v.isEmpty else { r2.isHidden = false; stt.text = "Enter a value"; stt.textColor = Thm.red; tf.becomeFirstResponder(); return }
        view.endEditing(true)
        op = ref ? "Refining" : "Scanning"
        let t = tyB.msk, m: SrMd = tyB.near ? .nby : .ext
        sel.removeAll()
        wk = true
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let r = ref ? en.ref(val: v, msk: t, mod: m) : en.scn(val: v, msk: t, mod: m)
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.wk = false
                self.pt?.invalidate(); self.pt = nil
                self.rows = r
                self.tbl.reloadData()
                self.upd()
                if !r.isEmpty { self.tf.text = "" }
                Hpt.suc()
            }
        }
        gst(true)
        r2.isHidden = false
        newB.isHidden = true
        tbl.eml.text = ""
        wtc()
    }
    private func wtc() {
        pt?.invalidate()
        pt = Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { [weak self] _ in self?.prg() }
        prg()
    }
    private func prg() {
        let (p, _, _, f) = MsEn.sh.prg()
        stt.textColor = Thm.sec
        if op == "Scanning" {
            stt.text = "Scanning \(Int(p * 100))%, \(num(Int(f))) found"
        } else {
            stt.text = "\(op) \(Int(p * 100))%"
        }
        if MsEn.sh.busy { gst(true) }
    }
    private func more() {
        let n = MsEn.sh.pag(rows.count, 100)
        guard !n.isEmpty, !MsEn.sh.busy else { return }
        rows += n
        tbl.reloadData()
        upd()
    }
    private func cls() {
        MsEn.sh.clr()
        rows = []
        sel.removeAll()
        MsEn.sh.err = ""
        tbl.reloadData()
        upd()
    }
    private func pick() -> [SrRes] { rows.filter { sel.contains($0.adr) } }
    private func pall() {
        sel = sel.count == rows.count ? [] : Set(rows.map { $0.adr })
        tbl.reloadData()
        upd()
    }
    private func pedt() {
        let l = pick()
        guard !l.isEmpty else { wal(); return }
        ask("Write to \(l.count) selected", "", "Write") { [weak self] v in
            var n = 0
            for r in l where MsEn.sh.wr(addr: r.adr, val: v, typ: r.typ) { n += 1 }
            self?.live(); self?.upd()
            if n < l.count { self?.msg("Write", "Wrote \(n) of \(l.count). \(MsEn.sh.err)") }
        }
    }
    private func plck() {
        let l = pick()
        guard !l.isEmpty else { fal(); return }
        let en = MsEn.sh
        let off = l.allSatisfy { en.isFz($0.adr) }
        var bad = 0
        for r in l {
            if off { en.ufrz(addr: r.adr) } else if !en.isFz(r.adr), !en.fzcr(addr: r.adr, typ: r.typ) { bad += 1 }
        }
        tbl.reloadData()
        upd()
        if bad > 0 { msg("Lock", "\(bad) failed. \(en.err)") }
    }
    private func psav() {
        for r in pick() where !SrBS.sh.has(r.adr) { SrBS.sh.add(r.adr, r.typ) }
        sel.removeAll()
        tbl.reloadData()
        upd()
        Hpt.suc()
    }
    private func wal() {
        let en = MsEn.sh
        guard en.has, !en.busy else { return }
        ask("Write to all \(num(Int(en.cnt))) results", "", "Write") { [weak self] v in
            self?.op = "Writing"
            self?.wk = true
            DispatchQueue.global(qos: .userInitiated).async {
                let n = en.wal(v)
                DispatchQueue.main.async {
                    guard let self = self else { return }
                    self.wk = false
                    self.pt?.invalidate(); self.pt = nil
                    self.live()
                    self.upd()
                    self.msg("Edit all", n == 0 ? (en.err.isEmpty ? "Nothing written" : en.err) : "Wrote \(num(Int(n))) addresses")
                }
            }
            self?.wtc()
        }
    }
    private func fal() {
        let en = MsEn.sh
        guard en.has, !en.busy else { return }
        let c = en.cnt
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let n = en.fzr(max: MsEn.mxf)
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.upd()
                self.tbl.reloadData()
                self.msg("Lock all", "Locked \(n) of \(num(Int(c)))" + (c > UInt64(MsEn.mxf) ? " (limit \(MsEn.mxf))" : "") + ". Locks end after 5 minutes.")
            }
        }
    }
    @objc private func ulk() { Hpt.tap(); MsEn.sh.ufza(); tbl.reloadData(); upd() }
    @objc private func bks() { navigationController?.pushViewController(SrBV(), animated: true) }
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
            if let c = tbl.cellForRow(at: ip) as? SrCel { c.vL.text = v; c.ico(MsEn.sh.isFz(r.adr), sel.contains(r.adr)) }
        }
    }
    func textFieldShouldReturn(_ t: UITextField) -> Bool {
        t.resignFirstResponder()
        go(MsEn.sh.has)
        return true
    }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { rows.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        guard let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as? SrCel, ip.row < rows.count else { return UITableViewCell() }
        let r = rows[ip.row]
        c.conf(r, MsEn.sh.isFz(r.adr), sel.contains(r.adr))
        c.ofz = { [weak self, weak c] in
            guard let self = self, ip.row < self.rows.count else { return }
            let x = self.rows[ip.row]
            let en = MsEn.sh
            if en.isFz(x.adr) { en.ufrz(addr: x.adr) } else if !en.fzcr(addr: x.adr, typ: x.typ) { self.msg("Lock failed", en.err) }
            c?.ico(en.isFz(x.adr), self.sel.contains(x.adr))
            self.upd()
        }
        c.osl = { [weak self, weak c] in
            guard let self = self, ip.row < self.rows.count else { return }
            let a = self.rows[ip.row].adr
            if self.sel.remove(a) == nil { self.sel.insert(a) }
            c?.ico(MsEn.sh.isFz(a), self.sel.contains(a))
            self.upd()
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
final class MwVC: BAsk, UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate {
    private let vf = SrFd("Value now")
    private let xf = SrFd("Expected change, e.g. 10, 15, 20")
    private let tyB = TyB(false)
    private let goB = UIButton(type: .system)
    private let stt = UILabel()
    private let tbl = SrTl()
    private let xpB = UIButton(type: .system)
    private let edB = UIButton(type: .system)
    private let lkB = UIButton(type: .system)
    private let svB = UIButton(type: .system)
    private var l = [MwHt]()
    private var lt: Timer?
    private var xpg = false
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Memory Watcher"
        xf.tf.font = .monospacedSystemFont(ofSize: 13, weight: .medium)
        for f in [vf, xf] { f.tf.delegate = self; f.tf.returnKeyType = f === vf ? .next : .go }
        let c = MwEn.sh.cur
        vf.tf.text = c.val
        xf.tf.text = c.exp.map { MwEn.num($0) }.joined(separator: ", ")
        if c.msk != 0 { tyB.msk = c.msk }
        goB.widthAnchor.constraint(equalToConstant: 44).isActive = true
        goB.addAction(UIAction { [weak self] _ in Hpt.tap(); self?.tog() }, for: .touchUpInside)
        stt.font = .monospacedDigitSystemFont(ofSize: 12, weight: .medium)
        stt.numberOfLines = 2
        stt.heightAnchor.constraint(equalToConstant: 32).isActive = true
        tbl.dataSource = self; tbl.delegate = self
        let r1 = UIStackView(arrangedSubviews: [tyB, vf]); r1.spacing = 6
        let r2 = UIStackView(arrangedSubviews: [xf, goB]); r2.spacing = 6
        let bar = tbr([
            (edB, "Edit", "pencil", { [weak self] in self?.edt() }),
            (lkB, "Lock", "lock.fill", { [weak self] in self?.lck() }),
            (svB, "Save", "bookmark.fill", { [weak self] in self?.sav() }),
            (xpB, "Export", "square.and.arrow.up.fill", { [weak self] in self?.xpt() })
        ])
        pil(view, [r1, r2, stt, tbl, bar])
        NotificationCenter.default.addObserver(self, selector: #selector(upd), name: .mwc, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(upd), name: .frz, object: nil)
    }
    deinit { lt?.invalidate(); NotificationCenter.default.removeObserver(self) }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        upd()
        lt?.invalidate()
        lt = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in self?.live() }
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        lt?.invalidate(); lt = nil
    }
    private func tog() {
        view.endEditing(true)
        let m = MwEn.sh
        if m.st == .scan || m.st == .live { m.stp(); return }
        m.beg(vf.tf.text ?? "", MwEn.prs(xf.tf.text ?? ""), tyB.msk)
    }
    @objc private func upd() {
        guard Thread.isMainThread else { DispatchQueue.main.async { [weak self] in self?.upd() }; return }
        let m = MwEn.sh, s = m.st
        let on = s == .scan || s == .live
        var c = sqc(true, on ? Thm.red : .white)
        c.image = sym(on ? "stop.fill" : "eye.fill", 15, .bold)
        goB.configuration = c
        goB.accessibilityLabel = on ? "Stop watching" : "Start watching"
        for f in [vf, xf] { f.tf.isEnabled = !on; f.alpha = on ? 0.6 : 1 }
        tyB.isEnabled = !on
        l = m.hits
        stt.textColor = s == .fail ? Thm.red : Thm.sec
        switch s {
        case .scan: stt.text = "Finding every place that holds this value"
        case .fail: stt.text = m.err
        case .idle: stt.text = l.isEmpty ? "" : "Stopped, \(l.count) match\(l.count == 1 ? "" : "es")"
        case .live:
            if let e = m.last, let d = e["change"] as? Double, let a = e["from"] as? Double, let b = e["to"] as? Double {
                stt.text = "Last: \(MwEn.num(a)) to \(MwEn.num(b)) (\(d > 0 ? "+" : "")\(MwEn.num(d)))\n\(m.gns) detected, \(l.count) match\(l.count == 1 ? "" : "es")"
            } else { stt.text = "Watching \(num(m.left)) places\nNow change the value in the app" }
        }
        stt.isHidden = (stt.text ?? "").isEmpty
        tbl.eml.text = !l.isEmpty ? "" : s == .live ? "Waiting for a change" : s == .scan ? "" : "Enter the value you see now and\nhow much you expect it to change"
        for b in [edB, lkB, svB] { b.isEnabled = !l.isEmpty }
        xpB.isEnabled = !l.isEmpty && !xpg
        tbl.reloadData()
    }
    private func best() -> [MwHt] { l.filter { $0.hit == l.first?.hit } }
    private func edt() {
        let b = best()
        ask("Write to \(b.count) best match\(b.count == 1 ? "" : "es")", "", "Write") { [weak self] v in
            let n = b.filter { MsEn.sh.wr(addr: $0.adr, val: v, typ: $0.typ) }.count
            if n < b.count { self?.msg("Write", "Wrote \(n) of \(b.count). \(MsEn.sh.err)") }
            self?.live()
        }
    }
    private func lck() {
        let b = best(), en = MsEn.sh
        let off = b.allSatisfy { en.isFz($0.adr) }
        for r in b { if off { en.ufrz(addr: r.adr) } else if !en.isFz(r.adr) { _ = en.fzcr(addr: r.adr, typ: r.typ) } }
        upd()
    }
    private func sav() {
        for r in best() where !SrBS.sh.has(r.adr) { SrBS.sh.add(r.adr, r.typ, MwEn.sh.own(r.adr).flatMap { MwEn.ttl($0) }) }
        Hpt.suc()
    }
    private func xpt() {
        xpg = true
        upd()
        Xp.beg("Exporting matches")
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let u = MwEn.sh.exp()
            Xp.end(u == nil ? "Export failed" : "Watcher export saved", u != nil)
            DispatchQueue.main.async {
                self?.xpg = false
                self?.upd()
                if let u = u { FlMg.sh.shre(u) }
            }
        }
    }
    private func live() {
        for ip in tbl.indexPathsForVisibleRows ?? [] where ip.row < l.count {
            if let c = tbl.cellForRow(at: ip) as? SrCel { c.vL.text = MsEn.sh.rd(l[ip.row].adr, l[ip.row].typ); c.ico(MsEn.sh.isFz(l[ip.row].adr), false) }
        }
    }
    func textFieldShouldReturn(_ t: UITextField) -> Bool {
        if t === vf.tf { xf.tf.becomeFirstResponder() } else { tog() }
        return true
    }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { l.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        guard let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as? SrCel, ip.row < l.count else { return UITableViewCell() }
        let r = l[ip.row]
        c.nosl()
        c.vL.text = MsEn.sh.rd(r.adr, r.typ)
        c.vL.textColor = r.hit == l.first?.hit ? Thm.grn : Thm.txt
        c.aL.text = MwEn.sh.own(r.adr).flatMap { MwEn.ttl($0) } ?? MsEn.hex(r.adr)
        c.tL.text = "\(r.hit)x " + r.typ.sht
        c.ico(MsEn.sh.isFz(r.adr), false)
        c.ofz = { [weak self] in
            let en = MsEn.sh
            if en.isFz(r.adr) { en.ufrz(addr: r.adr) } else if !en.fzcr(addr: r.adr, typ: r.typ) { self?.msg("Lock failed", en.err) }
        }
        return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        guard ip.row < l.count else { return }
        Hpt.tap()
        sact(l[ip.row].adr, l[ip.row].typ, nil, t.cellForRow(at: ip)) { [weak self] in self?.live() }
    }
}
final class SrBV: BAsk, UITableViewDataSource, UITableViewDelegate {
    private let tbl = SrTl()
    private var lt: Timer?
    private var l = [SrBk]()
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Saved"
        tbl.dataSource = self; tbl.delegate = self
        pil(view, [tbl])
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(image: sym("square.and.arrow.up"), style: .plain, target: self, action: #selector(xp)),
            UIBarButtonItem(image: sym("lock.open.fill"), style: .plain, target: self, action: #selector(uf))
        ]
        navigationItem.rightBarButtonItems?.first?.accessibilityLabel = "Export JSON"
        navigationItem.rightBarButtonItems?.last?.accessibilityLabel = "Unlock all"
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
            self.tbl.eml.text = self.l.isEmpty ? "Nothing saved" : ""
            self.tbl.reloadData()
        }
    }
    private func live() {
        for ip in tbl.indexPathsForVisibleRows ?? [] where ip.row < l.count {
            let b = l[ip.row]
            if let c = tbl.cellForRow(at: ip) as? SrCel { c.vL.text = MsEn.sh.rd(b.adr, b.ty, b.len); c.ico(MsEn.sh.isFz(b.adr), false) }
        }
    }
    @objc private func xp() {
        guard !l.isEmpty, let u = SrBS.sh.exp() else { msg("Export", "Nothing to export."); return }
        FlMg.sh.shre(u)
    }
    @objc private func uf() { MsEn.sh.ufza(); rl() }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { l.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        guard let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as? SrCel, ip.row < l.count else { return UITableViewCell() }
        let b = l[ip.row]
        c.nosl()
        c.vL.text = MsEn.sh.rd(b.adr, b.ty, b.len)
        c.aL.text = b.lbl + "  " + MsEn.hex(b.adr)
        c.tL.text = b.ty.sht
        c.ico(MsEn.sh.isFz(b.adr), false)
        c.ofz = { [weak self, weak c] in
            guard let self = self, ip.row < self.l.count else { return }
            let x = self.l[ip.row]
            let en = MsEn.sh
            if en.isFz(x.adr) { en.ufrz(addr: x.adr) } else if !en.fzcr(addr: x.adr, typ: x.ty, ln: x.len) { self.msg("Lock failed", en.err) }
            c?.ico(en.isFz(x.adr), false)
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
            self.tbl.eml.text = self.l.isEmpty ? "Nothing saved" : ""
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
