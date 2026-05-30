import Foundation
import Virtualization

/// Gestiona la configuración de discos de la VM
class DiskManager {
    
    /// Crea un dispositivo de almacenamiento a partir de una URL
    func createStorageDevice(from url: URL, readOnly: Bool = false) throws -> VZVirtioBlockDeviceConfiguration {
        let attachment = try VZDiskImageStorageDeviceAttachment(
            url: url,
            readOnly: readOnly
        )
        return VZVirtioBlockDeviceConfiguration(attachment: attachment)
    }
}
EOF