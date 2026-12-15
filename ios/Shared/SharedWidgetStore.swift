import Foundation
import WidgetKit

public struct WidgetDeviceSlot: Codable, Identifiable, Hashable {
    public let id: String
    public let name: String
    public let status: String

    public init(id: String, name: String, status: String) {
        self.id = id
        self.name = name
        self.status = status
    }
}

public struct WidgetSnapshot: Codable {
    public let loggedIn: Bool
    public let devices: [WidgetDeviceSlot]
    public let updatedAt: Date

    public init(loggedIn: Bool, devices: [WidgetDeviceSlot], updatedAt: Date = Date()) {
        self.loggedIn = loggedIn
        self.devices = Array(devices.prefix(3))
        self.updatedAt = updatedAt
    }

    public static let empty = WidgetSnapshot(loggedIn: false, devices: [])
}

public enum SharedWidgetStore {
    public static let appGroupID = "group.com.cloudora.water05.shared"
    private static let snapshotKey = "water_widget_snapshot_v1"

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? .standard
    }

    public static func save(_ snapshot: WidgetSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: snapshotKey)
        if defaults != .standard {
            UserDefaults.standard.set(data, forKey: snapshotKey)
        }
        WidgetCenter.shared.reloadAllTimelines()
    }

    public static func load() -> WidgetSnapshot {
        if let data = defaults.data(forKey: snapshotKey),
           let decoded = try? JSONDecoder().decode(WidgetSnapshot.self, from: data) {
            return decoded
        }
        if let data = UserDefaults.standard.data(forKey: snapshotKey),
           let decoded = try? JSONDecoder().decode(WidgetSnapshot.self, from: data) {
            return decoded
        }
        return .empty
    }

    public static func clear() {
        defaults.removeObject(forKey: snapshotKey)
        UserDefaults.standard.removeObject(forKey: snapshotKey)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
