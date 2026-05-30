import Foundation

/// Sistema de logging simple para la aplicación
enum Logger {
    
    static func log(_ message: String, category: String = "General") {
        let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
        print("[\(timestamp)] [\(category)] \(message)")
    }
    
    static func error(_ message: String) {
        log("ERROR: \(message)", category: "Error")
    }
    
    static func vm(_ message: String) {
        log(message, category: "VM")
    }
    
    static func spice(_ message: String) {
        log(message, category: "SPICE")
    }
}
EOF