import UIKit
private final class NCel: GCel {
    func conf(_ e: NEnt) {
        bLbl.text = e.code.map(String.init) ?? (e.error != nil ? "ERR" : (e.kind == "socket" ? "SOCK" : "..."))
        let code = e.code ?? 0
        bLbl.textColor = e.error != nil || code >= 400 ? .systemRed : code >= 300 ? .systemOrange : code >= 200 ? .systemGreen : Thm.sec
        tLbl.text = "\(e.mtd)  \(e.path)"
        var sub = e.host
        if let d = e.dur { sub += "  \(Int(d * 1000)) ms" }
        if e.fin && e.kind != "socket" { sub += "  \(ByteCountFormatter.string(fromByteCount: Int64(e.rsSz), countStyle: .file))" }
        if let p = e.tm["protocol"] as? String { sub += "  \(p)" }
        if e.pin { sub += "  PIN" }
        if let c = e.ecat { sub += "  \(c)" }
        sLbl.text = sub
    }
}
final class NtVC: Sub, UITableViewDataSource, UITableViewDelegate {
    private let tbl = UITableView(frame: .zero, style: .plain)
    private let eml = UILabel()
    private var itms: [NEnt] = []
    private var pend = false
    private let pBtn = PBtn()
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Network"
        tbl.backgroundColor = .clear
        tbl.separatorStyle = .none
        tbl.delaysContentTouches = false
        tbl.dataSource = self; tbl.delegate = self
        tbl.register(NCel.self, forCellReuseIdentifier: "c")
        tbl.rowHeight = UITableView.automaticDimension
        tbl.estimatedRowHeight = 64
        tbl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tbl)
        eml.text = "No requests yet.\nUse the app and they will appear here."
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
            UIBarButtonItem(customView: pBtn),
            UIBarButtonItem(image: sym("trash"), style: .plain, target: self, action: #selector(clr)),
            UIBarButtonItem(image: sym("square.and.arrow.up"), menu: UIMenu(children: [
                UIAction(title: "Export dump", image: sym("doc.text")) { [weak self] _ in self?.expA() },
                UIAction(title: "Export HAR", image: sym("shippingbox")) { [weak self] _ in self?.expH() }
            ]))
        ]
        pBtn.addTarget(self, action: #selector(togN), for: .touchUpInside)
        NotificationCenter.default.addObserver(self, selector: #selector(chg), name: .ntu, object: nil)
        rld()
    }
    @objc private func togN() { Cfg.sh.non.toggle(); Hpt.tap(); rld() }
    @objc private func chg() {
        guard !pend else { return }
        pend = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { self.pend = false; self.rld() }
    }
    private func rld() {
        let old = itms.count
        itms = NLog.sh.ents.reversed()
        eml.isHidden = !itms.isEmpty
        pBtn.kind = Cfg.sh.non ? .pause : .play
        title = "Network \(itms.count)"
        if itms.count != old { tbl.reloadData() }
        else { tbl.visibleCells.compactMap { tbl.indexPath(for: $0) }.forEach { ip in (tbl.cellForRow(at: ip) as? NCel)?.conf(itms[ip.row]) } }
    }
    @objc private func clr() { Hpt.tap(.medium); NLog.sh.wipe() }
    @objc private func expA() {
        Hpt.tap()
        let fmt = Cfg.sh.fmt
        let dmp = NLog.sh.exp()
        let cont = fmt == .json ? Rndr.js(dmp) : Rndr.txt(dmp)
        if let u = FlMg.sh.save(pfx: "network", cont: cont, ext: fmt.ext) { FlMg.sh.shre(u) }
    }
    @objc private func expH() {
        Hpt.tap()
        if let u = FlMg.sh.save(pfx: "network", cont: Rndr.js(NLog.sh.har()), ext: "har") { FlMg.sh.shre(u) }
    }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { itms.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        guard let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as? NCel else { return UITableViewCell() }
        c.conf(itms[ip.row]); return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        Hpt.tap()
        let e = itms[ip.row]
        navigationController?.pushViewController(DpVC(ttl: "\(e.mtd) \(e.code ?? 0)") { (e.detl(), nil) }, animated: true)
    }
}
