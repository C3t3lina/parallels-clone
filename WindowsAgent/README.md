# Windows Agent - Parallels Clone

Este agente debe ejecutarse dentro de la máquina virtual de Windows.

## Funcionalidades

- Comunicación con macOS vía puerto serie (virtio-serial) o SPICE
- Sincronización de clipboard
- Montaje de carpetas compartidas

## Ejecución

```bash
# Con puerto específico
WindowsAgent.exe COM3

# Sin argumentos (usa el primer puerto disponible)
WindowsAgent.exe
```

## Estado actual

- [x] Estructura base del agente
- [x] Manejo de mensajes (ping, clipboard, carpetas)
- [ ] Comunicación real con macOS
- [ ] Montaje real de virtio-fs
- [ ] Sincronización bidireccional de clipboard

## Notas

Este agente es experimental y forma parte del proyecto Parallels Clone.
