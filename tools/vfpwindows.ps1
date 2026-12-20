# What is a hung headless VFP waiting on? Lists every window of the running vfp9 processes (or one -Id), visible or
# not, with its class and caption, and the child windows that carry text. A modal names itself in the caption
# ("Program Error", a MessageBox title); a hidden child window carries the name of the program that was running.
# Often the "modal" turns out to be VFP's own Program Error dialog (docs/04-headless-vfp.md).
#
#   .\tools\vfpwindows.ps1            # every vfp9
#   .\tools\vfpwindows.ps1 -Id 20964  # one process (run-vfp.ps1 starts its own; the developer's VFP is another)
#
# Read only: it sends nothing to the windows. Run it while the probe hangs, before run-vfp.ps1's watchdog fires.
param([int]$Id = 0)
Add-Type @"
using System; using System.Text; using System.Collections.Generic; using System.Runtime.InteropServices;
public static class VfpWin {
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc f, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr p, EnumProc f, IntPtr l);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  static string T(IntPtr h){var s=new StringBuilder(1024);GetWindowText(h,s,1024);return s.ToString();}
  static string C(IntPtr h){var s=new StringBuilder(256);GetClassName(h,s,256);return s.ToString();}
  public static List<string> Dump(uint pid){
    var r=new List<string>();
    EnumWindows((h,l)=>{uint p;GetWindowThreadProcessId(h,out p); if(p!=pid) return true;
      r.Add(string.Format("  {0} [{1}] '{2}'", IsWindowVisible(h) ? "VISIBLE" : "hidden ", C(h), T(h)));
      EnumChildWindows(h,(c,l2)=>{var t=T(c); if(t.Length>0) r.Add(string.Format("      child [{0}] '{1}'",C(c),t)); return true;},IntPtr.Zero);
      return true;},IntPtr.Zero);
    return r;}
}
"@
$procs = @(Get-Process vfp9 -ErrorAction SilentlyContinue | Where-Object { $Id -eq 0 -or $_.Id -eq $Id })
if (-not $procs) { "no vfp9 process$(if ($Id) { " with id $Id" })"; exit 1 }
foreach ($p in $procs) {
   "vfp9 $($p.Id)  started $($p.StartTime.ToString('HH:mm:ss'))  cpu $([math]::Round($p.CPU, 1)) s"
   [VfpWin]::Dump([uint32]$p.Id) | Where-Object { $_ -notmatch "\[(IME|MSCTFIME UI|OleMainThreadWndClass|CicMarshalWndClass|GDI\+ Hook Window Class|__VFP2C_\w+|DDEMLEvent|DDEMLMom|OleDdeWndClass)\]" }
}
