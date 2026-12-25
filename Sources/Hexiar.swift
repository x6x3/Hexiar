import UIKit
@_cdecl("hxi")
public func hxi() {
    guard saf({ NtIn.sh.ini() }) else { return }
    _ = saf { Asv.sh.ini() }
    DispatchQueue.main.async {
        _ = saf {
            OvMg.sh.beg()
            Eng.sh.beg()
            if Cfg.sh.aRec {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { _ = saf { DyRc.sh.sRec() } }
            }
        }
    }
}
