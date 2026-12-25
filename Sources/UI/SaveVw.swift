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
    func conf(_ f: DFil) {
        tLbl.text = f.url.lastPathComponent
        sLbl.text = "\(ByteCountFormatter.string(fromByteCount: f.size, countStyle: .file))  \(DateFormatter.localizedString(from: f.date, dateStyle: .medium, timeStyle: .medium))"
    }
}
final class SaveVC: Sub, UITableViewDataSource, UITableViewDelegate {
    private let tbl = UITableView(frame: .zero, style: .plain)
    private let eml = UILabel()
    private var fle: [DFil] = []
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Saved"
        tbl.backgroundColor = .clear; tbl.separatorStyle = .none
        tbl.delaysContentTouches = false
        tbl.dataSource = self; tbl.delegate = self
        tbl.register(FCel.self, forCellReuseIdentifier: "c")
        tbl.rowHeight = UITableView.automaticDimension; tbl.estimatedRowHeight = 64
        tbl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tbl)
        eml.text = "No saved dumps yet."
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
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fle = FilMg.sh.list()
        eml.isHidden = !fle.isEmpty
        tbl.reloadData()
    }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { fle.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as! FCel
        let f = fle[ip.row]
        c.conf(f)
        c.osh = { [weak c] in FilMg.sh.shre(f.url, from: c?.shb) }
        return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        Hpt.tap()
        let url = fle[ip.row].url
        navigationController?.pushViewController(
            DmpVC(title: url.lastPathComponent) { (FilMg.sh.prev(url), url) }, animated: true)
    }
    func tableView(_ t: UITableView, trailingSwipeActionsConfigurationForRowAt ip: IndexPath) -> UISwipeActionsConfiguration? {
        let del = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in
            guard let self = self else { return done(false) }
            FilMg.sh.dlt(self.fle[ip.row].url)
            self.fle.remove(at: ip.row)
            t.deleteRows(at: [ip], with: .fade)
            self.eml.isHidden = !self.fle.isEmpty
            Hpt.tap(.medium)
            done(true)
        }
        del.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [del])
    }
}
