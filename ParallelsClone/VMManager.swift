import Foundation
import Virtualization

/// Gestiona el arranque y ciclo de vida de la VM de Windows.
/// 
/// Esta versión incluye mejor manejo de estados y preparación
/// para un arranque más estable de Windows.
class VMManager: ObservableObject {
    @Published var isRunning = false
    @Published var errorMessage: String?
    @Published var statusMessage: String?
    
    private(set) var virtualMachine: VZVirtualMachine?
    private let sharedFoldersManager = SharedFoldersManager()
    private let spiceManager = SpiceCommunicationManager()
    
    func startVM(diskURL: URL?, cpuCount: Int, memoryGB: Int, sharedFolders: [URL]) {
        errorMessage = nil
        statusMessage = "Validando configuración..."
        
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
            let config = try createStableWindowsConfig(
                diskURL: diskURL,
                cpuCount: cpuCount,
                memoryGB: memoryGB
            );
            
            let vm = VZVirtualMachine(configuration: config);
            self.virtualMachine = vm;
            
            statusMessage = "Iniciando Windows...";
            
            vm.start { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success:
                        self.isRunning = true;
                        self.statusMessage = "Windows ejecutándose";
                        self.spiceManager.startListening();
                        
                    case .failure(let error):
                        self.errorMessage = error.localizedDescription;
                        self.isRunning = false;
                        self.statusMessage = null;
                    }
                }
            }
        } catch {
            errorMessage = error.localizedDescription;
            statusMessage = null;
        }
    }
    
    private func createStableWindowsConfig(diskURL: URL, cpuCount: Int, memoryGB: Int) throws -> VZVirtualMachineConfiguration {
        let config = VZVirtualMachineConfiguration();
        
        config.cpuCount = cpuCount;
        config.memorySize = UInt64(memoryGB) * 1024 * 1024 * 1024;
        
        // Disco
        let attachment = try VZDiskImageStorageDeviceAttachment(url: diskURL, readOnly: false);
        config.storageDevices = [VZVirtioBlockDeviceConfiguration(attachment: attachment)];
        
        // Red
        let network = VZVirtioNetworkDeviceConfiguration();
        network.attachment = VZSharedNetworkDeviceAttachment();
        config.networkDevices = [network];
        
        // Carpetas compartidas
        config.directorySharingDevices = sharedFoldersManager.createVirtioFileSystemDevices();
        
        try config.validate();
        return config;
    }
    
    func stopVM() {
        statusMessage = "Deteniendo...";
        virtualMachine?.stop { _ in
            DispatchQueue.main.async {
                self.isRunning = false;
                self.virtualMachine = null;
                self.statusMessage = null;
            }
        }
    }
}