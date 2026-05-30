import Foundation

/// Tipos de mensajes soportados en la comunicación entre macOS y Windows
enum MessageType: String, Codable {
    case clipboardUpdate = "CLIPBOARD_UPDATE"
    case clipboardRequest = "CLIPBOARD_REQUEST"
    case sharedFolderMount = "SHARED_FOLDER_MOUNT"
    case sharedFolderUnmount = "SHARED_FOLDER_UNMOUNT"
    case ping = "PING"
    case pong = "PONG"
    case vmStatus = "VM_STATUS"
}

/// Mensaje base para la comunicación
struct VMMessage: Codable {
    let type: MessageType
    let payload: [String: String]?
    let timestamp: Date?
    
    init(type: MessageType, payload: [String: String]? = nil) {
        self.type = type
        self.payload = payload
        self.timestamp = Date()
    }
    
    // MARK: - Constructores de conveniencia
    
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
    
    static func sharedFolderUnmount(name: String) -> VMMessage {
        return VMMessage(
            type: .sharedFolderUnmount,
            payload: ["name": name]
        )
    }
    
    static var ping: VMMessage {
        return VMMessage(type: .ping)
    }
    
    static var pong: VMMessage {
        return VMMessage(type: .pong)
    }
    
    static func vmStatus(status: String) -> VMMessage {
        return VMMessage(
            type: .vmStatus,
            payload: ["status": status]
        )
    }
}
EOF