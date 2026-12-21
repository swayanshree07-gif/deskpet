# PiaPia sense (Windows): prints where your windows and cursor are, as one JSON line, whenever it changes.
# Read-only for your windows: it never moves, focuses or changes them. The only window it changes is PiaPia's own
# overlay (click-through on/off, told by PiaPia on stdin). Exits when PiaPia exits.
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
    [DllImport("user32.dll")] static extern bool GetLastInputInfo(ref LASTINPUTINFO i);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string cls, string title);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("kernel32.dll")] static extern bool GetSystemPowerStatus(out POWERSTATUS s);
    struct LASTINPUTINFO { public uint cbSize; public uint dwTime; }
    struct POWERSTATUS { public byte ACLineStatus, BatteryFlag, BatteryLifePercent, SystemStatusFlag; public int BatteryLifeTime, BatteryFullLifeTime; }
    [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr v);
    [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int a, out RECT r, int s);
    [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int a, out int v, int s);
    struct RECT { public int L, T, R, B; }
    struct POINT { public int X, Y; }
    static readonly string[] Terms = { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass", "mintty", "VirtualConsoleClass", "PseudoConsoleWindow" };

    [DllImport("user32.dll")] static extern int SetWindowLong(IntPtr h, int i, int v);
    [DllImport("user32.dll")] static extern bool SetLayeredWindowAttributes(IntPtr h, uint key, byte alpha, uint flags);
    const int WS_EX_TRANSPARENT = 0x20, WS_EX_LAYERED = 0x80000;

    public static void Init() { try { SetProcessDpiAwarenessContext(new IntPtr(-4)); } catch { } }

    // Keyboard shortcuts, only while PiaPia runs: Ctrl+Alt+B feed, N nap/wake, R dance, W work, C casual, F preview, Q quit.
    // Registered on this thread; a key that another app already owns is simply skipped.
    [DllImport("user32.dll")] static extern bool RegisterHotKey(IntPtr h, int id, uint mods, uint vk);
    [DllImport("user32.dll")] static extern bool PeekMessage(out MSG m, IntPtr h, uint min, uint max, uint remove);
    struct MSG { public IntPtr hwnd; public uint message; public IntPtr wParam, lParam; public uint time; public POINT pt; }
    static readonly string[] Actions = { "feed", "nap", "dance", "work", "casual", "preview", "quit" };
    static readonly uint[] Vks = { 0x42, 0x4E, 0x52, 0x57, 0x43, 0x46, 0x51 };   // B N R W C F Q
    public static void RegisterKeys() {
        for (int i = 0; i < Vks.Length; i++) RegisterHotKey(IntPtr.Zero, 0x7000 + i, 0x0002 | 0x0001 | 0x4000, Vks[i]);   // Ctrl+Alt, no repeat
    }
    // Shortcut presses since the last call, as event lines for PiaPia's inbox.
    public static string Keys() {
        var sb = new StringBuilder();
        MSG m;
        while (PeekMessage(out m, IntPtr.Zero, 0x0312, 0x0312, 1)) {               // WM_HOTKEY
            int i = m.wParam.ToInt32() - 0x7000;
            if (i >= 0 && i < Actions.Length)
                sb.Append("{\"k\":\"key\",\"a\":\"" + Actions[i] + "\",\"t\":" + DateTimeOffset.UtcNow.ToUnixTimeSeconds() + "}\n");
        }
        return sb.ToString();
    }

    // Commands from PiaPia on stdin ("pass 1" / "pass 0"), read on a background thread so the main loop never blocks.
    public static volatile bool Pass = true;      // start click-through: never block the desktop by default
    public static volatile bool StdinClosed = false;
    public static void StartReader() {
        var t = new System.Threading.Thread(() => {
            try {
                string line;
                while ((line = Console.In.ReadLine()) != null) {
                    if (line == "pass 1") Pass = true;
                    else if (line == "pass 0") Pass = false;
                }
            } catch { }
            StdinClosed = true;
        });
        t.IsBackground = true;
        t.Start();
    }

    // PiaPia's own overlay only: WS_EX_LAYERED + WS_EX_TRANSPARENT makes Windows send clicks to whatever is underneath.
    // Re-applied every tick in case Godot rewrites the window style. Returns how many windows it found.
    public static int ClickThrough(uint self, bool on) {
        int found = 0;
        EnumWindows((h, l) => {
            uint pid; GetWindowThreadProcessId(h, out pid);
            if (pid != self || !IsWindowVisible(h)) return true;
            found++;
            int ex = GetWindowLong(h, -20);
            int want = on ? (ex | WS_EX_TRANSPARENT | WS_EX_LAYERED) : (ex & ~WS_EX_TRANSPARENT);
            if (want != ex) {
                SetWindowLong(h, -20, want);
                if ((want & WS_EX_LAYERED) != 0 && (ex & WS_EX_LAYERED) == 0)
                    SetLayeredWindowAttributes(h, 0, 255, 2);           // LWA_ALPHA, fully opaque: keep drawing as before
            }
            return true;
        }, IntPtr.Zero);
        return found;
    }

    // A dialog box: the standard dialog class, or any owned window with a title bar (Save As, Settings, message boxes).
    static bool IsDialog(IntPtr h) {
        var cls = new StringBuilder(64); GetClassName(h, cls, 64);
        if (cls.ToString() == "#32770") return true;
        return (GetWindowLong(h, -16) & 0x00C00000) == 0x00C00000;             // WS_CAPTION
    }

    public static string Snapshot(uint self) {
        var list = new List<string>();
        IntPtr fg = GetForegroundWindow();
        EnumWindows((h, l) => {                                       // top -> bottom
            if (!IsWindowVisible(h) || IsIconic(h) || GetWindowTextLength(h) == 0) return true;
            if (GetWindow(h, 4) != IntPtr.Zero && !IsDialog(h)) return true;   // owned popups (menus, tooltips), but not dialog boxes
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
        // whole seconds since the last key press or mouse move (never what was typed), and the battery
        var li = new LASTINPUTINFO(); li.cbSize = 8;
        long idle = GetLastInputInfo(ref li) ? (long)(((uint)Environment.TickCount - li.dwTime) / 1000) : -1L;
        POWERSTATUS ps; string bat = "null";
        if (GetSystemPowerStatus(out ps) && ps.BatteryLifePercent <= 100 && (ps.BatteryFlag & 128) == 0)
            bat = "[" + ps.BatteryLifePercent + "," + (ps.ACLineStatus == 1 ? "true" : "false") + "]";
        // taskbars where they are right now (an auto-hidden one sits almost entirely off screen)
        var bars = new List<string>();
        foreach (var cls in new[] { "Shell_TrayWnd", "Shell_SecondaryTrayWnd" }) {
            IntPtr tb = IntPtr.Zero;
            while ((tb = FindWindowEx(IntPtr.Zero, tb, cls, null)) != IntPtr.Zero) {
                RECT tr;
                if (IsWindowVisible(tb) && GetWindowRect(tb, out tr))
                    bars.Add("[" + tr.L + "," + tr.T + "," + (tr.R - tr.L) + "," + (tr.B - tr.T) + "]");
            }
        }
        return "{\"pointer\":[" + p.X + "," + p.Y + "],\"idle\":" + idle + ",\"bat\":" + bat + ",\"bars\":[" + String.Join(",", bars) + "],\"windows\":[" + String.Join(",", list) + "]}";
    }
}
"@

[PiaPiaSense]::Init()
$last = ""
$n = 0
[PiaPiaSense]::StartReader()
[PiaPiaSense]::RegisterKeys()
$inbox = Join-Path $env:LOCALAPPDATA 'PiaPia\events.jsonl'
while ($true) {
    $n++
    if ($Self -gt 0 -and $n % 30 -eq 0 -and -not (Get-Process -Id $Self -ErrorAction SilentlyContinue)) { break }
    if ($Self -gt 0) { [void][PiaPiaSense]::ClickThrough([uint32]$Self, [PiaPiaSense]::Pass) }
    $k = [PiaPiaSense]::Keys()
    if ($k) { try { [IO.File]::AppendAllText($inbox, $k) } catch { } }
    $s = [PiaPiaSense]::Snapshot([uint32]$Self)
    if ($s -ne $last) { [Console]::Out.WriteLine($s); [Console]::Out.Flush(); $last = $s }
    Start-Sleep -Milliseconds 33
}
