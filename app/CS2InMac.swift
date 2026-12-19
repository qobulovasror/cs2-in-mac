// CS2InMac: cs2inmac skripti uchun oyna (O'ynash/Steam/To'xtatish/Sozlash + holat).
import SwiftUI

@main
struct CS2InMacApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    var body: some Scene {
        Window("CS2InMac", id: "main") { ContentView(launcher: delegate.launcher) }
            .windowResizability(.contentSize)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    let launcher = Launcher() // @State emas: CLT'da SwiftUI makro plagini yo'q

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    // Chiqish setup'ni yarmida uzib qo'ymasin.
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard launcher.busy else { return .terminateNow }
        return confirm("Sozlash hali tugamagan", "Chiqsangiz u to'xtaydi va keyin \"Sozlash\"ni qayta bosish kerak bo'ladi.", ok: "Baribir chiqish")
            ? .terminateNow : .terminateCancel
    }
}

func confirm(_ title: String, _ text: String, ok: String) -> Bool {
    let alert = NSAlert()
    alert.messageText = title
    alert.informativeText = text
    alert.alertStyle = .warning
    alert.addButton(withTitle: ok)
    alert.addButton(withTitle: "Bekor qilish")
    return alert.runModal() == .alertFirstButtonReturn
}

struct Check: Identifiable {
    var id: String { label }
    let ok: Bool
    let label: String
}

@Observable
final class Launcher {
    var checks: [Check] = []
    var log = ""
    var busy = false
    var wineRunning = false
    var cs2Running = false
    private var launchedAt: Date?
    private let script = Bundle.main.path(forResource: "cs2inmac", ofType: nil) ?? ""

    var loaded: Bool { !checks.isEmpty }
    var cs2Installed: Bool { checks.contains { $0.label == "CS2" && $0.ok } }
    var ready: Bool { loaded && checks.allSatisfy { $0.ok || $0.label == "CS2" } }
    // Play'dan keyin CS2 oynasi chiqquncha (ko'pi bilan 2 daqiqa) qayta bosib bo'lmaydi.
    var launching: Bool { launchedAt.map { Date().timeIntervalSince($0) < 120 } ?? false }
    var lastLine: String { log.split(separator: "\n").last.map(String.init) ?? "" }

    func run(_ command: String) {
        guard !busy else { return }
        busy = true
        log = ""
        if command == "play", cs2Installed { launchedAt = Date() }
        if command == "stop" { launchedAt = nil }
        start(command, output: { [weak self] in self?.append($0) }) { [weak self] in
            self?.busy = false
            self?.refreshStatus()
            self?.pollRunning()
        }
    }

    func refreshStatus() {
        var out = ""
        start("status", output: { out += $0 }) { [weak self] in
            self?.checks = out.split(separator: "\n").compactMap { line in
                let t = line.trimmingCharacters(in: .whitespaces)
                guard t.hasPrefix("[+] ") || t.hasPrefix("[-] ") else { return nil }
                return Check(ok: t.hasPrefix("[+]"), label: String(t.dropFirst(4)))
            }
        }
    }

    func pollRunning() {
        cs2Running = pgrep("win64.cs2[.]exe")
        wineRunning = cs2Running || pgrep("cs2InMac/engine/Wine") // skript setup bilan bir xil shart
        if cs2Running || !launching { launchedAt = nil }
    }

    private func pgrep(_ pattern: String) -> Bool {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        p.arguments = ["-f", pattern]
        p.standardOutput = FileHandle.nullDevice
        guard (try? p.run()) != nil else { return false }
        p.waitUntilExit()
        return p.terminationStatus == 0
    }

    // \r: curl progress satrini ustidan yozadi.
    private func append(_ s: String) {
        var text = log
        for ch in s {
            if ch == "\r" {
                text = String(text[..<(text.lastIndex(of: "\n").map(text.index(after:)) ?? text.startIndex)])
            } else {
                text.append(ch)
            }
        }
        log = text
    }

    private func start(_ command: String, output: @escaping (String) -> Void, done: @escaping () -> Void) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/bash")
        p.arguments = [script, command]
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = pipe
        // EOF = skript tugadi va hamma chiqishi o'qildi.
        pipe.fileHandleForReading.readabilityHandler = { h in
            let data = h.availableData
            if data.isEmpty {
                h.readabilityHandler = nil
                DispatchQueue.main.async(execute: done)
            } else {
                let s = String(decoding: data, as: UTF8.self)
                DispatchQueue.main.async { output(s) }
            }
        }
        do {
            try p.run()
        } catch {
            pipe.fileHandleForReading.readabilityHandler = nil
            output("XATO: skript ishga tushmadi: \(error.localizedDescription)\n")
            done()
        }
    }
}

struct ContentView: View {
    let launcher: Launcher
    @AppStorage("showLog") private var showLog = false

    private var state: (text: String, color: Color) {
        if launcher.cs2Running { return ("CS2 ishlayapti", .green) }
        if launcher.launching { return ("CS2 ochilmoqda…", .orange) }
        if launcher.wineRunning { return ("Steam ishlayapti", .blue) }
        return ("To'xtagan", .secondary)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("CS2InMac").font(.title2.bold())
                Spacer()
                Label(state.text, systemImage: "circle.fill")
                    .foregroundStyle(state.color)
                    .font(.callout)
            }

            primaryButton

            HStack {
                Button("Steam oynasi") { launcher.run("steam") }
                    .disabled(launcher.busy || !launcher.ready)
                    .help("Steam oynasini ochadi (sozlamalar, do'stlar)")
                Button("To'xtatish") { stop() }
                    .disabled(launcher.busy || !launcher.wineRunning)
                    .help("Steam va CS2 ni yopadi")
                Spacer()
                if launcher.ready {
                    Button("Qayta sozlash") { launcher.run("setup") }
                        .disabled(launcher.busy || launcher.wineRunning)
                        .help(launcher.wineRunning ? "Avval Steam'ni to'xtating" : "Engine va grafika sozlamalarini tekshirib, tuzatadi")
                }
            }

            if !launcher.lastLine.isEmpty {
                Text(launcher.lastLine)
                    .font(.caption)
                    .foregroundStyle(launcher.lastLine.hasPrefix("XATO") ? .red : .secondary)
                    .lineLimit(2)
            }

            GroupBox("Holat") {
                LazyVGrid(columns: [GridItem(.flexible(), alignment: .leading), GridItem(.flexible(), alignment: .leading)], spacing: 6) {
                    ForEach(launcher.checks) { c in
                        Label(c.label, systemImage: c.ok ? "checkmark.circle.fill" : "xmark.circle")
                            .foregroundStyle(c.ok ? .green : .secondary)
                            .font(.callout)
                    }
                }
                .padding(4)
            }

            // DisclosureGroup emas: u ochilishda fokusni olib, ramkani noto'g'ri joyda chizadi.
            Button { showLog.toggle() } label: {
                Label("Log", systemImage: showLog ? "chevron.down" : "chevron.right")
            }
            .buttonStyle(.plain)

            if showLog {
                ScrollView {
                    Text(launcher.log)
                        .font(.system(.caption, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .defaultScrollAnchor(.bottom)
                .frame(height: 150)
            }
        }
        .padding(20)
        .frame(width: 440)
        .task {
            launcher.refreshStatus()
            while !Task.isCancelled {
                launcher.pollRunning()
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }

    @ViewBuilder private var primaryButton: some View {
        let setupNeeded = launcher.loaded && !launcher.ready
        Button {
            launcher.run(setupNeeded ? "setup" : "play")
        } label: {
            HStack {
                if launcher.busy { ProgressView().controlSize(.small) }
                Text(primaryTitle(setupNeeded))
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .disabled(!launcher.loaded || launcher.busy || launcher.cs2Running || launcher.launching)
    }

    private func primaryTitle(_ setupNeeded: Bool) -> String {
        if !launcher.loaded { return "Tekshirilmoqda…" }
        if launcher.busy { return "Bajarilmoqda…" }
        if setupNeeded { return "Sozlash" }
        if launcher.cs2Running { return "CS2 ochiq" }
        if launcher.launching { return "CS2 ochilmoqda…" }
        return launcher.cs2Installed ? "O'ynash" : "CS2 ni o'rnatish"
    }

    private func stop() {
        if launcher.cs2Running, !confirm("CS2 yopilsinmi?", "O'yin darhol yopiladi. Online o'yin o'rtasida chiqish jarimaga olib kelishi mumkin.", ok: "To'xtatish") {
            return
        }
        launcher.run("stop")
    }
}
