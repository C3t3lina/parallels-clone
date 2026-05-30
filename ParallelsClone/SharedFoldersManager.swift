import Foundation
import Virtualization

/// Gestiona el montaje real de carpetas compartidas usando virtio-fs.
/// 
/// Esta clase configura los dispositivos virtio-fs que permiten a Windows
/// acceder a carpetas del host (macOS). El montaje real en Windows requiere
/// un driver de virtio-fs (actualmente experimental).
class SharedFoldersManager {
    
    private var sharedFolders: [String: URL] = [:]
    
    func clear() {
        sharedFolders.removeAll()
    }
    
    func addSharedFolder(name: String, url: URL) {
        sharedFolders[name] = url
        print("[SharedFolders] Carpeta registrada: \(name) → \(url.path)")
    }
    
    /// Crea los dispositivos virtio-fs para la VM
    func createVirtioFileSystemDevices() -> [VZVirtioFileSystemDeviceConfiguration] {
        var devices: [VZVirtioFileSystemDeviceConfiguration] = []
        
        for (tag, url) in sharedFolders {
            let device = VZVirtioFileSystemDeviceConfiguration(tag: tag)
            device.share = VZSingleDirectoryShare(directoryURL: url)
            devices.append(device)
        }
        
        return devices
    }
    
    func getSharedFolders() -> [String: URL] {
        return sharedFolders
    }
}