#Requires AutoHotkey v2.0 64-bit
#SingleInstance Force
Persistent
; Lee un teclado numérico USB por WinUSB (ver driver.ps1) y lanza la accion asignada a cada tecla.

PROGRAMA := "SparePad"

GUID := "{7B0C5B0E-3C55-4E0B-9E0C-1C1E5E2A4101}"  ; el mismo que pone driver.ps1: así se encuentra el teclado, sea del modelo que sea
GENERAL := A_ScriptDir "\macros.ini"  ; perfil activo, idioma, tamaño y sitio
CARPETA := A_ScriptDir "\presets"     ; un archivo por perfil
CONFIG := ""                          ; archivo del perfil activo
ENLACE := A_Startup "\" PROGRAMA ".lnk"
GUARDADO := LeerAjustes()
PROBANDO := A_Args.Length && A_Args[1] = "test"
alEncender := A_Args.Length && A_Args[1] = "inicio"  ; lo ha abierto Windows al iniciar sesión
sinIconos := alEncender  ; pedirlos entonces es lento: primero se enseña el mapa
IDIOMA := PROBANDO ? "es" : Ajuste("idioma", IdiomaDeWindows())
TEXTOS := LeerIdioma(IDIOMA)
TIPOGRAFIA := IDIOMA = "zh" ? "Microsoft YaHei UI" : "Segoe UI"
CLAUDE := "shell:AppsFolder\Claude_pzs8sxrjxfjjc!Claude"
WHATSAPP := "shell:AppsFolder\5319275A.WhatsAppDesktop_cv1g1gvanyjgm!App"
AJUSTES := "shell:AppsFolder\windows.immersivecontrolpanel_cw5n1h2txyewy!microsoft.windows.immersivecontrolpanel"
PANICO := "chrome.exe"  ; lo que cierra el botón del pánico
; Botones de voz, en los idiomas en que pueden estar las aplicaciones. Si una actualización les cambia el nombre, se corrige aquí.
INICIAR := "i)^((talk to claude|use voice mode|start (a )?(call|voice))"
    . "|hablar con claude|(iniciar|empezar|comenzar|activar|usar) .*(modo de voz|llamada|conversación de voz)"
    . "|(начать|включить|запустить|использовать) .*(голосов\S* (режим|чат)|звонок|разговор)"
    . "|(почати|розпочати|увімкнути|запустити|використ\S*) .*(голосов\S* (режим|чат)|дзвінок|розмову)"
    . "|(开始|启动|开启|启用|使用|进入).*(语音模式|语音对话|通话))"
COLGAR := "i)^((end|stop|exit|leave|close|turn off) (the )?(voice|call)|hang ?up"
    . "|colgar|(finalizar|terminar|detener|parar|salir|desactivar|cerrar|abandonar) .*(modo de voz|llamada|conversación de voz)"
    . "|(завершить|закончить|остановить|выключить|отключить|выйти|покинуть) .*(голосов\S* (режим|чат)|звон|разговор)"
    . "|(завершити|закінчити|зупинити|вимкнути|вийти|покинути) .*(голосов\S* (режим|чат)|дзвін|розмов)"
    . "|挂断|(结束|停止|退出|关闭).*(语音模式|语音对话|通话))"
VOCES := Map(9, {nombre: "Claude", exe: "claude.exe", abrir: CLAUDE}
    , 10, {nombre: "Antigravity", exe: "Antigravity.exe", abrir: EnvGet("LOCALAPPDATA") "\Programs\antigravity\Antigravity.exe"})

; código, nombre, columna, fila, ancho, alto
TECLAS := [[0x53, Tr("BloqNum"), 0, 0, 1, 1], [0x54, "/", 1, 0, 1, 1], [0x55, "*", 2, 0, 1, 1], [0x2A, Tr("Retroceso"), 3, 0, 1, 1]
    , [0x5F, "7", 0, 1, 1, 1], [0x60, "8", 1, 1, 1, 1], [0x61, "9", 2, 1, 1, 1], [0x56, "-", 3, 1, 1, 1]
    , [0x5C, "4", 0, 2, 1, 1], [0x5D, "5", 1, 2, 1, 1], [0x5E, "6", 2, 2, 1, 1], [0x57, "+", 3, 2, 1, 1]
    , [0x59, "1", 0, 3, 1, 1], [0x5A, "2", 1, 3, 1, 1], [0x5B, "3", 2, 3, 1, 1], [0x58, Tr("Intro"), 3, 3, 1, 2]
    , [0x62, "0", 0, 4, 2, 1], [0x63, Tr("Punto"), 2, 4, 1, 1]]
TIPOS := TrLista(["Nada", "Mezclador de volumen", "Abrir Claude", "Programa, archivo o web", "Atajo de teclado", "Volumen y multimedia", "Micrófono", "Siguiente perfil", "Hablar con Claude", "Hablar con Antigravity", "Spotify", "Bloquear / pánico", "WhatsApp", "Ver el escritorio"
    , "Recorte de pantalla", "Copiar texto de la pantalla", "Grabar la pantalla", "Historial del portapapeles", "Pegar sin formato", "Escribir un texto guardado", "Emojis y símbolos", "Dictado por voz", "Mover a la otra pantalla", "Media pantalla, izquierda", "Media pantalla, derecha", "Siempre encima", "Vista de tareas", "Cerrar la ventana", "Cambiar la salida de sonido", "Volumen del programa", "Suspender", "Administrador de tareas", "Brillo de la pantalla", "Modo claro / oscuro", "Luz nocturna", "Apagar la pantalla", "Vaciar la papelera"])
DETALLES := TrLista(["La tecla no hace nada.", "Abre el mezclador de Windows; otra pulsación lo cierra.", "Abre Claude o lo trae delante.", "Abre lo que elijas aquí abajo.", "Pulsa por ti una combinación de teclas.", "Controla el sonido y la reproducción de todo Windows.", "Silencia o activa todos los micrófonos a la vez. Silenciados, siempre se ve el micro tachado.", "Pasa al siguiente mapa de teclas. Está en el mismo sitio en todos los perfiles.", "Empieza la conversación de voz; otra pulsación la cuelga.", "Empieza la conversación de voz; otra pulsación la cuelga.", "Controla solo Spotify, aunque suene otra cosa.", "Mantenida 3 segundos bloquea Windows. Cuatro toques seguidos cierran Chrome.", "Abre WhatsApp; si ya está delante, lo minimiza.", "Minimiza todo; otra pulsación devuelve las ventanas."
    , "Eliges un trozo de la pantalla y se copia como imagen."
    , "Eliges un trozo de la pantalla y se copia el texto que haya, aunque sea una imagen."
    , "Abre la grabadora de Windows 11 para que elijas qué grabar."
    , "Enseña lo último que has copiado para volver a pegarlo."
    , "Pega solo el texto, sin colores, tamaños ni enlaces."
    , "Escribe por ti una firma, una dirección o una respuesta."
    , "Abre el panel de emojis de Windows donde estés escribiendo."
    , "Lo que digas se escribe donde esté el cursor."
    , "Pasa la ventana que estás usando a la siguiente pantalla."
    , "Coloca la ventana en la mitad izquierda."
    , "Coloca la ventana en la mitad derecha."
    , "Deja la ventana por encima de las demás; otra pulsación lo quita."
    , "Enseña todas las ventanas abiertas y los escritorios."
    , "Cierra la ventana que estás usando. Si hay algo sin guardar, el programa pregunta."
    , "Pasa el sonido de los altavoces a los auriculares y al revés."
    , "Cambia solo el sonido de la ventana que tienes delante."
    , "Pone el PC a dormir."
    , "Enseña qué está gastando el PC y permite cerrar lo que se cuelga."
    , "Sube o baja el brillo de las pantallas que lo permitan."
    , "Cambia Windows entre colores claros y oscuros."
    , "Pone la pantalla más cálida para cansar menos la vista."
    , "Apaga las pantallas sin suspender el PC. Vuelven al mover el ratón."
    , "Borra para siempre lo que haya en la papelera. Windows pregunta antes."])
; Cómo se listan al programar una tecla: título y acciones.
SECCIONES := [[Tr("Abrir"), [4, 3, 13]], [Tr("Sonido"), [6, 30, 11, 29, 2, 7]], [Tr("Hablar"), [9, 10]], [Tr("Capturar"), [15, 16, 17]], [Tr("Escribir"), [5, 20, 19, 18, 21, 22]]
    , [Tr("Ventanas"), [14, 27, 23, 24, 25, 26, 28]], [Tr("Sistema"), [12, 31, 36, 32, 33, 34, 35, 37]], [PROGRAMA, [8, 1]]]
CORTOS := Map(3, "Claude", 9, Tr("Con {1}", "Claude"), 10, Tr("Con {1}", "Antigravity"))  ; nombre dentro de su grupo
MEDIDAS := [[Tr("Mini"), 250, 280], [Tr("Pequeño"), 380, 400], [Tr("Mediano"), 544, 572], [Tr("Grande"), 720, 757]]
VER := 0x53  ; BloqNum: hace de Alt. Mantenida 3 s oculta el mapa; con el mapa oculto, un toque lo enseña
MANTENER := 500  ; milisegundos de clic para cambiar una tecla en vez de usarla
ALT := 0x100  ; la acción de una tecla con BloqNum se guarda con el código de la tecla + ALT
SPOTIFY := TrLista(["Reproducir / pausa", "Siguiente", "Anterior", "Subir volumen", "Bajar volumen"])
MEDIOS := TrLista(["Subir volumen", "Bajar volumen", "Silenciar", "Reproducir / pausa", "Siguiente", "Anterior"])
BRILLOS := TrLista(["Subir brillo", "Bajar brillo"])
ESTE := TrLista(["Subir este programa", "Bajar este programa", "Silenciar este programa"])
VARIANTES := Map(6, MEDIOS, 11, SPOTIFY, 30, ESTE, 33, BRILLOS)  ; acciones en las que hay que elegir una de la lista
; Acciones de Windows: nombre corto para la tecla, símbolo y las teclas que envían o la función que las hace.
HERRAMIENTAS := Map(
    15, {corto: Tr("Recorte"), glifo: 0xE7A8, teclas: "#+s"},
    16, {corto: Tr("Leer texto"), glifo: 0xE8D2, hacer: CopiarTextoDePantalla},
    17, {corto: Tr("Grabar"), glifo: 0xE714, teclas: "#+r"},
    18, {corto: Tr("Copiado"), glifo: 0xF0E3, teclas: "#v"},
    19, {corto: Tr("Pegar"), glifo: 0xE77F, hacer: PegarSinFormato},
    20, {corto: Tr("Texto"), glifo: 0xE70B, hacer: 0},
    21, {corto: Tr("Emojis"), glifo: 0xE76E, teclas: "#."},
    22, {corto: Tr("Dictar"), glifo: 0xF12E, teclas: "#h"},
    23, {corto: Tr("Otra pantalla"), glifo: 0xE8A7, teclas: "#+{Right}"},
    24, {corto: Tr("Izquierda"), glifo: 0xE90C, teclas: "#{Left}"},
    25, {corto: Tr("Derecha"), glifo: 0xE90D, teclas: "#{Right}"},
    26, {corto: Tr("Encima"), glifo: 0xE718, hacer: SiempreEncima},
    27, {corto: Tr("Ventanas"), glifo: 0xE7C4, teclas: "#{Tab}"},
    28, {corto: Tr("Cerrar"), glifo: 0xE8BB, hacer: CerrarVentana},
    29, {corto: Tr("Salida"), glifo: 0xE7F6, hacer: 0},
    31, {corto: Tr("Suspender"), glifo: 0xE708, hacer: Suspender},
    32, {corto: Tr("Tareas"), glifo: 0xE9D9, teclas: "^+{Esc}"},
    34, {corto: Tr("Claro / oscuro"), glifo: 0xE793, hacer: ModoOscuro},
    35, {corto: Tr("Luz nocturna"), glifo: 0xF08C, hacer: LuzNocturna},
    36, {corto: Tr("Pantalla"), glifo: 0xE7E8, hacer: ApagarPantalla},
    37, {corto: Tr("Papelera"), glifo: 0xE74D, hacer: VaciarPapelera})
PLAYPAUSA := Chr(0xE768) Chr(0xE769)
MEDIOS_TECLA := ["Volume_Up", "Volume_Down", "Volume_Mute", "Media_Play_Pause", "Media_Next", "Media_Prev"]
altFijo := false, altUsado := false  ; Alt dejado puesto con el ratón; BloqNum ya usado con otra tecla
brillo := Map()  ; teclas que se quedan un rato en azul: código -> cuándo se encendió
mudo := false  ; si el micrófono está silenciado; lo mantiene al día MirarMicro

if PROBANDO
    ExitApp(Prueba())
if A_Args.Length > 1 && A_Args[1] = "volumen" {  ; dice el volumen de una aplicación, sin tocarlo
    FileAppend(A_Args[2] ": " VolumenApp(A_Args[2], 0) "`n", "*", "UTF-8")
    ExitApp()
}
if A_Args.Length && A_Args[1] = "voz" {  ; dice qué botones de voz encuentra, sin pulsarlos
    for , app in VOCES {
        t0 := A_TickCount
        FileAppend(app.nombre ": " AlternarVoz(app, true) " (" A_TickCount - t0 " ms)`n", "*", "UTF-8")
    }
    ExitApp()
}

if !Presets().Length {
    DirCreate(CARPETA)
    CONFIG := CARPETA "\Principal.ini"
    FileAppend("", CONFIG, "UTF-16")  ; con BOM, para que el INI admita cualquier carácter
    Guardar(0x5F, 2, ""), Guardar(0x60, 3, "")
}
CONFIG := CARPETA "\" Ajuste("activo") ".ini"
if !FileExist(CONFIG)
    CONFIG := CARPETA "\" Presets()[1] ".ini"

DllCall("shell32\SetCurrentProcessExplicitAppUserModelID", "Str", PROGRAMA)  ; en la barra de tareas, su icono y no el de AutoHotkey
origen := 0, sobre := 0, enUso := 0, escala := 1, piezas := [], aviso := ""
TINTE := 0x12F2F5FA  ; aclarado del fondo: los dos primeros dígitos son la opacidad (00 = invisible, FF = opaco)
CONTORNO := 0xB310141B  ; borde de lo que va directamente sobre el fondo: nombre del perfil, minimizar y cerrar
; Relleno y dibujo de cada tecla, según a qué afecta. Los dos primeros dígitos del relleno son su opacidad.
COLORES := Map("neutra", [0xA61F2938, 0xFFFFFFFF], "windows", [0xB30A5460, 0xFFB8F5EE], "spotify", [0xB3125A2E, 0xFFA6F7C2], "voz", [0xD9E8EDF5, 0xFF14181F], "mudo", [0xB38A2027, 0xFFFFD9D9])
usb := 0, archivo := 0, evento := 0, anteriores := [], botones := Map(), dibujos := Map()
try TraySetIcon(A_ScriptDir "\sparepad.ico")  ; antes de crear la ventana, para que ella también lo use
CrearVentana()
CrearAvisoMicro()
CrearCandado()
A_TrayMenu.Delete()
A_TrayMenu.Add(Tr("Mostrar el mapa"), (*) => ventana.Show())
A_TrayMenu.Default := Tr("Mostrar el mapa"), A_TrayMenu.ClickCount := 1
OnMessage(0x404, (w, l, *) => l = 0x205 ? (SetTimer(MenuPrincipal.Bind(true), -1), 1) : "")  ; clic derecho junto al reloj: el mismo menú
OnMessage(0x7E, (*) => SetTimer(Colocar, -1500))  ; se ha conectado o quitado una pantalla: vuelve a su sitio
OnMessage(0x232, (w, l, m, hwnd) => hwnd = ventana.Hwnd ? GuardarSitio() : "")  ; al soltar el mapa tras moverlo o estirarlo
A_IconTip := PROGRAMA
ventana.Show("NA")  ; sin quitar el foco
; La primera, porque Windows no repinta una ventana que no se activa; las otras, por los iconos que aún no supiera dar al encender.
for espera in alEncender ? [50, 15000, 60000] : [50]
    SetTimer(RotularTodas.Bind(), -espera)
sinIconos := false
SetTimer(RepasarInicio, -5000)
MirarMicro(), SetTimer(MirarMicro, 300)
SetTimer(() => (MirarFoco(), 0), 200)
Conectar()
if !usb && !HayPreparado()  ; primera vez en este PC
    Preparar()

; ---------- Ventana ----------
CrearVentana() {
    global ventana, botonPreset
    DllCall("LoadLibrary", "Str", "gdiplus")
    si := Buffer(24, 0), NumPut("UInt", 1, si)
    DllCall("gdiplus\GdiplusStartup", "Ptr*", &ficha := 0, "Ptr", si, "Ptr", 0)
    try {  ; menús oscuros si Windows lo está (funciones sin nombre de uxtheme)
        ux := DllCall("GetModuleHandle", "Str", "uxtheme", "Ptr")
        DllCall(DllCall("GetProcAddress", "Ptr", ux, "Ptr", 135, "Ptr"), "Int", 1), DllCall(DllCall("GetProcAddress", "Ptr", ux, "Ptr", 136, "Ptr"))
    }
    ventana := Gui("-Caption +AlwaysOnTop +MinimizeBox +MinSize250x280 +0x02000000 +E0x08040000", PROGRAMA)  ; al pulsarlo no le quita el foco al programa en uso, y aun así está en la barra de tareas
    ventana.BackColor := "000000"
    DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", ventana.Hwnd, "UInt", 33, "Int*", 2, "UInt", 4)  ; esquinas redondeadas
    Transparentar(ventana)
    OnMessage(0x14, PintarFondo), OnMessage(0x84, ZonaRaton), OnMessage(0xA1, Estirar), OnMessage(0x83, (w, l, m, hwnd) => hwnd = ventana.Hwnd ? 0 : "")  ; 0x83: sin marco, tampoco al estirarla

    botonPreset := Pieza("Button", ["preset"], 20, 14, 400, 32, Activo())
    botonPreset.OnEvent("Click", (*) => MenuPrincipal())
    for t in TECLAS {
        b := Pieza("Button", t, 20 + t[3] * 128, 56 + t[4] * 92, t[5] * 128 - 8, t[6] * 92 - 8, t[2])
        b.OnEvent("Click", ((tecla, *) => Pulsar(tecla)).Bind(t))  ; solo con el teclado: del ratón se encarga RatonBaja
        botones[t[1]] := b
        Rotular(t)
    }
    Pieza("Button", ["minimizar"], 428, 8, 46, 42, Tr("Minimizar")).OnEvent("Click", (*) => ventana.Minimize())
    Pieza("Button", ["cerrar"], 478, 8, 46, 42, Tr("Cerrar")).OnEvent("Click", (*) => ventana.Hide())

    ventana.OnEvent("Size", Ajustar)
    ventana.OnEvent("DropFiles", SoltarArchivo)
    ventana.OnEvent("ContextMenu", (g, c, *) => (t := c ? TeclaDe(c.Hwnd) : 0) ? Editar(t) : "")  ; clic derecho, o la tecla de menú
    OnMessage(0x201, RatonBaja), OnMessage(0x203, RatonBaja), OnMessage(0x200, RatonMueve), OnMessage(0x202, RatonSube)
    ventana.Show("Hide w" Ajuste("ancho", 544) " h" Max(280, Ajuste("alto", 572)))
    Colocar()
}
Transparentar(g) {  ; con una región vacía, Windows respeta la transparencia de cada píxel sin desenfocar lo de detrás
    bb := Buffer(24, 0), NumPut("UInt", 3, "Int", 1, "Ptr", DllCall("CreateRectRgn", "Int", 0, "Int", 0, "Int", -1, "Int", -1, "Ptr"), bb)
    DllCall("dwmapi\DwmEnableBlurBehindWindow", "Ptr", g.Hwnd, "Ptr", bb)
}
; Lleva el mapa al sitio guardado (x, y), si cae en alguna pantalla conectada.
Colocar() {
    x := Ajuste("x"), y := Ajuste("y")
    if IsInteger(x) && IsInteger(y) && DllCall("MonitorFromPoint", "Int64", (y + 60) << 32 | (x + 60) & 0xFFFFFFFF, "UInt", 0, "Ptr") && !DllCall("IsIconic", "Ptr", ventana.Hwnd)
        DllCall("SetWindowPos", "Ptr", ventana.Hwnd, "Ptr", 0, "Int", x, "Int", y, "Int", 0, "Int", 0, "UInt", 0x15)  ; sin cambiar tamaño, orden ni foco
}
Pieza(clase, t, x, y, w, h, texto) {
    c := ventana.Add(clase, Format("x{} y{} w{} h{}", x, y, w, h), texto)
    c.OnNotify(-12, Pintar.Bind(t))  ; NM_CUSTOMDRAW: sigue siendo un control normal, solo cambia el dibujo
    piezas.Push([c, x, y, w, h])
    return c
}
Ajustar(g, estadoVentana, ancho, alto) {
    global escala
    if estadoVentana = -1  ; minimizada
        return
    kx := ancho / 544, ky := alto / 524, escala := Min(kx, ky)
    for p in piezas
        p[1].Move(Round(p[2] * kx), Round(p[3] * ky), Round(p[4] * kx), Round(p[5] * ky))
    WinRedraw(ventana)
}
GuardarSitio() {
    if DllCall("IsZoomed", "Ptr", ventana.Hwnd) || DllCall("IsIconic", "Ptr", ventana.Hwnd)
        return
    ventana.GetClientPos(, , &w, &h), rc := Buffer(16), DllCall("GetWindowRect", "Ptr", ventana.Hwnd, "Ptr", rc)
    GuardarAjustes("ancho", w, "alto", h, "x", NumGet(rc, 0, "Int"), "y", NumGet(rc, 4, "Int"))
}
; Cambia el tamaño sin despegarse de la esquina de la pantalla que tenga más cerca, y sin salirse.
Dimensionar(ancho, alto) {
    info := Buffer(40, 0), NumPut("UInt", 40, info), rc := Buffer(16)
    DllCall("GetMonitorInfoW", "Ptr", DllCall("MonitorFromWindow", "Ptr", ventana.Hwnd, "UInt", 2, "Ptr"), "Ptr", info)
    L := NumGet(info, 20, "Int"), T := NumGet(info, 24, "Int"), R := NumGet(info, 28, "Int"), B := NumGet(info, 32, "Int")
    DllCall("GetWindowRect", "Ptr", ventana.Hwnd, "Ptr", rc)
    x := NumGet(rc, 0, "Int"), y := NumGet(rc, 4, "Int"), x2 := NumGet(rc, 8, "Int"), y2 := NumGet(rc, 12, "Int")
    k := A_ScreenDPI / 96, menor := Min(1, (R - L) / (ancho * k), (B - T) / (alto * k))
    w := Round(ancho * k * menor), h := Round(alto * k * menor)
    x := Max(L, Min(R - w, x + x2 > L + R ? x2 - w : x)), y := Max(T, Min(B - h, y + y2 > T + B ? y2 - h : y))
    DllCall("SetWindowPos", "Ptr", ventana.Hwnd, "Ptr", 0, "Int", x, "Int", y, "Int", w, "Int", h, "UInt", 0x14)
    GuardarSitio()
}

; Windows solo deja estirar ventanas con marco: se le pone mientras dura el gesto.
Estirar(zona, l, m, hwnd) {
    if hwnd != ventana.Hwnd || zona < 10 || zona > 17
        return
    estilo := DllCall("GetWindowLongW", "Ptr", hwnd, "Int", -16, "Int")
    DllCall("SetWindowLongW", "Ptr", hwnd, "Int", -16, "Int", estilo | 0x40000)
    DllCall("DefWindowProcW", "Ptr", hwnd, "UInt", m, "Ptr", zona, "Ptr", l)  ; no vuelve hasta soltar el botón
    DllCall("SetWindowLongW", "Ptr", hwnd, "Int", -16, "Int", estilo)
    return 0
}
; Sin barra de título: los bordes cambian el tamaño y el fondo sirve para mover la ventana.
ZonaRaton(w, l, m, hwnd) {
    if hwnd != ventana.Hwnd
        return
    rc := Buffer(16), DllCall("GetWindowRect", "Ptr", hwnd, "Ptr", rc)
    x := l << 48 >> 48, y := l << 32 >> 48, b := 7
    izq := x < NumGet(rc, 0, "Int") + b, arr := y < NumGet(rc, 4, "Int") + b
    der := x >= NumGet(rc, 8, "Int") - b, aba := y >= NumGet(rc, 12, "Int") - b
    if arr
        return izq ? 13 : der ? 14 : 12
    if aba
        return izq ? 16 : der ? 17 : 15
    return izq ? 10 : der ? 11 : 2
}

PonerEstado(texto, bien) {  ; solo se avisa cuando algo va mal, junto al nombre del preset
    global aviso := bien ? "" : "  ·  " texto
    A_IconTip := PROGRAMA aviso
    Repintar(botonPreset)
}
Capa() => altFijo || Mantenida(VER) ? ALT : 0
Rotular(t) {
    nombre := t[2]
    for capa in t[1] = VER ? [0] : [0, ALT] {
        c := t[1] + capa, a := Leer(c), callado := a.tipo = 7 && mudo, propio := callado ? 0 : IconoPropio(a.icono)  ; silenciado manda el micro tachado
        if dibujos.Has(c) && dibujos[c].icono
            DllCall("DestroyIcon", "Ptr", dibujos[c].icono)
        dibujos[c] := {vacia: a.tipo = 1, texto: a.tipo = 1 ? "" : Describir(a), icono: propio || Icono(a), glifo: Glifo(a), voz: !propio && (a.tipo = 9 || a.tipo = 10), color: callado ? "mudo" : Afecta(a)
            , brilla: a.tipo = 7 || a.tipo = 6 && a.valor = 3}
        nombre .= (capa ? "; " Tr("con Alt") ": " : ": ") Describir(a)
    }
    botones[t[1]].Text := nombre  ; lo que leen los lectores de pantalla
    Repintar(botones[t[1]])
}
Afecta(a) {
    switch a.tipo {
        case 2, 6, 29: return "windows"  ; el sonido de todo el PC
        case 11: return "spotify"
        case 9, 10: return "voz"
    }
    return "neutra"
}
RotularTodas() {
    for t in TECLAS
        Rotular(t)
}
; Si la tecla tiene, en cualquiera de las dos capas, una acción que cumpla la condición.
Tiene(t, condicion) => t[1] != VER && (condicion(Leer(t[1])) || condicion(Leer(t[1] + ALT)))

; Icono real del programa, sin la flecha de acceso directo, o 0 si no tiene.
Icono(a, pedir := true) {
    if sinIconos
        return 0
    if a.tipo = 4 && (web := DireccionWeb(a.valor)) != "" && (deWeb := IconoWeb(web, pedir))
        return deWeb
    ruta := a.tipo = 3 || a.tipo = 9 ? CLAUDE : a.tipo = 10 ? VOCES[10].abrir : a.tipo = 13 ? WHATSAPP : a.tipo = 4 ? a.valor : ""
    info := Buffer(696, 0)
    if EsApp(ruta) {
        if DllCall("shell32\SHParseDisplayName", "Str", ruta, "Ptr", 0, "Ptr*", &pidl := 0, "UInt", 0, "Ptr", 0)
            return 0
        lista := DllCall("shell32\SHGetFileInfoW", "Ptr", pidl, "UInt", 0, "Ptr", info, "UInt", 696, "UInt", 0x4008, "Ptr")
        DllCall("ole32\CoTaskMemFree", "Ptr", pidl)
    } else if ruta != "" && FileExist(ruta)
        lista := DllCall("shell32\SHGetFileInfoW", "Str", ruta, "UInt", 0, "Ptr", info, "UInt", 696, "UInt", 0x4000, "Ptr")
    else
        return 0
    ; Se pide el dibujo base de la lista del sistema: la flecha es una capa aparte.
    return lista ? DllCall("comctl32\ImageList_GetIcon", "Ptr", lista, "Int", NumGet(info, 8, "Int"), "UInt", 1, "Ptr") : 0
}
; La dirección, si la tecla abre una página web (también desde un acceso directo .url), o "".
DireccionWeb(v) {
    if v ~= "i)\.url$" && FileExist(v)
        v := IniRead(v, "InternetShortcut", "URL", "")
    return v ~= "i)^https?://" ? v : v ~= "i)^www\." ? "https://" v : ""
}
; Icono de la propia página, guardado en "iconos". Si aún no está, lo pide y devuelve 0; al llegar se redibuja la tecla.
IconoWeb(web, pedir) {  ; sin "pedir" no descarga nada: mientras se escribe la dirección
    static pedidos := Map()
    archivo := A_ScriptDir "\iconos\" SubStr(RegExReplace(RegExReplace(web, "i)^https?://|[?#].*$"), "[^\w.-]", "_"), 1, 120)
    if FileExist(archivo)
        return CargarIcono(archivo)
    if !pedir || pedidos.Has(web)  ; un solo intento cada vez que se abre el programa
        return 0
    pedidos[web] := true
    DirCreate(A_ScriptDir "\iconos")
    Run(Format('"{}" "{}\iconos.ahk" "{}" "{}"', A_AhkPath, A_ScriptDir, StrReplace(web, '"', "%22"), archivo), , , &pid)
    SetTimer(Esperar, 400)
    return 0
    Esperar() {
        if ProcessExist(pid)
            return
        SetTimer(Esperar, 0)
        if FileExist(archivo)
            for t in TECLAS
                if Tiene(t, a => a.tipo = 4 && DireccionWeb(a.valor) = web)
                    Rotular(t)
    }
}
CargarIcono(archivo) {
    if icono := DllCall("LoadImageW", "Ptr", 0, "Str", archivo, "UInt", 1, "Int", 48, "Int", 48, "UInt", 0x10, "Ptr")  ; .ico
        return icono
    if DllCall("gdiplus\GdipCreateBitmapFromFile", "Str", archivo, "Ptr*", &mapa := 0)
        return 0
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", 48, "Int", 48, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &chico := 0)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", chico, "Ptr*", &g := 0), DllCall("gdiplus\GdipSetInterpolationMode", "Ptr", g, "Int", 7)
    DllCall("gdiplus\GdipGetImageWidth", "Ptr", mapa, "UInt*", &w := 0), DllCall("gdiplus\GdipGetImageHeight", "Ptr", mapa, "UInt*", &h := 0)
    k := 48 / Max(w, h, 1), w := Max(1, Round(w * k)), h := Max(1, Round(h * k))  ; sin deformar las que no son cuadradas
    DllCall("gdiplus\GdipDrawImageRectI", "Ptr", g, "Ptr", mapa, "Int", (48 - w) // 2, "Int", (48 - h) // 2, "Int", w, "Int", h)
    DllCall("gdiplus\GdipCreateHICONFromBitmap", "Ptr", chico, "Ptr*", &icono)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g), DllCall("gdiplus\GdipDisposeImage", "Ptr", chico), DllCall("gdiplus\GdipDisposeImage", "Ptr", mapa)
    return icono
}
EsApp(v) => InStr(v, "shell:AppsFolder\") = 1
NombreApp(v) {
    static nombres := Map()
    if !nombres.Has(v) {
        id := SubStr(v, StrLen("shell:AppsFolder\") + 1), nombre := ""
        try nombre := ComObject("Shell.Application").NameSpace("shell:AppsFolder").ParseName(id).Name
        if nombre = ""  ; recién encendido el PC, Windows aún no lo sabe: no se recuerda
            return id
        nombres[v] := nombre
    }
    return nombres[v]
}
; Símbolo de Segoe Fluent Icons para lo que no tiene icono propio.
Glifo(a) {
    switch a.tipo {
        case 1: return Chr(0xE710)
        case 2: return Chr(0xE9E9)
        case 3: return Chr(0xE8BD)
        case 4: return Chr(a.valor ~= "i)^(https?://|www\.)" ? 0xE774 : 0xE8E5)
        case 5: return Chr(0xE765)
        case 7: return Chr(mudo ? 0xEC54 : 0xE720)
        case 8: return Chr(0xE8AB)
        case 9, 10: return Chr(0xE717)
        case 11: return a.valor = 1 ? PLAYPAUSA : Chr([0, 0xE893, 0xE892, 0xE995, 0xE993][a.valor])
        case 99: return Chr(0xE890)
        case 6: return a.valor = 4 ? PLAYPAUSA : Chr([0xE995, 0xE993, 0xE74F, 0, 0xE893, 0xE892][a.valor])
        case 12: return Chr(0xE72E)
        case 13: return Chr(0xE8BD)
        case 14: return Chr(0xE7F4)
        case 30: return Chr([0xE995, 0xE993, 0xE74F][a.valor])
        case 33: return Chr([0xE706, 0xEC8A][a.valor])
        default: return Chr(HERRAMIENTAS[a.tipo].glifo)
    }
}

; Prepara un mapa de bits con transparencia, deja dibujar en él y lo copia tal cual a la ventana.
Lienzo(hdc, w, h, dibujar, fondo := TINTE) {
    bi := Buffer(40, 0), NumPut("UInt", 40, "Int", w, "Int", -h, "UShort", 1, "UShort", 32, bi)
    mem := DllCall("CreateCompatibleDC", "Ptr", hdc, "Ptr")
    dib := DllCall("CreateDIBSection", "Ptr", mem, "Ptr", bi, "UInt", 0, "Ptr*", &bits := 0, "Ptr", 0, "UInt", 0, "Ptr")
    previo := DllCall("SelectObject", "Ptr", mem, "Ptr", dib, "Ptr")
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", w, "Int", h, "Int", w * 4, "Int", 0xE200B, "Ptr", bits, "Ptr*", &mapa := 0)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", mapa, "Ptr*", &g := 0)
    DllCall("gdiplus\GdipGraphicsClear", "Ptr", g, "UInt", fondo)
    DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4), DllCall("gdiplus\GdipSetTextRenderingHint", "Ptr", g, "Int", 3)
    dibujar(g, mem)
    DllCall("gdiplus\GdipFlush", "Ptr", g, "Int", 1)
    DllCall("BitBlt", "Ptr", hdc, "Int", 0, "Int", 0, "Int", w, "Int", h, "Ptr", mem, "Int", 0, "Int", 0, "UInt", 0xCC0020)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g), DllCall("gdiplus\GdipDisposeImage", "Ptr", mapa)
    DllCall("SelectObject", "Ptr", mem, "Ptr", previo), DllCall("DeleteObject", "Ptr", dib), DllCall("DeleteDC", "Ptr", mem)
}
PintarFondo(hdc, l, m, hwnd) {
    if hwnd = candado.Hwnd {
        candado.GetClientPos(, , &w, &h)
        Lienzo(hdc, w, h, PintarCandado.Bind(w), 0)
        return 1
    }
    if hwnd != ventana.Hwnd
        return
    rc := Buffer(16), DllCall("GetClientRect", "Ptr", hwnd, "Ptr", rc)
    if (w := NumGet(rc, 8, "Int")) && (h := NumGet(rc, 12, "Int"))
        Lienzo(hdc, w, h, (*) => 0)
    return 1
}
Pintar(t, boton, nm) {
    if NumGet(nm, 24, "UInt") != 1  ; CDDS_PREPAINT
        return 0
    w := NumGet(nm, 48, "Int"), h := NumGet(nm, 52, "Int"), s := NumGet(nm, 64, "UInt")
    if w > 0 && h > 0
        Lienzo(NumGet(nm, 32, "Ptr"), w, h, Dibujar)
    return 4  ; CDRF_SKIPDEFAULT

    Dibujar(g, mem) {
        if t[1] = "cerrar" || t[1] = "minimizar"
            return Circulo(g, w, h, t[1] = "cerrar", s)
        dpi := A_ScreenDPI / 96, e := escala * dpi
        plano := t.Length = 1, codigo := plano || t[1] = VER ? t[1] : t[1] + Capa(), d := plano ? {vacia: false, color: ""} : dibujos[codigo]
        encima := (s & 0x40) || sobre = t
        ; Azul: mientras se pulsa o, en las teclas que "brillan", lo que diga su cuenta atrás.
        azul := s & 1 || origen = t ? 1 : plano ? 0 : t[1] = VER ? !!Capa() : d.brilla ? Nivel(codigo) : Mantenida(t[1])
        conFoco := (s & 0x10) && !(SendMessage(0x129, 0, 0, boton) & 1)  ; solo al moverse con el teclado
        libre := d.vacia && t[1] != VER, claro := !plano && d.color = "voz"
        fondo := plano ? (encima ? 0x26000000 : 0) : libre ? 0x26283244 : COLORES[d.color][1]
        if encima && !plano
            fondo := Mezclar(fondo, 0xFFFFFFFF, claro ? 1 : 0.2)
        fondo := Mezclar(fondo, 0xE62F6FED, azul), tinta := plano ? 0xFFFFFFFF : Mezclar(libre ? 0x99FFFFFF : COLORES[d.color][2], 0xFFFFFFFF, azul), nombre := plano || claro || libre ? tinta : 0xFFFFFFFF  ; los textos, siempre en blanco: teñidos se leían mal
        borde := conFoco ? (plano ? 0xFF2F6FED : 0xFFFFFFFF) : Mezclar(libre ? 0x99FFFFFF : claro ? 0x4010141B : 0, 0xB38AB4FF, azul)

        p := Redondo(w, h, 20 * e)
        DllCall("gdiplus\GdipCreateSolidFill", "UInt", fondo, "Ptr*", &relleno := 0)
        DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", relleno, "Ptr", p)
        DllCall("gdiplus\GdipCreatePen1", "UInt", borde, "Float", conFoco ? 2 * dpi : dpi, "Int", 2, "Ptr*", &lapiz := 0)
        if libre && !conFoco {  ; a rayas, claras sobre un trazo oscuro para verse en cualquier fondo: está disponible
            DllCall("gdiplus\GdipCreatePen1", "UInt", 0x6610141B, "Float", dpi, "Int", 2, "Ptr*", &debajo := 0)
            DllCall("gdiplus\GdipDrawPath", "Ptr", g, "Ptr", debajo, "Ptr", p), DllCall("gdiplus\GdipDeletePen", "Ptr", debajo)
            DllCall("gdiplus\GdipSetPenDashStyle", "Ptr", lapiz, "Int", 1)
        }
        DllCall("gdiplus\GdipDrawPath", "Ptr", g, "Ptr", lapiz, "Ptr", p)
        DllCall("gdiplus\GdipDeletePen", "Ptr", lapiz), DllCall("gdiplus\GdipDeleteBrush", "Ptr", relleno), DllCall("gdiplus\GdipDeletePath", "Ptr", p)

        letra := Max(7.5 * dpi, 9 * e)
        if plano {
            Escribir(g, Chr(0xE70D), Fuente(letra * 1.1, 0, "Segoe Fluent Icons"), tinta, 2 * dpi, 0, letra * 2.4, h, 1, true)
            Escribir(g, boton.Text aviso, Fuente(letra, 1, TIPOGRAFIA), tinta, 2 * dpi + letra * 2.4, 0, w - letra * 2.6, h, 0, true)
            return
        }
        ; En pequeño no caben los tres datos: solo el dibujo.
        mini := h < 66 * dpi || w < 84 * dpi, lado := Round(mini ? Min(32 * dpi, h * 0.62, w * 0.62) : 32 * Min(e, 1.5 * dpi))
        ; Hablar lleva un teléfono grande junto al icono, para distinguirla de la tecla que solo abre el programa.
        doble := d.voz && d.icono, alta := doble && h > w * 1.4
        if doble && !alta
            lado := Min(lado, Round(w * 0.46))
        arriba := (mini ? (h - lado) / 2 : h / 2 - 21 * e) - (alta ? lado * 0.5 : 0), izq := (w - lado) / 2 - (doble && !alta ? lado * 0.46 : 0)
        if !mini
            Escribir(g, t[2], Fuente(letra, 1, TIPOGRAFIA), nombre, 8 * e, 5 * e, w - 12 * e, letra * 2, 0)
        if t[1] = VER {  ; el ojo y, a su lado, "/Alt"
            Escribir(g, d.glifo, Fuente(lado * 0.5, 0, "Segoe Fluent Icons"), tinta, 0, arriba - 2, w * 0.5, lado + 4, 2)
            Escribir(g, "/Alt", Fuente(Max(letra, lado * 0.32), 1, TIPOGRAFIA), tinta, w * 0.5, arriba - 2, w * 0.5, lado + 4, 0)
        } else if !d.icono
            Escribir(g, d.glifo, Fuente(lado * (libre ? 0.42 : 0.6), 0, "Segoe Fluent Icons"), tinta, 0, arriba - 2, w, lado + 4, 1)
        if !mini
            Escribir(g, d.texto, Fuente(letra, 0, TIPOGRAFIA), nombre, 2 * e, h / 2 + 14 * e + (alta ? lado * 0.5 : 0), w - 4 * e, letra * 2.2, 1)
        if d.icono {
            DllCall("gdiplus\GdipFlush", "Ptr", g, "Int", 1)
            DllCall("DrawIconEx", "Ptr", mem, "Int", Round(izq), "Int", Round(arriba), "Ptr", d.icono, "Int", lado, "Int", lado, "UInt", 0, "Ptr", 0, "UInt", 3)
            if doble
                Escribir(g, d.glifo, Fuente(lado * 0.56, 0, "Segoe Fluent Icons"), tinta, alta ? 0 : izq + lado * 0.96, arriba + (alta ? lado * 0.96 : 0), alta ? w : lado, lado, 1)
        }
    }
}
; En vez de Redraw(): AutoHotkey no repinta si la ventana se restauró sin pasar por su Show(), y la tecla se quedaba en azul.
Repintar(control) => DllCall("InvalidateRect", "Ptr", control.Hwnd, "Ptr", 0, "Int", 1)
Redondo(w, h, r) {  ; contorno de un botón, con esquinas de diámetro "r"
    DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", &p := 0), x := w - 2 - r, y := h - 2 - r
    for q in [[1, 1, 180], [x, 1, 270], [x, y, 0], [1, y, 90]]
        DllCall("gdiplus\GdipAddPathArc", "Ptr", p, "Float", q[1], "Float", q[2], "Float", r, "Float", r, "Float", q[3], "Float", 90)
    DllCall("gdiplus\GdipClosePathFigure", "Ptr", p)
    return p
}
; Color entre "a" (k = 0) y "b" (k = 1), con su transparencia.
Mezclar(a, b, k) {
    c := 0
    for n in [24, 16, 8, 0]
        c |= Round((a >> n & 255) * (1 - k) + (b >> n & 255) * k) << n
    return c
}
; Azul durante 3 segundos y después se desvanece.
Encender(codigo) {
    brillo[codigo] := A_TickCount
    SetTimer(Apagar, 30)
    if botones.Has(codigo & 0xFF)
        Repintar(botones[codigo & 0xFF])
}
Apagar() {
    for c, desde in brillo.Clone() {
        if A_TickCount - desde < 3000
            continue
        if A_TickCount - desde >= 3600
            brillo.Delete(c)
        Repintar(botones[c & 0xFF])
    }
    if !brillo.Count
        SetTimer(Apagar, 0)
}
Nivel(codigo) => brillo.Has(codigo) ? Max(0, Min(1, 1 - (A_TickCount - brillo[codigo] - 3000) / 600)) : 0
Mantenida(codigo) {  ; vale para las dos capas: es la misma tecla
    for c in anteriores
        if c = (codigo & 0xFF)
            return true
    return false
}
; Minimizar y cerrar: solo el símbolo; el círculo, estilo Aero, aparece al pasar el ratón.
Circulo(g, w, h, cerrar, s) {
    d := Min(w, h) - 3, x := (w - d) / 2, y := (h - d) / 2
    encima := s & 0x41, foco := (s & 0x10) && (s & 0x40) = 0 && !(SendMessage(0x129, 0, 0, ventana) & 1)
    if encima {
        Ovalo(x, y, d, d, cerrar ? 0xD9F0808A : 0xD98AB4FF, cerrar ? 0xD9C42B1C : 0xD92F6FED)
        Ovalo(x + d * 0.14, y + d * 0.05, d * 0.72, d * 0.46, 0x66FFFFFF, 0x05FFFFFF)
    }
    cx := w / 2, cy := h / 2, r := d * 0.2, fino := Max(1.4, d * 0.05)
    ; Cada trazo claro lleva debajo otro oscuro más ancho, para verse sobre cualquier fondo.
    for capa in [[CONTORNO, 2.6, CONTORNO, fino + 2], [foco ? 0xFF8AB4FF : 0xCCFFFFFF, foco ? 2 : 1, 0xFFFFFFFF, fino]] {
        DllCall("gdiplus\GdipCreatePen1", "UInt", capa[1], "Float", capa[2], "Int", 2, "Ptr*", &lapiz := 0)
        if encima || foco
            DllCall("gdiplus\GdipDrawEllipse", "Ptr", g, "Ptr", lapiz, "Float", x, "Float", y, "Float", d, "Float", d)
        DllCall("gdiplus\GdipDeletePen", "Ptr", lapiz)
        ; El símbolo se traza desde el centro exacto: con letra quedaba algo descentrado.
        DllCall("gdiplus\GdipCreatePen1", "UInt", capa[3], "Float", capa[4], "Int", 2, "Ptr*", &lapiz := 0)
        for q in cerrar ? [[-r, -r, r, r], [-r, r, r, -r]] : [[-r, 0, r, 0]]
            DllCall("gdiplus\GdipDrawLine", "Ptr", g, "Ptr", lapiz, "Float", cx + q[1], "Float", cy + q[2], "Float", cx + q[3], "Float", cy + q[4])
        DllCall("gdiplus\GdipDeletePen", "Ptr", lapiz)
    }

    Ovalo(x, y, w, h, arriba, abajo) {
        rc := Buffer(16), NumPut("Float", x, "Float", y - 1, "Float", w, "Float", h + 2, rc)
        DllCall("gdiplus\GdipCreateLineBrushFromRect", "Ptr", rc, "UInt", arriba, "UInt", abajo, "Int", 1, "Int", 3, "Ptr*", &pincel := 0)
        DllCall("gdiplus\GdipFillEllipse", "Ptr", g, "Ptr", pincel, "Float", x, "Float", y, "Float", w, "Float", h)
        DllCall("gdiplus\GdipDeleteBrush", "Ptr", pincel)
    }
}
Fuente(puntos, estilo, nombre) {
    static hechas := Map()
    puntos := Round(puntos * 2) / 2, clave := puntos "|" estilo "|" nombre
    if !hechas.Has(clave) {
        DllCall("gdiplus\GdipCreateFontFamilyFromName", "Str", nombre, "Ptr", 0, "Ptr*", &familia := 0)
        DllCall("gdiplus\GdipCreateFont", "Ptr", familia, "Float", puntos * 96 / 72, "Int", estilo, "Int", 2, "Ptr*", &letra := 0)  ; en píxeles
        DllCall("gdiplus\GdipDeleteFontFamily", "Ptr", familia)
        hechas[clave] := letra
    }
    return hechas[clave]
}
Escribir(g, texto, letra, color, x, y, w, h, alineado, contorno := false) {
    DllCall("gdiplus\GdipCreateStringFormat", "Int", 0x1000, "Int", 0, "Ptr*", &formato := 0)  ; una sola línea
    DllCall("gdiplus\GdipSetStringFormatAlign", "Ptr", formato, "Int", alineado)
    DllCall("gdiplus\GdipSetStringFormatLineAlign", "Ptr", formato, "Int", 1)
    DllCall("gdiplus\GdipSetStringFormatTrimming", "Ptr", formato, "Int", 3)  ; "..." si no cabe
    ; Debajo va una sombra o, si el texto no tiene tecla detrás, un borde por los cuatro lados.
    capas := (color >> 8 & 255) < 0x40 ? [[0, 0, color]] : contorno ? [[-1, -1, 0x8010141B], [1, -1, 0x8010141B], [-1, 1, 0x8010141B], [1, 1, 0x8010141B], [0, 0, color]] : [[1, 1, 0xB3000000], [0, 0, color]]
    for capa in capas {
        rc := Buffer(16), NumPut("Float", x + capa[1], "Float", y + capa[2], "Float", w, "Float", h, rc)
        DllCall("gdiplus\GdipCreateSolidFill", "UInt", capa[3], "Ptr*", &tinta := 0)
        DllCall("gdiplus\GdipDrawString", "Ptr", g, "Str", texto, "Int", -1, "Ptr", letra, "Ptr", rc, "Ptr", formato, "Ptr", tinta)
        DllCall("gdiplus\GdipDeleteBrush", "Ptr", tinta)
    }
    DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", formato)
}
CambiarInicio(si) {
    try PonerInicio(si)
    catch as e
        MsgBox(Tr("No he podido cambiar el inicio con Windows:") "`n" e.Message, PROGRAMA, "Icon! Owner" ventana.Hwnd)
}
; Tarea de inicio de sesión: Windows deja la carpeta Inicio para el final, más de un minuto si hay muchos programas.
Tareas() {
    servicio := ComObject("Schedule.Service"), servicio.Connect()
    return {servicio: servicio, carpeta: servicio.GetFolder("\")}
}
InicioPuesto() {
    try return (Tareas().carpeta.GetTask(PROGRAMA), 1)
    return FileExist(ENLACE) ? 1 : 0
}
PonerInicio(si) {
    if !si {
        try Tareas().carpeta.DeleteTask(PROGRAMA, 0)
        if FileExist(ENLACE)
            FileDelete(ENLACE)
        if InicioPuesto()
            throw Error(PROGRAMA)
        return
    }
    try {
        t := Tareas(), tarea := t.servicio.NewTask(0), usuario := A_ComputerName "\" A_UserName
        if dominio := EnvGet("USERDOMAIN")
            usuario := dominio "\" A_UserName
        tarea.Triggers.Create(9).UserId := usuario  ; al iniciar sesión
        orden := tarea.Actions.Create(0), orden.Path := A_AhkPath, orden.Arguments := '"' A_ScriptFullPath '" inicio', orden.WorkingDirectory := A_ScriptDir
        a := tarea.Settings, a.DisallowStartIfOnBatteries := false, a.StopIfGoingOnBatteries := false, a.ExecutionTimeLimit := "PT0S", a.Priority := 4
        t.carpeta.RegisterTaskDefinition(PROGRAMA, tarea, 6, usuario, , 3)
    } catch {  ; un PC de empresa puede prohibir las tareas: queda la carpeta Inicio, más lenta
        FileCreateShortcut(A_AhkPath, ENLACE, A_ScriptDir, '"' A_ScriptFullPath '" inicio', PROGRAMA, A_ScriptDir "\sparepad.ico")
        return
    }
    if FileExist(ENLACE)
        FileDelete(ENLACE)
}
RepasarInicio() {  ; si se ha movido la carpeta o aún usa el acceso directo antiguo
    if InicioPuesto()
        try PonerInicio(true)
}

; Colores de las ventanas, claros u oscuros como los tenga puestos Windows.
Tema() {
    oscuro := !RegRead("HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize", "AppsUseLightTheme", 1)
    return oscuro ? {oscuro: true, fondo: "1B212B", campo: "283244", texto: "E8EDF5", suave: "A9B4C6"} : {oscuro: false, fondo: "FFFFFF", campo: "FFFFFF", texto: "1F2530", suave: "5B6472"}
}
Vestir(g) {  ; con todos los controles ya puestos y antes de enseñarla
    q := Tema()
    if !q.oscuro
        return
    DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", g.Hwnd, "UInt", 20, "Int*", 1, "UInt", 4)  ; barra de título
    for c in g {
        if c.Type = "Button" && c.Text != "" && !c.HasProp("propio")
            c.OnNotify(-12, PintarBoton)
        else if c.Type ~= "^(Edit|TreeView|ListView|ListBox|DDL)$" {
            c.Opt("Background" q.campo " c" q.texto)
            DllCall("uxtheme\SetWindowTheme", "Ptr", c.Hwnd, "Str", c.Type = "DDL" ? "DarkMode_CFD" : "DarkMode_Explorer", "Ptr", 0)
        }
    }
}
PintarBoton(boton, nm) {  ; los botones oscuros de Windows llevan un borde blanco y no distinguen el principal
    if NumGet(nm, 24, "UInt") != 1
        return 0
    w := NumGet(nm, 48, "Int"), h := NumGet(nm, 52, "Int"), s := NumGet(nm, 64, "UInt")
    Lienzo(NumGet(nm, 32, "Ptr"), w, h, Dibujar, 0xFF000000 | ("0x" Tema().fondo))
    return 4
    Dibujar(g, mem) {
        principal := (ControlGetStyle(boton) & 15) = 1, dpi := A_ScreenDPI / 96, p := Redondo(w, h, 8 * dpi)
        fondo := s & 4 ? 0xFF222A36 : principal ? 0xFF2F6FED : 0xFF344056
        DllCall("gdiplus\GdipCreateSolidFill", "UInt", s & 0x41 ? Mezclar(fondo, 0xFFFFFFFF, 0.15) : fondo, "Ptr*", &relleno := 0)
        DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", relleno, "Ptr", p), DllCall("gdiplus\GdipDeleteBrush", "Ptr", relleno)
        if (s & 0x10) && !(SendMessage(0x129, 0, 0, boton) & 1) {  ; al moverse con el teclado
            DllCall("gdiplus\GdipCreatePen1", "UInt", 0xFFFFFFFF, "Float", 2 * dpi, "Int", 2, "Ptr*", &lapiz := 0)
            DllCall("gdiplus\GdipDrawPath", "Ptr", g, "Ptr", lapiz, "Ptr", p), DllCall("gdiplus\GdipDeletePen", "Ptr", lapiz)
        }
        DllCall("gdiplus\GdipDeletePath", "Ptr", p)
        Escribir(g, boton.Text, Fuente(10 * dpi, 0, TIPOGRAFIA), s & 4 ? 0xFF7F8BA0 : 0xFFFFFFFF, 0, 0, w, h, 1)
    }
}
PintarFila(arbol, nm) {  ; la acción elegida, en azul aunque se esté escribiendo en el buscador
    if NumGet(nm, 24, "UInt") = 1
        return 0x20
    if NumGet(nm, 24, "UInt") = 0x10001 && (NumGet(nm, 64, "UInt") & 1) {
        NumPut("UInt", NumGet(nm, 64, "UInt") & ~0x51, nm, 64), NumPut("UInt", 0xFFFFFF, "UInt", 0xED6F2F, nm, 80)
        return 2
    }
    return 0
}
; Si "texto" contiene lo buscado, sin distinguir mayúsculas ni acentos.
Contiene(texto, buscado) => buscado = "" || DllCall("FindNLSStringEx", "Str", "", "UInt", 0x400030, "Str", texto, "Int", -1, "Str", buscado, "Int", -1, "Ptr", 0, "Ptr", 0, "Ptr", 0, "Ptr", 0) >= 0

Editar(t) {
    global altFijo
    if t[1] = VER {  ; con el ratón, Alt se queda puesto hasta el siguiente clic
        altFijo := !altFijo
        for , b in botones
            Repintar(b)
        return
    }
    codigo := t[1] + Capa(), a := Leer(codigo), propio := a.icono, dibujo := 0, tema1 := Tema(), normal := "c" tema1.texto, suave := "c" tema1.suave
    d := Gui("+Owner" ventana.Hwnd " -MinimizeBox", Tr("Tecla {1}", (codigo > ALT ? "Alt + " : "") t[2]))
    d.BackColor := tema1.fondo, d.SetFont("s10 " normal, TIPOGRAFIA), d.MarginX := 20, d.MarginY := 18
    ; Izquierda: qué hace. Derecha: cómo se ve y, debajo, lo que haya que concretar.
    d.SetFont("s10 bold"), d.Add("Text", "x20 y18 w230", Tr("Al pulsar {1}", (codigo > ALT ? "Alt + " : "") t[2])), d.SetFont("norm")
    ; Encima del campo mientras está vacío: el aviso propio de Windows no se lee en oscuro.
    pista := d.Add("Text", "x27 y49 w200 h19 " suave " Background" tema1.campo, Tr("Buscar una acción")), pista.OnEvent("Click", (*) => filtro.Focus())
    filtro := d.Add("Edit", "x20 y46 w230 r1 +0x4000000"), filtro.OnEvent("Change", Llenar)
    lista := d.Add("TreeView", "x20 y80 w230 h350 -Lines -Buttons +0x1000"), filas := [], marcada := 0, elegida := a.tipo  ; 0x1000: se marca la fila entera

    vista := d.Add("Button", "x278 y46 w76 h76", Tr("Cambiar icono..."))
    vista.propio := true, vista.OnNotify(-12, PintarVista), vista.OnEvent("Click", ElegirIcono)
    d.SetFont("s12 bold"), titulo := d.Add("Text", "x370 y44 w250 h24"), d.SetFont("s9 norm " suave)
    detalle := d.Add("Text", "x370 y70 w250 h52"), d.SetFont("s10 " normal)
    cambiar := d.Add("Button", "x278 y134 w166 h30", Tr("Cambiar icono...")), cambiar.OnEvent("Click", ElegirIcono)
    quitar := d.Add("Button", "x454 y134 w166 h30", Tr("Icono automático")), quitar.OnEvent("Click", (*) => (propio := "", Refrescar()))
    d.Add("Text", "x278 y180 w342 h1 Background" (tema1.oscuro ? "3A465A" : "D5D9E0"))

    grupos := Map(0, [], 4, [], 5, [], 20, [], 29, [])
    ruta := d.Add("Edit", "x278 y220 w342 r1", a.tipo = 4 ? a.valor : ""), ruta.OnEvent("Change", Refrescar)
    apps := d.Add("Button", "x278 y256 w166 h30", Tr("Aplicación instalada...")), apps.OnEvent("Click", (*) => ElegirApp(d, UsarRuta))
    buscar := d.Add("Button", "x454 y256 w166 h30", Tr("Buscar archivo...")), buscar.OnEvent("Click", BuscarArchivo)
    grupos[4].Push(d.Add("Text", "x278 y196 w342", Tr("Programa, archivo, carpeta o dirección web")), ruta, apps, buscar)

    atajo := d.Add("Hotkey", "x278 y220 w250", a.tipo = 5 ? StrReplace(a.valor, "#") : "")
    win := d.Add("Checkbox", "x540 y223 w80 Checked" (a.tipo = 5 && InStr(a.valor, "#") ? 1 : 0) (tema1.oscuro ? " -Theme" : ""), "+ Win")  ; con tema, su texto saldría negro
    grupos[5].Push(d.Add("Text", "x278 y196 w342", Tr("Haz clic en la casilla y pulsa el atajo")), atajo, win)

    elegir := Map()
    for n, opciones in VARIANTES {
        elegir[n] := d.Add("DropDownList", "x278 y220 w342 Choose" (a.tipo = n ? a.valor : 1), opciones), elegir[n].OnEvent("Change", Refrescar)
        grupos[n] := [d.Add("Text", "x278 y196 w342", Tr("Qué control")), elegir[n]]
    }
    escrito := d.Add("Edit", "x278 y232 w342 r7 WantReturn", a.tipo = 20 ? TextoGuardado(a.valor) : "")
    grupos[20].Push(d.Add("Text", "x278 y194 w342 h36", Tr("Texto que se escribirá. No guardes contraseñas: queda a la vista.")), escrito)
    salida := d.Add("ListView", "x278 y232 w342 r8 Checked -Hdr", [""]), aparatos := []
    try aparatos := SalidasDeSonido()
    for aparato in aparatos
        salida.Add(a.tipo = 29 && InStr(a.valor, aparato.id) ? "Check" : "", aparato.nombre)
    grupos[29].Push(d.Add("Text", "x278 y194 w342 h36", Tr("Entre qué salidas alternar. Sin marcar, todas.")), salida)
    d.SetFont(suave), grupos[0].Push(d.Add("Text", "x278 y196 w342", Tr("No hay nada más que configurar."))), d.SetFont(normal)

    lista.GetPos(, &y, , &h), y += h + 18
    d.Add("Button", "x424 w94 h32 Default y" y, Tr("Guardar")).OnEvent("Click", Aceptar)
    d.Add("Button", "x526 w94 h32 y" y, Tr("Cancelar")).OnEvent("Click", (*) => Cerrar())
    d.OnEvent("Close", (*) => Cerrar()), d.OnEvent("Escape", (*) => Cerrar())
    lista.OnEvent("ItemSelect", Marcar), lista.OnNotify(-12, PintarFila)
    lista.OnEvent("ItemExpand", (l, id, abierto) => abierto || l.Modify(id, "Expand"))  ; los grupos no se pliegan
    Llenar(), Vestir(d)
    ventana.Opt("+Disabled")
    d.Show()

    Llenar(*) {  ; la lista por grupos, solo con lo que se busca
        pista.Visible := filtro.Value = ""
        lista.Opt("-Redraw"), marcada := 0, filas := [], lista.Delete()
        for grupo in SECCIONES {
            padre := 0
            for n in grupo[2] {
                if !Contiene(grupo[1] " " TIPOS[n] " " DETALLES[n], Trim(filtro.Value))
                    continue
                if !padre
                    filas.Push({id: padre := lista.Add(grupo[1], 0, "Bold Expand"), tipo: 0})
                filas.Push({id: lista.Add(CORTOS.Get(n, TIPOS[n]), padre), tipo: n})
                if n = elegida
                    marcada := filas.Length
            }
        }
        for fila in filas
            if !fila.tipo
                lista.Modify(fila.id, "Expand")
        if filas.Length {
            marcada := marcada || 2, elegida := filas[marcada].tipo
            lista.Modify(filas[marcada].id, "Select")
        } else
            lista.Add(Tr("Ninguna acción coincide"))  ; se queda la que hubiera
        lista.Opt("+Redraw"), Mostrar()
        if filas.Length
            lista.Modify(filas[marcada].id, "Vis")
    }
    Marcar(l, id, *) {
        if id != l.GetSelection()  ; aviso atrasado de una fila que el buscador ya ha quitado
            return
        for i, fila in filas
            if fila.id = id {
                if !fila.tipo  ; un título no es una acción: sigue a la de debajo, o a la de encima si se venía subiendo
                    i := i > 1 && marcada = i + 1 ? i - 1 : i + 1, l.Modify(filas[i].id, "Select Vis")
                marcada := i, elegida := filas[i].tipo
                return Mostrar()
            }
    }
    AccionActual() {  ; la acción tal como está ahora mismo en la ventana
        n := elegida, v := ""
        if VARIANTES.Has(n)
            v := elegir[n].Value
        else switch n {
            case 4: v := Trim(ruta.Value)
            case 5: v := atajo.Value = "" ? "" : (win.Value ? "#" : "") atajo.Value
            case 20: v := escrito.Value = "" ? "" : "|" StrReplace(StrReplace(StrReplace(escrito.Value, "\", "\\"), "`r"), "`n", "\n") "|"  ; en una línea, y sin que el INI le quite espacios o comillas
            case 29:
                fila := 0
                while fila := salida.GetNext(fila, "C")
                    v .= (v = "" ? "" : "|") aparatos[fila].id
        }
        return {tipo: n, valor: v}
    }
    Mostrar(*) {
        n := elegida
        for grupo, controles in grupos
            for c in controles
                c.Visible := grupo = (grupos.Has(n) ? n : 0)
        titulo.Text := TIPOS[n], detalle.Text := DETALLES[n]
        Refrescar()
    }
    Refrescar(*) {
        actual := AccionActual()
        if dibujo
            DllCall("DestroyIcon", "Ptr", dibujo)
        dibujo := actual.tipo = 1 ? 0 : IconoPropio(propio) || Icono(actual, false)
        cambiar.Enabled := vista.Enabled := actual.tipo != 1, quitar.Enabled := actual.tipo != 1 && propio != ""
        Repintar(vista)
    }
    PintarVista(boton, nm) {
        if NumGet(nm, 24, "UInt") != 1
            return 0
        w := NumGet(nm, 48, "Int"), h := NumGet(nm, 52, "Int")
        Lienzo(NumGet(nm, 32, "Ptr"), w, h, Dibujar, NumGet(nm, 64, "UInt") & 0x50 ? 0xFF2F6FED : 0xFF283244)  ; azul con el ratón o el foco encima
        return 4
        Dibujar(g, mem) {
            lado := Round(w * 0.6)
            if !dibujo
                return Escribir(g, Glifo(AccionActual()), Fuente(w * 0.3, 0, "Segoe Fluent Icons"), 0xFFFFFFFF, 0, 0, w, h, 1)
            DllCall("gdiplus\GdipFlush", "Ptr", g, "Int", 1)
            DllCall("DrawIconEx", "Ptr", mem, "Int", (w - lado) // 2, "Int", (h - lado) // 2, "Ptr", dibujo, "Int", lado, "Int", lado, "UInt", 0, "Ptr", 0, "UInt", 3)
        }
    }
    UsarRuta(v) => (ruta.Value := v, Refrescar())
    BuscarArchivo(*) {
        d.Opt("+OwnDialogs")
        if f := FileSelect(, , Tr("Elige un programa o archivo"))
            UsarRuta(f)
    }
    ElegirIcono(*) {
        d.Opt("+OwnDialogs")
        if !(f := FileSelect(, , Tr("Elige una imagen, o un programa para usar su icono"), Tr("Imágenes y programas") " (*.png; *.jpg; *.jpeg; *.gif; *.bmp; *.ico; *.exe; *.lnk)"))
            return
        if !(prueba := IconoPropio(f))
            return MsgBox(Tr("No puedo leer un icono en ese archivo. Prueba con una imagen PNG, JPG o ICO."), PROGRAMA, "Icon! Owner" d.Hwnd)
        DllCall("DestroyIcon", "Ptr", prueba)
        propio := f, Refrescar()
    }
    Cerrar() {
        ventana.Opt("-Disabled")
        d.Destroy()
        if dibujo
            DllCall("DestroyIcon", "Ptr", dibujo), dibujo := 0
    }
    Aceptar(*) {
        actual := AccionActual()
        if (actual.tipo = 4 || actual.tipo = 5 || actual.tipo = 20) && actual.valor = "" {
            MsgBox(Tr("Falta indicar qué hace la tecla."), PROGRAMA, "Icon! Owner" d.Hwnd)
            return
        }
        try Guardar(codigo, actual.tipo, actual.valor, actual.tipo = 1 ? "" : GuardarIcono(propio))
        catch as e {
            MsgBox(Tr("No he podido guardar:") "`n" e.Message, PROGRAMA, "Icon! Owner" d.Hwnd)
            return
        }
        if actual.tipo = 8  ; al mover la de perfil cambian dos teclas
            RotularTodas()
        else
            Rotular(t)
        Cerrar()
    }
}
; Icono elegido a mano: una imagen guardada en "iconos" (solo el nombre) o la ruta de un programa. 0 si no hay o ya no existe.
IconoPropio(v) {
    if v = ""
        return 0
    archivo := InStr(v, "\") ? v : A_ScriptDir "\iconos\" v
    return EsImagen(archivo) ? CargarIcono(archivo) : Icono({tipo: 4, valor: archivo})
}
EsImagen(v) => v ~= "i)\.(png|jpe?g|gif|bmp|ico)$"
; Copia la imagen al programa, para que la tecla no la pierda si borras o mueves el original.
; shortcut: las copias que se dejan de usar no se borran (otro preset puede usarlas); limpiar si "iconos" crece mucho.
GuardarIcono(v) {
    if !InStr(v, "\") || !EsImagen(v)
        return v
    SplitPath(v, &nombre)
    DirCreate(A_ScriptDir "\iconos"), nombre := "propio_" A_Now "_" nombre
    FileCopy(v, A_ScriptDir "\iconos\" nombre, true)
    return nombre
}

; Lista con buscador de todo lo que hay en el menú Inicio, incluidas las aplicaciones de la Tienda.
ElegirApp(padre, usar) {
    todas := Map()
    for app in ComObject("Shell.Application").NameSpace("shell:AppsFolder").Items {
        nombre := app.Name
        while todas.Has(nombre)
            nombre .= " "
        todas[nombre] := "shell:AppsFolder\" app.Path
    }
    v := Gui("+Owner" padre.Hwnd " -MinimizeBox", Tr("Elegir aplicación"))
    tema1 := Tema(), v.BackColor := tema1.fondo, v.SetFont("s10 c" tema1.texto, TIPOGRAFIA), v.MarginX := 16, v.MarginY := 14
    v.Add("Text", "x16 y14 w320", Tr("Escribe para buscar:"))
    filtro := v.Add("Edit", "x16 y36 w320")
    lista := v.Add("ListBox", "x16 y72 w320 r14 Sort")
    v.Add("Button", "x152 y+12 w88 Default", Tr("Elegir")).OnEvent("Click", Elegir)
    v.Add("Button", "x+8 yp w88", Tr("Cancelar")).OnEvent("Click", (*) => Cerrar())
    filtro.OnEvent("Change", Filtrar), lista.OnEvent("DoubleClick", Elegir)
    v.OnEvent("Close", (*) => Cerrar()), v.OnEvent("Escape", (*) => Cerrar())
    Filtrar(), Vestir(v)
    padre.Opt("+Disabled")
    v.Show()

    Filtrar(*) {
        visibles := []
        for nombre in todas
            if Contiene(nombre, filtro.Value)
                visibles.Push(nombre)
        lista.Delete(), lista.Add(visibles)
        if visibles.Length
            lista.Choose(1)
    }
    Elegir(*) {
        if !lista.Value
            return
        elegida := todas[lista.Text]
        Cerrar(), usar(elegida)
    }
    Cerrar() {
        padre.Opt("-Disabled")
        v.Destroy()
    }
}

; ---------- Configuración ----------
; Los ajustes generales se leen y se escriben enteros: si las funciones INI de Windows tropezaban con el archivo, lo dejaban ilegible.
LeerAjustes() {
    r := Map(), texto := "", dentro := false
    loop 30 {  ; al encender, un antivirus puede tenerlo ocupado un momento
        if !FileExist(GENERAL)
            break
        try {
            texto := FileRead(GENERAL)
            break
        } catch
            Sleep(100)
    }
    loop parse texto, "`n", "`r"
        if SubStr(A_LoopField, 1, 1) = "["
            dentro := A_LoopField = "[general]"
        else if dentro && RegExMatch(A_LoopField, "^(\w+)=([^\r]*)", &m)
            r[m[1]] := m[2]
    return r
}
Ajuste(clave, defecto := "") => GUARDADO.Get(clave, defecto)
GuardarAjustes(pares*) {
    loop pares.Length // 2
        GUARDADO[pares[A_Index * 2 - 1]] := pares[A_Index * 2]
    texto := "[general]`r`n", nuevo := GENERAL ".nuevo"
    for clave, valor in GUARDADO
        texto .= clave "=" valor "`r`n"
    try {
        if FileExist(nuevo)
            FileDelete(nuevo)
        FileAppend(texto, nuevo, "UTF-8"), FileMove(nuevo, GENERAL, 1)  ; o queda el nuevo entero, o el de antes
    }
}
; La tecla de cambiar de perfil es la misma en todos: si faltara en uno, no se podría salir de él. Está en los ajustes generales.
TeclaPerfil() => IsInteger(c := Ajuste("teclaperfil", 0x54)) ? Integer(c) : 0x54
MoverTeclaPerfil(nueva) {  ; en los demás perfiles, lo que hubiera en la tecla nueva pasa a la que queda libre
    vieja := TeclaPerfil()
    if nueva = vieja
        return
    for n in Presets() {
        otro := CARPETA "\" n ".ini", s1 := Format("{:02X}", vieja), s2 := Format("{:02X}", nueva)
        if n != Activo()
            for clave in ["tipo", "valor", "icono"]
                v1 := IniRead(otro, s1, clave, clave = "tipo" ? 1 : ""), v2 := IniRead(otro, s2, clave, clave = "tipo" ? 1 : ""), IniWrite(v2, otro, s1, clave), IniWrite(v1, otro, s2, clave)
    }
    GuardarAjustes("teclaperfil", nueva)
}
Guardar(codigo, tipo, valor, propio := "") {
    if tipo = 8 {
        MoverTeclaPerfil(codigo), GuardarAjustes("iconoperfil", propio)
        tipo := 1, valor := "", propio := ""
    } else if codigo = TeclaPerfil()
        throw Error(Tr("Esta tecla cambia de perfil en todos ellos. Para usarla en otra cosa, pon antes «Siguiente perfil» en otra tecla."))
    IniWrite(tipo, CONFIG, Format("{:02X}", codigo), "tipo")
    IniWrite(valor, CONFIG, Format("{:02X}", codigo), "valor")
    IniWrite(propio, CONFIG, Format("{:02X}", codigo), "icono")
}
Leer(codigo) {
    if codigo = VER
        return {tipo: 99, valor: "", icono: ""}
    if codigo = TeclaPerfil()
        return {tipo: 8, valor: "", icono: Ajuste("iconoperfil")}
    s := Format("{:02X}", codigo)
    tipo := IniRead(CONFIG, s, "tipo", codigo = 0x62 + ALT ? 14 : 1), valor := IniRead(CONFIG, s, "valor", "")
    valido := IsInteger(tipo) && tipo != 8 && tipo >= 1 && tipo <= TIPOS.Length && (!VARIANTES.Has(Integer(tipo)) || IsInteger(valor) && valor >= 1 && valor <= VARIANTES[Integer(tipo)].Length)
    return valido ? {tipo: Integer(tipo), valor: valor, icono: IniRead(CONFIG, s, "icono", "")} : {tipo: 1, valor: "", icono: ""}
}
Describir(a) {
    switch a.tipo {
        case 1: return "—"
        case 2: return Tr("Mezclador")
        case 3: return "Claude"
        case 4:
            if EsApp(a.valor)
                return NombreApp(a.valor)
            if RegExMatch(a.valor, "i)^(?:https?://)?(?:www\.)?([^/\\]+)", &m) && !InStr(a.valor, "\")
                return m[1]
            SplitPath(RTrim(a.valor, "\"), , , , &nombre)
            return nombre
        case 5: return StrReplace(StrReplace(StrReplace(StrReplace(RegExReplace(a.valor, "([\^+!#])", "$1 "), "# ", "Win+"), "^ ", "Ctrl+"), "! ", "Alt+"), "+ ", Tr("Mayús") "+")
        case 30: return ["App +", "App −", "App"][a.valor]
        case 6, 11, 33: return VARIANTES[a.tipo][a.valor]
        case 7: return mudo ? Tr("Silenciado") : Tr("Micrófono")
        case 8: return Tr("Otro perfil")
        case 9, 10: return Tr("Voz {1}", VOCES[a.tipo].nombre)
        case 20: return SubStr(Trim(StrReplace(TextoGuardado(a.valor), "`n", " ")), 1, 30)
        case 12: return Tr("Bloquear")
        case 13: return "WhatsApp"
        case 14: return Tr("Escritorio")
        case 99: return Tr("Ocultar / Alt")
        default: return HERRAMIENTAS[a.tipo].corto
    }
}

; ---------- Ratón ----------
; Un clic hace lo mismo que la tecla del teclado; mantener pulsado (o el clic derecho) la cambia; arrastrar la mueve. Libre, se programa.
TeclaDe(hwnd, conVer := false) {
    for t in TECLAS
        if botones[t[1]].Hwnd = hwnd && (conVer || t[1] != VER)  ; esa no se mueve ni se cambia
            return t
    return 0
}
TeclaBajo(l, hwnd) {  ; l: posición del ratón relativa al botón donde empezó
    pt := Buffer(8), NumPut("Int", l << 48 >> 48, "Int", l << 32 >> 48, pt)
    DllCall("ClientToScreen", "Ptr", hwnd, "Ptr", pt)
    return TeclaDe(DllCall("WindowFromPoint", "Int64", NumGet(pt, "Int64"), "Ptr"), true)
}
; Si el mapa está activo (desde la barra de tareas), un atajo o un texto acabarían en él.
MirarFoco() {  ; recuerda el último programa usado, para DevolverFoco
    global enUso
    try if (h := VentanaUsada()) && WinGetPID(h) != ProcessExist()
        enUso := h
}
DevolverFoco() {
    if !PROBANDO && WinActive(ventana) && WinExist(enUso)
        WinActivate(enUso), WinWaitActive(enUso, , 0.3)
}
RatonBaja(w, l, m, hwnd) {
    global origen, sobre, capaOrigen, inicioClic
    if !(t := TeclaDe(hwnd, true))
        return
    origen := t, sobre := 0, capaOrigen := Capa(), inicioClic := {hora: A_TickCount, l: l}
    DllCall("SetCapture", "Ptr", hwnd), Repintar(botones[t[1]])
    if t[1] != VER
        SetTimer(ClicLargo, -MANTENER)
    return 0  ; el botón de Windows no lo recibe: activaría la ventana
}
SoltarRaton() {
    global origen, sobre
    de := origen, origen := 0, sobre := 0
    SetTimer(ClicLargo, 0), DllCall("ReleaseCapture"), Repintar(botones[de[1]])
    return de
}
ClicLargo() {
    if origen && !sobre
        Editar(SoltarRaton())
}
RatonMueve(w, l, m, hwnd) {
    global sobre
    if !origen
        return
    if !(w & 1)
        return SoltarRaton()
    if origen[1] = VER || dibujos[origen[1] + capaOrigen].vacia
        return
    if Abs((l << 48 >> 48) - (inicioClic.l << 48 >> 48)) > 8 || Abs((l << 32 >> 48) - (inicioClic.l << 32 >> 48)) > 8
        SetTimer(ClicLargo, 0)  ; se está arrastrando
    t := TeclaBajo(l, hwnd), antes := sobre
    sobre := t = origen || t && t[1] = VER ? 0 : t
    if t != origen
        DllCall("SetCursor", "Ptr", DllCall("LoadCursorW", "Ptr", 0, "Ptr", 32646, "Ptr"))
    if sobre != antes
        for q in [antes, sobre]
            if q
                Repintar(botones[q[1]])
}
RatonSube(w, l, m, hwnd) {
    if !origen
        return
    a := TeclaBajo(l, hwnd), de := SoltarRaton(), capa := capaOrigen
    if a = de {
        if A_TickCount - inicioClic.hora < MANTENER || dibujos[de[1] + (de[1] = VER ? 0 : capa)].vacia
            SetTimer(() => Pulsar(de), -1)
    } else if a && a[1] != VER && de[1] != VER && !dibujos[de[1] + capa].vacia {
        try Intercambiar(de[1] + capa, a[1] + capa)
        catch as e
            MsgBox(Tr("No he podido mover la tecla:") "`n" e.Message, PROGRAMA, "Icon! Owner" ventana.Hwnd)
        Rotular(de), Rotular(a)
    }
    return 0
}
Pulsar(t) {
    codigo := t[1] = VER ? VER : t[1] + Capa()
    if t[1] = VER || dibujos[codigo].vacia
        return Editar(t)
    a := Leer(codigo)
    if sonido := SonidoTecla(a)
        Sonar(sonido)
    if a.tipo = 12  ; con el ratón no hay que mantenerla 3 segundos: eso es para cambiarla
        return (Sonar("bloqueo"), DllCall("LockWorkStation"))
    Ejecutar(codigo)
}
Intercambiar(c1, c2) {
    a := Leer(c1), b := Leer(c2)
    if b.tipo = 8  ; la de cambiar de perfil se mueve primero, para dejar libre su sitio
        t := c1, c1 := c2, c2 := t, t := a, a := b, b := t
    Guardar(c2, a.tipo, a.valor, a.icono), Guardar(c1, b.tipo, b.valor, b.icono)
}
SoltarArchivo(g, control, archivos, *) {
    if !(t := control ? TeclaDe(control.Hwnd) : 0)
        return
    try Guardar(t[1] + Capa(), 4, archivos[1])
    catch as e
        MsgBox(Tr("No he podido guardar:") "`n" e.Message, PROGRAMA, "Icon! Owner" ventana.Hwnd)
    Rotular(t)
}

; ---------- Presets ----------
Presets() {
    r := []
    loop files CARPETA "\*.ini"
        r.Push(SubStr(A_LoopFileName, 1, -4))
    return r
}
Activo() {
    SplitPath(CONFIG, , , , &nombre)
    return nombre
}
UsarPreset(nombre) {
    global CONFIG := CARPETA "\" nombre ".ini"
    GuardarAjustes("activo", nombre)
    botonPreset.Text := nombre, brillo.Clear()
    for t in TECLAS
        if botones.Has(t[1])
            Rotular(t)
}
SiguientePreset() {
    lista := Presets(), sig := 1
    for i, n in lista
        if n = Activo()
            sig := Mod(i, lista.Length) + 1
    Sonar("preset"), UsarPreset(lista[sig])
    ToolTip(lista.Length = 1 ? Tr("Solo hay un perfil: {1}", lista[1]) : Tr("Perfil: {1}", lista[sig]))
    SetTimer(() => ToolTip(), -1500)
}
MenuPrincipal(bandeja := false) {
    m := Menu()
    try DllCall(DllCall("GetProcAddress", "Ptr", DllCall("GetModuleHandle", "Str", "uxtheme", "Ptr"), "Ptr", 136, "Ptr"))  ; por si ha cambiado el tema
    if bandeja && !MapaVisible()
        m.Add(Tr("Mostrar el mapa"), (*) => ventana.Show()), m.Add()
    for n in Presets() {
        m.Add(StrReplace(n, "&", "&&"), ((nombre, *) => UsarPreset(nombre)).Bind(n), "Radio")
        if n = Activo()
            m.Check(StrReplace(n, "&", "&&"))
    }
    este := StrReplace(Activo(), "&", "&&"), perfiles := Menu()
    perfiles.Add(Tr("Nuevo, vacío..."), (*) => PedirNombre(Tr("Nuevo perfil"), "", (desde, hasta) => FileAppend("", hasta, "UTF-16")))
    perfiles.Add(Tr("Duplicar «{1}»...", este), (*) => PedirNombre(Tr("Nuevo perfil"), "", FileCopy))
    perfiles.Add(Tr("Cambiar nombre a «{1}»...", este), (*) => PedirNombre(Tr("Cambiar nombre"), Activo(), FileMove))
    perfiles.Add(borrar := Tr("Eliminar «{1}»...", este), EliminarPreset)
    if Presets().Length < 2
        perfiles.Disable(borrar)
    tamanos := Menu(), ventana.GetClientPos(, , &ancho, &alto)
    for t in MEDIDAS {
        tamanos.Add(t[1], ((q, *) => Dimensionar(q[2], q[3])).Bind(t), "Radio")
        if Abs(ancho - t[2]) < 3 && Abs(alto - t[3]) < 3
            tamanos.Check(t[1])
    }
    teclado := Menu()
    teclado.Add(Tr("Usar un teclado con SparePad..."), Preparar)
    teclado.Add(Tr("Volver a escribir números con él..."), Devolver)
    m.Add(), m.Add(Tr("Editar perfiles"), perfiles), m.Add(Tr("Tamaño"), tamanos), m.Add(Tr("Teclado"), teclado), m.Add("Idioma / Language", MenuIdioma())
    m.Add(), m.Add(Tr("Iniciar con Windows"), (*) => CambiarInicio(!puesto)), puesto := InicioPuesto()
    if puesto
        m.Check(Tr("Iniciar con Windows"))
    m.Add(Tr("Cerrar SparePad"), (*) => ExitApp())
    DllCall("SetForegroundWindow", "Ptr", A_ScriptHwnd)  ; si no, el menú no se cerraría al hacer clic fuera
    m.Show()
}
NombreValido(n) => n != "" && !(n ~= '[\\/:*?"<>|]|\.$') && StrLen(n) <= 60 && !FileExist(CARPETA "\" n ".ini")
PedirNombre(titulo, inicial, operacion) {
    ventana.Opt("+OwnDialogs")
    r := InputBox(Tr("Nombre del perfil:"), titulo, "w320 h130", inicial)
    n := Trim(r.Value)
    if r.Result != "OK" || n = inicial
        return
    if !NombreValido(n)
        return MsgBox(Tr('Ese nombre ya existe o tiene caracteres no permitidos (\ / : * ? " < > |).'), PROGRAMA, "Icon! Owner" ventana.Hwnd)
    try operacion(CONFIG, CARPETA "\" n ".ini"), UsarPreset(n)
    catch as e
        MsgBox(Tr("No he podido guardar el perfil:") "`n" e.Message, PROGRAMA, "Icon! Owner" ventana.Hwnd)
}
EliminarPreset(*) {
    ventana.Opt("+OwnDialogs")
    if MsgBox(Tr('¿Eliminar el perfil «{1}»? Irá a la Papelera.', Activo()), PROGRAMA, "YesNo Icon? Default2") != "Yes"
        return
    try FileRecycle(CONFIG), UsarPreset(Presets()[1])
    catch as e
        MsgBox(Tr("No he podido eliminarlo:") "`n" e.Message, PROGRAMA, "Icon! Owner" ventana.Hwnd)
}

; ---------- Idioma ----------
; Los textos del programa están en español; cada archivo de "idiomas" los traduce, en líneas "español = traducción".
; Para añadir un idioma basta con copiar uno de esos archivos y traducirlo: aparece solo en el menú.
Tr(texto, dato := "") => StrReplace(TEXTOS.Get(texto, texto), "{1}", dato)
TrLista(lista) {
    for i, texto in lista
        lista[i] := Tr(texto)
    return lista
}
LeerIdioma(codigo) {
    textos := Map()
    if FileExist(ruta := A_ScriptDir "\idiomas\" codigo ".txt")
        loop parse FileRead(ruta, "UTF-8"), "`n", "`r"
            if corte := InStr(A_LoopField, " = ")
                textos[SubStr(A_LoopField, 1, corte - 1)] := SubStr(A_LoopField, corte + 3)
    return textos
}
IdiomaDeWindows() {
    return Map(0x0A, "es", 0x22, "uk", 0x04, "zh", 0x19, "ru").Get(("0x" A_Language) & 0x3FF, "en")
}
MenuIdioma() {
    m := Menu(), nombres := Map("es", "Español")
    loop files A_ScriptDir "\idiomas\*.txt"
        codigo := SubStr(A_LoopFileName, 1, -4), nombres[codigo] := LeerIdioma(codigo).Get("Idioma", codigo)
    for codigo, nombre in nombres {
        m.Add(nombre, ((c, *) => (GuardarAjustes("idioma", c), Reload())).Bind(codigo), "Radio")
        if codigo = IDIOMA
            m.Check(nombre)
    }
    return m
}

; ---------- Acciones ----------
Ejecutar(codigo) {
    a := Leer(codigo), DevolverFoco()
    try switch a.tipo {
        case 2: AlternarMezclador()
        case 3: Run(CLAUDE)
        case 4: Run(Destino(a.valor))
        case 5: Send(ParaEnviar(a.valor))
        case 6:
            Send("{" MEDIOS_TECLA[a.valor] "}")
            if a.valor = 3
                Encender(codigo)
        case 8: SiguientePreset()
        case 9, 10: AlternarVoz(VOCES[a.tipo])
        case 11: ControlarSpotify(Integer(a.valor))
        case 12: Bloqueo(codigo)
        case 13: AlternarWhatsApp()
        case 14: AlternarEscritorio()
        case 20: PegarTexto(TextoGuardado(a.valor))
        case 29: CambiarSalida(a.valor)
        case 30: VolumenDelPrograma(Integer(a.valor))
        case 33: CambiarBrillo(a.valor = 1 ? 10 : -10)
        case 7:
            Encender(codigo), SetTimer(AvisarMicro, -1)  ; aparte: sus esperas no frenan las demás teclas
        default:
            if HERRAMIENTAS.Has(a.tipo)
                (h := HERRAMIENTAS[a.tipo]).HasProp("teclas") ? Send(h.teclas) : (h.hacer)()
    }
    catch as e
        TrayTip(e.Message, PROGRAMA ": " Tr("no he podido hacer la acción"), "Icon!")
}
; Minimiza la ventana o la vuelve a mostrar, sin quitar el foco a lo que estés usando.
MapaVisible() => DllCall("IsWindowVisible", "Ptr", ventana.Hwnd) && !DllCall("IsIconic", "Ptr", ventana.Hwnd)
AlternarVentana() {
    h := ventana.Hwnd
    if MapaVisible()
        return (Sonar("ocultar"), DllCall("ShowWindow", "Ptr", h, "Int", 7))  ; minimizar sin activar
    Sonar("mostrar"), DllCall("ShowWindow", "Ptr", h, "Int", 4)  ; mostrar sin activar
    DllCall("SetWindowPos", "Ptr", h, "Ptr", -1, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x13)  ; por encima de todo
    WinRedraw(ventana)  ; lo pintado mientras estaba minimizada no vale
}

; Minimiza todo menos este mapa; si ya no queda nada abierto, devuelve las ventanas como estaban.
; No usa el "mostrar escritorio" de Windows porque también esconde el mapa, y al sacarlo olvida las demás.
AlternarEscritorio() {
    static guardadas := [], rebeldes := Map()  ; rebeldes: no se dejan minimizar (p. ej. abiertas como administrador)
    abiertas := []
    for h in WinGetList()  ; de la de delante a la de atrás
        try if (WinGetStyle(h) & 0x20000) && !(WinGetExStyle(h) & 0x80) && WinGetTitle(h) != "" && h != ventana.Hwnd && !rebeldes.Has(h) && (m := WinGetMinMax(h)) != -1
            abiertas.Push({h: h, max: m = 1})
    if abiertas.Length {
        for v in guardadas  ; las que ya estaban minimizadas de antes van detrás
            if DllCall("IsIconic", "Ptr", v.h)
                abiertas.Push(v)
        guardadas := abiertas
        for v in guardadas
            DllCall("ShowWindowAsync", "Ptr", v.h, "Int", 7)  ; minimizar sin activar la siguiente
        SetTimer(Comprobar, -500)
        return
    }
    loop guardadas.Length {  ; de atrás adelante, para conservar el orden
        v := guardadas[guardadas.Length + 1 - A_Index]
        if DllCall("IsIconic", "Ptr", v.h)
            DllCall("ShowWindowAsync", "Ptr", v.h, "Int", v.max ? 3 : 9)
    }
    if guardadas.Length
        delante := guardadas[1].h, SetTimer(() => WinExist(delante) && WinActivate(delante), -400)  ; cuando acaben de abrirse las demás
    guardadas := []
    Comprobar() {
        for v in guardadas
            if WinExist(v.h) && !DllCall("IsIconic", "Ptr", v.h)
                rebeldes[v.h] := true
    }
}

; Al mantener pulsada una tecla de volumen, la repite como haría un teclado.
Repetir(codigo) {
    static turno := 0
    a := Leer(codigo)
    if !((a.tipo = 6 || a.tipo = 30 || a.tipo = 33) && a.valor <= 2 || a.tipo = 11 && a.valor >= 4)
        return
    mio := ++turno
    SetTimer(Otra, -400)
    Otra() {
        if mio = turno && Mantenida(codigo)
            Ejecutar(codigo), SetTimer(Otra, -60)
    }
}

; Mantener 3 segundos bloquea Windows; cuatro toques seguidos cierran lo que diga PANICO.
Bloqueo(codigo) {
    static toques := 0, ultimo := 0
    toques := A_TickCount - ultimo < 600 ? toques + 1 : 1, ultimo := A_TickCount
    if toques = 4 {
        toques := 0
        return CerrarTodo(PANICO)
    }
    desde := ultimo
    SetTimer(Avanzar, 15)
    Avanzar() {
        global progreso := (A_TickCount - desde) / 3000
        if desde != ultimo || !Mantenida(codigo) || progreso >= 1 {
            SetTimer(Avanzar, 0)
            if DllCall("IsWindowVisible", "Ptr", candado.Hwnd)
                candado.Hide(), DllCall("winmm\PlaySoundW", "Ptr", 0, "Ptr", 0, "UInt", 0)  ; corta el progreso
            if desde = ultimo && Mantenida(codigo)
                toques := 0, Sonar("bloqueo"), DllCall("LockWorkStation")
        } else if progreso >= 0.1 {  ; un toque corto no llega a enseñar nada
            if !DllCall("IsWindowVisible", "Ptr", candado.Hwnd) {
                MonitorGet(MonitorGetPrimary(), &izq, &arr, &der, &aba), lado := 220 * A_ScreenDPI // 96
                candado.Show("NA w220 h220 x" (izq + der - lado) // 2 " y" (arr + aba - lado) // 2), WinMoveTop(candado)
                Sonar("progreso")  ; dura lo que tarda en llenarse el círculo
            }
            DllCall("InvalidateRect", "Ptr", candado.Hwnd, "Ptr", 0, "Int", 1), DllCall("UpdateWindow", "Ptr", candado.Hwnd)
        }
    }
}
SonidoTecla(a) {  ; lo que suena al pulsar, una sola vez aunque se mantenga
    switch a.tipo {
        case 7, 8, 12, 99: return ""  ; micrófono, preset, bloqueo y ojo ponen el suyo al actuar
        case 6, 30, 33: return a.valor = 1 ? "subir" : a.valor = 2 ? "bajar" : "clic"
        case 11: return a.valor = 4 ? "subir" : a.valor = 5 ? "bajar" : "clic"
    }
    return "clic"
}
Sonar(nombre) => DllCall("winmm\PlaySoundW", "Str", A_ScriptDir "\sonidos\" nombre ".wav", "Ptr", 0, "UInt", 0x20003)  ; sin esperar a que acabe
CrearCandado() {
    global candado := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x08000000", PROGRAMA ": " Tr("bloqueando")), progreso := 0
    Transparentar(candado)
}
PintarCandado(w, g, *) {
    r := w * 0.42, x := w / 2 - r, grosor := w * 0.045
    DllCall("gdiplus\GdipCreateSolidFill", "UInt", 0xD914181F, "Ptr*", &tinta := 0)
    DllCall("gdiplus\GdipFillEllipse", "Ptr", g, "Ptr", tinta, "Float", x, "Float", x, "Float", 2 * r, "Float", 2 * r)
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", tinta)
    for q in [[0x33FFFFFF, 360], [0xFF5A8DF5, 360 * progreso]] {  ; el aro entero, tenue, y encima lo que se lleva
        DllCall("gdiplus\GdipCreatePen1", "UInt", q[1], "Float", grosor, "Int", 2, "Ptr*", &lapiz := 0)
        DllCall("gdiplus\GdipDrawArc", "Ptr", g, "Ptr", lapiz, "Float", x, "Float", x, "Float", 2 * r, "Float", 2 * r, "Float", -90, "Float", q[2])
        DllCall("gdiplus\GdipDeletePen", "Ptr", lapiz)
    }
    Escribir(g, Chr(progreso < 0.85 ? 0xE785 : 0xE72E), Fuente(w * 0.25, 0, "Segoe Fluent Icons"), 0xFFFFFFFF, 0, 0, w, w, 1)  ; se cierra al final
}
CerrarTodo(exe) {
    for h in WinGetList("ahk_exe " exe)
        try PostMessage(0x10, 0, 0, , h)  ; WM_CLOSE
    SetTimer(Rematar, -1500)
    Rematar() {  ; lo que siga abierto está preguntando si quieres salir
        for h in WinGetList("ahk_exe " exe)
            try ProcessClose(WinGetPID(h))
    }
}

; Abre WhatsApp, lo trae delante maximizado o, si ya está delante, lo minimiza.
AlternarWhatsApp() {
    h := WinExist("ahk_exe WhatsApp.Root.exe ahk_class WinUIDesktopWin32WindowClass")
    if !h
        Run(WHATSAPP)
    else if WinActive(h) && WinGetMinMax(h) != -1  ; recién minimizada puede seguir constando como activa
        WinMinimize(h)
    else
        WinMaximize(h), WinActivate(h)
}
; Cierra Configuración solo si está a la vista y en la página del mezclador; si no, lo abre.
AlternarMezclador() {
    for h in WinGetList("ahk_class ApplicationFrameWindow")
        if WinGetMinMax(h) != -1 && TieneElemento(h, "SystemSettings_Audio_Mixer_AppList_ItemsControl")
            return WinClose(h)
    for h in WinGetList(NombreApp(AJUSTES) " ahk_class ApplicationFrameWindow")
        if WinGetMinMax(h) = -1  ; si estaba minimizada, Windows cambia de página sin enseñarla
            WinRestore(h)
    Run("ms-settings:apps-volume")
}
TieneElemento(hwnd, id) {
    uia := Accesibilidad()
    ComCall(6, uia, "Ptr", hwnd, "Ptr*", &raiz := 0), raiz := ComValue(13, raiz)
    v := Buffer(24, 0), NumPut("UShort", 8, v), NumPut("Ptr", DllCall("oleaut32\SysAllocString", "Str", id, "Ptr"), v, 8)
    ComCall(23, uia, "Int", 30011, "Ptr", v, "Ptr*", &cond := 0), cond := ComValue(13, cond)
    DllCall("oleaut32\VariantClear", "Ptr", v)
    ComCall(5, raiz, "Int", 4, "Ptr", cond, "Ptr*", &hallado := 0)
    if hallado
        ObjRelease(hallado)
    return !!hallado
}
Accesibilidad() {
    static uia := ComObject("{ff48dba4-60ef-4201-aa87-54103eef594e}", "{30cbe57d-d9d0-452a-ab13-7ac5ac4825ee}")
    return uia
}

; Pulsa el botón de colgar si hay una conversación en marcha; si no, el de iniciar, en el chat abierto.
AlternarVoz(app, soloMirar := false) {
    static ocupado := false
    if ocupado
        return
    ocupado := true
    try {
        ventanaApp := 0
        for h in WinGetList("ahk_exe " app.exe " ahk_class Chrome_WidgetWin_1")
            if WinGetTitle(h) != "" && !ventanaApp
                ventanaApp := h
        if !ventanaApp {
            if !soloMirar
                Run(app.abrir)
            return Avisar(Tr("Abriendo {1}... vuelve a pulsar cuando esté listo", app.nombre))
        }
        if WinGetMinMax(ventanaApp) = -1 && !soloMirar
            WinRestore(ventanaApp)
        loop 8 {  ; la primera consulta tarda: la aplicación activa entonces su accesibilidad
            if boton := BuscarBoton(ventanaApp, [COLGAR, INICIAR]) {
                if soloMirar
                    return boton.nombre
                if boton.orden = 2
                    WinActivate(ventanaApp)
                ComCall(16, boton.elemento, "Int", 10000, "Ptr*", &patron := 0)  ; Invoke
                patron := ComValue(13, patron), ComCall(3, patron)
                return Avisar(boton.orden = 1 ? Tr("{1}: conversación terminada", app.nombre) : Tr("{1}: conversación iniciada", app.nombre))
            }
            Sleep(400)
        }
        Avisar(Tr("No encuentro el botón de voz de {1}. Abre un chat y prueba otra vez.", app.nombre))
    } finally
        ocupado := false
}
Avisar(texto) {
    ToolTip(texto)
    SetTimer(() => ToolTip(), -2500)
}
; Devuelve el primer botón de la ventana que cumpla el patrón más prioritario, o 0.
BuscarBoton(hwnd, patrones) {
    uia := Accesibilidad()
    ComCall(6, uia, "Ptr", hwnd, "Ptr*", &raiz := 0), raiz := ComValue(13, raiz)
    v := Buffer(24, 0), NumPut("UShort", 3, v), NumPut("Int", 50000, v, 8)  ; tipo de control = botón
    ComCall(23, uia, "Int", 30003, "Ptr", v, "Ptr*", &cond := 0), cond := ComValue(13, cond)
    ComCall(20, uia, "Ptr*", &cache := 0), cache := ComValue(13, cache), ComCall(3, cache, "Int", 30005)  ; nombre
    ComCall(8, raiz, "Int", 4, "Ptr", cond, "Ptr", cache, "Ptr*", &lista := 0)
    if !lista
        return 0
    lista := ComValue(13, lista), ComCall(3, lista, "Int*", &total := 0)
    mejor := 0
    loop total {
        ComCall(4, lista, "Int", A_Index - 1, "Ptr*", &el := 0), el := ComValue(13, el)
        ComCall(12, el, "Int", 30005, "Ptr", v)
        nombre := NumGet(v, "UShort") = 8 && NumGet(v, 8, "Ptr") ? StrGet(NumGet(v, 8, "Ptr"), "UTF-16") : ""
        DllCall("oleaut32\VariantClear", "Ptr", v)
        for i, patron in patrones
            if nombre ~= patron && (!mejor || i < mejor.orden)
                mejor := {elemento: el, nombre: nombre, orden: i}
    }
    return mejor
}

; Actúa solo sobre Spotify, aunque suene otra cosa.
ControlarSpotify(accion) {
    DetectHiddenWindows(true)
    ventanaSpotify := 0
    for h in WinGetList("ahk_exe Spotify.exe")
        if WinGetTitle(h) != "" && WinGetClass(h) ~= "^Chrome_WidgetWin"
            ventanaSpotify := ventanaSpotify || h
    if !ventanaSpotify {
        Run("spotify:")
        return Avisar(Tr("Abriendo {1}... vuelve a pulsar cuando esté listo", "Spotify"))
    }
    if accion <= 3  ; WM_APPCOMMAND: pausa, siguiente y anterior
        return PostMessage(0x319, ventanaSpotify, [14, 11, 12][accion] << 16, , ventanaSpotify)
    nivel := VolumenApp("Spotify.exe", accion = 4 ? 0.05 : -0.05)
    Avisar(nivel = "" ? Tr("Spotify aún no está sonando: dale a reproducir primero") : "Spotify: " Round(nivel * 100) " %")
}
; Suma "cambio" al volumen de una aplicación en el mezclador. Devuelve el nivel final, o "" si no tiene sonido abierto.
VolumenApp(exe, cambio, callar := false) {
    nivel := ""
    enumerador := ComObject("{BCDE0395-E52F-467C-8E3D-C4579291692E}", "{A95664D2-9614-4F35-A746-DE8DB63617E6}")
    iid := Buffer(16), DllCall("ole32\CLSIDFromString", "Str", "{77AA99A0-1BD6-484F-8BC7-2C654C9A9B6F}", "Ptr", iid)
    ComCall(3, enumerador, "Int", 0, "UInt", 1, "Ptr*", &p := 0), salidas := ComValue(13, p)
    ComCall(3, salidas, "UInt*", &nSalidas := 0)
    loop nSalidas {
        ComCall(4, salidas, "UInt", A_Index - 1, "Ptr*", &p := 0), salida := ComValue(13, p)
        ComCall(3, salida, "Ptr", iid, "UInt", 23, "Ptr", 0, "Ptr*", &p := 0), gestor := ComValue(13, p)
        ComCall(5, gestor, "Ptr*", &p := 0), sesiones := ComValue(13, p)
        ComCall(3, sesiones, "Int*", &nSesiones := 0)
        loop nSesiones {
            ComCall(4, sesiones, "Int", A_Index - 1, "Ptr*", &p := 0), sesion := ComValue(13, p)
            ComCall(14, ComObjQuery(sesion, "{BFB7FF88-7239-4FC9-8FA2-07C950BE9C6D}"), "UInt*", &pid := 0)
            nombre := ""
            try nombre := ProcessGetName(pid)
            if nombre != exe
                continue
            volumen := ComObjQuery(sesion, "{87CE5498-68D6-44E5-9215-6DA47EF883D8}")
            if nivel = "" {
                ComCall(4, volumen, "Float*", &actual := 0)
                nivel := Max(0, Min(1, actual + cambio))
            }
            if cambio
                ComCall(3, volumen, "Float", nivel, "Ptr", 0)
            if callar {
                if !IsSet(silencio)
                    ComCall(6, volumen, "Int*", &antes := 0), silencio := !antes
                ComCall(5, volumen, "Int", silencio, "Ptr", 0)
            }
        }
    }
    return nivel
}

; Cambia el micrófono predeterminado de Windows (y el de comunicaciones) y devuelve si queda silenciado.
; ---------- Herramientas de Windows ----------
TextoGuardado(v) => StrReplace(StrReplace(StrReplace(SubStr(v, 2, -1), "\\", Chr(1)), "\n", "`n"), Chr(1), "\")
PegarTexto(texto) {  ; pega y devuelve al portapapeles lo que hubiera
    static antes := 0
    if texto = ""
        return
    if !antes
        antes := ClipboardAll()
    if !(A_Clipboard == texto)  ; si se repite deprisa ya está puesto, y volver a ponerlo cortaría el pegado anterior
        A_Clipboard := texto
    if ClipWait(1)
        Send("^v")
    SetTimer(Devolverlo, -500)
    Devolverlo() {
        if antes
            A_Clipboard := antes, antes := 0
    }
}
PegarSinFormato() => A_Clipboard = "" ? Send("^v") : PegarTexto(A_Clipboard)
; La ventana que se está usando, o 0 si es el escritorio, la barra de tareas o el propio mapa.
VentanaUsada() {
    h := WinExist("A")
    return h && h != ventana.Hwnd && !(WinGetClass(h) ~= "^(Progman|WorkerW|Shell_(Secondary)?TrayWnd)$") ? h : 0
}
SiempreEncima() {
    if h := VentanaUsada()
        WinSetAlwaysOnTop(-1, h), Avisar(WinGetExStyle(h) & 8 ? Tr("Siempre encima: sí") : Tr("Siempre encima: no"))
}
CerrarVentana() {
    if h := VentanaUsada()
        PostMessage(0x112, 0xF060, 0, , h)  ; como la X: el programa puede preguntar
}
VolumenDelPrograma(orden) {
    if !(h := VentanaUsada())
        return
    exe := WinGetProcessName(h), nombre := RegExReplace(exe, "i)\.exe$")
    nivel := VolumenApp(exe, orden = 1 ? 0.05 : orden = 2 ? -0.05 : 0, orden = 3)
    Avisar(nivel = "" ? Tr("{1} no está sonando", nombre) : nombre (orden = 3 ? "" : ": " Round(nivel * 100) " %"))
}
SalidasDeSonido() {
    r := [], enumerador := ComObject("{BCDE0395-E52F-467C-8E3D-C4579291692E}", "{A95664D2-9614-4F35-A746-DE8DB63617E6}")
    ComCall(3, enumerador, "Int", 0, "UInt", 1, "Ptr*", &p := 0), todas := ComValue(13, p)
    ComCall(4, enumerador, "Int", 0, "Int", 0, "Ptr*", &p := 0), usada := IdDe(ComValue(13, p))
    clave := Buffer(20), DllCall("ole32\CLSIDFromString", "Str", "{A45C254E-DF1C-4EFD-8020-67D146A850E0}", "Ptr", clave), NumPut("UInt", 14, clave, 16)  ; su nombre
    ComCall(3, todas, "UInt*", &n := 0)
    loop n {
        ComCall(4, todas, "UInt", A_Index - 1, "Ptr*", &p := 0), aparato := ComValue(13, p)
        ComCall(4, aparato, "UInt", 0, "Ptr*", &p := 0), datos := ComValue(13, p), valor := Buffer(24, 0)
        ComCall(5, datos, "Ptr", clave, "Ptr", valor)
        nombre := NumGet(valor, 0, "UShort") = 31 ? StrGet(NumGet(valor, 8, "Ptr")) : "?"
        DllCall("ole32\PropVariantClear", "Ptr", valor)
        r.Push({id: id := IdDe(aparato), nombre: nombre, usada: id = usada})
    }
    return r
    IdDe(x) {
        ComCall(5, x, "Ptr*", &t := 0), texto := StrGet(t), DllCall("ole32\CoTaskMemFree", "Ptr", t)
        return texto
    }
}
CambiarSalida(elegidas) {
    posibles := [], sigue := 1
    for aparato in SalidasDeSonido()
        if elegidas = "" || InStr(elegidas, aparato.id) {
            posibles.Push(aparato)
            if aparato.usada
                sigue := posibles.Length + 1
        }
    if !posibles.Length
        return
    nueva := posibles[sigue > posibles.Length ? 1 : sigue]
    UsarSalida(nueva.id), Avisar(Tr("Sonido por {1}", nueva.nombre))
}
UsarSalida(id) {  ; interfaz sin documentar, la misma que usa el panel de sonido desde Windows 7
    politica := ComObject("{870AF99C-171D-4F9E-AF0D-E63DF40C2BC9}", "{F8679F50-850A-41CF-9C72-430F290290C8}")
    for papel in [0, 1, 2]
        ComCall(13, politica, "Str", id, "Int", papel)
}
CambiarBrillo(cuanto) {
    hechas := 0
    loop MonitorGetCount() {  ; pantallas de sobremesa, por el cable
        MonitorGet(A_Index, &x, &y)
        m := DllCall("MonitorFromPoint", "Int64", y << 32 | x & 0xFFFFFFFF, "UInt", 2, "Ptr")
        if !DllCall("dxva2\GetNumberOfPhysicalMonitorsFromHMONITOR", "Ptr", m, "UInt*", &n := 0) || !n
            continue
        fisicas := Buffer(264 * n, 0)
        if !DllCall("dxva2\GetPhysicalMonitorsFromHMONITOR", "Ptr", m, "UInt", n, "Ptr", fisicas)
            continue
        loop n {
            h := NumGet(fisicas, 264 * (A_Index - 1), "Ptr")
            if DllCall("dxva2\GetMonitorBrightness", "Ptr", h, "UInt*", &minimo := 0, "UInt*", &actual := 0, "UInt*", &maximo := 0)
                hechas += !!DllCall("dxva2\SetMonitorBrightness", "Ptr", h, "UInt", Max(minimo, Min(maximo, actual + cuanto)))
        }
        DllCall("dxva2\DestroyPhysicalMonitors", "UInt", n, "Ptr", fisicas)
    }
    try {  ; pantalla de un portátil
        wmi := ComObjGet("winmgmts:\\.\root\wmi")
        for p in wmi.ExecQuery("SELECT * FROM WmiMonitorBrightness")
            actual := p.CurrentBrightness
        for p in wmi.ExecQuery("SELECT * FROM WmiMonitorBrightnessMethods")
            p.WmiSetBrightness(0, Max(0, Min(100, actual + cuanto))), hechas++
    }
    if !hechas
        Avisar(Tr("Ninguna pantalla deja cambiar el brillo"))
    return hechas
}
ModoOscuro() {
    clave := "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize", claro := !RegRead(clave, "AppsUseLightTheme", 1)
    RegWrite(claro, "REG_DWORD", clave, "AppsUseLightTheme"), RegWrite(claro, "REG_DWORD", clave, "SystemUsesLightTheme")
    DllCall("SendMessageTimeoutW", "Ptr", 0xFFFF, "UInt", 0x1A, "Ptr", 0, "Str", "ImmersiveColorSet", "UInt", 2, "UInt", 200, "Ptr*", 0)
}
; Windows no da forma oficial de cambiarla: se edita su ajuste y, si no tiene la forma conocida, se abre su página.
LuzNocturna() {
    clave := "HKCU\Software\Microsoft\Windows\CurrentVersion\CloudStore\Store\DefaultAccount\Current\default$windows.data.bluelightreduction.bluelightreductionstate\windows.data.bluelightreduction.bluelightreductionstate"
    if (nuevo := LuzCambiada(RegRead(clave, "Data", ""), DateDiff(A_NowUTC, "19700101", "Seconds"))) = ""
        return Run("ms-settings:nightlight")
    RegWrite(nuevo, "REG_BINARY", clave, "Data")
}
LuzCambiada(d, segundos) {  ; "d" en hexadecimal: 10 bytes, hora (5), 2A2B0E, largo, 43420100, "1000" si está encendida...
    if !RegExMatch(d, "i)^(43420100.{12})(.{10})(2A2B0E)(..)(43420100)(1000)?(C614.*)$", &m)
        return ""
    hora := ""
    loop 5
        hora .= Format("{:02X}", segundos >> 7 * (A_Index - 1) & 0x7F | (A_Index < 5 ? 0x80 : 0))
    return m[1] hora m[3] Format("{:02X}", ("0x" m[4]) + (m[6] ? -2 : 2)) m[5] (m[6] ? "" : "1000") m[7]
}
Suspender() => SetTimer(() => DllCall("powrprof\SetSuspendState", "Int", 0, "Int", 0, "Int", 0), -700)  ; con la tecla ya suelta, para no despertarlo
ApagarPantalla() => SetTimer(() => PostMessage(0x112, 0xF170, 2, , ventana), -700)
VaciarPapelera() {
    info := Buffer(24, 0), NumPut("UInt", 24, info)
    if !DllCall("shell32\SHQueryRecycleBinW", "Ptr", 0, "Ptr", info) && !NumGet(info, 16, "Int64")
        return Avisar(Tr("La papelera ya está vacía"))
    DllCall("shell32\SHEmptyRecycleBinW", "Ptr", ventana.Hwnd, "Ptr", 0, "UInt", 0)  ; Windows pide confirmación
}
CopiarTextoDePantalla() {
    static turno := 0
    mio := ++turno, antes := DllCall("GetClipboardSequenceNumber"), limite := A_TickCount + 60000
    Send("#+s"), SetTimer(Esperar, 200)
    Esperar() {
        if mio != turno || A_TickCount > limite
            return SetTimer(Esperar, 0)
        if DllCall("GetClipboardSequenceNumber") = antes || !DllCall("IsClipboardFormatAvailable", "UInt", 2)
            return
        SetTimer(Esperar, 0), Avisar(Tr("Leyendo el texto..."))
        codigo := RunWait('powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' A_ScriptDir '\leer-texto.ps1"', A_ScriptDir, "Hide")
        Avisar(codigo ? Tr("No he encontrado texto") : Tr("Texto copiado"))
    }
}

; Interruptor de todos los micrófonos, no solo del predeterminado: una llamada puede estar usando cualquier otro.
; Si queda alguno abierto, los silencia todos; si ya lo están todos, los activa todos. Vuelve a leerlos antes de darlo por hecho.
AlternarMicro(leer := Micros, poner := PonerMudo, espera := 80) {
    entradas := leer()
    if !entradas.Length
        throw Error(Tr("No hay ningún micrófono conectado."))
    nuevo := !TodosMudos(entradas)
    loop 2 {  ; el segundo intento es para los que no hayan hecho caso y los recién conectados
        for entrada in entradas
            try poner(entrada, nuevo)
        Sleep(espera), entradas := leer(), hechos := 0
        for entrada in entradas
            hechos += entrada.mudo = nuevo
        if hechos && hechos = entradas.Length
            return nuevo
    }
    throw Error(Tr("Algún micrófono no ha cambiado. Compruébalo antes de hablar."))
}
TodosMudos(entradas) {
    for entrada in entradas
        if entrada.mudo != 1
            return false
    return entradas.Length > 0
}
PonerMudo(entrada, si) => ComCall(14, entrada.volumen, "Int", si, "Ptr", 0)
Micros() {  ; entradas de sonido activas. mudo: 1 sí, 0 no, -1 si no se deja leer, para no darlo nunca por silenciado
    enumerador := ComObject("{BCDE0395-E52F-467C-8E3D-C4579291692E}", "{A95664D2-9614-4F35-A746-DE8DB63617E6}")
    iid := Buffer(16), DllCall("ole32\CLSIDFromString", "Str", "{5CDF2C82-841E-4546-9722-0CF74078229A}", "Ptr", iid)
    ComCall(3, enumerador, "Int", 1, "UInt", 1, "Ptr*", &p := 0), lista := ComValue(13, p)
    ComCall(3, lista, "UInt*", &cuantos := 0), entradas := []
    loop cuantos {
        entrada := {volumen: 0, mudo: -1}, entradas.Push(entrada)
        try {
            ComCall(4, lista, "UInt", A_Index - 1, "Ptr*", &p := 0), aparato := ComValue(13, p)
            ComCall(3, aparato, "Ptr", iid, "UInt", 23, "Ptr", 0, "Ptr*", &p := 0), entrada.volumen := ComValue(13, p)
            ComCall(15, entrada.volumen, "Int*", &m := 0), entrada.mudo := !!m
        }
    }
    return entradas
}
AvisarMicro() {
    try {
        silenciado := AlternarMicro(), Sonar(silenciado ? "micro-off" : "micro-on")
        ToolTip(silenciado ? Tr("Todos los micrófonos SILENCIADOS") : Tr("Todos los micrófonos activados"))
        SetTimer(() => ToolTip(), -1500)
    } catch as e
        ToolTip(e.Message), SetTimer(() => ToolTip(), -5000)
    MirarMicro()
}
; Micrófono tachado sobre el reloj, para cuando la ventana no está a la vista. Los clics lo atraviesan.
CrearAvisoMicro() {
    global avisoMicro := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x08000020", PROGRAMA ": " Tr("micrófono silenciado"))
    avisoMicro.BackColor := "14181F", avisoMicro.MarginX := 0, avisoMicro.MarginY := 0
    avisoMicro.SetFont("s15 cFF7B7B", "Segoe Fluent Icons")
    avisoMicro.Add("Text", "x0 y0 w40 h40 Center 0x200", Chr(0xEC54))
    DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", avisoMicro.Hwnd, "UInt", 33, "Int*", 2, "UInt", 4)  ; esquinas redondeadas
    WinSetTransparent(225, avisoMicro)
}
; Se consulta a Windows, no se recuerda: así también vale si lo silencias desde otro sitio.
MirarMicro() {
    global mudo
    ahora := false
    try ahora := TodosMudos(Micros())  ; sin micrófono conectado no hay nada que tachar
    if ahora != mudo {
        mudo := ahora
        for t in TECLAS
            if Tiene(t, a => a.tipo = 7)
                Rotular(t)
    }
    oculta := !MapaVisible()
    puesto := DllCall("IsWindowVisible", "Ptr", avisoMicro.Hwnd)
    if mudo && oculta && !puesto {
        MonitorGetWorkArea(MonitorGetPrimary(), , , &der, &aba)
        lado := 40 * A_ScreenDPI // 96
        avisoMicro.Show("NA w40 h40 x" der - lado - 12 " y" aba - lado - 12)
    } else if !(mudo && oculta) && puesto
        avisoMicro.Hide()
}
Destino(v) => FileExist(v) ? '"' v '"' : v ~= "i)^www\." ? "https://" v : v
ParaEnviar(v) => RegExReplace(v, "^([\^+!#]*)(.+)$", "$1{$2}")

; ---------- Conexión ----------
Conectar() {
    if Abrir() {
        SetTimer(Conectar, 0)
        global anteriores := []
        PonerEstado("", true)
        SetTimer(Mirar, 10)
        Pedir()
    } else {
        PonerEstado(Tr("No encuentro el teclado"), false)
        SetTimer(Conectar, 2000)
    }
}

Abrir() {
    global usb, archivo, tuberia, tam, informe, leidos, ov, evento
    static dll := DllCall("LoadLibrary", "Str", "winusb")
    for ruta in Rutas() {
        archivo := DllCall("CreateFileW", "Str", ruta, "UInt", 0xC0000000, "UInt", 3, "Ptr", 0, "UInt", 3, "UInt", 0x40000000, "Ptr", 0, "Ptr")
        if archivo = -1
            continue
        info := Buffer(12, 0), usb := 0
        if DllCall("winusb\WinUsb_Initialize", "Ptr", archivo, "Ptr*", &usb)
            && DllCall("winusb\WinUsb_QueryPipe", "Ptr", usb, "UChar", 0, "UChar", 0, "Ptr", info) {
            tuberia := NumGet(info, 4, "UChar"), tam := NumGet(info, 6, "UShort")
            informe := Buffer(tam, 0), leidos := Buffer(4, 0), ov := Buffer(32, 0)
            evento := DllCall("CreateEventW", "Ptr", 0, "Int", 1, "Int", 0, "Ptr", 0, "Ptr")
            ; SET_PROTOCOL 0: pide el informe básico de 8 bytes. Si el teclado no lo admite, ya lo estaba usando.
            interfaz := Buffer(9, 0), DllCall("winusb\WinUsb_QueryInterfaceSettings", "Ptr", usb, "UChar", 0, "Ptr", interfaz)
            DllCall("winusb\WinUsb_ControlTransfer", "Ptr", usb, "Int64", 0x0B21 | NumGet(interfaz, 2, "UChar") << 32, "Ptr", 0, "UInt", 0, "UInt*", &hechos := 0, "Ptr", 0)
            return true
        }
        Soltar()
    }
    return false
}

Rutas() {  ; teclados preparados y conectados ahora mismo
    r := [], id := Buffer(16), largo := 0
    DllCall("ole32\CLSIDFromString", "Str", GUID, "Ptr", id)
    if DllCall("cfgmgr32\CM_Get_Device_Interface_List_SizeW", "UInt*", &largo, "Ptr", id, "Ptr", 0, "UInt", 0) || largo < 2
        return r
    lista := Buffer(largo * 2, 0), pos := 0
    if DllCall("cfgmgr32\CM_Get_Device_Interface_ListW", "Ptr", id, "Ptr", 0, "Ptr", lista, "UInt", largo, "UInt", 0)
        return r
    while (ruta := StrGet(lista.Ptr + pos * 2)) != ""
        r.Push(ruta), pos += StrLen(ruta) + 1
    return r
}
HayPreparado() {  ; aunque ahora esté desconectado
    modelos := []
    loop reg "HKLM\SYSTEM\CurrentControlSet\Enum\USB", "K"
        modelos.Push(A_LoopRegKey "\" A_LoopRegName)
    for modelo in modelos
        loop reg modelo, "K"
            if InStr(RegRead(A_LoopRegKey "\" A_LoopRegName "\Device Parameters", "DeviceInterfaceGUIDs", ""), GUID)
                return true
    return false
}

; ---------- Preparar el teclado ----------
; Se pulsa el 5 en el numérico y luego una letra en el normal: así nunca se desactiva el teclado con el que se escribe.
Preparar(*) {
    static v := 0
    if v
        return WinActivate(v)
    if usb  ; el ya preparado no pasa por Windows: aquí no se le oiría
        return MsgBox(Tr("Ya tienes un teclado conectado a SparePad. Para usar otro, haz antes que ese vuelva a escribir números."), PROGRAMA, "Iconi Owner" ventana.Hwnd)
    v := Gui("+Owner" ventana.Hwnd " -MinimizeBox", Tr("Usar un teclado con SparePad"))
    tema1 := Tema(), v.BackColor := tema1.fondo, v.MarginX := 24, v.MarginY := 20
    v.SetFont("s13 bold c" tema1.texto, TIPOGRAFIA), titulo := v.Add("Text", "w440 h52")
    v.SetFont("s10 norm c" tema1.suave), detalle := v.Add("Text", "y+4 w440 h100")
    v.SetFont("c" tema1.texto)
    listo := v.Add("Button", "x264 y+12 w96 h32 Hidden", Tr("Convertir")), listo.OnEvent("Click", Aplicar)
    v.Add("Button", "x368 yp w96 h32", Tr("Cancelar")).OnEvent("Click", Cerrar)
    v.OnEvent("Close", Cerrar), v.OnEvent("Escape", Cerrar)
    elegido := 0, ocupado := false
    Decir(Tr("1. Pulsa el 5 del teclado numérico que quieres convertir."), Tr("Conéctalo por USB o con su adaptador. Todavía no se cambia nada."))
    Vestir(v), v.Show()
    OirTeclados(v.Hwnd, true), OnMessage(0xFF, Oir)

    Decir(a, b) => (titulo.Text := a, detalle.Text := b)
    Oir(w, l, m, hwnd) {
        if !ocupado && tecla := TeclaCruda(l)
            Paso(tecla)
    }
    Paso(tecla) {
        if !elegido {
            if tecla.codigo != 0x4C || tecla.extendida  ; el 5 del bloque numérico, con BloqNum o sin él
                return
            if !(elegido := TecladoUsb(tecla.aparato))
                Decir(Tr("Ese teclado no sirve."), Tr("No está conectado por USB. Los Bluetooth y los integrados en un portátil no se pueden convertir. Pulsa el 5 en otro."))
            else
                Decir(Tr("2. Ahora pulsa una letra en tu teclado normal."), Tr("Es para asegurarnos de que no te quedas sin el teclado con el que escribes."))
        } else if !listo.Visible && tecla.vk >= 65 && tecla.vk <= 90 {
            otro := TecladoUsb(tecla.aparato)
            if otro && otro.padre = elegido.padre {
                elegido := 0
                return Decir(Tr("Es el mismo teclado."), Tr("Los números y las letras llegan por la misma conexión, así que te quedarías sin escribir. Pulsa el 5 en un teclado numérico aparte."))
            }
            ocupado := true, Decir(Tr("Comprobando..."), elegido.nombre)
            codigo := Driver("Ensayo", elegido.id), ocupado := false
            if codigo {
                elegido := 0
                return Decir(Tr("Ese teclado no sirve."), Motivo(codigo) "`n" Tr("Pulsa el 5 en otro."))
            }
            Decir(Tr("3. Listo para convertirlo: {1}", elegido.nombre), Tr("Dejará de escribir números y solo servirá para SparePad. Se guarda una copia y puedes devolverlo a la normalidad desde el menú. Windows te pedirá permiso."))
            listo.Visible := true, listo.Focus()
        }
    }
    Aplicar(*) {
        if ocupado
            return
        ocupado := true, listo.Enabled := false, Decir(Tr("Convirtiendo..."), Tr("No desconectes el teclado."))
        codigo := Driver("Aplicar", elegido.id), ocupado := false
        if codigo {
            listo.Enabled := true
            return Decir(Tr("No se ha podido convertir."), Motivo(codigo))
        }
        Cerrar(), Conectar()
        MsgBox(Tr("Hecho. Pulsa cualquier tecla numérica: se iluminará en el mapa."), PROGRAMA, "Iconi Owner" ventana.Hwnd)
    }
    Cerrar(*) {
        if ocupado
            return true  ; a mitad del cambio no se cierra
        OnMessage(0xFF, Oir, 0), OirTeclados(0, false)
        v.Destroy(), v := 0
    }
}
Devolver(*) {
    if !HayPreparado()
        return MsgBox(Tr("No hay ningún teclado convertido."), PROGRAMA, "Iconi Owner" ventana.Hwnd)
    if MsgBox(Tr("¿Volver a usarlo como un teclado normal? Escribirá números y dejará de funcionar con SparePad. Tus perfiles no se borran."), PROGRAMA, "YesNo Icon? Default2 Owner" ventana.Hwnd) != "Yes"
        return
    SetTimer(Mirar, 0), SetTimer(Conectar, 0), Soltar()  ; Windows no puede cambiarlo mientras esté abierto
    codigo := Driver("Deshacer")
    Conectar()
    MsgBox(codigo ? Motivo(codigo) : Tr("Hecho. El teclado vuelve a escribir números."), PROGRAMA, (codigo ? "Icon!" : "Iconi") " Owner" ventana.Hwnd)
}
Driver(accion, id := "") {  ; 0 si ha ido bien; los demás códigos están explicados en driver.ps1
    orden := (accion = "Ensayo" ? "" : "*RunAs ") 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' A_ScriptDir '\driver.ps1" -Accion ' accion (id ? ' -Id "' id '"' : "")
    try return RunWait(orden, A_ScriptDir, "Hide")
    catch
        return -1  ; no se ha dado permiso
}
Motivo(codigo) {
    return Map(-1, Tr("No has dado permiso, así que no se ha cambiado nada.")
        , 3, Tr("No es un teclado USB básico, y SparePad no sabría leerlo. No se ha cambiado nada.")
        , 4, Tr("Comparte la conexión con un ratón, que dejaría de funcionar. No se ha cambiado nada.")
        , 5, Tr("Algo ha fallado y el teclado ha vuelto a como estaba.")
        , 6, Tr("Desconecta el teclado y vuelve a conectarlo.")).Get(codigo, Tr("Algo ha fallado. El detalle está en copia-driver\registro.txt."))
}
OirTeclados(hwnd, si) {  ; Raw Input: dice de qué teclado viene cada pulsación
    d := Buffer(16, 0), NumPut("UShort", 1, "UShort", 6, "UInt", si ? 0 : 1, "Ptr", hwnd, d)
    DllCall("RegisterRawInputDevices", "Ptr", d, "UInt", 1, "UInt", 16)
}
TeclaCruda(l) {
    b := Buffer(64, 0), n := 64
    if DllCall("GetRawInputData", "Ptr", l, "UInt", 0x10000003, "Ptr", b, "UInt*", &n, "UInt", 24, "Int") < 32 || NumGet(b, 0, "UInt") != 1
        return 0
    marcas := NumGet(b, 26, "UShort"), aparato := NumGet(b, 8, "Ptr")
    if marcas & 1 || !aparato  ; al soltar, o escrita por un programa
        return 0
    return {aparato: aparato, codigo: NumGet(b, 24, "UShort"), extendida: marcas & 2, vk: NumGet(b, 30, "UShort")}
}
TecladoUsb(aparato) {  ; la conexión USB de un teclado, y el aparato entero ("padre"), que puede tener varias
    DllCall("GetRawInputDeviceInfoW", "Ptr", aparato, "UInt", 0x20000007, "Ptr", 0, "UInt*", &n := 0)
    b := Buffer(n * 2 + 2, 0)
    if !n || DllCall("GetRawInputDeviceInfoW", "Ptr", aparato, "UInt", 0x20000007, "Ptr", b, "UInt*", &n, "Int") < 1
        return 0
    id := StrReplace(RegExReplace(SubStr(StrGet(b), 5), "#\{[^{]*$"), "#", "\")
    if DllCall("cfgmgr32\CM_Locate_DevNodeW", "UInt*", &nodo := 0, "Str", id, "UInt", 0)
        return 0
    b := Buffer(1024, 0)
    loop {
        if DllCall("cfgmgr32\CM_Get_Parent", "UInt*", &nodo, "UInt", nodo, "UInt", 0)
            || DllCall("cfgmgr32\CM_Get_Device_IDW", "UInt", nodo, "Ptr", b, "UInt", 512, "UInt", 0)
            return 0
        id := StrGet(b)
    } until InStr(id, "USB\VID_") = 1
    clave := Buffer(20), DllCall("ole32\CLSIDFromString", "Str", "{540B947E-8B40-45BC-A8A2-6A0B894CBDA2}", "Ptr", clave), NumPut("UInt", 4, clave, 16)
    nombre := DllCall("cfgmgr32\CM_Get_DevNode_PropertyW", "UInt", nodo, "Ptr", clave, "UInt*", &clase := 0, "Ptr", b, "UInt*", &tamano := 1024, "UInt", 0) ? "USB" : StrGet(b)
    padre := id
    if InStr(id, "&MI_") && !DllCall("cfgmgr32\CM_Get_Parent", "UInt*", &nodo, "UInt", nodo, "UInt", 0)
        DllCall("cfgmgr32\CM_Get_Device_IDW", "UInt", nodo, "Ptr", b, "UInt", 512, "UInt", 0), padre := StrGet(b)
    return {id: id, padre: padre, nombre: nombre}
}

Soltar() {
    global usb, archivo, evento
    if usb
        DllCall("winusb\WinUsb_Free", "Ptr", usb)
    if archivo && archivo != -1
        DllCall("CloseHandle", "Ptr", archivo)
    if evento
        DllCall("CloseHandle", "Ptr", evento)
    usb := 0, archivo := 0, evento := 0
}

Pedir() {
    DllCall("ResetEvent", "Ptr", evento)
    DllCall("RtlZeroMemory", "Ptr", ov, "UPtr", 32), NumPut("Ptr", evento, ov, 24)
    if !DllCall("winusb\WinUsb_ReadPipe", "Ptr", usb, "UChar", tuberia, "Ptr", informe, "UInt", tam, "Ptr", 0, "Ptr", ov) && A_LastError != 997
        Reconectar()
}

Mirar() {
    if DllCall("WaitForSingleObject", "Ptr", evento, "UInt", 0) != 0
        return
    if !DllCall("winusb\WinUsb_GetOverlappedResult", "Ptr", usb, "Ptr", ov, "Ptr", leidos, "Int", 0)
        return Reconectar()
    ahora := Pulsadas(informe, NumGet(leidos, "UInt"))
    Pedir()
    Procesar(ahora)
}

Procesar(ahora) {
    global anteriores
    previas := anteriores, anteriores := ahora
    for , b in botones  ; ilumina en pantalla las teclas pulsadas
        Repintar(b)
    global altUsado
    for c in Nuevas(ahora, previas)
        if c = VER && !altUsado && !MapaVisible()
            AlternarVentana()  ; al soltarla: hasta entonces no se sabe si iba con otra
    pulsadas := []
    for c in Nuevas(previas, ahora)
        if c = VER
            altUsado := false, SetTimer(OcultarMapa, -3000)
        else
            pulsadas.Push(c + Capa())
    for c in pulsadas {
        altUsado := altUsado || Mantenida(VER)
        if sonido := SonidoTecla(Leer(c))
            Sonar(sonido)
        Ejecutar(c), Repetir(c)
    }
}
OcultarMapa() {
    global altUsado
    if !Mantenida(VER) || altUsado || !MapaVisible()
        return
    altUsado := true  ; que al soltarla no vuelva a salir
    AlternarVentana()
}

Reconectar() {  ; adaptador desconectado o PC recién despertado
    SetTimer(Mirar, 0)
    Soltar()
    global anteriores := []  ; una tecla que estuviera pulsada deja de contar
    PonerEstado(Tr("Teclado desconectado"), false)
    SetTimer(Conectar, 2000)
}

; Informe estándar de teclado: modificadores, reservado y hasta 6 teclas. Los códigos 1-3 son errores.
Pulsadas(buf, n) {
    r := []
    loop Max(0, n - 2)
        if (c := NumGet(buf, A_Index + 1, "UChar")) > 3
            r.Push(c)
    return r
}
Nuevas(antes, ahora) {
    r := []
    for c in ahora {
        estaba := false
        for a in antes
            estaba := estaba || a = c
        if !estaba
            r.Push(c)
    }
    return r
}

; ---------- Autocomprobación: SparePad.ahk test ----------
Prueba() {
    global CONFIG := A_Temp "\sparepad-test.ini"
    try FileDelete(CONFIG)
    FileAppend("", CONFIG, "UTF-16")
    b := Buffer(8, 0), NumPut("UChar", 0x59, b, 2), NumPut("UChar", 0x62, b, 3)
    p := Pulsadas(b, 8), n := Nuevas([0x59], p)
    Guardar(0x59, 4, "C:\Música ♪\a & b.exe"), Guardar(0x5A, 6, "99")
    casos := [p.Length = 2, n.Length = 1 && n[1] = 0x62, Pulsadas(Buffer(8, 1), 8).Length = 0
        , Leer(0x59).valor = "C:\Música ♪\a & b.exe", Describir(Leer(0x59)) = "a & b", Leer(0x5A).tipo = 1, Leer(0x5B).tipo = 1
        , ParaEnviar("^+F5") = "^+{F5}", ParaEnviar("#s") = "#{s}", ParaEnviar("^+") = "^{+}"
        , Describir({tipo: 5, valor: "#^+s"}) = "Win+Ctrl+Mayús+s", Describir({tipo: 4, valor: "https://www.youtube.com/x"}) = "youtube.com"
        , Destino("www.youtube.com") = "https://www.youtube.com", Destino(A_WinDir) = '"' A_WinDir '"']
    ; Recorrido completo: pulsar, mantener y soltar debe ejecutar la accion una sola vez.
    global anteriores := [], botones := Map()
    salida := A_Temp "\sparepad-test.txt"
    try FileDelete(salida)
    Guardar(0x5C, 4, A_ComSpec ' /c echo x>>"' salida '"')
    Procesar([0x5C]), Procesar([0x5C, 0x5D]), Procesar([])
    loop 50
        Sleep(FileExist(salida) ? 10 : 100)
    casos.Push(EsApp(CLAUDE) && !EsApp("C:\x.exe"), Describir({tipo: 4, valor: CLAUDE}) = "Claude", Icono({tipo: 4, valor: CLAUDE}) && Icono({tipo: 4, valor: A_ComSpec}) && !Icono({tipo: 1, valor: ""}))
    Guardar(0x5B, 11, 2)
    casos.Push(Describir(Leer(0x5B)) = "Siguiente"), Guardar(0x5B, 11, 9), casos.Push(Leer(0x5B).tipo = 1)
    casos.Push(Leer(VER).tipo = 99 && Describir(Leer(VER)) != "")
    casos.Push(FileExist(salida) && StrLen(Trim(FileRead(salida), " `r`n")) = 1)
    try FileDelete(salida)
    Guardar(0x5A, 7, ""), Intercambiar(0x59, 0x5A)
    casos.Push(Leer(0x59).tipo = 7 && Leer(0x5A).valor = "C:\Música ♪\a & b.exe")
    ; Presets: el siguiente da la vuelta y cada uno conserva sus teclas.
    global CARPETA := A_Temp "\sparepad-presets", GENERAL := CARPETA "\general.txt", GUARDADO := Map(), botonPreset := {Text: ""}
    try DirDelete(CARPETA, true)
    DirCreate(CARPETA)
    FileAppend("[5F]`r`ntipo=2`r`n[general]`r`nx=-900`r`nactivo=Uno`r`n", GENERAL, "UTF-16"), roto := FileOpen(GENERAL, "rw"), roto.Length -= 1, roto.Close(), FileAppend("[general]`r`nancho=544`r`n", GENERAL, "UTF-8-RAW")  ; archivo dañado de verdad en un arranque
    casos.Push(LeerAjustes().Get("x") = -900 && LeerAjustes().Get("activo") = "Uno" && !LeerAjustes().Has("tipo"))
    FileCopy(CONFIG, CARPETA "\Uno.ini"), FileCopy(CONFIG, CARPETA "\Vídeo ♪.ini"), FileDelete(CONFIG)
    UsarPreset("Uno"), Guardar(0x59, 3, ""), SiguientePreset()
    casos.Push(Activo() = "Vídeo ♪" && Leer(0x59).tipo = 7 && LeerAjustes().Get("activo") = "Vídeo ♪")
    SiguientePreset()
    casos.Push(Activo() = "Uno" && Leer(0x59).tipo = 3, NombreValido("Juegos") && !NombreValido("uno") && !NombreValido("a/b") && !NombreValido(""))
    ; La tecla de cambiar de perfil es la misma en todos, no se pisa y, al moverla, no se pierde lo que hubiera.
    Guardar(0x5A, 3, ""), UsarPreset("Vídeo ♪"), casos.Push(Leer(0x54).tipo = 8), Guardar(0x5A, 8, "")
    casos.Push(Leer(0x5A).tipo = 8 && Leer(0x54).tipo = 1), UsarPreset("Uno"), casos.Push(Leer(0x5A).tipo = 8 && Leer(0x54).tipo = 3)
    try Guardar(0x5A, 2, ""), casos.Push(false)
    catch
        casos.Push(Leer(0x5A).tipo = 8)
    Intercambiar(0x54, 0x5A), casos.Push(Leer(0x54).tipo = 8 && Leer(0x5A).tipo = 3 && LeerAjustes().Get("teclaperfil") = 0x54)
    ; Capa Alt: el 0 trae el escritorio, y cada capa guarda lo suyo.
    Guardar(0x5F, 3, ""), Guardar(0x5F + ALT, 2, "")
    casos.Push(Leer(0x62 + ALT).tipo = 14 && Leer(0x5F).tipo = 3 && Leer(0x5F + ALT).tipo = 2 && Leer(0x60 + ALT).tipo = 1)
    ; Icono propio: se guarda, viaja con la tecla y desaparece al cambiar la acción por otra.
    Guardar(0x59, 3, "", "x.png"), Intercambiar(0x59, 0x5A)
    casos.Push(Leer(0x5A).icono = "x.png" && Leer(0x59).icono = "" && !IconoPropio("no-existe.png") && !IconoPropio(""), GuardarIcono("a.png") = "a.png" && GuardarIcono(A_ComSpec) = A_ComSpec)
    listadas := 0
    for grupo in SECCIONES
        listadas += grupo[2].Length
    Guardar(0x5A, 2, ""), casos.Push(Leer(0x5A).icono = "" && listadas = TIPOS.Length && DETALLES.Length = TIPOS.Length)
    logo := IconoPropio(A_ScriptDir "\sparepad.ico"), casos.Push(!!logo), DllCall("DestroyIcon", "Ptr", logo)
    DirDelete(CARPETA, true)
    global mudo := true, tachado := Glifo({tipo: 7}), mudo := false
    casos.Push(tachado = Chr(0xEC54) && Glifo({tipo: 7}) = Chr(0xE720))
    ; Micrófono: con entradas de mentira, para no tocar las de verdad. Cada una es [mudo, veces que ignora la orden].
    for caso in [[[[0, 0]], 1], [[[1, 0]], 0], [[[0, 0], [0, 0], [0, 0]], 1], [[[1, 0], [1, 0]], 0]
        , [[[1, 0], [0, 0]], 1]    ; el predeterminado ya mudo y otro abierto: silencia, no activa
        , [[[0, 0], [0, 1]], 1], [[[1, 1], [1, 0]], 0]    ; hace caso al segundo intento
        , [[], "error"], [[[0, 0], [0, 9]], "error"], [[[1, 0], [1, 9]], "error"], [[[0, 0], [-1, 9]], "error"]]  ; ninguna, no obedece, no se deja leer
        casos.Push(ProbarMicro(caso[1]) = caso[2])
    casos.Push(ProbarMicro([[0, 0]], [[0, 0]]) = 1, ProbarMicro([[0, 0]], [[0, 9]]) = "error"    ; se conecta otro a mitad
        , ProbarMicro([[0, 0], [0, 9]], , 1) = 1, ProbarMicro([[0, 0]], , 1) = "error")    ; se desconecta el último a mitad
    casos.Push(!TodosMudos([]) && !TodosMudos([{mudo: 1}, {mudo: 0}]) && !TodosMudos([{mudo: 1}, {mudo: -1}]) && TodosMudos([{mudo: 1}, {mudo: 1}]))
    casos.Push(Mezclar(0x10203040, 0xE62F6FED, 0) = 0x10203040 && Mezclar(0x10203040, 0xE62F6FED, 1) = 0xE62F6FED)
    ; El azul aguanta 3 s y luego baja hasta apagarse.
    brillo[1] := A_TickCount - 2500, brillo[2] := A_TickCount - 3300, brillo[3] := A_TickCount - 3700
    casos.Push(Nivel(1) = 1 && Nivel(2) > 0.3 && Nivel(2) < 0.6 && Nivel(3) = 0 && Nivel(4) = 0)
    casos.Push(DireccionWeb("www.a.com") = "https://www.a.com" && DireccionWeb("http://a.com/b") != "" && DireccionWeb("C:\x.exe") = "" && DireccionWeb(CLAUDE) = "")
    casos.Push(SonidoTecla({tipo: 6, valor: "1"}) = "subir" && SonidoTecla({tipo: 11, valor: "5"}) = "bajar" && SonidoTecla({tipo: 6, valor: "3"}) = "clic" && SonidoTecla({tipo: 7, valor: ""}) = "")
    ; Voz: cada idioma se reconoce, y una nota de voz no se confunde con la conversación.
    for texto in ["Start voice mode", "Talk to Claude", "Iniciar modo de voz", "Начать голосовой режим", "Увімкнути голосовий режим", "开始语音模式"]
        casos.Push(texto ~= INICIAR && !(texto ~= COLGAR))
    for texto in ["End call", "Finalizar modo de voz", "Salir del modo de voz", "Завершить голосовой режим", "Вийти з голосового режиму", "结束语音模式"]
        casos.Push(texto ~= COLGAR && !(texto ~= INICIAR))
    casos.Push(!("Grabar nota de voz" ~= INICIAR) && !("Detener nota de voz" ~= COLGAR))
    casos.Push(TecladoUsb(0) = 0 && Motivo(4) != Motivo(99))
    ; Herramientas de Windows: ningún tipo se queda sin nombre ni símbolo, y los textos guardados vuelven iguales.
    loop TIPOS.Length {
        prueba := {tipo: A_Index, valor: VARIANTES.Has(A_Index) ? 1 : A_Index = 20 ? "|x|" : ""}
        casos.Push(A_Index = 4 || A_Index = 5 || Describir(prueba) != "" && Glifo(prueba) != "")
    }
    global CONFIG := A_Temp "\sparepad-test.ini"
    Guardar(0x59, 20, '| "a" \\n\nb |'), casos.Push(TextoGuardado(Leer(0x59).valor) = ' "a" \n`nb ')
    FileDelete(CONFIG)
    apagada := "434201000A0201002A06D3DCC4D9062A2B0E1043420100C614EEAB8883ECC2E5EE0100000000", encendida := LuzCambiada(apagada, 1797000000)
    casos.Push(InStr(encendida, "2A2B0E12434201001000C614") = 31 && LuzCambiada(encendida, 0x6B312E53) = apagada && LuzCambiada("00", 1) = "")
    casos.Push(SalidasDeSonido().Length >= 0)
    for i, clase in ["neutra", "windows", "neutra", "neutra", "neutra", "windows", "neutra", "neutra", "voz", "voz", "spotify"]
        casos.Push(Afecta({tipo: i, valor: 1}) = clase)
    casos.Push(Contiene("Micrófono", "MICROFONO") && Contiene("x", "") && !Contiene("Micrófono", "brillo"))
    ; Idiomas: ningún archivo se deja textos sin traducir.
    usados := [], pos := 1, fuente := FileRead(A_ScriptFullPath, "UTF-8")
    while pos := RegExMatch(fuente, "Tr\(([`"'])(.+?)\1", &m, pos)
        usados.Push(m[2]), pos += m.Len
    for lista in [TIPOS, DETALLES, SPOTIFY, MEDIOS]
        usados.Push(lista*)
    loop files A_ScriptDir "\idiomas\*.txt" {
        textos := LeerIdioma(SubStr(A_LoopFileName, 1, -4))
        for texto in usados
            if !textos.Has(texto)
                FileAppend(A_LoopFileName ": falta «" texto "»`n", "*", "UTF-8"), casos.Push(false)
    }
    casos.Push(usados.Length > 80)
    for i, ok in casos
        if !ok
            return i
    return 0
}
ProbarMicro(estados, llegan := [], sevan := 0) {  ; lo que hace AlternarMicro con esas entradas: 1 silencia, 0 activa, "error" no lo da por hecho
    entradas := [], lecturas := 0
    Meter(estados)
    try return AlternarMicro(Leer, Poner, 0)
    catch
        return "error"
    Meter(nuevas) {
        for e in nuevas
            entradas.Push({mudo: e[1], ignora: e[2]})
    }
    Leer() {
        if ++lecturas = 2 {
            Meter(llegan)
            loop sevan
                entradas.Pop()
        }
        return entradas.Clone()
    }
    Poner(entrada, si) {
        if entrada.ignora-- > 0
            throw Error("no obedece")
        entrada.mudo := si
    }
}
