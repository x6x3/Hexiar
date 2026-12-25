import UIKit
@_cdecl("hxi")
public func hxi() {
    NtIn.sh.ini()
    Asv.sh.ini()
    DispatchQueue.main.async {
        OvMg.sh.beg()
        Eng.sh.beg()
        if Cfg.sh.aRec {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { DyRc.sh.sRec() }
        }
    }
}
