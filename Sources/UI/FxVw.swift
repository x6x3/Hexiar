import UIKit
final class FxOv: UIView {
    var opk: (() -> Void)?
    private let lbl = UILabel()
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        lbl.font = .monospacedSystemFont(ofSize: 10, weight: .semibold)
        lbl.textColor = .white
        lbl.backgroundColor = UIColor(red: 0.04, green: 0.52, blue: 1, alpha: 0.92)
        lbl.layer.cornerRadius = 4
        lbl.clipsToBounds = true
        lbl.textAlignment = .center
        addSubview(lbl)
        NotificationCenter.default.addObserver(self, selector: #selector(upd), name: .fxc, object: nil)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        Flex.sh.on && bounds.contains(point) ? self : nil
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard Flex.sh.on, let t = touches.first else { return }
        let p = t.location(in: self)
        Flex.sh.pick(convert(p, to: nil))
        if Flex.sh.sel != nil { opk?() }
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        setNeedsDisplay()
    }
    @objc private func upd() {
        isHidden = Flex.sh.sel == nil && !Flex.sh.on
        setNeedsDisplay()
        guard let v = Flex.sh.sel, v.window != nil else { lbl.isHidden = true; return }
        let r = rc(v)
        lbl.isHidden = false
        lbl.text = " \(NSStringFromClass(type(of: v)))  \(Int(r.width))x\(Int(r.height)) "
        lbl.sizeToFit()
        lbl.bounds.size.height = 16
        var y = r.minY - 20
        if y < 4 { y = r.maxY + 4 }
        lbl.frame.origin = CGPoint(x: min(max(r.minX, 4), max(4, bounds.width - lbl.bounds.width - 4)), y: y)
    }
    private func rc(_ v: UIView) -> CGRect { convert(v.convert(v.bounds, to: nil), from: nil) }
    override func draw(_ rect: CGRect) {
        guard let c = UIGraphicsGetCurrentContext() else { return }
        func box(_ v: UIView?, _ col: UIColor) {
            guard let v = v, v.window != nil else { return }
            let r = rc(v)
            col.withAlphaComponent(0.14).setFill()
            c.fill(r)
            col.setStroke()
            c.setLineWidth(1.5)
            c.stroke(r.insetBy(dx: 0.75, dy: 0.75))
        }
        box(Flex.sh.ref, .systemOrange)
        box(Flex.sh.sel, UIColor(red: 0.04, green: 0.52, blue: 1, alpha: 1))
        guard let a = Flex.sh.sel, let b = Flex.sh.ref, a !== b, a.window != nil, b.window != nil else { return }
        UIColor.systemRed.setStroke()
        c.setLineWidth(1)
        for (p, q, s) in Flex.sh.gaps(a, b) {
            let p2 = convert(p, from: nil), q2 = convert(q, from: nil)
            c.move(to: p2); c.addLine(to: q2); c.strokePath()
            let m = CGPoint(x: (p2.x + q2.x) / 2, y: (p2.y + q2.y) / 2)
            let at: [NSAttributedString.Key: Any] = [.font: UIFont.monospacedSystemFont(ofSize: 10, weight: .bold), .foregroundColor: UIColor.white, .backgroundColor: UIColor.systemRed]
            NSAttributedString(string: " \(s) ", attributes: at).draw(at: CGPoint(x: m.x + 2, y: m.y + 2))
        }
    }
}
enum FxDm {
    static func make(_ v: UIView) -> UIViewController {
        func kv(_ l: [FRow]) -> [String: String] { Dictionary(l.map { ($0.t, $0.s) }, uniquingKeysWith: { a, _ in a }) }
        var n = 0
        let sel: [String: Any] = [
            "info": kv(Flex.sh.info(v)), "properties": kv(Flex.sh.prp(v)), "ivars": kv(Flex.sh.ivr(v)),
            "parents": sequence(first: v, next: { $0.superview }).dropFirst().map { NSStringFromClass(type(of: $0)) },
            "tree": VwDm.desc(v, dep: 0, cnt: &n)
        ]
        let d = JSONSerialization.isValidJSONObject(sel) ? (try? JSONSerialization.data(withJSONObject: sel, options: [.prettyPrinted, .sortedKeys])) : nil
        let top = d.flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
        let vc = DpVC(ttl: "Element") {
            let (all, tmp) = CpSt.run()
            if let t = tmp { try? FileManager.default.removeItem(at: t) }
            let s = "{\n\"selected\": " + top + ",\n\"screen\": " + all + "\n}"
            return (s, FlMg.sh.save(pfx: "element", cont: s, ext: "json"))
        }
        vc.hint = "Dumping element"
        vc.ins = { [weak v, weak vc] in
            guard let v = v else { return }
            Flex.sh.sel = v
            vc?.navigationController?.pushViewController(FxVC(), animated: true)
        }
        return vc
    }
}
private final class FNCl: GCel {
    func conf(_ n: FNod, sel: Bool) {
        let v = n.v
        let at = NSMutableAttributedString(string: String(repeating: " ", count: min(n.dep, 12) * 2))
        let im = NSTextAttachment()
        im.image = sym(n.kid ? (n.open ? "chevron.down" : "chevron.right") : "circle.fill", n.kid ? 10 : 4, .bold)?.withTintColor(Thm.sec)
        at.append(NSAttributedString(attachment: im))
        bLbl.attributedText = at
        tLbl.text = NSStringFromClass(type(of: v))
        sLbl.text = "\(Ut.rect(v.frame))" + (v.isHidden ? "  hidden" : "")
        tLbl.textColor = v.isHidden ? Thm.ter : Thm.txt
        contentView.backgroundColor = sel ? UIColor(red: 0.04, green: 0.52, blue: 1, alpha: 0.28) : .clear
    }
}
final class FxVC: Sub, UITableViewDataSource, UITableViewDelegate {
    private let tbl = UITableView(frame: .zero, style: .plain)
    private var nds: [FNod] = []
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Hierarchy"
        tbl.backgroundColor = .clear
        tbl.separatorStyle = .none
        tbl.delaysContentTouches = false
        tbl.dataSource = self; tbl.delegate = self
        tbl.register(FNCl.self, forCellReuseIdentifier: "c")
        tbl.rowHeight = 50
        tbl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tbl)
        NSLayoutConstraint.activate([
            tbl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tbl.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tbl.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tbl.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(image: sym("arrow.clockwise"), style: .plain, target: self, action: #selector(rld)),
            UIBarButtonItem(image: sym("xmark"), style: .plain, target: self, action: #selector(clr))
        ]
        navigationItem.rightBarButtonItems?.first?.accessibilityLabel = "Reload"
        navigationItem.rightBarButtonItems?.last?.accessibilityLabel = "Clear selection"
        if let s = Flex.sh.sel { Flex.sh.rvl(s) }
        rld()
    }
    @objc private func rld() {
        nds = Flex.sh.nod()
        tbl.reloadData()
        if let s = Flex.sh.sel, let i = nds.firstIndex(where: { $0.v === s }) {
            tbl.scrollToRow(at: IndexPath(row: i, section: 0), at: .middle, animated: false)
        }
    }
    @objc private func clr() {
        Hpt.tap()
        Flex.sh.ref = nil
        Flex.sh.sel = nil
        tbl.reloadData()
    }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { nds.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        guard let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as? FNCl else { return UITableViewCell() }
        let n = nds[ip.row]
        c.conf(n, sel: n.v === Flex.sh.sel)
        let ib = UIButton(type: .system)
        ib.setImage(sym("slider.horizontal.3", 15), for: .normal)
        ib.tintColor = Thm.sec
        ib.frame = CGRect(x: 0, y: 0, width: 44, height: 44)
        ib.accessibilityLabel = "Details"
        ib.addAction(UIAction { [weak self] _ in self?.dtl(ip.row) }, for: .touchUpInside)
        c.accessoryView = ib
        return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        Hpt.tap()
        let n = nds[ip.row]
        Flex.sh.ref = Flex.sh.sel
        Flex.sh.sel = n.v
        if n.kid {
            let id = ObjectIdentifier(n.v)
            if Flex.sh.xp.contains(id) { Flex.sh.xp.remove(id) } else { Flex.sh.xp.insert(id) }
        }
        nds = Flex.sh.nod()
        t.reloadData()
    }
    private func dtl(_ i: Int) {
        guard i < nds.count else { return }
        Hpt.tap()
        let v = nds[i].v
        Flex.sh.sel = v
        navigationController?.pushViewController(FxDt(v), animated: true)
    }
}
final class FxDt: Sub, UITableViewDataSource, UITableViewDelegate {
    private var obj: UIView
    private let seg = UISegmentedControl(items: ["Info", "Properties", "Ivars", "Methods"])
    private let tbl = UITableView(frame: .zero, style: .plain)
    private var rows: [FRow] = []
    private var all: [[FRow]] = [[], [], [], []]
    init(_ v: UIView) {
        obj = v
        super.init(nibName: nil, bundle: nil)
        title = NSStringFromClass(type(of: v))
    }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad()
        seg.selectedSegmentIndex = 0
        seg.addTarget(self, action: #selector(chg), for: .valueChanged)
        seg.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(seg)
        tbl.backgroundColor = .clear
        tbl.separatorStyle = .none
        tbl.delaysContentTouches = false
        tbl.dataSource = self; tbl.delegate = self
        tbl.register(GCel.self, forCellReuseIdentifier: "c")
        tbl.rowHeight = UITableView.automaticDimension
        tbl.estimatedRowHeight = 48
        tbl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tbl)
        NSLayoutConstraint.activate([
            seg.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 2),
            seg.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            seg.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            tbl.topAnchor.constraint(equalTo: seg.bottomAnchor, constant: 4),
            tbl.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tbl.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tbl.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(image: sym("arrow.up.left"), style: .plain, target: self, action: #selector(up)),
            UIBarButtonItem(image: sym("arrow.clockwise"), style: .plain, target: self, action: #selector(rfr))
        ]
        navigationItem.rightBarButtonItems?.first?.accessibilityLabel = "Parent view"
        navigationItem.rightBarButtonItems?.last?.accessibilityLabel = "Reload"
        rfr()
    }
    @objc private func rfr() {
        all = [Flex.sh.info(obj), [], [], []]
        all[1] = Flex.sh.prp(obj)
        all[2] = Flex.sh.ivr(obj)
        all[3] = Flex.sh.mth(obj)
        chg()
    }
    @objc private func chg() {
        rows = all[seg.selectedSegmentIndex]
        tbl.reloadData()
    }
    @objc private func up() {
        Hpt.tap()
        guard let s = obj.superview else { return }
        obj = s
        Flex.sh.sel = s
        title = NSStringFromClass(type(of: s))
        rfr()
    }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { rows.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        guard let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as? GCel else { return UITableViewCell() }
        let r = rows[ip.row]
        c.bLbl.isHidden = true
        c.tLbl.text = r.t
        c.sLbl.text = r.s
        c.sLbl.numberOfLines = 3
        c.tLbl.textColor = r.key != nil ? Thm.txt : Thm.sec
        return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        let r = rows[ip.row]
        guard r.key != nil else { UIPasteboard.general.string = r.s; Hpt.tap(); return }
        let a = UIAlertController(title: r.t, message: r.typ, preferredStyle: .alert)
        a.overrideUserInterfaceStyle = .dark
        a.addTextField { $0.text = r.s; $0.autocorrectionType = .no; $0.autocapitalizationType = .none }
        a.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        a.addAction(UIAlertAction(title: "Set", style: .default) { [weak self] _ in
            guard let self = self else { return }
            let ok = Flex.sh.edit(self.obj, r, a.textFields?.first?.text ?? "")
            ok ? Hpt.suc() : Hpt.tap(.heavy)
            self.rfr()
        })
        OvMg.sh.prst(a, sourceView: nil)
    }
}
