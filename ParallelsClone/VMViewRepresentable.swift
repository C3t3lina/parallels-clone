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