#Requires AutoHotkey v2.0
#SingleInstance Force

; --- CONFIGURATION ---
ListenPort := 5301   ; Set Forza Horizon 6 "Data Out IP Port" to this number
SeguePort  := 5300   ; Set this to whatever UDP port Segue is listening on
TargetIP   := "127.0.0.1"
; ---------------------

; Initialize Winsock
wsaData := Buffer(408, 0)
if DllCall("Ws2_32\WSAStartup", "UShort", 0x0202, "Ptr", wsaData) != 0 {
    MsgBox("Failed to start Winsock.")
    ExitApp()
}

; Create non-blocking UDP socket
sock := DllCall("Ws2_32\socket", "Int", 2, "Int", 2, "Int", 17, "Ptr")
mode := Buffer(4, 0)
NumPut("UInt", 1, mode, 0)
DllCall("Ws2_32\ioctlsocket", "Ptr", sock, "Int", 0x8004667E, "Ptr", mode)

; Bind socket to ListenPort
bindAddr := CreateSockAddr(TargetIP, ListenPort)
if DllCall("Ws2_32\bind", "Ptr", sock, "Ptr", bindAddr, "Int", 16) != 0 {
    MsgBox("Could not bind to port " ListenPort ". Make sure nothing else is using it.")
    ExitApp()
}

segueAddr := CreateSockAddr(TargetIP, SeguePort)
recvBuf   := Buffer(1024, 0)

isDriving := false
lastPacketTick := 0
gameActive := false

SetTimer(WatchProcesses, 2000) ; Check every 2 seconds if FH6 or Segue is open
OnExit((*) => DllCall("Ws2_32\WSACleanup"))

WatchProcesses() {
    global gameActive, isDriving
    ; Checks if Forza Horizon 6 or Segue is running
    running := ProcessExist("ForzaHorizon6.exe") || ProcessExist("Segue.exe")

    if (running && !gameActive) {
        gameActive := true
        SetTimer(CheckTelemetry, 20)
    } else if (!running && gameActive) {
        gameActive := false
        isDriving := false
        SetTimer(CheckTelemetry, 0)
    }
}

CheckTelemetry() {
    global isDriving, lastPacketTick
    gotActivePacket := false

    loop {
        bytes := DllCall("Ws2_32\recv", "Ptr", sock, "Ptr", recvBuf, "Int", 1024, "Int", 0, "Int")
        if (bytes <= 0)
            break

        DllCall("Ws2_32\sendto", "Ptr", sock, "Ptr", recvBuf, "Int", bytes, "Int", 0, "Ptr", segueAddr, "Int", 16)

        if (bytes >= 4 && NumGet(recvBuf, 0, "Int") = 1) {
            gotActivePacket := true
            lastPacketTick := A_TickCount
        }
    }

    if (gotActivePacket && !isDriving) {
        isDriving := true
        Send("{Media_Play_Pause}")
    }
    else if (isDriving && (A_TickCount - lastPacketTick > 250)) {
        isDriving := false
        Send("{Media_Play_Pause}")
    }
}

CreateSockAddr(ip, port) {
    addr := Buffer(16, 0)
    NumPut("UShort", 2, addr, 0)
    NumPut("UShort", DllCall("Ws2_32\htons", "UShort", port, "UShort"), addr, 2)
    NumPut("UInt", DllCall("Ws2_32\inet_addr", "AStr", ip, "UInt"), addr, 4)
    return addr
}
