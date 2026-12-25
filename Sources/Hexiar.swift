import UIKit
@_cdecl("hxi")
public func hxi() {
    NetIn.sh.ini()
    DispatchQueue.main.async {
        OvMgr.sh.beg()
        if Cfg.sh.aRec {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { DyRec.sh.sRec() }
        }
    }
}
