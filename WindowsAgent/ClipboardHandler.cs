using System;
using System.Windows;

namespace WindowsAgent
{
    /// <summary>
    /// Maneja la sincronización del clipboard con macOS.
    /// 
    /// Esta versión incluye mejor manejo de errores
    /// y preparación para sincronización bidireccional.
    /// </summary>
    public class ClipboardHandler
    {
        /// <summary>
        /// Recibe contenido desde macOS y lo pone en el portapapeles de Windows
        /// </summary>
        public void UpdateClipboard(string content)
        {
            try
            {
                if (!string.IsNullOrEmpty(content))
                {
                    Clipboard.SetText(content);
                    Console.WriteLine($"[Clipboard] Portapapeles actualizado desde macOS");
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"[Clipboard] Error al actualizar: {ex.Message}");
            }
        }

        /// <summary>
        /// Lee el portapapeles actual de Windows para enviarlo a macOS
        /// </summary>
        public string GetClipboardContent()
        {
            try
            {
                if (Clipboard.ContainsText())
                {
                    return Clipboard.GetText();
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"[Clipboard] Error al leer: {ex.Message}");
            }
            return string.Empty;
        }
    }
}