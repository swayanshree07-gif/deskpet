# PiaPia sense (Windows): prints where your windows and cursor are, as one JSON line, whenever it changes.
# Read-only: it never moves, focuses or changes any window. Exits when PiaPia exits.
param([int]$Self = 0)

Add-Type -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;

public static class PiaPiaSense {
    delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc f, IntPtr l);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] static extern bool IsZoomed(IntPtr h);
    [DllImport("user32.dll")] static extern int GetWindowTextLength(IntPtr h);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int i);
    [DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr h, uint cmd);
    [DllImport("user32.dll")] static extern bool GetCursorPos(out POINT p);
    [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr v);
    [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int a, out RECT r, int s);
    [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int a, out int v, int s);
    struct RECT { public int L, T, R, B; }
    struct POINT { public int X, Y; }
    static readonly string[] Terms = { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass", "mintty", "VirtualConsoleClass", "PseudoConsoleWindow" };

    public static void Init() { try { SetProcessDpiAwarenessContext(new IntPtr(-4)); } catch { } }

    public static string Snapshot(uint self) {
        var list = new List<string>();
        IntPtr fg = GetForegroundWindow();
        EnumWindows((h, l) => {                                       // top -> bottom
            if (!IsWindowVisible(h) || IsIconic(h) || GetWindowTextLength(h) == 0) return true;
            if (GetWindow(h, 4) != IntPtr.Zero) return true;               // owned popups
            if ((GetWindowLong(h, -20) & 0x80) != 0) return true;          // tool windows
            int cloaked; DwmGetWindowAttribute(h, 14, out cloaked, 4);
            if (cloaked != 0) return true;                                 // hidden store apps, other desktops
            uint pid; GetWindowThreadProcessId(h, out pid);
            if (pid == self) return true;
            RECT r; if (DwmGetWindowAttribute(h, 9, out r, 16) != 0) return true;   // visible frame, no shadow
            if (r.R - r.L < 80 || r.B - r.T < 40) return true;
            var cls = new StringBuilder(256); GetClassName(h, cls, 256);
            string c = cls.ToString();
            if (c == "Progman" || c == "WorkerW" || c == "Shell_TrayWnd") return true;
            bool term = Array.IndexOf(Terms, c) >= 0;
            list.Add(String.Format("{{\"id\":{0},\"x\":{1},\"y\":{2},\"w\":{3},\"h\":{4},\"focus\":{5},\"term\":{6},\"max\":{7}}}",
                h.ToInt64(), r.L, r.T, r.R - r.L, r.B - r.T, h == fg ? "true" : "false", term ? "true" : "false", IsZoomed(h) ? "true" : "false"));
            return true;
        }, IntPtr.Zero);
        list.Reverse();                                                    // bottom -> top, like the GNOME bridge
        POINT p; GetCursorPos(out p);
        return "{\"pointer\":[" + p.X + "," + p.Y + "],\"windows\":[" + String.Join(",", list) + "]}";
    }
}
"@

[PiaPiaSense]::Init()
$last = ""
$n = 0
while ($true) {
    $n++
    if ($Self -gt 0 -and $n % 30 -eq 0 -and -not (Get-Process -Id $Self -ErrorAction SilentlyContinue)) { break }
    $s = [PiaPiaSense]::Snapshot([uint32]$Self)
    if ($s -ne $last) { [Console]::Out.WriteLine($s); [Console]::Out.Flush(); $last = $s }
    Start-Sleep -Milliseconds 33
}
