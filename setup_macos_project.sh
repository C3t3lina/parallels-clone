#!/bin/bash

# ==============================================
# Script para generar el proyecto Parallels Clone
# Solo las partes que se pueden hacer en macOS
# ==============================================

echo "Creando estructura del proyecto Parallels Clone (macOS side)..."

# Crear carpetas
mkdir -p ParallelsClone

# Archivo principal de la app
cat > ParallelsClone/ParallelsCloneApp.swift << 'EOF'
import SwiftUI

@main
struct ParallelsCloneApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
EOF

# ContentView.swift
cat > ParallelsClone/ContentView.swift << 'EOF'
import SwiftUI
import Virtualization

struct ContentView: View {
    @StateObject private var vmManager = VMManager()
    @State private var selectedDiskURL: URL?
    @State private var cpuCount: Int = 4
    @State private var memoryGB: Int = 8
    @State private var sharedFolders: [URL] = []
    
    var body: some View {
        VStack {
            if vmManager.isRunning, let vm = vmManager.virtualMachine {
                RunningVMView(vmManager: vmManager, virtualMachine: vm, sharedFoldersCount: sharedFolders.count)
            } else {
                StartScreen(
                    vmManager: vmManager,
                    selectedDiskURL: $selectedDiskURL,
                    cpuCount: $cpuCount,
                    memoryGB: $memoryGB,
                    sharedFolders: $sharedFolders
                )
            }
        }
        .frame(minWidth: 950, minHeight: 700)
    }
}

struct StartScreen: View {
    @ObservedObject var vmManager: VMManager
    @Binding var selectedDiskURL: URL?
    @Binding var cpuCount: Int
    @Binding var memoryGB: Int
    @Binding var sharedFolders: [URL]
    
    var body: some View {
        VStack(spacing: 30) {
            Text("Parallels Clone")
                .font(.system(size: 42, weight: .bold))
            
            Text("Windows VM con integración")
                .foregroundColor(.secondary)
            
            VStack(spacing: 20) {
                Button("Seleccionar disco de Windows") {
                    selectDisk()
                }
                .buttonStyle(.bordered)
                
                if let url = selectedDiskURL {
                    Text(url.lastPathComponent)
                        .font(.caption)
                        .foregroundColor(.green)
                }
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("Recursos")
                        .font(.headline)
                    
                    HStack {
                        Text("CPUs")
                        Spacer()
                        Stepper("\(cpuCount)", value: $cpuCount, in: 1...ProcessInfo.processInfo.processorCount)
                    }
                    
                    HStack {
                        Text("Memoria")
                        Spacer()
                        Stepper("\(memoryGB) GB", value: $memoryGB, in: 2...64)
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.08))
                .cornerRadius(10)
                
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Carpetas compartidas (\(sharedFolders.count))")
                            .font(.headline)
                        Spacer()
                        Button("Añadir") {
                            addSharedFolder()
                        }
                        .buttonStyle(.bordered)
                    }
                    
                    if sharedFolders.isEmpty {
                        Text("Sin carpetas compartidas")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(Array(sharedFolders.enumerated()), id: \.offset) { index, folder in
                            HStack {
                                Text("• \(folder.lastPathComponent)")
                                    .font(.caption)
                                Spacer()
                                Button("Eliminar") {
                                    sharedFolders.remove(at: index)
                                }
                                .font(.caption)
                                .foregroundColor(.red)
                            }
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.08))
                .cornerRadius(10)
            }
            .frame(maxWidth: 420)
            
            Button("Iniciar Windows VM") {
                vmManager.startVM(
                    diskURL: selectedDiskURL,
                    cpuCount: cpuCount,
                    memoryGB: memoryGB,
                    sharedFolders: sharedFolders
                )
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(selectedDiskURL == nil)
            
            if let error = vmManager.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(30)
    }
    
    private func selectDisk() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.diskImage, .iso]
        panel.canChooseFiles = true
        if panel.runModal() == .OK {
            selectedDiskURL = panel.url
        }
    }
    
    private func addSharedFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        if panel.runModal() == .OK, let url = panel.url {
            sharedFolders.append(url)
        }
    }
}

struct RunningVMView: View {
    @ObservedObject var vmManager: VMManager
    let virtualMachine: VZVirtualMachine
    let sharedFoldersCount: Int
    
    var body: some View {
        VStack(spacing: 0) {
            VMViewRepresentable(virtualMachine: virtualMachine)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            HStack {
                Text("VM en ejecución • \(sharedFoldersCount) carpetas compartidas")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button("Detener VM") {
                    vmManager.stopVM()
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .background(Color(NSColor.windowBackgroundColor))
        }
    }
}
EOF

# VMManager.swift
cat > ParallelsClone/VMManager.swift << 'EOF'
import Foundation
import Virtualization

class VMManager: ObservableObject {
    @Published var isRunning = false
    @Published var errorMessage: String?
    @Published var statusMessage: String?
    
    private(set) var virtualMachine: VZVirtualMachine?
    private let sharedFoldersManager = SharedFoldersManager()
    private let spiceManager = SpiceCommunicationManager()
    
    func startVM(diskURL: URL?, cpuCount: Int, memoryGB: Int, sharedFolders: [URL]) {
        errorMessage = nil
        statusMessage = "Preparando VM..."
        
        guard let diskURL = diskURL else {
            errorMessage = "No se ha seleccionado disco"
            statusMessage = nil
            return
        }
        
        sharedFoldersManager.clear()
        for (index, url) in sharedFolders.enumerated() {
            sharedFoldersManager.addSharedFolder(name: "Shared\(index)", url: url)
        }
        
        do {
            let config = try createWindowsConfiguration(
                diskURL: diskURL,
                cpuCount: cpuCount,
                memoryGB: memoryGB
            )
            
            let vm = VZVirtualMachine(configuration: config)
            self.virtualMachine = vm
            
            statusMessage = "Iniciando Windows..."
            
            vm.start { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success:
                        self.isRunning = true
                        self.statusMessage = "Windows en ejecución"
                        self.spiceManager.startListening()
                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                        self.isRunning = false
                        self.statusMessage = nil
                    }
                }
            }
        } catch {
            errorMessage = error.localizedDescription
            statusMessage = nil
        }
    }
    
    private func createWindowsConfiguration(diskURL: URL, cpuCount: Int, memoryGB: Int) throws -> VZVirtualMachineConfiguration {
        let config = VZVirtualMachineConfiguration()
        
        config.cpuCount = cpuCount
        config.memorySize = UInt64(memoryGB) * 1024 * 1024 * 1024
        
        let attachment = try VZDiskImageStorageDeviceAttachment(url: diskURL, readOnly: false)
        config.storageDevices = [VZVirtioBlockDeviceConfiguration(attachment: attachment)]
        
        let network = VZVirtioNetworkDeviceConfiguration()
        network.attachment = VZSharedNetworkDeviceAttachment()
        config.networkDevices = [network]
        
        config.directorySharingDevices = sharedFoldersManager.createVirtioFileSystemDevices()
        
        try config.validate()
        return config
    }
    
    func stopVM() {
        statusMessage = "Deteniendo..."
        virtualMachine?.stop { _ in
            DispatchQueue.main.async {
                self.isRunning = false
                self.virtualMachine = nil
                self.statusMessage = nil
            }
        }
    }
}
EOF

# VMViewRepresentable.swift
cat > ParallelsClone/VMViewRepresentable.swift << 'EOF'
import SwiftUI
import Virtualization

struct VMViewRepresentable: NSViewRepresentable {
    let virtualMachine: VZVirtualMachine
    
    func makeNSView(context: Context) -> VZVirtualMachineView {
        let view = VZVirtualMachineView()
        view.virtualMachine = virtualMachine
        view.automaticallyReconfiguresDisplay = true
        return view
    }
    
    func updateNSView(_ nsView: VZVirtualMachineView, context: Context) {
        if nsView.virtualMachine != virtualMachine {
            nsView.virtualMachine = virtualMachine
        }
    }
}
EOF

# SharedFoldersManager.swift
cat > ParallelsClone/SharedFoldersManager.swift << 'EOF'
import Foundation
import Virtualization

class SharedFoldersManager {
    
    private var sharedFolders: [String: URL] = [:]
    
    func clear() {
        sharedFolders.removeAll()
    }
    
    func addSharedFolder(name: String, url: URL) {
        sharedFolders[name] = url
    }
    
    func createVirtioFileSystemDevices() -> [VZVirtioFileSystemDeviceConfiguration] {
        var devices: [VZVirtioFileSystemDeviceConfiguration] = []
        
        for (tag, url) in sharedFolders {
            let device = VZVirtioFileSystemDeviceConfiguration(tag: tag)
            device.share = VZSingleDirectoryShare(directoryURL: url)
            devices.append(device)
        }
        
        return devices
    }
}
EOF

# SpiceCommunicationManager.swift
cat > ParallelsClone/SpiceCommunicationManager.swift << 'EOF'
import Foundation
import Virtualization

class SpiceCommunicationManager {
    
    private var spicePort: VZSpiceAgentPortAttachment?
    
    func configureSpicePort() -> VZSpiceAgentPortAttachment {
        let port = VZSpiceAgentPortAttachment()
        self.spicePort = port
        print("[SPICE] Puerto configurado")
        return port
    }
    
    func sendMessage(_ message: VMMessage) {
        print("[SPICE] Enviando: \(message.type)")
    }
    
    func startListening() {
        print("[SPICE] Escuchando mensajes...")
    }
    
    func closeCommunication() {
        spicePort = nil
        print("[SPICE] Comunicación cerrada")
    }
}
EOF

# ClipboardSyncManager.swift
cat > ParallelsClone/ClipboardSyncManager.swift << 'EOF'
import Foundation

class ClipboardSyncManager {
    
    private let communicationManager: SpiceCommunicationManager
    
    init(communicationManager: SpiceCommunicationManager) {
        self.communicationManager = communicationManager
    }
    
    func sendClipboardToWindows(_ content: String) {
        let message = VMMessage.clipboardUpdate(content: content)
        communicationManager.sendMessage(message)
    }
    
    func receiveClipboardFromWindows(_ content: String) {
        print("[Clipboard] Recibido: \(content.prefix(50))...")
    }
    
    func startMonitoring() {
        print("[Clipboard] Monitorización iniciada")
    }
}
EOF

# CommunicationManager.swift
cat > ParallelsClone/CommunicationManager.swift << 'EOF'
import Foundation

class CommunicationManager {
    
    func sendMessage(_ message: VMMessage) {
        print("[Communication] Enviando: \(message.type)")
    }
    
    func sendSharedFolders(_ folders: [String: URL]) {
        for (name, url) in folders {
            let message = VMMessage(
                type: .sharedFolderMount,
                payload: ["name": name, "path": url.path]
            )
            sendMessage(message)
        }
    }
    
    func sendClipboardUpdate(_ content: String) {
        let message = VMMessage.clipboardUpdate(content: content)
        sendMessage(message)
    }
}
EOF

# CommunicationProtocol.swift
cat > ParallelsClone/CommunicationProtocol.swift << 'EOF'
import Foundation

enum MessageType: String, Codable {
    case clipboardUpdate = "CLIPBOARD_UPDATE"
    case clipboardRequest = "CLIPBOARD_REQUEST"
    case sharedFolderMount = "SHARED_FOLDER_MOUNT"
    case ping = "PING"
    case pong = "PONG"
}

struct VMMessage: Codable {
    let type: MessageType
    let payload: [String: String]?
    
    static func clipboardUpdate(content: String, format: String = "text") -> VMMessage {
        return VMMessage(
            type: .clipboardUpdate,
            payload: ["content": content, "format": format]
        )
    }
    
    static func sharedFolderMount(name: String, path: String) -> VMMessage {
        return VMMessage(
            type: .sharedFolderMount,
            payload: ["name": name, "path": path]
        )
    }
    
    static var ping: VMMessage {
        return VMMessage(type: .ping, payload: nil)
    }
    
    static var pong: VMMessage {
        return VMMessage(type: .pong, payload: nil)
    }
}
EOF

echo "Proyecto generado exitosamente en la carpeta ParallelsClone/"
echo "Archivos creados:"
ls -1 ParallelsClone/