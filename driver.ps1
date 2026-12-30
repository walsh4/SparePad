# Cambia el driver de UN teclado numerico USB entre HidUsb (teclado normal) y WinUSB (solo lo lee SparePad).
#   -Accion Estado            lista los teclados que SparePad tiene preparados (no cambia nada)
#   -Accion Ensayo -Id ...    comprueba si ese teclado sirve (no cambia nada)
#   -Accion Aplicar -Id ...   guarda copia y pone WinUSB (pide administrador)
#   -Accion Deshacer          devuelve a la normalidad los teclados preparados (pide administrador)
# Salida: 0 bien, 1 error sin cambios, 3 no es un teclado basico, 4 comparte conexion con un raton,
#         5 fallo pero ha vuelto a como estaba, 6 hay que desconectar y conectar el teclado.
# Sin acentos a proposito: PowerShell 5.1 los estropea si el archivo no lleva BOM.
param([ValidateSet('Estado', 'Ensayo', 'Aplicar', 'Deshacer')][string]$Accion = 'Estado', [string]$Id, [switch]$Pausa)
$ErrorActionPreference = 'Stop'

$Guid = '{7B0C5B0E-3C55-4E0B-9E0C-1C1E5E2A4101}'   # el mismo que busca SparePad.ahk
$Enum = 'HKLM:\SYSTEM\CurrentControlSet\Enum'
$codigo = 1

function Stop-Con($n, $texto) { $script:codigo = $n; throw $texto }
function Test-Conectado($id) { [bool](Get-PnpDevice -PresentOnly -InstanceId $id -ErrorAction SilentlyContinue) }
function Get-Servicio($id) { (Get-ItemProperty "$Enum\$id").Service }

# Solo cuentan los que llevan nuestra marca: otros aparatos con WinUSB no se tocan.
function Get-Preparados {
    foreach ($modelo in Get-ChildItem "$Enum\USB" -ErrorAction SilentlyContinue) {
        foreach ($uno in Get-ChildItem $modelo.PSPath -ErrorAction SilentlyContinue) {
            $marca = Get-ItemProperty "$($uno.PSPath)\Device Parameters" -Name DeviceInterfaceGUIDs -ErrorAction SilentlyContinue
            if ($marca -and $marca.DeviceInterfaceGUIDs -contains $Guid) { "USB\$($modelo.PSChildName)\$($uno.PSChildName)" }
        }
    }
}

function Wait-Servicio($id, $esperado) {
    foreach ($i in 1..20) {
        try { if ((Test-Conectado $id) -and (Get-Servicio $id) -eq $esperado) { return $true } } catch { }
        Start-Sleep -Milliseconds 500
    }
    $false
}

function Restore-Teclado($id) {
    # Al quitar el dispositivo y volver a buscarlo, Windows elige de nuevo su driver de teclado.
    $conectado = Test-Conectado $id
    pnputil /remove-device "$id" | Out-Host
    pnputil /scan-devices | Out-Host
    if ($conectado -and -not (Wait-Servicio $id 'HidUsb')) { Stop-Con 6 'No ha vuelto solo. Desconecta y vuelve a conectar el teclado.' }
    "Hecho: $id vuelve a ser un teclado normal."
}

function Assert-Sirve($id) {
    if ($id -notmatch '^USB\\VID_[0-9A-F]{4}&PID_[0-9A-F]{4}(&MI_[0-9A-F]{2})?\\[^\\"'']+$') { throw 'Falta -Id, o no es un dispositivo USB.' }
    if (-not (Test-Conectado $id)) { throw 'Ese teclado no esta conectado.' }
    if ((Get-Servicio $id) -ne 'HidUsb') { throw "El driver actual es $(Get-Servicio $id), no el original. No toco nada." }
    $datos = Get-PnpDeviceProperty -InstanceId $id -KeyName DEVPKEY_Device_CompatibleIds, DEVPKEY_Device_Children
    # Teclado de arranque: garantiza el informe de 8 bytes que sabe leer SparePad.
    if (($datos | Where-Object KeyName -eq 'DEVPKEY_Device_CompatibleIds').Data -notcontains 'USB\Class_03&SubClass_01&Prot_01') { Stop-Con 3 'No es un teclado USB basico. No toco nada.' }
    foreach ($h in ($datos | Where-Object KeyName -eq 'DEVPKEY_Device_Children').Data) {
        if ($h -and (Get-PnpDevice -InstanceId $h).Class -eq 'Mouse') { Stop-Con 4 'Comparte conexion con un raton, que dejaria de funcionar. No toco nada.' }
    }
}

Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
public static class DriverTeclado {
    [StructLayout(LayoutKind.Sequential)]
    struct DevInfo { public int cbSize; public Guid ClassGuid; public int DevInst; public IntPtr Reserved; }
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct InstallParams {
        public int cbSize; public int Flags; public int FlagsEx; public IntPtr hwndParent; public IntPtr Handler;
        public IntPtr Context; public IntPtr FileQueue; public IntPtr ClassInstallReserved; public int Reserved;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 260)] public string DriverPath;
    }
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct DrvInfo {
        public int cbSize; public int DriverType; public IntPtr Reserved;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 256)] public string Description;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 256)] public string MfgName;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 256)] public string ProviderName;
        public long DriverDate; public long DriverVersion;
    }
    [DllImport("setupapi.dll", SetLastError = true)] static extern IntPtr SetupDiCreateDeviceInfoList(IntPtr g, IntPtr h);
    [DllImport("setupapi.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool SetupDiOpenDeviceInfoW(IntPtr s, string id, IntPtr h, int f, IntPtr d);
    [DllImport("setupapi.dll", SetLastError = true)] static extern bool SetupDiSetDeviceRegistryPropertyW(IntPtr s, IntPtr d, int prop, byte[] datos, int tam);
    [DllImport("setupapi.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool SetupDiGetDeviceInstallParamsW(IntPtr s, IntPtr d, ref InstallParams p);
    [DllImport("setupapi.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool SetupDiSetDeviceInstallParamsW(IntPtr s, IntPtr d, ref InstallParams p);
    [DllImport("setupapi.dll", SetLastError = true)] static extern bool SetupDiBuildDriverInfoList(IntPtr s, IntPtr d, int t);
    [DllImport("setupapi.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool SetupDiEnumDriverInfoW(IntPtr s, IntPtr d, int t, int i, ref DrvInfo r);
    [DllImport("setupapi.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool SetupDiGetDriverInfoDetailW(IntPtr s, IntPtr d, ref DrvInfo r, IntPtr det, int tam, out int hace);
    [DllImport("setupapi.dll", SetLastError = true)] static extern bool SetupDiDestroyDeviceInfoList(IntPtr s);
    [DllImport("newdev.dll", SetLastError = true)] static extern bool DiInstallDevice(IntPtr h, IntPtr s, IntPtr d, ref DrvInfo r, int f, out bool reboot);

    static void Check(bool ok, string paso) {
        if (!ok) { int e = Marshal.GetLastWin32Error(); throw new Exception(paso + ": 0x" + e.ToString("X8") + " " + new Win32Exception(e).Message); }
    }
    public static string Run(string id, string inf, bool instalar) {
        string clase = "{88BAE032-5A81-49f0-BC3D-A4FF138216D6}"; // USBDevice, la de winusb.inf
        IntPtr g = Marshal.AllocHGlobal(16), det = Marshal.AllocHGlobal(4096), dev = Marshal.AllocHGlobal(64), d = IntPtr.Zero;
        Marshal.Copy(new Guid(clase).ToByteArray(), 0, g, 16);
        // El ensayo consulta la clase sin tocar el dispositivo; instalar exige cambiarle antes la clase.
        IntPtr s = SetupDiCreateDeviceInfoList(instalar ? IntPtr.Zero : g, IntPtr.Zero);
        Check(s != new IntPtr(-1), "crear lista");
        try {
            if (instalar) {
                d = dev;
                Marshal.WriteInt32(d, Marshal.SizeOf(typeof(DevInfo)));
                Check(SetupDiOpenDeviceInfoW(s, id, IntPtr.Zero, 0, d), "abrir dispositivo");
                byte[] b = System.Text.Encoding.Unicode.GetBytes(clase + "\0");
                Check(SetupDiSetDeviceRegistryPropertyW(s, d, 8, b, b.Length), "cambiar clase"); // 8 = SPDRP_CLASSGUID
            }
            InstallParams p = new InstallParams(); p.cbSize = Marshal.SizeOf(typeof(InstallParams));
            Check(SetupDiGetDeviceInstallParamsW(s, d, ref p), "leer parametros");
            p.Flags |= 0x00010000;   // DI_ENUMSINGLEINF: mirar solo winusb.inf
            p.FlagsEx |= 0x00000800; // DI_FLAGSEX_ALLOWEXCLUDEDDRVS
            p.DriverPath = inf;
            Check(SetupDiSetDeviceInstallParamsW(s, d, ref p), "poner parametros");
            Check(SetupDiBuildDriverInfoList(s, d, 1), "buscar drivers"); // 1 = SPDIT_CLASSDRIVER
            string vistos = "";
            for (int i = 0; ; i++) {
                DrvInfo r = new DrvInfo(); r.cbSize = Marshal.SizeOf(typeof(DrvInfo));
                if (!SetupDiEnumDriverInfoW(s, d, 1, i, ref r)) break;
                int hace;
                Marshal.WriteInt32(det, 1584); // sizeof(SP_DRVINFO_DETAIL_DATA_W) en 64 bits
                Check(SetupDiGetDriverInfoDetailW(s, d, ref r, det, 4096, out hace), "leer detalle");
                string seccion = Marshal.PtrToStringUni(new IntPtr(det.ToInt64() + 32));
                vistos += "[" + r.Description + " / " + seccion + "] ";
                // Hay dos "WinUsb Device" en el INF: solo vale la seccion WINUSB, no la del filtro.
                if (!seccion.Equals("WINUSB", StringComparison.OrdinalIgnoreCase)) continue;
                if (!instalar) return "Driver encontrado: " + r.Description + " (" + r.ProviderName + "), seccion " + seccion;
                bool reboot;
                Check(DiInstallDevice(IntPtr.Zero, s, d, ref r, 0, out reboot), "instalar driver");
                return reboot ? "Instalado; Windows pide reiniciar" : "Instalado";
            }
            throw new Exception("No aparece el driver WinUSB. Vistos: " + vistos);
        } finally { SetupDiDestroyDeviceInfoList(s); Marshal.FreeHGlobal(g); Marshal.FreeHGlobal(det); Marshal.FreeHGlobal(dev); }
    }
}
'@


$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($Accion -in 'Aplicar', 'Deshacer' -and -not $admin) {
    if ($Pausa) { throw 'Sigo sin permiso de administrador; paro aqui.' } # evita relanzarse en bucle
    if ($Id) { Assert-Sirve $Id; $extra = "-Id `"$Id`"" }
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Accion $Accion $extra -Pausa"
    'Sigue en la ventana de administrador que se acaba de abrir.'
    return
}

$inf = "$env:windir\INF\winusb.inf"
$carpeta = Join-Path $PSScriptRoot 'copia-driver'
if ($Accion -in 'Aplicar', 'Deshacer') {
    New-Item -ItemType Directory -Force $carpeta | Out-Null
    Start-Transcript "$carpeta\registro.txt" | Out-Null
}
try {
    switch ($Accion) {
        'Estado' { $p = @(Get-Preparados); if ($p) { $p | ForEach-Object { "$_  driver: $(Get-Servicio $_)  conectado: $(Test-Conectado $_)" } } else { 'No hay ningun teclado preparado.' } }
        'Ensayo' { Assert-Sirve $Id; [DriverTeclado]::Run($Id, $inf, $false) }
        'Deshacer' {
            $p = @(Get-Preparados)
            if (-not $p) { 'No hay ningun teclado preparado.' }
            foreach ($uno in $p) { Restore-Teclado $uno }
        }
        'Aplicar' {
            Assert-Sirve $Id
            $copia = Join-Path $carpeta (Get-Date -Format 'yyyyMMdd-HHmmss')
            New-Item -ItemType Directory -Force $copia | Out-Null
            $clase = (Get-ItemProperty "$Enum\$Id").Driver
            reg.exe export "HKLM\SYSTEM\CurrentControlSet\Enum\$Id" "$copia\dispositivo.reg" /y | Out-Null
            if ($LASTEXITCODE) { throw 'No pude guardar la copia. No he cambiado nada.' }
            reg.exe export "HKLM\SYSTEM\CurrentControlSet\Control\Class\$clase" "$copia\driver.reg" /y | Out-Null
            if ($LASTEXITCODE) { throw 'No pude guardar la copia. No he cambiado nada.' }
            "Copia guardada en $copia"
            try {
                [DriverTeclado]::Run($Id, $inf, $true)
                New-ItemProperty "$Enum\$Id\Device Parameters" -Name DeviceInterfaceGUIDs -PropertyType MultiString -Value @($Guid) -Force | Out-Null
                pnputil /restart-device "$Id" | Out-Host
                if (-not (Wait-Servicio $Id 'WINUSB')) { throw 'El driver no ha quedado activo.' }
                'Hecho: ese teclado ya no escribe; ahora lo lee SparePad.'
            } catch {
                "Ha fallado: $($_.Exception.Message)`nVuelvo al driver original..."
                Restore-Teclado $Id
                Stop-Con 5 'No se ha podido preparar; el teclado sigue como estaba.'
            }
        }
    }
    $codigo = 0
} catch { Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red }
if ($Accion -in 'Aplicar', 'Deshacer') { Stop-Transcript | Out-Null }
if ($Pausa) { cmd /c pause }
exit $codigo
