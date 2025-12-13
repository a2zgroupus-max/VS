; A2Z Discharge Creator Electron Installer (NSIS 3)
; Built from electron/dist/A2ZDischargeCreator-win32-x64

!include "MUI2.nsh"
!include "x64.nsh"

; Basic installer info
Name "A2Z Discharge Creator"
OutFile "dist\A2ZDischargeCreator-Setup.exe"
InstallDir "$PROGRAMFILES\A2ZDischargeCreator"

; Request admin privileges for better compatibility
RequestExecutionLevel admin

; MUI2 Settings
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_LANGUAGE "English"

; Installer sections
Section "Install"
  SetOutPath "$INSTDIR"
  
  ; Copy the entire Electron app
  File /r "dist\A2ZDischargeCreator-win32-x64\*.*"
  
  ; Create Start Menu shortcuts
  CreateDirectory "$SMPROGRAMS\A2Z Discharge Creator"
  CreateShortcut "$SMPROGRAMS\A2Z Discharge Creator\A2Z Discharge Creator.lnk" \
    "$INSTDIR\A2ZDischargeCreator.exe" "" "$INSTDIR\A2ZDischargeCreator.exe" 0
  CreateShortcut "$SMPROGRAMS\A2Z Discharge Creator\Uninstall.lnk" \
    "$INSTDIR\uninstall.exe"
  
  ; Create Desktop shortcut (optional)
  CreateShortcut "$DESKTOP\A2Z Discharge Creator.lnk" \
    "$INSTDIR\A2ZDischargeCreator.exe" "" "$INSTDIR\A2ZDischargeCreator.exe" 0
  
  ; Write uninstaller
  WriteUninstaller "$INSTDIR\uninstall.exe"
  
  ; Write registry for Add/Remove Programs
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\A2ZDischargeCreator" \
    "DisplayName" "A2Z Discharge Creator"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\A2ZDischargeCreator" \
    "UninstallString" "$INSTDIR\uninstall.exe"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\A2ZDischargeCreator" \
    "DisplayVersion" "0.1.0"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\A2ZDischargeCreator" \
    "Publisher" "a2zgroupus-max"
SectionEnd

; Uninstaller section
Section "Uninstall"
  RMDir /r "$INSTDIR"
  RMDir /r "$SMPROGRAMS\A2Z Discharge Creator"
  Delete "$DESKTOP\A2Z Discharge Creator.lnk"
  DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\A2ZDischargeCreator"
SectionEnd
