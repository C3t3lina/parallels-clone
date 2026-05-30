import Foundation
import Virtualization

/// Gestiona la configuración de red de la VM
class NetworkManager {
    
    /// Crea una configuración de red compartida
    func createSharedNetworkDevice() -> VZVirtioNetworkDeviceConfiguration {
        let network = VZVirtioNetworkDeviceConfiguration()
        network.attachment = VZSharedNetworkDeviceAttachment()
        return network
    }
    
    /// Crea una configuración de red bridged (más avanzada)
    func createBridgedNetworkDevice() -> VZVirtioNetworkDeviceConfiguration? {
        // Requiere permisos especiales y configuración manual
        // Por ahora devolvemos nil
        return nil
    }
}
EOF