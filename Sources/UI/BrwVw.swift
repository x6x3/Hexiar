import UIKit
import UniformTypeIdentifiers
private final class BCel: UITableViewCell {
    let ico = UIImageView()
    let tLbl = UILabel()
    let sLbl = UILabel()
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear; contentView.backgroundColor = .clear
        let sel = UIView(); sel.backgroundColor = Thm.fill
        selectedBackgroundView = sel
        ico.tintColor = Thm.txt
        ico.contentMode = .scaleAspectFit
        tLbl.font = .systemFont(ofSize: 14, weight: .medium); tLbl.textColor = Thm.txt
        tLbl.lineBreakMode = .byTruncatingMiddle
        sLbl.font = .systemFont(ofSize: 11); sLbl.textColor = Thm.sec
        let t = UIStackView(arrangedSubviews: [tLbl, sLbl])
        t.axis = .vertical; t.spacing = 2
        let r = UIStackView(arrangedSubviews: [ico, t])
        r.axis = .horizontal; r.spacing = 12; r.alignment = .center
        r.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(r)
        ico.widthAnchor.constraint(equalToConstant: 24).isActive = true
        NSLayoutConstraint.activate([
            r.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            r.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            r.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 9),
            r.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -9)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
    func conf(_ i: BItm, path: Bool = false) {
        ico.image = sym(FBrw.sh.sym(i), 16)
        tLbl.text = i.name
        let sz = i.dir ? "" : ByteCountFormatter.string(fromByteCount: i.size, countStyle: .file) + "  "
        sLbl.text = path ? i.url.deletingLastPathComponent().path : sz + DateFormatter.localizedString(from: i.date, dateStyle: .short, timeStyle: .short)
        accessoryType = i.dir ? .disclosureIndicator : .none
        tintColor = Thm.ter
    }
}
class BAsk: Sub {
    func ask(_ t: String, _ txt: String = "", _ ok: String = "OK", _ f: @escaping (String) -> Void) {
        let a = UIAlertController(title: t, message: nil, preferredStyle: .alert)
        a.overrideUserInterfaceStyle = .dark
        a.addTextField { $0.text = txt; $0.autocorrectionType = .no; $0.autocapitalizationType = .none }
        a.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        a.addAction(UIAlertAction(title: ok, style: .default) { _ in
            let s = a.textFields?.first?.text ?? ""
            if !s.isEmpty { f(s) }
        })
        OvMg.sh.prst(a, sourceView: nil)
    }
    func msg(_ t: String, _ m: String?) {
        let a = UIAlertController(title: t, message: m, preferredStyle: .alert)
        a.overrideUserInterfaceStyle = .dark
        a.addAction(UIAlertAction(title: "OK", style: .default))
        OvMg.sh.prst(a, sourceView: nil)
    }
}
final class BrVC: BAsk, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate, UIDocumentPickerDelegate {
    private let dir: URL?
    private let tbl = UITableView(frame: .zero, style: .plain)
    private let sbr = UISearchBar()
    private let emp = UILabel()
    private var itms: [BItm] = []
    private var srch = false
    private var qry = 0
    init(_ d: URL?) {
        dir = d
        super.init(nibName: nil, bundle: nil)
        title = d == nil ? "Browse" : (d!.path == "/" ? "/" : d!.lastPathComponent)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad()
        tbl.backgroundColor = .clear
        tbl.separatorStyle = .none
        tbl.delaysContentTouches = false
        tbl.dataSource = self; tbl.delegate = self
        tbl.register(BCel.self, forCellReuseIdentifier: "c")
        tbl.rowHeight = UITableView.automaticDimension
        tbl.estimatedRowHeight = 56
        tbl.keyboardDismissMode = .onDrag
        tbl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tbl)
        emp.textColor = Thm.ter; emp.font = .systemFont(ofSize: 14)
        emp.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emp)
        var top = view.safeAreaLayoutGuide.topAnchor
        if dir != nil {
            sbr.searchBarStyle = .minimal
            sbr.placeholder = "Search names"
            sbr.autocapitalizationType = .none
            sbr.autocorrectionType = .no
            sbr.overrideUserInterfaceStyle = .dark
            sbr.delegate = self
            sbr.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(sbr)
            NSLayoutConstraint.activate([
                sbr.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
                sbr.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
                sbr.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4)
            ])
            top = sbr.bottomAnchor
            let add = UIBarButtonItem(image: sym("plus"), menu: UIMenu(children: [
                UIAction(title: "New File", image: sym("doc.badge.plus")) { [weak self] _ in self?.mkf(false) },
                UIAction(title: "New Folder", image: sym("folder.badge.plus")) { [weak self] _ in self?.mkf(true) },
                UIAction(title: "Import File", image: sym("square.and.arrow.down")) { [weak self] _ in self?.imp() }
            ]))
            navigationItem.rightBarButtonItem = add
        }
        NSLayoutConstraint.activate([
            tbl.topAnchor.constraint(equalTo: top),
            tbl.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tbl.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tbl.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emp.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emp.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        rld()
    }
    private func rld() {
        guard !srch else { return }
        if let d = dir { itms = FBrw.sh.list(d) } else { itms = [] }
        emp.text = dir == nil ? "" : "Empty folder"
        emp.isHidden = dir == nil || !itms.isEmpty
        tbl.reloadData()
    }
    private func mkf(_ d: Bool) {
        guard let dir = dir else { return }
        ask(d ? "New Folder" : "New File", d ? "folder" : "file.txt", "Create") { [weak self] n in
            if FBrw.sh.mk(dir, n, dir: d) { Hpt.suc() } else { self?.msg("Failed", "Could not create \(n).") }
            self?.rld()
        }
    }
    private func imp() {
        let p = UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true)
        p.delegate = self
        OvMg.sh.prst(p, sourceView: nil)
    }
    func documentPicker(_ c: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let d = dir else { return }
        var ok = 0
        for u in urls where FBrw.sh.imp(u, d) { ok += 1 }
        ok > 0 ? Hpt.suc() : Hpt.tap(.heavy)
        rld()
    }
    func searchBar(_ b: UISearchBar, textDidChange t: String) {
        qry += 1
        let id = qry
        let q = t.trimmingCharacters(in: .whitespaces)
        guard let d = dir, !q.isEmpty else { srch = false; rld(); return }
        srch = true
        DispatchQueue.global(qos: .userInitiated).async {
            let r = FBrw.sh.find(d, q)
            DispatchQueue.main.async {
                guard id == self.qry else { return }
                self.itms = r
                self.emp.text = "No matches"
                self.emp.isHidden = !r.isEmpty
                self.tbl.reloadData()
            }
        }
    }
    func searchBarSearchButtonClicked(_ b: UISearchBar) { b.resignFirstResponder() }
    private func rem(_ i: BItm) {
        let a = UIAlertController(title: "Delete \(i.name)?", message: "This cannot be undone.", preferredStyle: .alert)
        a.overrideUserInterfaceStyle = .dark
        a.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        a.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            if FBrw.sh.del(i.url) { Hpt.suc() } else { self?.msg("Failed", "Could not delete \(i.name).") }
            if self?.srch == true { self?.itms.removeAll { $0.url == i.url }; self?.tbl.reloadData() } else { self?.rld() }
        })
        OvMg.sh.prst(a, sourceView: nil)
    }
    func tableView(_ t: UITableView, numberOfRowsInSection s: Int) -> Int { dir == nil ? FBrw.sh.rts().count : itms.count }
    func tableView(_ t: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        guard let c = t.dequeueReusableCell(withIdentifier: "c", for: ip) as? BCel else { return UITableViewCell() }
        if dir == nil {
            let r = FBrw.sh.rts()[ip.row]
            c.ico.image = sym(r.1, 16)
            c.tLbl.text = r.0
            c.sLbl.text = r.2.path
            c.accessoryType = .disclosureIndicator
            c.tintColor = Thm.ter
        } else {
            c.conf(itms[ip.row], path: srch)
        }
        return c
    }
    func tableView(_ t: UITableView, didSelectRowAt ip: IndexPath) {
        t.deselectRow(at: ip, animated: true)
        Hpt.tap()
        sbr.resignFirstResponder()
        if dir == nil { navigationController?.pushViewController(BrVC(FBrw.sh.rts()[ip.row].2), animated: true); return }
        let i = itms[ip.row]
        navigationController?.pushViewController(i.dir ? BrVC(i.url) : PrVC(i.url), animated: true)
    }
    func tableView(_ t: UITableView, trailingSwipeActionsConfigurationForRowAt ip: IndexPath) -> UISwipeActionsConfiguration? {
        guard dir != nil else { return nil }
        let i = itms[ip.row]
        let d = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in self?.rem(i); done(true) }
        d.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [d])
    }
    func tableView(_ t: UITableView, contextMenuConfigurationForRowAt ip: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        guard dir != nil else { return nil }
        let i = itms[ip.row]
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in
            UIMenu(children: [
                UIAction(title: "Info", image: UIImage(systemName: "info.circle")) { [weak self] _ in self?.msg(i.name, FBrw.sh.info(i.url)) },
                UIAction(title: "Rename", image: UIImage(systemName: "pencil")) { [weak self] _ in
                    self?.ask("Rename", i.name, "Rename") { n in
                        if !FBrw.sh.mv(i.url, n) { self?.msg("Failed", "Could not rename.") }
                        self?.rld()
                    }
                },
                UIAction(title: "Share", image: UIImage(systemName: "square.and.arrow.up")) { _ in FlMg.sh.shre(i.url, from: t.cellForRow(at: ip)) },
                UIAction(title: "Copy Path", image: UIImage(systemName: "doc.on.doc")) { _ in UIPasteboard.general.string = i.url.path },
                UIAction(title: "Delete", image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in self?.rem(i) }
            ])
        }
    }
}
final class PrVC: BAsk, UIScrollViewDelegate {
    private let url: URL
    private let tv = UITextView()
    private let scr = UIScrollView()
    private let iv = UIImageView()
    private var edit = false
    init(_ u: URL) {
        url = u
        super.init(nibName: nil, bundle: nil)
        title = u.lastPathComponent
    }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad()
        tv.backgroundColor = .clear
        tv.textColor = Thm.txt
        tv.font = Thm.mono
        tv.isEditable = false
        tv.autocorrectionType = .no
        tv.autocapitalizationType = .none
        tv.keyboardDismissMode = .onDrag
        tv.textContainerInset = UIEdgeInsets(top: 12, left: 8, bottom: 12, right: 8)
        scr.delegate = self
        scr.minimumZoomScale = 1; scr.maximumZoomScale = 6
        iv.contentMode = .scaleAspectFit
        for v in [tv, scr] as [UIView] {
            v.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(v)
            NSLayoutConstraint.activate([
                v.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 4),
                v.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -4),
                v.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
                v.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4)
            ])
        }
        iv.translatesAutoresizingMaskIntoConstraints = false
        scr.addSubview(iv)
        NSLayoutConstraint.activate([
            iv.topAnchor.constraint(equalTo: scr.contentLayoutGuide.topAnchor),
            iv.bottomAnchor.constraint(equalTo: scr.contentLayoutGuide.bottomAnchor),
            iv.leadingAnchor.constraint(equalTo: scr.contentLayoutGuide.leadingAnchor),
            iv.trailingAnchor.constraint(equalTo: scr.contentLayoutGuide.trailingAnchor),
            iv.widthAnchor.constraint(equalTo: scr.frameLayoutGuide.widthAnchor),
            iv.heightAnchor.constraint(equalTo: scr.frameLayoutGuide.heightAnchor)
        ])
        load(false)
    }
    func viewForZooming(in s: UIScrollView) -> UIView? { iv }
    private func load(_ e: Bool) {
        let u = url
        DispatchQueue.global(qos: .userInitiated).async {
            let p = FBrw.sh.prev(u, edit: e)
            DispatchQueue.main.async {
                switch p {
                case .img(let i): self.iv.image = i; self.scr.isHidden = false; self.tv.isHidden = true
                case .text(let s): self.tv.text = s; self.tv.isHidden = false; self.scr.isHidden = true
                }
                self.bar()
            }
        }
    }
    private func bar() {
        var it = [UIBarButtonItem(image: sym("square.and.arrow.up"), style: .plain, target: self, action: #selector(shr))]
        if FBrw.sh.edt(url) {
            it.append(edit
                ? UIBarButtonItem(image: sym("checkmark"), style: .plain, target: self, action: #selector(sav))
                : UIBarButtonItem(image: sym("pencil"), style: .plain, target: self, action: #selector(edt)))
        }
        it.append(UIBarButtonItem(image: sym("info.circle"), style: .plain, target: self, action: #selector(inf)))
        navigationItem.rightBarButtonItems = it
    }
    @objc private func shr() { Hpt.tap(); FlMg.sh.shre(url) }
    @objc private func inf() { Hpt.tap(); msg(url.lastPathComponent, FBrw.sh.info(url)) }
    @objc private func edt() {
        Hpt.tap()
        edit = true
        tv.isEditable = true
        load(true)
        tv.becomeFirstResponder()
    }
    @objc private func sav() {
        view.endEditing(true)
        if FBrw.sh.wrt(url, tv.text) {
            Hpt.suc()
            edit = false
            tv.isEditable = false
            load(false)
        } else {
            Hpt.tap(.heavy)
            msg("Save failed", "Content is invalid or file is not writable.")
        }
    }
}
