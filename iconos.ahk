#Requires AutoHotkey v2.0 64-bit
#SingleInstance Off
#NoTrayIcon
; Lo lanza SparePad.ahk: iconos.ahk <dirección> <archivo>. Guarda el icono más grande que ofrezca esa página.
; Va aparte para que una web lenta no frene las teclas.
SetTimer(() => ExitApp(2), -40000)
web := A_Args[1], destino := A_Args[2], mejor := 0
DllCall("LoadLibrary", "Str", "gdiplus")
si := Buffer(24, 0), NumPut("UInt", 1, si), DllCall("gdiplus\GdiplusStartup", "Ptr*", &ficha := 0, "Ptr", si, "Ptr", 0)

candidatos := [], html := ""
try {
    r := Pedir(web), base := r.Option[1], html := r.ResponseText
} catch
    base := web
if RegExMatch(html, "i)<base\b[^>]*\bhref\s*=\s*[`"']?([^`"'\s>]+)", &m)
    base := Unir(base, m[1])
pos := 1
while pos := RegExMatch(html, "i)<link\b[^>]*>", &m, pos) {
    pos += m.Len
    if m[0] ~= "i)\brel\s*=\s*[`"']?[^`"'>]*\bicon\b|apple-touch-icon" && RegExMatch(m[0], "i)\shref\s*=\s*[`"']?([^`"'\s>]+)", &h)
        candidatos.Push(Unir(base, StrReplace(h[1], "&amp;", "&")))
}
candidatos.Push(Unir(base, "/favicon.ico"))
for direccion in candidatos {
    if A_Index > 8
        break
    try {
        if !(direccion ~= "i)^https?://")
            continue
        r := Pedir(direccion)
        if r.Status != 200
            continue
        flujo := ComObject("ADODB.Stream"), flujo.Type := 1, flujo.Open(), flujo.Write(r.ResponseBody)
        if flujo.Size > 2000000
            continue
        flujo.SaveToFile(destino ".tmp", 2), flujo.Close()
        if (ancho := Lado(destino ".tmp")) > mejor
            mejor := ancho, FileMove(destino ".tmp", destino, true)
    }
}
try FileDelete(destino ".tmp")
ExitApp(mejor ? 0 : 1)

Pedir(direccion) {
    r := ComObject("WinHttp.WinHttpRequest.5.1")
    r.SetTimeouts(4000, 4000, 4000, 6000), r.Open("GET", direccion)
    r.SetRequestHeader("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
    r.Send()
    return r
}
Unir(base, parte) {
    total := Buffer(8192), n := 4096
    return DllCall("shlwapi\UrlCombineW", "Str", base, "Str", parte, "Ptr", total, "UInt*", &n, "UInt", 0) ? "" : StrGet(total)
}
Lado(archivo) {  ; ancho de la imagen, o 0 si Windows no sabe abrirla (svg, webp, una página de error...)
    f := FileRead(archivo, "RAW")
    if f.Size > 22 && NumGet(f, 0, "UInt") = 0x10000 {  ; .ico: lleva varios tamaños
        loop NumGet(f, 4, "UShort")
            if A_Index * 16 + 6 <= f.Size
                ancho := Max(ancho ?? 0, NumGet(f, A_Index * 16 - 10, "UChar") || 256)
        return ancho ?? 0
    }
    if DllCall("gdiplus\GdipCreateBitmapFromFile", "Str", archivo, "Ptr*", &mapa := 0)
        return 0
    DllCall("gdiplus\GdipGetImageWidth", "Ptr", mapa, "UInt*", &ancho := 0), DllCall("gdiplus\GdipDisposeImage", "Ptr", mapa)
    return ancho
}
