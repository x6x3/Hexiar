import UIKit
private final class FCel: GCel {
    let shb = UIButton(type: .system)
    var osh: (() -> Void)?
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        bLbl.isHidden = true
        shb.setImage(UIImage(systemName: "square.and.arrow.up"), for: .normal)
        shb.tintColor = Thm.txt
        shb.frame = CGRect(x: 0, y: 0, width: 36, height: 36)
        shb.addTarget(self, action: #selector(tps), for: .touchUpInside)
        accessoryView = shb
    }
    required init?(coder: NSCoder) { fatalError() }
    @objc private func tps() { Hpt.tap(); osh?() }
    func conf(_ f: DFil, _ rcv: Bool = false) {
        tLbl.text = (rcv ? "Recovered  " : "") + f.url.lastPathComponent
        sLbl.text = "\(ByteCountFormatter.string(fromByteCount: f.size, countStyle: .file))  \(DateFormatter.localizedString(from: f.date, dateStyle: .medium, timeStyle: .medium))"
    }
}
final class SvVC: Sub, UITableViewDataSource, UITableViewDelegate {
    private let tbl = UITableView(frame: .zero, style: .plain)
    private let eml = UILabel()
    private var fle: [DFil] = []
    private var aut: [DFil] = []
    private var rcv = Set<URL>()
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Saved"
        tbl.backgroundColor = .clear; tbl.separatorStyle = .none
        tbl.delaysContentTouches = false
        tbl.dataSource = self; tbl.delegate = self
        tbl.register(FCel.self, forCellReuseIdentifier: "c")
        tbl.rowHeight = UITableView.automaticDimension; tbl.estimatedRowHeight = 64
        tbl.sectionHeaderHeight = 28
        tbl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tbl)
        eml.text = "Nothing saved yet"
        eml.textColor = Thm.ter; eml.font = .systemFont(ofSize: 14)
        eml.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(eml)
        let xb = UIBarButtonItem(image: sym("square.and.arrow.up.on.square.fill"), style: .plain, target: self, action: #selector(xal))
        xb.accessibilityLabel = "Export all"
        navigationItem.rightBarButtonItem = xb
        NSLayoutConstraint.activate([
            tbl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tbl.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tbl.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tbl.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            eml.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            eml.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Asv.sh.ack = true
        fle = FlMg.sh.list()
        aut = Asv.sh.list()
        rcv = Set(Asv.sh.rcv().map { $0.url })
        eml.isHidden = !(fle.isEmpty && aut.isEmpty)
        navigationItem.rightBarButtonItem?.isEnabled = eml.isHidden
        tbl.reloadData()
    }
    @objc private func xal() {
        Hpt.tap()
        let l = (fle + aut).map { $0.url }
        guard !l.isEmpty else { return }
        navigationItem.rightBarButtonItem?.isEnabled = false
        FlMg.sh.all(l) { [weak self] u in
            self?.navigationItem.rightBarButtonItem?.isEnabled = true
            if let u = u { FlMg.sh.shre(u) }
        }
    }
    private func lst(_ s: Int) -> [DFil] { s == 0 ? aut : fle }
    func numberOfSections(in t: UITableView) -> Int { 2 }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { lst(s).count }
    func tableView(_ t: UITableView, heightForHeaderInSection s: Int) -> CGFloat { lst(s).isEmpty || (s == 1 && aut.isEmpty) ? 0 : 28 }
    func tableView(_ t: UITableView, viewForHeaderInSection s: Int) -> UIView? {
        guard !lst(s).isEmpty, !(s == 1 && aut.isEmpty) else { return nil }
        let l = UILabel()
        l.text = "   " + (s == 0 ? "AUTO-SAVES" : "DUMPS")
        l.font = .systemFont(ofSize: 11, weight: .semibold); l.textColor = Thm.ter
        return l
    }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        guard let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as? FCel else { return UITableViewCell() }
        let f = lst(ip.section)[ip.row]
        c.conf(f, ip.section == 0 && rcv.contains(f.url))
        c.osh = { [weak c] in FlMg.sh.shre(f.url, from: c?.shb) }
        return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        Hpt.tap()
        let url = lst(ip.section)[ip.row].url
        navigationController?.pushViewController(
            DpVC(ttl: url.lastPathComponent) { (FlMg.sh.prev(url), url) }, animated: true)
    }
    func tableView(_ t: UITableView, trailingSwipeActionsConfigurationForRowAt ip: IndexPath) -> UISwipeActionsConfiguration? {
        let del = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in
            guard let self = self else { return done(false) }
            let sec = ip.section
            let u = self.lst(sec)[ip.row].url
            if sec == 0 { Asv.sh.dlt(u); self.aut.remove(at: ip.row) } else { FlMg.sh.dlt(u); self.fle.remove(at: ip.row) }
            t.reloadData()
            self.eml.isHidden = !(self.fle.isEmpty && self.aut.isEmpty)
            self.navigationItem.rightBarButtonItem?.isEnabled = self.eml.isHidden
            Hpt.tap(.medium)
            done(true)
        }
        del.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [del])
    }
}
