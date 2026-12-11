; LabVIEW CANsub Windows installer
; Installs the versioned libcansub_codec DLL and cansub_root_cert.crt.
; libcansub_codec.dll is a symlink to the versioned DLL.
; PRODUCT_VERSION is passed by build_nsis.bat from CSB_VERSION in cansub_codec.h.

!include "MUI2.nsh"
!include "LogicLib.nsh"

!ifndef PRODUCT_VERSION
  !error "PRODUCT_VERSION is not set. Run Installers\Windows\build_nsis.bat."
!endif

!define PRODUCT_NAME "LabVIEW CANsub"
!define PRODUCT_PUBLISHER "Dome Automation"
!define PRODUCT_UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\LV-CANSUB"
!define INSTALL_DIR "$PROGRAMFILES64\CIF_Foundation\Libraries"
!define UNINSTALLER_NAME "lv-cansub-Uninstall.exe"
!define CODEC_DLL "libcansub_codec-${PRODUCT_VERSION}.dll"
!define CODEC_LINK "libcansub_codec.dll"
!define CERT_NAME "cansub_root_cert.crt"

Name "${PRODUCT_NAME} ${PRODUCT_VERSION}"
OutFile "lv-cansub-${PRODUCT_VERSION}.exe"
InstallDir "${INSTALL_DIR}"
RequestExecutionLevel admin
ShowInstDetails show
ShowUnInstDetails show

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_TEXT "Setup has successfully installed ${PRODUCT_NAME}.$\r$\n$\r$\nIf you are developing applications with CANsub in LabVIEW you should also install the CAN RW CANsub package using VIPM."
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

Section "Install"
  SetOutPath "${INSTALL_DIR}"
  File "resource\${CODEC_DLL}"
  File "resource\${CERT_NAME}"

  Delete "${INSTALL_DIR}\${CODEC_LINK}"
  Delete "${INSTALL_DIR}\cansub_lv_wrapper.dll"
  Delete "${INSTALL_DIR}\cansub_lv_wrapper-1.0.0.0.dll"
  System::Call 'kernel32::CreateSymbolicLinkW(w "${INSTALL_DIR}\${CODEC_LINK}", w "${CODEC_DLL}", i 0) i.r0'
  ${If} $0 = 0
    MessageBox MB_ICONSTOP "Could not create ${CODEC_LINK} as a link to ${CODEC_DLL}."
    Abort
  ${EndIf}

  WriteUninstaller "${INSTALL_DIR}\${UNINSTALLER_NAME}"

  WriteRegStr HKLM "${PRODUCT_UNINST_KEY}" "DisplayName" "${PRODUCT_NAME}"
  WriteRegStr HKLM "${PRODUCT_UNINST_KEY}" "UninstallString" "$\"${INSTALL_DIR}\${UNINSTALLER_NAME}$\""
  WriteRegStr HKLM "${PRODUCT_UNINST_KEY}" "DisplayVersion" "${PRODUCT_VERSION}"
  WriteRegStr HKLM "${PRODUCT_UNINST_KEY}" "Publisher" "${PRODUCT_PUBLISHER}"
  WriteRegStr HKLM "${PRODUCT_UNINST_KEY}" "InstallLocation" "${INSTALL_DIR}"
  WriteRegDWORD HKLM "${PRODUCT_UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKLM "${PRODUCT_UNINST_KEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  Delete "${INSTALL_DIR}\${CODEC_LINK}"
  Delete "${INSTALL_DIR}\${CODEC_DLL}"
  Delete "${INSTALL_DIR}\${CERT_NAME}"
  Delete "${INSTALL_DIR}\${UNINSTALLER_NAME}"
  DeleteRegKey HKLM "${PRODUCT_UNINST_KEY}"
SectionEnd
