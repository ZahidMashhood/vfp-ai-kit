* reportshot.prg - reportshot.ps1's VFP half: renders a report with no preview window, logs every text it
* draws (page, FRX record, position, text) and saves pages as PNG. Writes only into tcOut.
* Called as:  do reportshot with <frx>, <out folder>, <max pages>, <prep program or "">, <dpi aware .T./.F.>
lparameters tcFrx, tcOut, tnPages, tcPrep, tlDpiAware
#define CRLF chr(13) + chr(10)
public gcRsLog
gcRsLog = addbs(m.tcOut) + "log.txt"
on error =strtofile("ERROR " + transform(error()) + " " + message() + " @" + program() + ":" + transform(lineno()) + CRLF, gcRsLog, 1)
if m.tlDpiAware
   *-- without this, on a display scaled above 100 % OutputPage saved only the top-left quarter of the page
   declare integer SetProcessDPIAware in user32
   =SetProcessDPIAware()
endif
set safety off
set talk off
if !empty(m.tcPrep)
   do (m.tcPrep)          && opens / prepares the data the report reads; must not show anything
endif
local loL, lnP, lnW, lnH
loL = createobject("zRsCapture")
loL.cFile = addbs(m.tcOut) + "texts.txt"
=strtofile("page" + chr(9) + "frxrec" + chr(9) + "left" + chr(9) + "top" + chr(9) + "width" + chr(9) + "height" + chr(9) + "text" + CRLF, loL.cFile, 0)
report form (m.tcFrx) object loL
loL.lCapture = .f.
lnW = loL.GetPageWidth()
lnH = loL.GetPageHeight()
=strtofile("PAGES " + transform(loL.PageTotal) + " size " + transform(lnW) + " x " + transform(lnH) + " (1/960 in)" + CRLF, gcRsLog, 1)
for lnP = 1 to min(m.tnPages, loL.PageTotal)
   *-- 150 dpi: the page is lnW / 960 inches wide
   loL.OutputPage(m.lnP, addbs(m.tcOut) + "page" + transform(m.lnP) + ".png", 104, 0, 0, int(m.lnW * 150 / 960), int(m.lnH * 150 / 960))
endfor
loL = .null.
=strtofile("DONE" + CRLF, gcRsLog, 1)
on error
return

define class zRsCapture as ReportListener
   ListenerType = 3          && render to pages in memory, no preview, no printer
   lCapture = .t.
   cFile = ""
   procedure Render(nFRXRecNo, nLeft, nTop, nWidth, nHeight, nObjectContinuationType, cContentsToBeRendered, GDIPlusImage)
      if this.lCapture
         *-- text arrives as Unicode: STRCONV(, 6) gives it back in the current code page
         =strtofile(transform(this.PageNo) + chr(9) + transform(nFRXRecNo) + chr(9) + transform(int(nLeft)) + chr(9) + ;
                    transform(int(nTop)) + chr(9) + transform(int(nWidth)) + chr(9) + transform(int(nHeight)) + chr(9) + ;
                    chrtran(strconv(nvl(cContentsToBeRendered, ""), 6), chr(13) + chr(10) + chr(9), "|| ") + CRLF, this.cFile, 1)
      endif
      dodefault(nFRXRecNo, nLeft, nTop, nWidth, nHeight, nObjectContinuationType, cContentsToBeRendered, GDIPlusImage)
      nodefault
   endproc
enddefine
