import AppKit
import SalterCore
import SwiftUI

struct MenuBarView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Şalter").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.text)
                Spacer()
                if model.activeCount > 0 {
                    Text("\(model.activeCount) çalışıyor").font(.system(size: 12)).foregroundStyle(Theme.text3)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 8)
            KeepAwakeRow()
                .padding(.horizontal, 8)
                .padding(.bottom, 8)
            if let release = model.updates.available {
                UpdateBanner(release: release).padding(.horizontal, 8).padding(.bottom, 8)
            }
            if model.pinnedIDs.isEmpty {
                Text("Sabitlenmiş servis yok. Ana pencerede bir servise sağ tıklayıp “Sabitle” diyebilirsin.")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.text3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 10)
            } else {
                VStack(spacing: 1) {
                    ForEach(model.pinnedIDs, id: \.self) { id in
                        MenuServiceRow(id: id) { openMainWindow(selecting: id) }
                    }
                }
                .padding(.horizontal, 6)
                .padding(.bottom, 6)
            }
            Rectangle().fill(Theme.line).frame(height: 1)
            HStack(spacing: 4) {
                Button { model.startPinned() } label: { Label("Sabitlenenleri başlat", systemImage: "play.fill") }
                    .disabled(model.startablePinnedIDs.isEmpty)
                Spacer()
                Button { Task { await model.stopAll() } } label: { Label("Tümünü durdur", systemImage: "stop.fill") }
                    .disabled(model.activeCount == 0)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            Rectangle().fill(Theme.line).frame(height: 1)
            HStack(spacing: 4) {
                Button { openMainWindow(selecting: nil) } label: { Label("Pencereyi aç", systemImage: "macwindow") }
                Spacer()
                Button { NSApp.terminate(nil) } label: { Label("Çık", systemImage: "power") }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
        }
        .labelStyle(CompactLabelStyle())
        .buttonStyle(PlainTextButtonStyle())
        .frame(width: 320)
        .background(Theme.bg)
    }

    private func openMainWindow(selecting id: String?) {
        if let id { model.selection = id }
        openWindow(id: "main")
        NSApp.activate()
    }
}

struct MenuServiceRow: View {
    @Environment(AppModel.self) private var model
    let id: String
    let open: () -> Void
    @State private var hovering = false

    var body: some View {
        let status = model.status(id)
        HStack(spacing: 8) {
            StatusDot(status: status)
            Text(model.displayName(id))
                .font(.system(size: 13))
                .foregroundStyle(Theme.text)
                .lineLimit(1)
            Spacer(minLength: 6)
            if status.isCrashed {
                Text("çöktü").font(.system(size: 11.5)).foregroundStyle(Theme.err)
            } else if let port = status.ports.first {
                Text(":\(String(port))").font(.system(size: 11.5).monospacedDigit()).foregroundStyle(Theme.text3)
            }
            StartStopButton(id: id)
        }
        .padding(.horizontal, 8)
        .frame(height: 30)
        .background(RoundedRectangle(cornerRadius: 6).fill(hovering ? Theme.selection : .clear))
        .contentShape(Rectangle())
        .onTapGesture(perform: open)
        .onHover { hovering = $0 }
        .help("Ana pencerede aç")
    }
}

/// Switch that keeps the Mac from idle-sleeping, so agents in other apps keep running.
struct KeepAwakeRow: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let on = model.keepAwake
        HStack(spacing: 8) {
            Image(systemName: on ? "cup.and.heat.waves.fill" : "cup.and.heat.waves")
                .font(.system(size: 12))
                .foregroundStyle(on ? Theme.accent : Theme.text3)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 1) {
                Text("Uyumayı engelle").font(.system(size: 13)).foregroundStyle(Theme.text)
                Text(on ? "Mac uyanık kalır" : "Mac boşta kalınca uyur")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.text3)
            }
            Spacer(minLength: 6)
            Toggle("Uyumayı engelle", isOn: Binding(get: { model.keepAwake }, set: { model.setKeepAwake($0) }))
                .toggleStyle(.switch)
                .controlSize(.mini)
                .labelsHidden()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 6).fill(on ? Theme.accent.opacity(0.12) : Theme.selection.opacity(0.5)))
    }
}

/// Small icon + title, for the menu bar's action row.
struct CompactLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 5) {
            configuration.icon.font(.system(size: 9))
            configuration.title
        }
    }
}
