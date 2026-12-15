import Foundation

struct BaseResponse<T: Decodable>: Decodable {
    let code: Int?
    let msg: String?
    let data: T?
    let time: Double?

    var isSuccess: Bool {
        code == 0 || code == 200
    }
}

struct EmptyPayload: Decodable {}

struct LoginInfo: Codable {
    let uid: String?
    let token: String?
    let oid: String?
}

struct LoginData: Codable {
    let al: LoginInfo?
}

struct UserInfo: Codable {
    let id: String?
    let name: String?
    let no: String?
    let pn: String?
    let img: String?
    let arrear: Double?
    let useScore: Int?
}

struct AddressInfo: Codable, Hashable {
    let prov: String?
    let city: String?
    let dist: String?
    let detail: String?

    var fullAddress: String {
        [prov, city, dist, detail]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined()
    }
}

struct DeviceModelInfo: Codable, Hashable {
    let dtype: Int?
    let unit: String?
}

struct DevicePropertyInfo: Codable, Hashable {
    let status: Int?
    let time: Int64?
    let mode: Int?
    let power: Int?
}

struct DeviceInfo: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let status: Int?
    let ntype: Int?
    let btype: Int?
    let addr: AddressInfo?
    let bm: DeviceModelInfo?
    let gene: DevicePropertyInfo?

    var statusLabel: String {
        let net = status ?? 0
        let nt = ntype ?? 0
        if net == 0 {
            if nt == 3 || nt == 10 {
                return "蓝牙"
            }
            return "离线"
        }
        if let gs = gene?.status {
            if gs == 99 { return "在线" }
            if gs == 98 { return "禁用" }
            return "运行中"
        }
        return "在线"
    }

    var isRunning: Bool {
        statusLabel == "运行中" || statusLabel == "启动中"
    }

    var isWaterDevice: Bool {
        let dt = bm?.dtype ?? -1
        return dt == 5 || dt == 8
    }

    var typeDisplayName: String {
        switch bm?.dtype ?? 0 {
        case 5: return "直饮机"
        case 6: return "淋浴器"
        case 8: return "饮水机"
        case 9: return "热水主机"
        case 10: return "洗衣机"
        case 20: return "吹风机"
        default: return "智能设备"
        }
    }
}

struct MasterData: Codable {
    let account: UserInfo?
    let favos: [DeviceInfo]?
}

struct WalletInfo: Codable {
    let olCash: Double?
    let olGift: Double?
    let ofCash: Double?
    let ofGift: Double?
    let total: Double?
}

struct PayItemInfo: Codable, Identifiable, Hashable {
    let type: Int
    var id: Int { type }

    var title: String {
        switch type {
        case 21: return "支付宝免密"
        case 91: return "账户钱包"
        case 20: return "先享后付"
        case 1: return "在线支付"
        default: return "方式 \(type)"
        }
    }
}

struct DeviceShare: Codable {
    let id: String?
}

struct DeviceDetailData: Codable {
    let device: DeviceInfo?
    let wallet: WalletInfo?
    let payItems: [PayItemInfo]?
    let deviceShare: DeviceShare?
    let user: UserInfo?
}

struct BillItem: Codable, Identifiable {
    let id: String?
    let dname: String?
    let money: Double?
    let ctime: Int64?
    let status: Int?

    var safeId: String {
        id ?? "\(dname ?? "")-\(ctime ?? 0)"
    }
}
