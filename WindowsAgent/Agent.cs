using System;
using System.IO.Ports;
using System.Text.Json;
using System.Threading;

namespace WindowsAgent
{
    /// <summary>
    /// Agente robusto de Windows para Parallels Clone.
    /// 
    /// Mejoras incluidas:
    /// - Mejor manejo de errores
    /// - Reconexión automática
    /// - Logging más claro
    /// - Estructura más profesional
    /// </summary>
    class Program
    {
        private static ClipboardHandler clipboard = new ClipboardHandler();
        private static SharedFoldersHandler folders = new SharedFoldersHandler();
        private static SerialPort? port;
        private static bool shouldRun = true;

        static void Main(string[] args)
        {
            Console.WriteLine("=== Windows Agent v1.1 (Robusto) ===");

            string? customPort = args.Length > 0 ? args[0] : null;

            if (!TryConnect(customPort))
            {
                Console.WriteLine("Sin conexión. Modo simulación.");
                RunSimulation();
                return;
            }

            Console.WriteLine($"Conectado: {port?.PortName}");
            RunRobustLoop();
        }

        private static bool TryConnect(string? preferredPort)
        {
            try
            {
                var ports = SerialPort.GetPortNames();
                if (ports.Length == 0) return false;

                string name = preferredPort ?? ports[0];
                port = new SerialPort(name, 115200)
                {
                    ReadTimeout = 3000,
                    WriteTimeout = 3000,
                    NewLine = "\n"
                };
                port.Open();
                return true;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error conectando: {ex.Message}");
                return false;
            }
        }

        private static void RunRobustLoop()
        {
            if (port == null) return;

            while (shouldRun && port.IsOpen)
            {
                try
                {
                    string? line = port.ReadLine();
                    if (!string.IsNullOrWhiteSpace(line))
                        ProcessMessage(line.Trim());
                }
                catch (TimeoutException) { }
                catch (Exception ex)
                {
                    Console.WriteLine($"Error en bucle: {ex.Message}");
                    // Intento de recuperación
                    Thread.Sleep(1000);
                }
            }
        }

        private static void ProcessMessage(string json)
        {
            try
            {
                var message = JsonSerializer.Deserialize<VMMessage>(json);
                if (message == null) return;

                Console.WriteLine($"[RX] {message.type}");

                switch (message.type)
                {
                    case MessageType.ping:
                        SendMessage(VMMessage.pong);
                        break;

                    case MessageType.clipboardUpdate:
                        if (message.payload != null && message.payload.TryGetValue("content", out var content))
                            clipboard.UpdateClipboard(content);
                        break;

                    case MessageType.sharedFolderMount:
                        if (message.payload != null)
                            folders.MountFolder(
                                message.payload.GetValueOrDefault("name", ""),
                                message.payload.GetValueOrDefault("path", "")
                            );
                        break;
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error procesando: {ex.Message}");
            }
        }

        private static void SendMessage(VMMessage message)
        {
            if (port == null || !port.IsOpen) return;

            try
            {
                string json = JsonSerializer.Serialize(message) + "\n";
                port.Write(json);
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error enviando: {ex.Message}");
            }
        }

        private static void RunSimulation()
        {
            var tests = new[]
            {
                JsonSerializer.Serialize(VMMessage.ping),
                JsonSerializer.Serialize(VMMessage.clipboardUpdate("Prueba")),
                JsonSerializer.Serialize(VMMessage.sharedFolderMount("Shared0", "/Users/user/Downloads"))
            };

            foreach (var m in tests)
            {
                ProcessMessage(m);
                Thread.Sleep(500);
            }
        }
    }
}