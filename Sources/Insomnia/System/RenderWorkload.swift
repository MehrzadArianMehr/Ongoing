import AppKit

/// Names and processes that are observable from the macOS host. A running VM
/// is a proxy for Windows work; macOS cannot see the applications in the guest.
enum RenderWorkload: String, CaseIterable, Sendable {
    case blender = "Blender"
    case maya = "Maya"
    case afterEffects = "After Effects"
    case premiere = "Premiere Pro"
    case mediaEncoder = "Media Encoder"
    case cinema4D = "Cinema 4D"
    case virtualMachine = "Running virtual machine"

    static func application(bundleID: String?, name: String?) -> Self? {
        let id = bundleID?.lowercased() ?? ""
        let name = name?.lowercased() ?? ""
        func family(_ prefix: String) -> Bool {
            id == prefix || id.hasPrefix(prefix + ".")
        }
        if family("org.blenderfoundation.blender") || name == "blender" { return .blender }
        if family("com.autodesk.maya") || name == "maya" || name.hasPrefix("maya 20") { return .maya }
        if family("com.adobe.aftereffects") || family("com.adobe.aftereffectsrenderengine") ||
            name.hasPrefix("adobe after effects") { return .afterEffects }
        if family("com.adobe.premierepro") || name.hasPrefix("adobe premiere pro") { return .premiere }
        if family("com.adobe.adobemediaencoder") || family("com.adobe.mediaencoder") ||
            name.hasPrefix("adobe media encoder") { return .mediaEncoder }
        if family("net.maxon.cinema4d") || family("com.maxon.cinema4d") ||
            name.hasPrefix("cinema 4d") { return .cinema4D }
        if family("com.parallels.vm") || family("com.parallels.macvm") { return .virtualMachine }
        return nil
    }

    static func executable(_ path: String) -> Self? {
        let path = path.trimmingCharacters(in: .whitespaces).lowercased()
        let name = path.split(separator: "/").last.map(String.init) ?? path
        switch name {
        case "blender", "blender-bin": return .blender
        case "maya", "mayabatch": return .maya
        case "render" where path.contains("/maya"): return .maya
        case "aerender", "aerendercore", "after effects": return .afterEffects
        case "adobe premiere pro", "premiere pro": return .premiere
        case "adobe media encoder": return .mediaEncoder
        case "cinema 4d", "c4dpy": return .cinema4D
        case "commandline" where path.contains("cinema 4d") || path.contains("/maxon/"): return .cinema4D
        case "prl_vm_app", "vmware-vmx", "virtualboxvm", "vboxheadless": return .virtualMachine
        default:
            return name.hasPrefix("qemu-system-") && path.contains("/utm.app/") ? .virtualMachine : nil
        }
    }

    @MainActor
    static func active() async -> Set<Self>? {
        let gui = Set(NSWorkspace.shared.runningApplications.compactMap { app in
            guard !app.isTerminated else { return nil as Self? }
            return application(bundleID: app.bundleIdentifier, name: app.localizedName)
        })
        guard let snapshot = try? await CancellableCommand().run(
            "/bin/ps", ["-xww", "-o", "comm="], timeout: 3
        ), snapshot.succeeded else {
            return gui.isEmpty ? nil : gui
        }
        return gui.union(snapshot.stdout.split(separator: "\n").compactMap { executable(String($0)) })
    }
}
