# Parallels Clone (macOS Side)

Proyecto de virtualización de Windows usando `Virtualization.framework` de Apple.

## Características

- Interfaz en SwiftUI
- Configuración de CPU, RAM y disco
- Carpetas compartidas (virtio-fs)
- Preparación para comunicación SPICE
- Soporte para clipboard y carpetas compartidas (estructura)

## Estructura del proyecto

```
ParallelsClone/
├── ParallelsCloneApp.swift
├── ContentView.swift
├── VMManager.swift
├── VMViewRepresentable.swift
├── SharedFoldersManager.swift
├── SpiceCommunicationManager.swift
├── ClipboardSyncManager.swift
├── CommunicationManager.swift
├── CommunicationProtocol.swift
└── README.md
```

## Cómo usar

1. Abre `ParallelsClone.xcodeproj` en Xcode
2. Compila y ejecuta la aplicación
3. Selecciona un disco de Windows (.vhdx o .iso)
4. Configura CPUs y memoria
5. Añade carpetas compartidas (opcional)
6. Inicia la VM

## Estado actual

- [x] Interfaz de usuario
- [x] Configuración de VM
- [x] Carpetas compartidas (configuración)
- [x] Protocolo de mensajes
- [ ] Comunicación real SPICE
- [ ] Agente de Windows funcional
- [ ] Montaje real de carpetas
- [ ] Sincronización real de clipboard

## Notas

Este proyecto solo implementa lo que es posible hacer desde macOS.
Las partes que requieren Windows (agente, montaje real, clipboard real)
deben implementarse por separado dentro de la máquina virtual.
