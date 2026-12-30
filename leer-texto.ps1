# Lee el texto de la imagen que hay en el portapapeles y lo deja copiado en su lugar. Usa el lector que trae Windows, sin internet.
# Salida: 0 copiado, 2 no hay texto o no hay imagen. -Imagen lee un archivo y escribe el texto en pantalla, sin tocar el portapapeles.
param([string]$Imagen)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing, System.Runtime.WindowsRuntime
$null = [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType = WindowsRuntime]
$null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Foundation, ContentType = WindowsRuntime]
$tarea = [WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' } | Select-Object -First 1
function Wait-Tarea($operacion, $tipo) { $t = $tarea.MakeGenericMethod($tipo).Invoke($null, @($operacion)); $t.Wait(); $t.Result }

try {
    $foto = if ($Imagen) { [Drawing.Image]::FromFile($Imagen) } else { [Windows.Forms.Clipboard]::GetImage() }
    if (-not $foto) { exit 2 }
    $memoria = New-Object IO.MemoryStream
    # Ampliada al doble: el lector falla con la letra pequena de la pantalla.
    $k = if ([Math]::Max($foto.Width, $foto.Height) -le 2000) { 2 } else { 1 }
    (New-Object Drawing.Bitmap $foto, ($foto.Width * $k), ($foto.Height * $k)).Save($memoria, [Drawing.Imaging.ImageFormat]::Bmp)
    $memoria.Position = 0
    $entrada = [IO.WindowsRuntimeStreamExtensions]::AsRandomAccessStream($memoria)
    $descodificador = Wait-Tarea ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($entrada)) ([Windows.Graphics.Imaging.BitmapDecoder])
    $mapa = Wait-Tarea ($descodificador.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
    $lector = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
    $texto = ((Wait-Tarea ($lector.RecognizeAsync($mapa)) ([Windows.Media.Ocr.OcrResult])).Lines | ForEach-Object Text) -join "`r`n"
    if (-not $texto) { exit 2 }
    if ($Imagen) { $texto } else { [Windows.Forms.Clipboard]::SetText($texto) }
} catch { Write-Output $_.Exception.Message; exit 2 }
