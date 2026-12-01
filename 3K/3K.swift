import AppKit
import SwiftUI
import Combine

private let periods = [1, 2, 3, 5, 10, 15, 30, 60]


private let defaults = UserDefaults.standard
private let backgrounds = ["#FBE4EE","#F4C9DC","#E3DDF7","#DDEAF9","#E0EFE6","#F5F0E6","#242429"]
private let digits = ["#3975C6","#244BCE","#244B8F","#6486A5","#4BA3C7","#258B9B","#9966CC","#7064C7","#88738F","#763F92","#AE79B5","#55418C","#329B82","#258D67","#748D78","#788343","#227A78","#365E46","#DB6595","#B76E85","#A83D75","#896B55","#555963","#222222"]
private func normalized(_ text: String) -> String? {
    let t = text.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    let h = t.hasPrefix("#") ? String(t.dropFirst()) : t
    guard h.count == 6, UInt32(h, radix: 16) != nil, h.allSatisfy({ "0123456789ABCDEF".contains($0) }) else { return nil }
    return "#" + h
}
private func color(_ hex: String) -> Color {
    let n = UInt32(normalized(hex)?.dropFirst() ?? "3975C6", radix: 16) ?? 0x3975C6
    return Color(red: Double((n >> 16) & 255)/255, green: Double((n >> 8) & 255)/255, blue: Double(n & 255)/255)
}
private func lightBackground(_ hex: String) -> Bool {
    let n = UInt32(normalized(hex)?.dropFirst() ?? "FBE4EE", radix: 16) ?? 0xFBE4EE
    return (0.299*Double((n >> 16)&255)+0.587*Double((n >> 8)&255)+0.114*Double(n&255)) > 128
}
struct ColorPreset: Codable, Identifiable {
    var id = UUID()
    var name: String
    var bg: String
    var fg: String
}
private let builtInPresets = [
    ColorPreset(id: UUID(uuidString: "00000000-0000-4000-8000-000000000001")!, name: "浅色", bg: "#FBE4EE", fg: "#3975C6"),
    ColorPreset(id: UUID(uuidString: "00000000-0000-4000-8000-000000000002")!, name: "深色", bg: "#242429", fg: "#98FF98")
]
final class Settings: ObservableObject {
    var allPresets: [ColorPreset] { builtInPresets + presets }
    func reserved(_ name: String) -> Bool { builtInPresets.contains { $0.name == name } }
    func renamePreset(_ id: UUID, to raw: String) {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, !reserved(name), !presets.contains(where: { $0.id != id && $0.name == name }), let i = presets.firstIndex(where: { $0.id == id }) else { return }
        presets[i].name = name
    }
    @Published var presets: [ColorPreset] = [] {
        didSet { if let data = try? JSONEncoder().encode(presets) { defaults.set(data, forKey: "colorPresets") } }
    }
    func apply(_ preset: ColorPreset) { bg = preset.bg; fg = preset.fg }
    func savePreset(_ name: String) {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, !reserved(name) else { return }
        if let i = presets.firstIndex(where: { $0.name == name }) {
            presets[i].bg = bg; presets[i].fg = fg
        } else { presets.append(ColorPreset(name: name, bg: bg, fg: fg)) }
    }

    @Published var small: Int { didSet { defaults.set(small, forKey: "small") } }
    @Published var large: Int { didSet { defaults.set(large, forKey: "large") } }
    @Published var smallFont: Double { didSet { defaults.set(smallFont, forKey: "smallFont") } }
    @Published var largeFont: Double { didSet { defaults.set(largeFont, forKey: "largeFont") } }
    @Published var opacity: Double { didSet { defaults.set(opacity, forKey: "opacity") } }
    @Published var pinned: Bool { didSet { defaults.set(pinned, forKey: "pinned") } }
    @Published var through: Bool { didSet { defaults.set(through, forKey: "through") } }
    @Published var smallSound: Bool { didSet { defaults.set(smallSound, forKey: "smallSound") } }
    @Published var largeSound: Bool { didSet { defaults.set(largeSound, forKey: "largeSound") } }
    @Published var smallEarly: Bool { didSet { defaults.set(smallEarly, forKey: "smallEarly") } }
    @Published var largeEarly: Bool { didSet { defaults.set(largeEarly, forKey: "largeEarly") } }
    @Published var smallClose: Bool { didSet { defaults.set(smallClose, forKey: "smallClose") } }
    @Published var largeClose: Bool { didSet { defaults.set(largeClose, forKey: "largeClose") } }
    @Published var earlySound: String { didSet { defaults.set(earlySound, forKey: "earlySound") } }
    @Published var closeSound: String { didSet { defaults.set(closeSound, forKey: "closeSound") } }
    @Published var volume: Double { didSet { defaults.set(volume, forKey: "volume") } }
    @Published var bg: String { didSet { defaults.set(bg, forKey: "bg") } }
    @Published var fg: String { didSet { defaults.set(fg, forKey: "fg") } }
    @Published var radius: Double { didSet { defaults.set(radius, forKey: "radius") } }
    @Published var smallPie: Bool { didSet { defaults.set(smallPie, forKey: "smallPie") } }
    @Published var largePie: Bool { didSet { defaults.set(largePie, forKey: "largePie") } }
    init() {
        defaults.register(defaults: ["small": 1, "large": 3, "smallFont": 32.0, "largeFont": 67.0, "opacity": 0.85, "through": false, "pinned": true, "smallSound": false, "largeSound": true, "smallEarly": true, "largeEarly": true, "smallClose": true, "largeClose": true, "earlySound": "Tink", "closeSound": "Glass", "volume": 0.6, "bg": "#242429", "fg": "#98FF98", "radius": 6.0, "pie": true])
        small = defaults.integer(forKey: "small")
        large = defaults.integer(forKey: "large")
        smallFont = defaults.double(forKey: "smallFont")
        largeFont = defaults.double(forKey: "largeFont")
        opacity = defaults.double(forKey: "opacity")
        through = defaults.bool(forKey: "through")
        pinned = defaults.bool(forKey: "pinned")
        smallSound = defaults.bool(forKey: "smallSound")
        largeSound = defaults.bool(forKey: "largeSound")
        smallEarly = defaults.bool(forKey: "smallEarly")
        largeEarly = defaults.bool(forKey: "largeEarly")
        smallClose = defaults.bool(forKey: "smallClose")
        largeClose = defaults.bool(forKey: "largeClose")
        earlySound = defaults.string(forKey: "earlySound") ?? "Tink"
        closeSound = defaults.string(forKey: "closeSound") ?? "Glass"
        volume = defaults.double(forKey: "volume")
        bg = defaults.string(forKey: "bg") ?? "#242429"
        fg = defaults.string(forKey: "fg") ?? "#98FF98"
        radius = defaults.double(forKey: "radius")
        smallPie = (defaults.object(forKey: "smallPie") as? Bool) ?? defaults.bool(forKey: "pie")
        largePie = (defaults.object(forKey: "largePie") as? Bool) ?? defaults.bool(forKey: "pie")
        if let data = defaults.data(forKey: "colorPresets"), let saved = try? JSONDecoder().decode([ColorPreset].self, from: data) {
            presets = saved.filter { p in
                !(p.name == "浅色 Timer" && p.bg == "#FBE4EE" && p.fg == "#3975C6") &&
                !(p.name == "深色 Timer" && p.bg == "#242429" && p.fg == "#98FF98")
            }.map { p in
                var item = p
                if builtInPresets.contains(where: { $0.name == item.name }) { item.name += "（自定义）" }
                return item
            }
        }
        if !periods.contains(small) { small = 1 }; if !periods.contains(large) { large = 3 }
        smallFont = min(48, max(16, smallFont)); largeFont = min(80, max(40, largeFont))
        opacity = min(1, max(0.2, opacity)); radius = min(16, max(0, radius))
    }
}

struct CandleTime {
    let seconds: Int
    let fraction: Double
    let boundary: TimeInterval
    init(_ date: Date, minutes: Int) {
        let cal = Calendar.current
        let hour = cal.dateInterval(of: .hour, for: date)?.start ?? date
        let length = Double(minutes * 60)
        let elapsed = max(0, date.timeIntervalSince(hour))
        let remainder = elapsed.truncatingRemainder(dividingBy: length)
        let remaining = length - remainder
        seconds = Int(ceil(remaining))
        fraction = remaining / length
        boundary = date.timeIntervalSince1970 + remaining
    }
    var text: String { String(format: "%02d:%02d", seconds / 60, seconds % 60) }

}

final class Clock: ObservableObject {
    @Published var now = Date()
    private var timer: Timer?
    private let settings: Settings
    private var previous: [Int: (Int, TimeInterval)] = [:]
    private var lastEarly: [Int: TimeInterval] = [:]
    private var lastPlayed: [String: TimeInterval] = [:]
    private var sound: NSSound?
    init(_ settings: Settings) {
        self.settings = settings
        let t = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in self?.tick() }
        t.tolerance = 0.02
        RunLoop.main.add(t, forMode: .common); timer = t
        tick()
    }
    deinit { timer?.invalidate() }
    func play(_ name: String) {
        sound?.stop()
        if let s = NSSound(contentsOfFile: "/System/Library/Sounds/\(name).aiff", byReference: true) ?? NSSound(named: NSSound.Name(name)) { sound = s; s.volume = Float(settings.volume); s.play() }
        else if settings.volume > 0 { NSSound.beep() }
    }
    func tick() {
        let date = Date(); let stamp = date.timeIntervalSince1970
        let delta = date.timeIntervalSince(now); now = date
        var early: TimeInterval?; var close: TimeInterval?
        for (id, period, enabled, warn, end) in [(0,settings.small,settings.smallSound,settings.smallEarly,settings.smallClose),(1,settings.large,settings.largeSound,settings.largeEarly,settings.largeClose)] {
            let t = CandleTime(date, minutes: period); let boundary = t.boundary.rounded()
            if let old = previous[id], old.0 == period, delta >= 0, delta < 3, old.1 != boundary, stamp >= old.1, stamp-old.1 < 2, enabled, end { close = old.1 }
            if previous[id]?.0 != period { lastEarly[id] = nil }
            if t.seconds <= 10 && lastEarly[id] != boundary {
                lastEarly[id] = boundary
                if enabled && warn { early = boundary }
            }
            previous[id] = (period,boundary)
        }
        if let b = close, lastPlayed["close"] != b { lastPlayed["close"] = b; play(settings.closeSound) }
        else if let b = early, lastPlayed["early"] != b { lastPlayed["early"] = b; play(settings.earlySound) }
    }
}

struct Pie: Shape {
    var fraction: Double
    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX,y: rect.midY); let r = min(rect.width,rect.height)/2
        var p = Path(); p.move(to:c); p.addArc(center:c,radius:r,startAngle:.degrees(-90),endAngle:.degrees(-90+360*min(1,max(0,fraction))),clockwise:false); p.closeSubpath(); return p
    }
}
struct PeriodView: View {
    let time: CandleTime
    @Binding var period: Int
    @Binding var enabled: Bool
    let font: CGFloat
    let isSmall: Bool
    @ObservedObject var settings: Settings
    let openSettings: () -> Void
    let hide: () -> Void
    var red: Bool { time.seconds <= 10 }
    var amber: Bool { !red && time.seconds <= 30 }
    var ink: Color { red ? .white : amber ? .black : color(settings.fg) }
    var muted: Color { red ? .white.opacity(0.85) : amber ? .black.opacity(0.8) : lightBackground(settings.bg) ? color("#817688") : .white.opacity(0.8) }
    func control(_ symbol: String, _ tint: Color, _ hint: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: symbol).font(.system(size:10,weight:.regular)).foregroundColor(tint).frame(width:18,height:22).contentShape(Rectangle()) }.buttonStyle(.plain).help(hint)
    }
    var body: some View {
        VStack(spacing:0) {
            ZStack {
                HStack(spacing:2) {
                    control(enabled ? "speaker.wave.2" : "speaker.slash", enabled ? ink : muted.opacity(0.7), "声音开关") { enabled.toggle() }
                    if isSmall { control("gearshape",muted,"设置",openSettings); control("minus",muted,"隐藏",hide); control(settings.pinned ? "pin" : "pin.slash", settings.pinned ? ink : muted.opacity(0.7), settings.pinned ? "取消置顶" : "开启置顶") { settings.pinned.toggle() } }
                    Spacer()
                    if isSmall ? settings.smallPie : settings.largePie {
                        ZStack { Circle().fill(ink.opacity(0.15)); Pie(fraction:time.fraction).fill(ink) }.frame(width:20,height:20)
                    }
                }
                Menu {
                    ForEach(periods,id: \.self) { p in Button { period = p } label: { if p == period { Label("\(p)分钟",systemImage:"checkmark") } else { Text("\(p)分钟") } } }
                } label: {
                    Text("\(period)m").font(.system(size:12)).foregroundColor(muted).overlay(alignment:.trailing) { Path { p in p.move(to: .zero); p.addLine(to: CGPoint(x:6,y:0)); p.addLine(to: CGPoint(x:3,y:4)); p.closeSubpath() }.fill(color("#817688")).frame(width:6,height:4).offset(x:9) }.padding(.horizontal,12)
                }.menuStyle(BorderlessButtonMenuStyle()).menuIndicator(.hidden).fixedSize()
            }.frame(height:24)
            Text(time.text).font(.system(size:font,weight:.medium,design:.default)).monospacedDigit().foregroundColor(ink).lineLimit(1).minimumScaleFactor(0.25).frame(maxWidth:.infinity,maxHeight:.infinity)
        }.padding(.horizontal,8).padding(.vertical,3).background(red ? color("#DF354C") : amber ? color("#FFE066") : color(settings.bg))
    }
}
struct TimerView: View {
    @ObservedObject var settings: Settings
    @ObservedObject var clock: Clock
    let openSettings: () -> Void
    let hide: () -> Void
    var body: some View {
        GeometryReader { geo in
            let ratio = (settings.smallFont+30)/(settings.smallFont+settings.largeFont+60)
            VStack(spacing:0) {
                PeriodView(time:CandleTime(clock.now,minutes:settings.small),period:$settings.small,enabled:$settings.smallSound,font:CGFloat(settings.smallFont),isSmall:true,settings:settings,openSettings:openSettings,hide:hide).frame(height:geo.size.height*CGFloat(ratio))
                PeriodView(time:CandleTime(clock.now,minutes:settings.large),period:$settings.large,enabled:$settings.largeSound,font:CGFloat(settings.largeFont),isSmall:false,settings:settings,openSettings:openSettings,hide:hide).frame(maxHeight:.infinity)
            }
        }.clipShape(RoundedRectangle(cornerRadius:CGFloat(settings.radius)))
    }
}
struct Palette: View {
    @Binding var value: String
    let choices: [String]
    let original: String
    @State private var draft = ""
    var body: some View {
        VStack(alignment:.leading,spacing:4) {
            ForEach(0..<((choices.count+11)/12),id: \.self) { row in
                HStack(spacing:4) {
                    ForEach(Array(choices.dropFirst(row*12).prefix(12)),id: \.self) { c in
                        Button { value=c; draft=c } label: { RoundedRectangle(cornerRadius:3).fill(color(c)).overlay(RoundedRectangle(cornerRadius:3).strokeBorder(Color.gray.opacity(0.4))).overlay { if value == c { Image(systemName:"checkmark").font(.system(size:9,weight:.bold)).foregroundColor(lightBackground(c) ? .black : .white) } }.frame(width:18,height:18) }.buttonStyle(.plain).help(c)
                    }
                }
            }
            HStack(spacing:6) {
                RoundedRectangle(cornerRadius:3).fill(color(value)).frame(width:18,height:18)
                TextField("#RRGGBB",text:$draft).textFieldStyle(.roundedBorder).frame(width:100).onChange(of:draft) { v in if let h=normalized(v) { value=h } }.onSubmit { draft=value }
                Button { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(draft, forType: .string) } label: { Image(systemName:"doc.on.doc") }.buttonStyle(.plain).help("复制颜色代码")
                Button { if let text = NSPasteboard.general.string(forType: .string), let h = normalized(text) { draft = h; value = h } } label: { Image(systemName:"doc.on.clipboard") }.buttonStyle(.plain).help("粘贴颜色代码")
                Button { value=original; draft=original } label: { Image(systemName:"arrow.counterclockwise") }.buttonStyle(.plain).help("恢复默认")
                if normalized(draft) == nil { Text("无效 HEX").font(.caption).foregroundColor(.red) }
                Spacer()
            }
        }.onAppear { draft=value }.onChange(of:value) { v in if normalized(draft) != v { draft = v } }
    }
}
struct PreferencesView: View {
    @ObservedObject var settings: Settings
    let clock: Clock
    @State private var presetName = ""
    @State private var selectedPreset: UUID? = nil
    @State private var confirmOverwrite = false
    @State private var confirmDelete = false
    private var cleanName: String { presetName.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var customSelected: Bool { settings.presets.contains { $0.id == selectedPreset } }
    private var validName: Bool { !cleanName.isEmpty && !settings.reserved(cleanName) }
    private let sounds = ["Tink","Glass","Ping","Pop","Purr","Funk","Submarine","Hero","Basso","Blow","Bottle","Frog","Morse","Sosumi"]
    func slider(_ label:String,_ value:Binding<Double>,_ range:ClosedRange<Double>,percent:Bool=false) -> some View {
        HStack(spacing:6) { Text(label).frame(width:90,alignment:.leading); Slider(value:value,in:range,step:percent ? 0.01 : 1); Text(percent ? "\(Int((value.wrappedValue*100).rounded()))%" : "\(Int(value.wrappedValue)) pt").monospacedDigit().frame(width:45,alignment:.trailing) }
    }
    func soundRow(_ label:String,_ value:Binding<String>) -> some View {
        HStack { Text(label); Spacer(); Picker("",selection:value) { ForEach(sounds,id: \.self) { Text($0).tag($0) } }.labelsHidden().frame(width:100); Button("试听") { clock.play(value.wrappedValue) } }
    }
    var body: some View {
        ScrollView {
        VStack(alignment:.leading,spacing:8) {
            Text("外观设置").font(.system(size:13,weight:.semibold))
            Text("配色方案")
            HStack(spacing:6) {
                Picker("", selection: $selectedPreset) {
                    Text("选择方案…").tag(UUID?.none)
                    ForEach(settings.allPresets) { p in Text(p.name).tag(Optional(p.id)) }
                }.labelsHidden().onChange(of: selectedPreset) { id in
                    if let p = settings.allPresets.first(where: { $0.id == id }) { settings.apply(p); presetName = settings.reserved(p.name) ? "" : p.name }
                }
                Button("应用") { if let p = settings.allPresets.first(where: { $0.id == selectedPreset }) { settings.apply(p) } }.disabled(selectedPreset == nil)
                Button("删除") { confirmDelete = true }.disabled(!customSelected)
            }
            Text("保存自定义方案")
            HStack(spacing:6) {
                TextField("方案名称", text: $presetName)
                Button("保存当前配色") {
                    let name = presetName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if settings.presets.contains(where: { $0.name == name }) { confirmOverwrite = true }
                    else { settings.savePreset(name); selectedPreset = settings.presets.first(where: { $0.name == name })?.id }
                }.disabled(!validName)
                Button("重命名") { if let id = selectedPreset { settings.renamePreset(id, to: cleanName) } }.disabled(!customSelected || !validName || settings.presets.contains(where: { $0.id != selectedPreset && $0.name == cleanName }))
            }
            Divider()
            Text("背景颜色"); Palette(value:$settings.bg,choices:backgrounds,original:"#FBE4EE")
            Text("数字颜色"); Palette(value:$settings.fg,choices:digits,original:"#3975C6")
            slider("窗口不透明度",$settings.opacity,0.2...1,percent:true)
            slider("副周期字号",$settings.smallFont,16...48)
            slider("主周期字号",$settings.largeFont,40...80)
            slider("窗口圆角",$settings.radius,0...16)
            Divider()
            Text("声音").font(.system(size:13,weight:.semibold))
            soundRow("提前10秒",$settings.earlySound); soundRow("归零报时",$settings.closeSound)
            slider("提醒音量",$settings.volume,0...1,percent:true)
            Divider()
            HStack(spacing:6) { Text("主周期声音管理").font(.system(size:13,weight:.semibold)); Toggle("提前10秒",isOn:$settings.largeEarly); Toggle("归零报时",isOn:$settings.largeClose) }.fixedSize(horizontal:true,vertical:false)
            Divider()
            HStack(spacing:6) { Text("副周期声音管理").font(.system(size:13,weight:.semibold)); Toggle("提前10秒",isOn:$settings.smallEarly); Toggle("归零报时",isOn:$settings.smallClose) }.fixedSize(horizontal:true,vertical:false)
            Divider()
            HStack(spacing:5) { Text("窗口设置").font(.system(size:13,weight:.semibold)); Toggle("主周期饼图",isOn:$settings.largePie); Toggle("副周期饼图",isOn:$settings.smallPie); Toggle("鼠标穿透",isOn:$settings.through) }.font(.system(size:11)).fixedSize(horizontal:true,vertical:false)
        }.font(.system(size:12)).padding(14)
        }.frame(width:390,height:620)
        .alert("覆盖同名方案？", isPresented: $confirmOverwrite) {
            Button("覆盖") { settings.savePreset(presetName); selectedPreset = settings.presets.first(where: { $0.name == presetName.trimmingCharacters(in: .whitespacesAndNewlines) })?.id }
            Button("取消", role: .cancel) {}
        }
        .confirmationDialog("删除所选配色方案？", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("删除", role: .destructive) { if customSelected { settings.presets.removeAll { $0.id == selectedPreset } }; selectedPreset = nil; presetName = "" }
            Button("取消", role: .cancel) {}
        }
    }
}

final class TimerHostingView: NSHostingView<TimerView> {
    override var mouseDownCanMoveWindow: Bool { true }
}

final class FloatingPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, NSMenuDelegate {
    let settings = Settings()
    lazy var clock = Clock(settings)
    var panel: FloatingPanel!
    var prefs: NSWindow?
    var status: NSStatusItem!
    var subscriptions = Set<AnyCancellable>()
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        // Standard responder-chain editing commands for accessory apps.
        let mainMenu = NSMenu()
        let editItem = NSMenuItem(); mainMenu.addItem(editItem)
        let edit = NSMenu(title: "编辑"); editItem.submenu = edit
        for (title, action, key) in [("撤销", "undo:", "z"), ("剪切", "cut:", "x"), ("复制", "copy:", "c"), ("粘贴", "paste:", "v"), ("全选", "selectAll:", "a")] {
            let item = NSMenuItem(title: title, action: NSSelectorFromString(action), keyEquivalent: key)
            item.target = nil; edit.addItem(item)
        }
        NSApp.mainMenu = mainMenu
        panel = FloatingPanel(contentRect: NSRect(x: 0, y: 0, width: 230, height: 173), styleMask: [.borderless, .resizable, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.isReleasedWhenClosed = false
        panel.isOpaque = false; panel.backgroundColor = .clear; panel.hasShadow = true
        panel.isFloatingPanel = settings.pinned; panel.level = settings.pinned ? .floating : .normal; panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.isMovableByWindowBackground = true
        panel.minSize = NSSize(width: 150, height: 130)
        panel.contentView = TimerHostingView(rootView: TimerView(settings: settings, clock: clock, openSettings: { [weak self] in self?.showPreferences() }, hide: { [weak self] in self?.panel.orderOut(nil) }))
        panel.delegate = self
        panel.center()
        if let value = UserDefaults.standard.string(forKey: "windowFrame") {
            let frame = NSRectFromString(value)
            if frame.width >= 150 && frame.height >= 130 && NSScreen.screens.contains(where: { $0.visibleFrame.intersection(frame).width >= 50 && $0.visibleFrame.intersection(frame).height >= 40 }) { panel.setFrame(frame, display: true) }
        }
        settings.$opacity.sink { [weak self] in self?.panel.alphaValue = CGFloat($0) }.store(in: &subscriptions)
        settings.$through.sink { [weak self] in self?.panel.ignoresMouseEvents = $0 }.store(in: &subscriptions)
        settings.$pinned.sink { [weak self] pinned in
            guard let self = self, let panel = self.panel else { return }
            panel.isFloatingPanel = pinned
            panel.level = pinned ? .floating : .normal
            if pinned && panel.isVisible { panel.orderFrontRegardless() }
        }.store(in: &subscriptions)
        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        status.button?.title = "3K"
        let menu = NSMenu(); menu.delegate = self; status.menu = menu
        panel.orderFrontRegardless()
    }
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let show = NSMenuItem(title: panel.isVisible ? "隐藏悬浮窗" : "显示悬浮窗", action: #selector(toggleWindow), keyEquivalent: ""); show.target = self; menu.addItem(show)
        let pin = NSMenuItem(title: "始终置顶", action: #selector(togglePinned), keyEquivalent: ""); pin.target = self; pin.state = settings.pinned ? .on : .off; menu.addItem(pin)
        let through = NSMenuItem(title: "鼠标穿透", action: #selector(toggleThrough), keyEquivalent: ""); through.target = self; through.state = settings.through ? .on : .off; menu.addItem(through)
        let p = NSMenuItem(title: "设置…", action: #selector(showPreferences), keyEquivalent: ","); p.target = self; menu.addItem(p)
        menu.addItem(.separator())
        let q = NSMenuItem(title: "退出", action: #selector(quit), keyEquivalent: "q"); q.target = self; menu.addItem(q)
    }
    @objc func toggleWindow() { if panel.isVisible { panel.orderOut(nil) } else { panel.orderFrontRegardless() } }
    @objc func togglePinned() { settings.pinned.toggle() }
    @objc func toggleThrough() { settings.through.toggle() }
    @objc func showPreferences() {
        if prefs == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 390, height: 620), styleMask: [.titled, .closable], backing: .buffered, defer: false)
            w.title = "3K 设置"; w.isReleasedWhenClosed = false
            w.contentViewController = NSHostingController(rootView: PreferencesView(settings: settings, clock: clock)); w.center(); w.level = .floating; prefs = w
        }
        NSApp.activate(ignoringOtherApps: true); prefs?.makeKeyAndOrderFront(nil)
    }
    func saveFrame() { if let panel = panel { UserDefaults.standard.set(NSStringFromRect(panel.frame), forKey: "windowFrame") } }
    func windowDidMove(_ notification: Notification) { saveFrame() }
    func windowDidResize(_ notification: Notification) { saveFrame() }
    func applicationWillTerminate(_ notification: Notification) { saveFrame() }
    @objc func quit() { NSApp.terminate(nil) }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
