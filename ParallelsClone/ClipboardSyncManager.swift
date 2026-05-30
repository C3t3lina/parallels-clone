import Foundation

/// Gestiona la sincronización real del clipboard entre macOS y Windows.
/// 
/// Esta clase se encarga de enviar y recibir contenido del portapapeles
/// a través del canal de comunicación (SPICE). La sincronización
/// bidireccional completa requiere que el agente de Windows también
/// implemente la parte correspondiente.
class ClipboardSyncManager {
    
    private let communicationManager: SpiceCommunicationManager
    
    init(communicationManager: SpiceCommunicationManager) {
        self.communicationManager = communicationManager
    }
    
    /// Envía el contenido del clipboard de macOS hacia Windows
    func sendClipboardToWindows(_ content: String) {
        guard !content.isEmpty else { return }
        
        let message = VMMessage.clipboardUpdate(content: content)
        communicationManager.sendMessage(message)
        print("[ClipboardSync] Enviado a Windows: \(content.prefix(50))...")
    }
    
    /// Recibe contenido desde Windows y lo aplica en macOS
    func receiveClipboardFromWindows(_ content: String) {
        // TODO: Aplicar el contenido al portapapeles de macOS usando NSPasteboard
        print("[ClipboardSync] Recibido desde Windows: \(content.prefix(50))...")
    }
    
    /// Inicia la monitorización automática del clipboard de macOS
    func startMonitoring() {
        // TODO: Monitorear cambios en NSPasteboard y enviarlos automáticamente
        print("[ClipboardSync] Monitorización del clipboard iniciada")
    }
}