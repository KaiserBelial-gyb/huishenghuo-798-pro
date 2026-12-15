import SwiftUI
import WidgetKit

struct WaterWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

struct WaterWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> WaterWidgetEntry {
        WaterWidgetEntry(
            date: Date(),
            snapshot: WidgetSnapshot(
                loggedIn: true,
                devices: [
                    WidgetDeviceSlot(id: "demo-1", name: "3楼热水左", status: "在线"),
                    WidgetDeviceSlot(id: "demo-2", name: "3楼热水右", status: "在线"),
                    WidgetDeviceSlot(id: "demo-3", name: "3楼冷水", status: "在线")
                ]
            )
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (WaterWidgetEntry) -> Void) {
        let snap = SharedWidgetStore.load()
        if context.isPreview && snap.devices.isEmpty {
            completion(placeholder(in: context))
        } else {
            completion(WaterWidgetEntry(date: Date(), snapshot: snap))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WaterWidgetEntry>) -> Void) {
        let entry = WaterWidgetEntry(date: Date(), snapshot: SharedWidgetStore.load())
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

// MARK: - 4x2 Widget (Scan + 3 Favorite Devices)

struct HuiShengHuo4x2Widget: Widget {
    let kind: String = "HuiShengHuo4x2Widget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WaterWidgetProvider()) { entry in
            Widget4x2View(entry: entry)
                .widgetAdaptivePadding()
                .widgetGlassBackground()
        }
        .configurationDisplayName("惠生活798 Pro · 4×2 卡片")
        .description("扫一扫 + 三个常用饮水设备一键直达")
        .supportedFamilies([.systemMedium])
    }
}

private struct Widget4x2View: View {
    let entry: WaterWidgetEntry

    private func slot(_ index: Int) -> WidgetDeviceSlot? {
        guard index < entry.snapshot.devices.count else { return nil }
        return entry.snapshot.devices[index]
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                scanTile
                deviceTile(slot: slot(0), index: 0)
            }
            HStack(spacing: 8) {
                deviceTile(slot: slot(1), index: 1)
                deviceTile(slot: slot(2), index: 2)
            }
        }
    }

    private var scanTile: some View {
        Link(destination: URL(string: "huishenghuo798://scan")!) {
            HStack(spacing: 7) {
                Image(systemName: "qrcode.viewfinder")
                    .font(.system(size: 19, weight: .bold))
                Text("扫一扫")
                    .font(.system(size: 15.5, weight: .bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 22 / 255, green: 112 / 255, blue: 240 / 255),
                                Color(red: 14 / 255, green: 165 / 255, blue: 233 / 255)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.42), lineWidth: 0.9)
            )
        }
    }

    private func deviceTile(slot: WidgetDeviceSlot?, index: Int) -> some View {
        let dest = widgetDestination(for: slot)
        return Link(destination: dest) {
            VStack(alignment: .leading, spacing: 3) {
                Text(slot?.name ?? emptyTitle(index: index))
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundStyle(Color(red: 16 / 255, green: 43 / 255, blue: 75 / 255))
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)

                Spacer(minLength: 0)

                if let slot {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(widgetStatusColor(slot.status))
                            .frame(width: 6, height: 6)
                        Text("\(slot.status) ›")
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundStyle(widgetStatusColor(slot.status))
                    }
                } else {
                    Text(emptySub(index: index))
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(Color(red: 93 / 255, green: 116 / 255, blue: 144 / 255))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(.horizontal, 11)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.82))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.95), lineWidth: 0.9)
            )
        }
    }

    private func emptyTitle(index: Int) -> String {
        if !entry.snapshot.loggedIn && index == 0 {
            return "点击登录同步"
        }
        return "待收藏设备"
    }

    private func emptySub(index: Int) -> String {
        if !entry.snapshot.loggedIn && index == 0 {
            return "打开应用 ›"
        }
        return "去添加 ›"
    }
}

// MARK: - 4x1 Style Widget (3 Favorite Devices Only)

struct HuiShengHuo4x1Widget: Widget {
    let kind: String = "HuiShengHuo4x1Widget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WaterWidgetProvider()) { entry in
            WidgetThreeDevicesView(entry: entry)
                .widgetAdaptivePadding()
                .widgetGlassBackground()
        }
        .configurationDisplayName("惠生活798 Pro · 常用设备")
        .description("仅展示三个常用饮水设备")
        .supportedFamilies([.systemMedium, .systemSmall])
    }
}

private struct WidgetThreeDevicesView: View {
    @Environment(\.widgetFamily) private var family
    let entry: WaterWidgetEntry

    private func slot(_ index: Int) -> WidgetDeviceSlot? {
        guard index < entry.snapshot.devices.count else { return nil }
        return entry.snapshot.devices[index]
    }

    var body: some View {
        if family == .systemSmall {
            VStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { idx in
                    compactRow(slot: slot(idx), index: idx)
                }
            }
        } else {
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { idx in
                    columnTile(slot: slot(idx), index: idx)
                }
            }
        }
    }

    private func columnTile(slot: WidgetDeviceSlot?, index: Int) -> some View {
        Link(destination: widgetDestination(for: slot)) {
            VStack(alignment: .center, spacing: 6) {
                ZStack {
                    Circle()
                        .fill(Color(red: 24 / 255, green: 112 / 255, blue: 236 / 255).opacity(0.12))
                        .frame(width: 34, height: 34)
                    Image(systemName: "drop.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color(red: 24 / 255, green: 112 / 255, blue: 236 / 255))
                }

                Text(slot?.name ?? (index == 0 && !entry.snapshot.loggedIn ? "点击同步" : "待收藏"))
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color(red: 16 / 255, green: 43 / 255, blue: 75 / 255))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)

                if let slot {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(widgetStatusColor(slot.status))
                            .frame(width: 5.5, height: 5.5)
                        Text(slot.status)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(widgetStatusColor(slot.status))
                    }
                } else {
                    Text(index == 0 && !entry.snapshot.loggedIn ? "打开应用" : "去添加")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color(red: 93 / 255, green: 116 / 255, blue: 144 / 255))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.84))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.95), lineWidth: 0.9)
            )
        }
    }

    private func compactRow(slot: WidgetDeviceSlot?, index: Int) -> some View {
        Link(destination: widgetDestination(for: slot)) {
            HStack(spacing: 6) {
                Circle()
                    .fill(slot.map { widgetStatusColor($0.status) } ?? Color.gray.opacity(0.45))
                    .frame(width: 6, height: 6)
                Text(slot?.name ?? (index == 0 && !entry.snapshot.loggedIn ? "点击同步" : "待收藏"))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color(red: 16 / 255, green: 43 / 255, blue: 75 / 255))
                    .lineLimit(1)
                Spacer(minLength: 2)
                Image(systemName: "chevron.right")
                    .font(.system(size: 9.5, weight: .bold))
                    .foregroundStyle(Color(red: 93 / 255, green: 116 / 255, blue: 144 / 255))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 9)
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(Color.white.opacity(0.84))
            )
        }
    }
}

// MARK: - Helpers

private func widgetDestination(for slot: WidgetDeviceSlot?) -> URL {
    guard let id = slot?.id,
          let encoded = id.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
          let url = URL(string: "huishenghuo798://device?id=\(encoded)") else {
        return URL(string: "huishenghuo798://home")!
    }
    return url
}

private func widgetStatusColor(_ status: String) -> Color {
    switch status {
    case "在线":
        return Color(red: 4 / 255, green: 135 / 255, blue: 94 / 255)
    case "蓝牙":
        return Color(red: 21 / 255, green: 101 / 255, blue: 200 / 255)
    case "运行中", "启动中":
        return Color(red: 199 / 255, green: 102 / 255, blue: 0 / 255)
    case "禁用":
        return Color(red: 196 / 255, green: 55 / 255, blue: 61 / 255)
    default:
        return Color(red: 107 / 255, green: 127 / 255, blue: 150 / 255)
    }
}

private struct WidgetGlassBackdrop: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(red: 226 / 255, green: 241 / 255, blue: 255 / 255),
                Color(red: 242 / 255, green: 249 / 255, blue: 255 / 255)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private extension View {
    @ViewBuilder
    func widgetAdaptivePadding() -> some View {
        if #available(iOSApplicationExtension 17.0, *) {
            self
        } else {
            self.padding(10)
        }
    }

    @ViewBuilder
    func widgetGlassBackground() -> some View {
        if #available(iOSApplicationExtension 17.0, *) {
            self.containerBackground(for: .widget) {
                WidgetGlassBackdrop()
            }
        } else {
            self.background(WidgetGlassBackdrop())
        }
    }
}

@main
struct HuiShengHuoWidgetBundle: WidgetBundle {
    var body: some Widget {
        HuiShengHuo4x2Widget()
        HuiShengHuo4x1Widget()
    }
}
