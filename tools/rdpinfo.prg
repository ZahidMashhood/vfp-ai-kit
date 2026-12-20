*-- rdpinfo.prg - how this VFP session was reached, and where files go to and come from the user.
*--   loInfo = RdpInfo()        && then loInfo.cWay, .cDownload, .cUpload, .cClient
*--   DO rdpinfo WITH "C:\out\rdpinfo.txt"   && writes the result to a file (for a headless check)
*-- cWay:      "Console", "RDP" (Remote Desktop app / mstsc / RemoteApp .rdp) or "RDP Web" (HTML5 web client)
*-- cDownload: a folder; a file copied there reaches the user ("" = none found)
*-- cUpload:   the folder the user's files come in through ("" = none found)
*-- cClient:   the client computer's name; blank for the web client; .NULL. if Windows did not answer
*-- docs/15-remote-desktop.md explains each test. Pure VFP + Win32, no class library.
lparameters tcOut

local loInfo
loInfo = RdpInfo()
if vartype(tcOut) = 'C' and !empty(tcOut)
   =strtofile('cWay='      + loInfo.cWay      + chr(13)+chr(10) + ;
              'cDownload=' + loInfo.cDownload + chr(13)+chr(10) + ;
              'cUpload='   + loInfo.cUpload   + chr(13)+chr(10) + ;
              'cClient='   + transform(loInfo.cClient) + chr(13)+chr(10) + ;
              'SESSIONNAME=' + getenv('SESSIONNAME') + chr(13)+chr(10) + 'DONE', tcOut)
endif
return loInfo

function RdpInfo()
   local loInfo, lcVirt, lcDrive, i
   loInfo = createobject('Empty')
   addproperty(loInfo, 'cWay', 'Console')
   addproperty(loInfo, 'cDownload', '')
   addproperty(loInfo, 'cUpload', '')
   addproperty(loInfo, 'cClient', .null.)

   if !IsRemoteSession()
      return loInfo
   endif
   loInfo.cWay    = 'RDP'
   loInfo.cClient = SessionInfo(10)          && WTSClientName

   *-- the web client: its virtual drive, or its PDF printer
   lcVirt = '\\tsclient\Remote Desktop Virtual Drive\'
   if directory(lcVirt) or HasPrinter('Remote Desktop Virtual Printer') ;
      or (!isnull(loInfo.cClient) and empty(loInfo.cClient))
      loInfo.cWay = 'RDP Web'
      if directory(lcVirt)
         loInfo.cDownload = lcVirt + 'Downloads\'   && the browser downloads what lands here
         loInfo.cUpload   = lcVirt + 'Uploads\'     && files the user uploaded in the web client
      endif
      return loInfo
   endif

   *-- the Remote Desktop app: the first redirected drive of the user's PC
   for i = 0 to 5
      lcDrive = '\\tsclient\' + chr(asc('C') + i) + '\'
      if directory(lcDrive)
         loInfo.cDownload = lcDrive + 'DownloadFiles\'
         loInfo.cUpload   = lcDrive + 'UploadFiles\'
         exit
      endif
   endfor
   return loInfo
endfunc

function IsRemoteSession()
   *-- SESSIONNAME is "Console" or "RDP-Tcp#n" - but it can be missing (an elevated or
   *-- COM-started process), so ask Windows as well.
   local lcName
   lcName = upper(getenv('SESSIONNAME'))
   if 'CONSOLE' $ lcName
      return .f.
   endif
   if 'RDP' $ lcName
      return .t.
   endif
   declare integer GetSystemMetrics in user32 integer nIndex
   return GetSystemMetrics(0x1000) # 0       && SM_REMOTESESSION
endfunc

function HasPrinter(tcName)
   local lnN, i
   local array laPrn[1]
   lnN = aprinters(laPrn)
   for i = 1 to lnN
      if upper(alltrim(laPrn[i, 1])) == upper(tcName)
         return .t.
      endif
   endfor
   return .f.
endfunc

function SessionInfo(tnClass)
   *-- WTSQuerySessionInformation for this session: 5 user, 6 session name, 10 client name
   local lnBuf, lnLen, lcVal, loErr
   lnBuf = 0
   lnLen = 0
   lcVal = .null.
   try
      declare integer WTSQuerySessionInformationA in wtsapi32 as zWTSQuery ;
         integer hServer, integer nSession, integer nClass, integer @ppBuf, integer @pLen
      declare WTSFreeMemory in wtsapi32 as zWTSFree integer pMem
      if zWTSQuery(0, -1, tnClass, @lnBuf, @lnLen) # 0 and lnBuf # 0
         lcVal = iif(lnLen > 0, sys(2600, lnBuf, lnLen), '')
         lcVal = left(lcVal, at(chr(0), lcVal + chr(0)) - 1)
         =zWTSFree(lnBuf)
      endif
   catch to loErr
      lcVal = .null.
   endtry
   return lcVal
endfunc
