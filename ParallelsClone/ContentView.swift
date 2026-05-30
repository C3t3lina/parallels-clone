import SwiftUI
import Virtualization

struct ContentView: View {
    @StateObject private var vmManager = VMManager()
    @State private var selectedDiskURL: URL?
    @State private var cpuCount: Int = 4
    @State private var memoryGB: Int = 8
    @State private var sharedFolders: [URL] = []
    @State private var enableClipboardSync = true
    @State private var enableNetwork = true
    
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
                    sharedFolders: $sharedFolders,
                    enableClipboardSync: $enableClipboardSync,
                    enableNetwork: $enableNetwork
                )
            }
        }
        .frame(minWidth: 1000, minHeight: 750)
    }
}

struct StartScreen: View {
    @ObservedObject var vmManager: VMManager
    @Binding var selectedDiskURL: URL?
    @Binding var cpuCount: Int
    @Binding var memoryGB: Int
    @Binding var sharedFolders: [URL]
    @Binding var enableClipboardSync: Bool
    @Binding var enableNetwork: Bool
    
    var body: some View {
        VStack(spacing: 35) {
            VStack(spacing: 6) {
                Text("Parallels Clone")
                    .font(.system(size: 44, weight: .bold))
                Text("Windows VM con integración avanzada")
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 22) {
                // Disco
                VStack(alignment: .leading, spacing: 8) {
                    Text("Disco de Windows")
                        .font(.headline)
                    Button("Seleccionar disco (.vhdx / .iso)") {
                        selectDisk()
                    }
                    .buttonStyle(.bordered)
                    
                    if let url = selectedDiskURL {
                        Text(url.lastPathComponent)
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                
                // Recursos
                VStack(alignment: .leading, spacing: 10) {
                    Text("Recursos de la VM")
                        .font(.headline)
                    
                    HStack {
                        Text("Procesadores (CPU)")
                        Spacer()
                        Stepper("\(cpuCount)", value: $cpuCount, in: 1...ProcessInfo.processInfo.processorCount)
                    }
                    
                    HStack {
                        Text("Memoria RAM")
                        Spacer()
                        Stepper("\(memoryGB) GB", value: $memoryGB, in: 2...128)
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.08))
                .cornerRadius(10)
                
                // Opciones avanzadas
                VStack(alignment: .leading, spacing: 10) {
                    Text("Opciones avanzadas")
                        .font(.headline)
                    
                    Toggle("Sincronización de clipboard", isOn: $enableClipboardSync)
                    Toggle("Red compartida", isOn: $enableNetwork)
                }
                .padding()
                .background(Color.gray.opacity(0.08))
                .cornerRadius(10)
                
                // Carpetas compartidas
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
                        Text("Ninguna carpeta compartida")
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
            .frame(maxWidth: 440)
            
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
            
            if let status = vmManager.statusMessage {
                Text(status)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(35)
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