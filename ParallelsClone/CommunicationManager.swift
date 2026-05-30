import Foundation

/// Gestiona la comunicación entre macOS (host) y el agente de Windows.
/// 
/// Esta clase es responsable de enviar y recibir mensajes a través de SPICE
/// o virtio-serial. Actualmente contiene la estructura base, pero la 
/// implementación real del canal de comunicación está pendiente.
class CommunicationManager {
    
    /// Envía un mensaje genérico al agente de Windows.
    func sendMessage(_ message: VMMessage) {
        // TODO: Implementar envío real a través de SPICE o virtio-serial
        print("[Communication] Enviando: \(message.type)")
    }
    
    /// Envía todas las carpetas compartidas al agente de Windows.
    func sendSharedFolders(_ folders: [String: URL]) {
        for (name, url) in folders {
            let message = VMMessage(
                type: .sharedFolderMount,
                payload: ["name": name, "path": url.path]
            )
            sendMessage(message)
        }
    }
    
    /// Envía una actualización del clipboard a Windows.
    func sendClipboardUpdate(_ content: String) {
        let message = VMMessage.clipboardUpdate(content: content)
        sendMessage(message)
    }
}