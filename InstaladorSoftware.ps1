#requires -Version 5.1
<#
 Instalador de software para Windows 11 (PowerShell + Windows Forms)
 Ejecutar con Windows PowerShell 5.1, en modo administrador y STA:
 powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File .\InstaladorSoftware.ps1

 El catalogo es editable en $Catalogo. Requiere winget para los paquetes externos.
 No elude UAC ni sustituye las credenciales de administrador.
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

# Comprueba privilegios antes de continuar.
$identidad = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identidad)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    [System.Windows.Forms.MessageBox]::Show(
        'Ejecuta este archivo con Windows PowerShell como administrador. La instalacion no puede elevar privilegios por si sola.',
        'Se requieren permisos de administrador',
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    ) | Out-Null
    return
}

# Catalogo. Id debe coincidir con el ID de Winget, salvo las funciones opcionales de Windows.
$Catalogo = @(
    [pscustomobject]@{ Nombre='Google Chrome'; Categoria='Ofimatica'; Id='Google.Chrome'; Perfil=@('Basico'); Especial='' ; Patron='Google Chrome' }
    [pscustomobject]@{ Nombre='Mozilla Firefox'; Categoria='Ofimatica'; Id='Mozilla.Firefox'; Perfil=@('Basico'); Especial='' ; Patron='Mozilla Firefox|Firefox' }
    [pscustomobject]@{ Nombre='Mozilla Thunderbird'; Categoria='Ofimatica'; Id='Mozilla.Thunderbird'; Perfil=@('Basico'); Especial='' ; Patron='Mozilla Thunderbird|Thunderbird' }
    [pscustomobject]@{ Nombre='AutoFirma'; Categoria='Ofimatica'; Id='SpanishGovernment.Autofirma'; Perfil=@('Basico'); Especial='' ; Patron='AutoFirma' }
    [pscustomobject]@{ Nombre='WinRAR'; Categoria='Utilidades'; Id='RARLab.WinRAR'; Perfil=@('Basico'); Especial='' ; Patron='WinRAR' }
    [pscustomobject]@{ Nombre='Adobe Acrobat Reader 64-bit'; Categoria='Ofimatica'; Id='Adobe.Acrobat.Reader.64-bit'; Perfil=@('Basico'); Especial='' ; Patron='Adobe Acrobat|Acrobat Reader' }
    [pscustomobject]@{ Nombre='LibreOffice'; Categoria='Ofimatica'; Id='TheDocumentFoundation.LibreOffice'; Perfil=@('Basico'); Especial='' ; Patron='LibreOffice' }
    [pscustomobject]@{ Nombre='PDF24 Creator'; Categoria='Ofimatica'; Id='geeksoftwareGmbH.PDF24Creator'; Perfil=@('Basico'); Especial='' ; Patron='PDF24 Creator' }
    [pscustomobject]@{ Nombre='Configurador FNMT'; Categoria='Ofimatica'; Id='FNMT.ConfiguradorFNMT'; Perfil=@('Basico'); Especial='' ; Patron='Configurador FNMT' }
    [pscustomobject]@{ Nombre='Instalador de tarjetas DNIe'; Categoria='Ofimatica'; Id='SpanishGovernment.InstaladorDNIe'; Perfil=@('Basico'); Especial='' ; Patron='DNIe' }
    [pscustomobject]@{ Nombre='Deposito Digital 2025 (D2)'; Categoria='Ofimatica'; Id='CORPME.D2.2025'; Perfil=@('Basico'); Especial='' ; Patron='Dep[oó]sito Digital' }
    [pscustomobject]@{ Nombre='Legalia 2'; Categoria='Ofimatica'; Id='CORPME.Legalia'; Perfil=@('Basico'); Especial='' ; Patron='Legalia' }
    [pscustomobject]@{ Nombre='GIMP'; Categoria='Multimedia'; Id='GIMP.GIMP'; Perfil=@('Basico'); Especial='' ; Patron='GIMP' }
    [pscustomobject]@{ Nombre='VLC'; Categoria='Multimedia'; Id='VideoLAN.VLC'; Perfil=@('Basico'); Especial='' ; Patron='VLC media player' }
    [pscustomobject]@{ Nombre='7-Zip'; Categoria='Utilidades'; Id='7zip.7zip'; Perfil=@('Basico'); Especial='' ; Patron='7-Zip' }
    [pscustomobject]@{ Nombre='PowerToys'; Categoria='Utilidades'; Id='Microsoft.PowerToys'; Perfil=@('Basico'); Especial='' ; Patron='PowerToys' }
    [pscustomobject]@{ Nombre='Everything'; Categoria='Utilidades'; Id='voidtools.Everything'; Perfil=@('Basico'); Especial='' ; Patron='Everything' }
    [pscustomobject]@{ Nombre='Windows Terminal'; Categoria='Utilidades'; Id='Microsoft.WindowsTerminal'; Perfil=@('Administracion','Desarrollo'); Especial='' ; Patron='Windows Terminal' }
    [pscustomobject]@{ Nombre='PowerShell 7'; Categoria='Administracion'; Id='Microsoft.PowerShell'; Perfil=@('Administracion','Desarrollo'); Especial='' ; Patron='PowerShell 7' }
    [pscustomobject]@{ Nombre='Sysinternals Suite'; Categoria='Administracion'; Id='Microsoft.Sysinternals.Suite'; Perfil=@('Administracion'); Especial='' ; Patron='Sysinternals' }
    [pscustomobject]@{ Nombre='OpenSSH Server'; Categoria='Administracion'; Id='WINDOWS_OPENSSH'; Perfil=@('Administracion'); Especial='OpenSSH'; Patron='' }
    [pscustomobject]@{ Nombre='PuTTY'; Categoria='Administracion'; Id='PuTTY.PuTTY'; Perfil=@('Administracion'); Especial='' ; Patron='PuTTY' }
    [pscustomobject]@{ Nombre='WinSCP'; Categoria='Administracion'; Id='WinSCP.WinSCP'; Perfil=@('Administracion'); Especial='' ; Patron='WinSCP' }
    [pscustomobject]@{ Nombre='Wireshark'; Categoria='Administracion'; Id='WiresharkFoundation.Wireshark'; Perfil=@('Administracion'); Especial='' ; Patron='Wireshark' }
    [pscustomobject]@{ Nombre='RustDesk'; Categoria='Administracion'; Id='RustDesk.RustDesk'; Perfil=@('Administracion'); Especial='' ; Patron='RustDesk' }
    [pscustomobject]@{ Nombre='Rufus'; Categoria='Administracion'; Id='Rufus.Rufus'; Perfil=@('Administracion'); Especial='' ; Patron='Rufus' }
    [pscustomobject]@{ Nombre='Visual Studio Code'; Categoria='Desarrollo'; Id='Microsoft.VisualStudioCode'; Perfil=@('Desarrollo'); Especial='' ; Patron='Visual Studio Code|Microsoft Visual Studio Code' }
    [pscustomobject]@{ Nombre='Git'; Categoria='Desarrollo'; Id='Git.Git'; Perfil=@('Desarrollo'); Especial='' ; Patron='^Git($|\s)' }
    [pscustomobject]@{ Nombre='.NET SDK 10'; Categoria='Desarrollo'; Id='Microsoft.DotNet.SDK.10'; Perfil=@('Desarrollo'); Especial='' ; Patron='Microsoft \.NET SDK 10|Microsoft \.NET SDK - 10' }
    [pscustomobject]@{ Nombre='DBeaver Community'; Categoria='Desarrollo'; Id='DBeaver.DBeaver.Community'; Perfil=@('Desarrollo'); Especial='' ; Patron='DBeaver' }
    [pscustomobject]@{ Nombre='Postman'; Categoria='Desarrollo'; Id='Postman.Postman'; Perfil=@('Desarrollo'); Especial='' ; Patron='Postman' }
    [pscustomobject]@{ Nombre='Docker Desktop'; Categoria='Desarrollo'; Id='Docker.DockerDesktop'; Perfil=@('Desarrollo'); Especial='' ; Patron='Docker Desktop' }
    [pscustomobject]@{ Nombre='Notepad++'; Categoria='Desarrollo'; Id='Notepad++.Notepad++'; Perfil=@('Basico','Administracion','Desarrollo'); Especial='' ; Patron='Notepad\+\+' }
    [pscustomobject]@{ Nombre='Microsoft Visual C++ Redistributable 2015-2022 x64'; Categoria='Frameworks'; Id='Microsoft.VCRedist.2015+.x64'; Perfil=@(); Especial='' ; Patron='Microsoft Visual C\+\+.*2015.*2022.*(x64|64-bit)' }
    [pscustomobject]@{ Nombre='Microsoft Visual C++ Redistributable 2015-2022 x86'; Categoria='Frameworks'; Id='Microsoft.VCRedist.2015+.x86'; Perfil=@(); Especial='' ; Patron='Microsoft Visual C\+\+.*2015.*2022.*(x86|32-bit)' }
    [pscustomobject]@{ Nombre='.NET Desktop Runtime 10'; Categoria='Frameworks'; Id='Microsoft.DotNet.DesktopRuntime.10'; Perfil=@(); Especial='' ; Patron='Microsoft (Windows|\.NET) Desktop Runtime -? 10' }
    [pscustomobject]@{ Nombre='.NET Desktop Runtime 8'; Categoria='Frameworks'; Id='Microsoft.DotNet.DesktopRuntime.8'; Perfil=@(); Especial='' ; Patron='Microsoft (Windows|\.NET) Desktop Runtime -? 8' }
    [pscustomobject]@{ Nombre='.NET Framework 3.5 (NetFx3)'; Categoria='Frameworks'; Id='WINDOWS_NETFX3'; Perfil=@(); Especial='NetFx35'; Patron='' }
    [pscustomobject]@{ Nombre='Java 8 (Oracle JRE)'; Categoria='Frameworks'; Id='Oracle.JavaRuntimeEnvironment'; Perfil=@(); Especial='' ; Patron='(?i)Java\s*8|Java\(TM\)[^0-9]*\b8\b' }
    [pscustomobject]@{ Nombre='Controles legacy de Visual Basic 6 (SP6)'; Categoria='Frameworks'; Id='WINDOWS_VB6CONTROLES'; Perfil=@(); Especial='VB6Controles'; Patron='' }

    # Categoria 'FG Tech': software propio de la empresa. Para aniadir una app
    # propia, copia la plantilla siguiente, ajusta Nombre, Id y Patron y dejala
    # con Categoria='FG Tech': aparecera automaticamente en la interfaz.
    # [pscustomobject]@{ Nombre='Nombre del programa'; Categoria='FG Tech'; Id='FGTech.Programa'; Perfil=@(); Especial='' ; Patron='Nombre del programa' }
)

# Orden alfabetico dentro de cada categoria para las listas de la interfaz.
$Catalogo = @($Catalogo | Sort-Object Categoria, Nombre)

$RutaLogs = Join-Path $env:ProgramData 'InstaladorSoftware\Logs'
New-Item -Path $RutaLogs -ItemType Directory -Force | Out-Null
$Sello = Get-Date -Format 'yyyyMMdd_HHmmss'
$LogGeneral = Join-Path $RutaLogs "Instalacion_$Sello.log"
$WingetCmd = Get-Command winget.exe -ErrorAction SilentlyContinue
$WingetExe = if ($WingetCmd) { $WingetCmd.Source } else { $null }

function Escribir-Log([string]$Mensaje) {
    $linea = ('[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Mensaje)
    Add-Content -LiteralPath $LogGeneral -Value $linea -Encoding UTF8
}

function Probar-Ejecutable([string]$Ruta) {
    # Sonda rapida: lanza el fichero sin ventana y comprueba que responde.
    $proceso = $null
    try {
        $info = New-Object System.Diagnostics.ProcessStartInfo
        $info.FileName = $Ruta
        $info.Arguments = '--version'
        $info.UseShellExecute = $false
        $info.CreateNoWindow = $true
        $proceso = [System.Diagnostics.Process]::Start($info)
        if (-not $proceso.WaitForExit(20000)) {
            try { $proceso.Kill() } catch { }
            return $false
        }
        return ($proceso.ExitCode -eq 0)
    } catch {
        return $false
    } finally {
        if ($proceso) { $proceso.Dispose() }
    }
}

function Actualizar-Winget {
    # Busca winget.exe y comprueba que se puede ejecutar de verdad: el alias
    # de WindowsApps puede existir pero denegar la ejecucion ("Acceso
    # denegado") tras una actualizacion de App Installer o al elevar con una
    # cuenta distinta a la que tiene registrado el alias.
    $candidatos = @()
    $comando = Get-Command winget.exe -ErrorAction SilentlyContinue
    if ($comando) { $candidatos += $comando.Source }
    $candidatos += (Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\winget.exe')
    $ubicaciones = @()
    try { $ubicaciones += @(Get-AppxPackage -Name Microsoft.DesktopAppInstaller -ErrorAction Stop | ForEach-Object { $_.InstallLocation }) } catch { }
    if ($ubicaciones.Count -eq 0) {
        try { $ubicaciones += @(Get-AppxPackage -AllUsers -Name Microsoft.DesktopAppInstaller -ErrorAction Stop | ForEach-Object { $_.InstallLocation }) } catch { }
    }
    foreach ($ubicacion in $ubicaciones) {
        if ($ubicacion) { $candidatos += (Join-Path $ubicacion 'winget.exe') }
    }

    foreach ($candidato in ($candidatos | Where-Object { $_ } | Select-Object -Unique)) {
        if (-not (Test-Path -LiteralPath $candidato)) { continue }
        if (Probar-Ejecutable $candidato) {
            if ($script:WingetExe -ne $candidato) {
                Escribir-Log "winget resuelto y operativo: $candidato"
            }
            $script:WingetExe = $candidato
            return $true
        }
        Escribir-Log "ADVERTENCIA: winget existe pero no se puede ejecutar: $candidato"
    }
    if ($script:WingetExe) { Escribir-Log 'winget deja de estar operativo. Se intentara reparar.' }
    $script:WingetExe = $null
    return $false
}

# Registro de App Installer en segundo plano: lanza un proceso oculto y sondea
# su fin con un temporizador, de forma que la ventana no queda bloqueada.
$script:ProcesoWinget = $null
$script:InicioRegistroWinget = Get-Date
$script:EstrategiaRegistro = 'Familia'
$script:SiguientePasoWinget = 'Nada'
$timerWinget = New-Object System.Windows.Forms.Timer
$timerWinget.Interval = 1500

function Lanzar-RegistroWinget {
    param([string]$Estrategia = 'Familia', [string]$Siguiente = 'Nada')
    if ($script:ProcesoWinget) {
        $script:ProcesoWinget.Refresh()
        if (-not $script:ProcesoWinget.HasExited) { return }
    }
    # Via 'Familia': registro por nombre de familia (puede quedar en cola si la
    # Store acaba de actualizar el paquete). Via 'Manifiesto': registra el
    # usuario actual desde el paquete ya presente en el equipo, sin Store.
    $plantilla = @'
$ErrorActionPreference = 'Stop'
function Nota($m) {
    try {
        Add-Content -LiteralPath (Join-Path $env:ProgramData 'InstaladorSoftware\Logs\RegistroWinget.log') -Value ('[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m) -Encoding UTF8
    } catch { }
}
try {
    Nota 'Estrategia: %%EST%%'
    if ('%%EST%%' -eq 'Familia') {
        Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe
    } else {
        $p = Get-AppxPackage -AllUsers Microsoft.DesktopAppInstaller | Select-Object -First 1
        if (-not $p) { throw 'App Installer no esta presente en el equipo (sin paquete staged).' }
        Add-AppxPackage -DisableDevelopmentMode -Register "$($p.InstallLocation)\AppxManifest.xml"
    }
    Nota 'Registro completado.'
    exit 0
} catch {
    Nota ('ERROR: ' + ($_ | Out-String).Trim())
    exit 1
}
'@
    $comando = $plantilla.Replace('%%EST%%', $Estrategia)
    $bytes = [System.Text.Encoding]::Unicode.GetBytes($comando)
    $codificado = [Convert]::ToBase64String($bytes)
    try {
        $script:EstrategiaRegistro = $Estrategia
        $script:SiguientePasoWinget = $Siguiente
        $script:ProcesoWinget = Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') `
            -ArgumentList "-NoProfile -NonInteractive -EncodedCommand $codificado" `
            -WindowStyle Hidden -PassThru -ErrorAction Stop
        $script:InicioRegistroWinget = Get-Date
        $lblEstado.Text = 'Registrando App Installer (winget) en segundo plano...'
        $timerWinget.Start()
        Escribir-Log "Registro de App Installer lanzado en segundo plano (via $Estrategia)."
    } catch {
        Escribir-Log "No se pudo lanzar el registro de App Installer: $($_.Exception.Message)"
    }
}

$timerWinget.Add_Tick({
    if ($null -eq $script:ProcesoWinget) { $timerWinget.Stop(); return }
    $script:ProcesoWinget.Refresh()
    if (-not $script:ProcesoWinget.HasExited) {
        # Progreso visible y tope de 3 minutos para no quedar atascados.
        $transcurrido = [int]((Get-Date) - $script:InicioRegistroWinget).TotalSeconds
        if ($transcurrido -gt 180) {
            try { $script:ProcesoWinget.Kill() } catch { }
            $script:ProcesoWinget.Dispose()
            $script:ProcesoWinget = $null
            $timerWinget.Stop()
            Escribir-Log 'El registro de App Installer supero los 3 minutos y fue cancelado.'
            if ($script:EstrategiaRegistro -eq 'Familia') {
                # La cola de despliegue esta atascada: se prueba con el manifiesto staged.
                Lanzar-RegistroWinget 'Manifiesto' $script:SiguientePasoWinget
            } elseif ($script:SiguientePasoWinget -eq 'SinStore') {
                Iniciar-InstalacionWingetSinStore
            } elseif (-not $script:EnCurso) {
                $lblEstado.Text = 'El registro de winget se ha atascado. Reinicia el equipo o usa "Instalar winget" (Microsoft Store).'
                [System.Windows.Forms.MessageBox]::Show(
                    'El registro de App Installer lleva mas de 3 minutos sin terminar y se ha cancelado.' +
                    "`r`nPuede quedar atascado tras una actualizacion de la Store. Reinicia el equipo e intentalo de nuevo," +
                    "`r`no usa el boton 'Instalar winget' para instalarlo manualmente desde Microsoft Store.",
                    'Winget atascado', 'OK', 'Warning') | Out-Null
            }
        } elseif (-not $script:EnCurso) {
            $lblEstado.Text = "Registrando App Installer (winget)... $transcurrido s"
        }
        return
    }
    $codigo = $script:ProcesoWinget.ExitCode
    $script:ProcesoWinget.Dispose()
    $script:ProcesoWinget = $null
    $timerWinget.Stop()
    $disponible = Actualizar-Winget
    $btnWinget.Visible = -not $disponible
    if ($disponible) {
        Escribir-Log 'App Installer (winget) registrado.'
        $lblEstado.Text = 'App Installer (winget) preparado.'
        [System.Windows.Forms.MessageBox]::Show(
            'App Installer (winget) ya esta preparado. Ya puedes instalar programas.',
            'Winget preparado', 'OK', 'Information') | Out-Null
        if (-not $script:EnCurso) { Iniciar-Deteccion 'Tras registrar winget' }
    } else {
        Escribir-Log "El registro de App Installer termino con codigo $codigo. Detalle: RegistroWinget.log"
        if ($script:EstrategiaRegistro -eq 'Familia') {
            # La via de familia fallo: se prueba con el manifiesto staged.
            Lanzar-RegistroWinget 'Manifiesto' $script:SiguientePasoWinget
        } elseif ($script:SiguientePasoWinget -eq 'SinStore') {
            Iniciar-InstalacionWingetSinStore
        } elseif (-not $script:EnCurso) {
            $lblEstado.Text = 'No se pudo preparar winget. Usa el boton "Instalar winget".'
        }
    }
})

# Deteccion rapida al arrancar: el registro de winget, si falta, se lanza en
# segundo plano al final del arranque (Lanzar-RegistroWinget).
Actualizar-Winget | Out-Null

# --- Actualizador automatico ---------------------------------------------
# La version oficial se consulta en la API de GitHub (releases/latest).
# Si el tag del ultimo release es mas nuevo que $Version, ofrece descargar
# el zip de ese tag y reemplazar este script y instalar.bat por los del
# repositorio. Para publicar una version: actualizar $Version, subir los
# cambios y crear un release con el tag "v<Version>" (ej. v0.2.20261209).
$Version = '0.2.20261209'
$RepoPropietario = 'fgalian'
$RepoNombre = 'Instalador'
$ApiReleases = "https://api.github.com/repos/$RepoPropietario/$RepoNombre/releases/latest"
$UrlZipTags = "https://github.com/$RepoPropietario/$RepoNombre/archive/refs/tags/{0}.zip"
$FicherosActualizables = @('InstaladorSoftware.ps1', 'instalar.bat')

function Obtener-ClienteWeb {
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    } catch { }
    $cliente = New-Object System.Net.WebClient
    $cliente.Headers.Add('User-Agent', 'FGTech-Instalador-Actualizador')
    return $cliente
}

function Extraer-TagVersion([string]$Tag) {
    if ($Tag -match '^[vV]?\s*(\d+(\.\d+){1,3})$') { return [version]$Matches[1] }
    return $null
}

function Extraer-TagDeUrl([string]$Url) {
    if ($Url -match '/releases/tag/([^/\s]+)') { return $Matches[1] }
    return $null
}

function Obtener-VersionFallback {
    # Plan B si la API falla (cuota de consultas agotada, error HTTP 403):
    # github.com/releases/latest redirige a la ultima etiqueta y no usa esa cuota.
    $peticion = [Net.HttpWebRequest]::Create("https://github.com/$RepoPropietario/$RepoNombre/releases/latest")
    $peticion.UserAgent = 'FGTech-Instalador-Actualizador'
    $peticion.Timeout = 15000
    $respuesta = $peticion.GetResponse()
    try {
        $tag = Extraer-TagDeUrl ([string]$respuesta.ResponseUri)
        if (-not $tag) { throw 'No se pudo leer el tag de la direccion final de GitHub.' }
        return $tag
    } finally {
        $respuesta.Close()
    }
}

function Evaluar-Actualizacion($Json) {
    # Devuelve la version remota solo si es mas nueva que la actual.
    if (-not $Json -or -not $Json.tag_name) { return $null }
    $remota = Extraer-TagVersion ([string]$Json.tag_name)
    if ($remota -and $remota -gt [version]$Version) {
        return [pscustomobject]@{ Tag = [string]$Json.tag_name; Version = $remota }
    }
    return $null
}

function Procesar-Comprobacion([string]$Modo, $Json, $ErrorComprobacion) {
    if ($Modo -eq 'Manual' -and -not $script:EnCurso) { $btnUpdate.Enabled = $true }
    if ($ErrorComprobacion) {
        $detalle = $ErrorComprobacion.Message
        if ($detalle -match '403') {
            $detalle = "GitHub ha limitado temporalmente las consultas desde esta direccion IP (se restablecen en unos minutos).`r`n$detalle"
        }
        Escribir-Log "ADVERTENCIA al consultar actualizaciones: $($ErrorComprobacion.Message)"
        if ($Modo -eq 'Manual') {
            $lblEstado.Text = 'No se pudo comprobar la version remota.'
            [System.Windows.Forms.MessageBox]::Show(
                "No se pudo consultar GitHub.`r`n$detalle",
                'Actualizador', 'OK', 'Warning'
            ) | Out-Null
        }
        return
    }
    $info = Evaluar-Actualizacion $Json
    if ($info) {
        Escribir-Log "Actualizacion disponible: $($info.Version)."
        if ($Modo -eq 'Manual') {
            $lblEstado.Text = "Nueva version disponible: $($info.Version)."
            $pregunta = [System.Windows.Forms.MessageBox]::Show(
                "Version instalada: $Version`r`nVersion publicada: $($info.Version)`r`n`r`n¿Descargar e instalar la actualizacion?",
                'Actualizador', 'YesNo', 'Question'
            )
            if ($pregunta -eq [System.Windows.Forms.DialogResult]::Yes) { Instalar-Actualizacion $info }
        } else {
            $lblMarca.Text = "FG Tech Software V$Version - actualizacion $($info.Version) disponible en el boton 'Buscar actualizaciones'"
        }
    } else {
        $publicada = if ($Json -and $Json.tag_name) { $Json.tag_name } else { 'desconocida' }
        Escribir-Log "Sin actualizaciones. Ultima publicada: $publicada."
        if ($Modo -eq 'Manual') {
            $lblEstado.Text = 'Ya tienes la ultima version publicada.'
            [System.Windows.Forms.MessageBox]::Show("Ya tienes la ultima version (V$Version).", 'Actualizador', 'OK', 'Information') | Out-Null
        }
    }
}

function Iniciar-Comprobacion([string]$Modo) {
    try {
        if ($script:ClienteVersion.IsBusy) {
            if ($Modo -eq 'Manual') { $lblEstado.Text = 'Ya hay una comprobacion en marcha.' }
            return
        }
        $script:ModoComprobacion = $Modo
        if ($Modo -eq 'Manual') {
            $btnUpdate.Enabled = $false
            $lblEstado.Text = 'Consultando la ultima version en GitHub...'
            $form.Refresh()
        }
        Escribir-Log "Comprobando actualizaciones (modo $Modo)."
        $script:ClienteVersion.DownloadStringAsync([Uri]$ApiReleases)
    } catch {
        if ($Modo -eq 'Manual') { $btnUpdate.Enabled = $true }
        Escribir-Log "ERROR al iniciar la comprobacion: $($_.Exception.Message)"
        Procesar-Comprobacion $Modo $null $_.Exception
    }
}

# Instalacion de App Installer desde GitHub (sin Store) en segundo plano:
# la descarga (~300 MB) y el despliegue del paquete tardan, asi que corren
# en un runspace aparte y la interfaz muestra el tiempo transcurrido.
$guionWingetSinStore = {
    param($d)
    function Nota([string]$m) {
        try {
            Add-Content -LiteralPath $d.Log -Value ('[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m) -Encoding UTF8
        } catch { }
    }
    $version = 'v1.30.320'
    $base = "https://github.com/microsoft/winget-cli/releases/download/$version"
    $carpeta = Join-Path ([IO.Path]::GetTempPath()) 'InstaladorWinget'
    try {
        try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
        New-Item -ItemType Directory -Path $carpeta -Force | Out-Null
        $bundle = Join-Path $carpeta 'DesktopAppInstaller.msixbundle'
        $depsZip = Join-Path $carpeta 'Dependencies.zip'
        $deps = Join-Path $carpeta 'deps'

        Nota 'Descargando App Installer desde GitHub (sin Store).'
        $cliente = New-Object System.Net.WebClient
        $cliente.Headers.Add('User-Agent', 'FGTech-Instalador-Actualizador')
        try {
            if (-not (Test-Path -LiteralPath $bundle) -or (Get-Item -LiteralPath $bundle).Length -lt 100MB) {
                $cliente.DownloadFile("$base/Microsoft.DesktopAppInstaller_8wekyb3d8bbwe.msixbundle", $bundle)
            }
            if (-not (Test-Path -LiteralPath $depsZip) -or (Get-Item -LiteralPath $depsZip).Length -lt 50MB) {
                $cliente.DownloadFile("$base/DesktopAppInstaller_Dependencies.zip", $depsZip)
            }
        } finally { $cliente.Dispose() }
        Nota 'Descarga terminada.'

        if (Test-Path -LiteralPath $deps) { Remove-Item -LiteralPath $deps -Recurse -Force }
        Expand-Archive -LiteralPath $depsZip -DestinationPath $deps -Force
        Nota 'Instalando dependencias de App Installer.'
        $rutaDeps = Join-Path $deps 'x64'
        if (Test-Path -LiteralPath $rutaDeps) {
            Get-ChildItem -LiteralPath $rutaDeps -Filter *.appx -ErrorAction SilentlyContinue |
                ForEach-Object { Add-AppxPackage -Path $_.FullName -ErrorAction SilentlyContinue }
        }

        Nota 'Instalando el paquete de App Installer.'
        Add-AppxPackage -Path $bundle -ErrorAction Stop
        Nota 'App Installer instalado desde GitHub (sin Store).'
        return @{ Exito = $true; Mensaje = '' }
    } catch {
        Nota ('ERROR al instalar winget desde GitHub: ' + ($_ | Out-String).Trim())
        return @{ Exito = $false; Mensaje = ($_ | Out-String).Trim() }
    } finally {
        Remove-Item -LiteralPath $carpeta -Recurse -Force -ErrorAction SilentlyContinue
    }
}

$script:EstadoInstalWinget = @{ EnCurso = $false }
$script:MotorInstalWinget = $null
$script:TrabajoInstalWinget = $null
$script:InicioInstalWinget = Get-Date
$timerInstalacionWinget = New-Object System.Windows.Forms.Timer
$timerInstalacionWinget.Interval = 1000

function Iniciar-InstalacionWingetSinStore {
    if ($script:EstadoInstalWinget.EnCurso) { return }
    $script:EstadoInstalWinget.EnCurso = $true
    $lblEstado.Text = 'Instalando App Installer (winget) desde GitHub (sin Store)...'
    Escribir-Log 'Instalacion de App Installer desde GitHub (sin Store) iniciada.'
    $datos = @{ Log = $LogGeneral }
    $script:MotorInstalWinget = [powershell]::Create()
    $script:TrabajoInstalWinget = $script:MotorInstalWinget.AddScript($guionWingetSinStore).AddArgument($datos).BeginInvoke()
    $script:InicioInstalWinget = Get-Date
    $timerInstalacionWinget.Start()
}

$timerInstalacionWinget.Add_Tick({
    if (-not $script:TrabajoInstalWinget) { $timerInstalacionWinget.Stop(); return }
    if (-not $script:TrabajoInstalWinget.IsCompleted) {
        $transcurrido = [int]((Get-Date) - $script:InicioInstalWinget).TotalSeconds
        if ($transcurrido -gt 1200) {
            $timerInstalacionWinget.Stop()
            $script:MotorInstalWinget.Stop()
            $script:MotorInstalWinget.Dispose()
            $script:MotorInstalWinget = $null
            $script:TrabajoInstalWinget = $null
            $script:EstadoInstalWinget.EnCurso = $false
            $lblEstado.Text = 'La instalacion sin Store ha tardado demasiado y se ha cancelado. Revisa el log.'
            Escribir-Log 'La instalacion de App Installer sin Store supero el tiempo maximo y fue cancelada.'
        } else {
            $lblEstado.Text = "Instalando App Installer (winget) sin Store... $transcurrido s"
        }
        return
    }
    $timerInstalacionWinget.Stop()
    $resultado = $null
    try {
        $salida = $script:MotorInstalWinget.EndInvoke($script:TrabajoInstalWinget)
        if ($salida -and $salida.Count -gt 0) { $resultado = $salida[0] }
    } catch {
        Escribir-Log "ERROR en la instalacion sin Store: $($_.Exception.Message)"
    } finally {
        $script:MotorInstalWinget.Dispose()
        $script:MotorInstalWinget = $null
        $script:TrabajoInstalWinget = $null
        $script:EstadoInstalWinget.EnCurso = $false
    }
    if ($resultado -and $resultado.Exito -and (Actualizar-Winget)) {
        $lblEstado.Text = 'App Installer (winget) preparado.'
        [System.Windows.Forms.MessageBox]::Show('App Installer (winget) ya esta preparado. Ya puedes instalar programas.', 'Winget preparado', 'OK', 'Information') | Out-Null
        if (-not $script:EnCurso) { Iniciar-Deteccion 'Tras instalar winget sin Store' }
    } else {
        $lblEstado.Text = 'No se pudo preparar winget ni desde GitHub. Usa el boton "Instalar winget".'
        if ($resultado -and $resultado.Mensaje) {
            [System.Windows.Forms.MessageBox]::Show(
                "No se pudo instalar winget desde GitHub.`r`n$($resultado.Mensaje)",
                'Winget', 'OK', 'Warning') | Out-Null
        }
    }
})

function Instalar-Actualizacion($Info) {
    if ($script:EnCurso) {
        [System.Windows.Forms.MessageBox]::Show('Hay una instalacion en curso. Espera a que termine.', 'Actualizador', 'OK', 'Warning') | Out-Null
        return
    }
    $sufijo = [Guid]::NewGuid().ToString('N').Substring(0, 8)
    $carpetaTemp = Join-Path ([IO.Path]::GetTempPath()) "InstaladorActualizacion_$sufijo"
    try {
        $lblEstado.Text = "Descargando la version $($Info.Version)..."
        $form.Refresh()
        $urlZip = $UrlZipTags -f $Info.Tag
        New-Item -ItemType Directory -Path $carpetaTemp -Force | Out-Null
        $zip = Join-Path $carpetaTemp 'actualizacion.zip'
        $clienteZip = Obtener-ClienteWeb
        try { $clienteZip.DownloadFile($urlZip, $zip) } finally { $clienteZip.Dispose() }
        $carpetaZip = Join-Path $carpetaTemp 'descomprimido'
        Expand-Archive -LiteralPath $zip -DestinationPath $carpetaZip -Force
        $raiz = Get-ChildItem -LiteralPath $carpetaZip -Directory | Select-Object -First 1
        if (-not $raiz) { throw 'El archivo descargado no tiene la estructura esperada.' }
        $copiados = @()
        foreach ($nombre in $FicherosActualizables) {
            $origen = Join-Path $raiz.FullName $nombre
            if (-not (Test-Path -LiteralPath $origen)) { continue }
            $destino = Join-Path $PSScriptRoot $nombre
            if (Test-Path -LiteralPath $destino) {
                Copy-Item -LiteralPath $destino -Destination ($destino + '.bak') -Force
            }
            Copy-Item -LiteralPath $origen -Destination $destino -Force
            Unblock-File -LiteralPath $destino
            $copiados += $nombre
        }
        if ($copiados.Count -eq 0) { throw 'No se encontraron ficheros actualizables en el archivo.' }
        Escribir-Log "Actualizacion a $($Info.Version) aplicada: $($copiados -join ', ')."
        $lblEstado.Text = "Actualizado a la version $($Info.Version)."
        $reiniciar = [System.Windows.Forms.MessageBox]::Show(
            "Actualizado a la version $($Info.Version).`r`n¿Reiniciar el instalador para usarla?",
            'Actualizador', 'YesNo', 'Information'
        )
        if ($reiniciar -eq [System.Windows.Forms.DialogResult]::Yes) {
            $exe = Join-Path $PSHOME 'powershell.exe'
            Start-Process -FilePath $exe -ArgumentList ("-NoProfile -ExecutionPolicy Bypass -STA -File `"$PSScriptRoot\InstaladorSoftware.ps1`"")
            $form.Close()
        }
    } catch {
        Escribir-Log "ERROR al aplicar la actualizacion: $($_.Exception.Message)"
        $lblEstado.Text = 'La actualizacion no se pudo completar.'
        [System.Windows.Forms.MessageBox]::Show(
            "No se pudo aplicar la actualizacion.`r`n$($_.Exception.Message)",
            'Actualizador', 'OK', 'Error'
        ) | Out-Null
    } finally {
        Remove-Item -LiteralPath $carpetaTemp -Recurse -Force -ErrorAction SilentlyContinue
        if (-not $script:EnCurso) { $btnUpdate.Enabled = $true }
    }
}

# Cliente reutilizado para todas las comprobaciones. La respuesta llega de
# forma asincrona (no congela la ventana) y se procesa en el hilo grafico.
$script:ClienteVersion = Obtener-ClienteWeb
$script:ClienteVersion.add_DownloadStringCompleted({
    param($emisor, $evento)
    try {
        $modo = $script:ModoComprobacion
        if ($evento.Error) {
            $tagAlterno = $null
            try { $tagAlterno = Obtener-VersionFallback } catch {
                Escribir-Log "ADVERTENCIA en el plan B del actualizador: $($_.Exception.Message)"
            }
            if ($tagAlterno) {
                Procesar-Comprobacion $modo ([pscustomobject]@{ tag_name = $tagAlterno }) $null
            } else {
                Procesar-Comprobacion $modo $null $evento.Error
            }
        } else {
            $json = $null
            try { $json = $evento.Result | ConvertFrom-Json } catch {
                Procesar-Comprobacion $modo $null $_.Exception
                return
            }
            Procesar-Comprobacion $modo $json $null
        }
    } catch {
        Escribir-Log "ERROR en la respuesta del actualizador: $($_.Exception.Message)"
    }
})

# Deteccion de aplicaciones instaladas en segundo plano: la consulta a winget
# y las caracteristicas de Windows tardan mucho, asi que se ejecutan en un
# runspace aparte y la interfaz sondea el resultado con un temporizador.
foreach ($app in $Catalogo) {
    $app | Add-Member -NotePropertyName Instalado -NotePropertyValue $false -Force
    $app | Add-Member -NotePropertyName NecesitaActualizacion -NotePropertyValue $false -Force
    $app | Add-Member -NotePropertyName VersionInstalada -NotePropertyValue '' -Force
    $app | Add-Member -NotePropertyName VersionNueva -NotePropertyValue '' -Force
}

$guionDeteccion = {
    param($d)
    function Escribir([string]$m) {
        try { Add-Content -LiteralPath $d.Log -Value ('[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m) -Encoding UTF8 } catch { }
    }
    function Reparar-OrigenesRemoto([int]$Paso) {
        # Reparacion escalonada de los origenes de winget dentro de la
        # deteccion en segundo plano (mismos pasos que en la instalacion).
        if ($Paso -eq 1) {
            Escribir 'Origenes de winget danados (0x8a15000f). Reparacion 1/2: source reset.'
            $reset = (& $d.Winget source reset --force 2>&1 | Out-String)
            Escribir ('source reset: ' + $reset.Trim())
        } elseif ($Paso -eq 2) {
            Escribir 'Origenes de winget danados (0x8a15000f). Reparacion 2/2: reinstalar el paquete de datos del origen desde el CDN.'
            $origen = Join-Path ([IO.Path]::GetTempPath()) 'WingetSource.msix'
            try {
                try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
                $cliente = New-Object System.Net.WebClient
                $cliente.Headers.Add('User-Agent', 'FGTech-Instalador-Actualizador')
                try { $cliente.DownloadFile('https://cdn.winget.microsoft.com/cache/source.msix', $origen) } finally { $cliente.Dispose() }
                Add-AppxPackage -Path $origen -ErrorAction Stop
                Escribir 'Paquete de datos del origen registrado.'
            } catch {
                Escribir ('ERROR al reinstalar el paquete de datos del origen: ' + ($_ | Out-String).Trim())
            } finally {
                Remove-Item -LiteralPath $origen -Force -ErrorAction SilentlyContinue
            }
            $upd = (& $d.Winget source update --name winget 2>&1 | Out-String)
            Escribir ('source update: ' + $upd.Trim())
        }
    }
    $estados = @{}
    foreach ($a in $d.Catalogo) { $estados[$a.Id] = $false }
    $versiones = @{}
    $nuevas = @{}
    foreach ($a in $d.Catalogo) {
        $versiones[$a.Id] = ''
        $nuevas[$a.Id] = ''
    }

    # Una sola consulta de Winget para todas las aplicaciones (sin invocar Winget por programa).
    $ids = @{}
    if ($d.Winget) {
        try {
            $salida = (& $d.Winget list --source winget --accept-source-agreements --disable-interactivity 2>&1 | Out-String)
            for ($pasoOrigenes = 1; $pasoOrigenes -le 2 -and $salida -match '(?i)0x8a15000f|source reset'; $pasoOrigenes++) {
                Reparar-OrigenesRemoto $pasoOrigenes
                $salida = (& $d.Winget list --source winget --accept-source-agreements --disable-interactivity 2>&1 | Out-String)
            }
            foreach ($a in $d.Catalogo) {
                if ($a.Especial) { continue }
                $patronId = '(?<!\S)' + [regex]::Escape($a.Id) + '(?!\S)'
                if ($salida -match $patronId) { $ids[$a.Id] = $true }
            }
            # Version instalada: el token numerico que sigue al Id en la tabla
            # de "winget list" (columnas Nombre, Id, Version, ...).
            foreach ($a in $d.Catalogo) {
                if ($a.Especial) { continue }
                $patronVersion = '(?<!\S)' + [regex]::Escape($a.Id) + '(?!\S)\s+([0-9][0-9A-Za-z.\-+]*)'
                if ($salida -match $patronVersion) { $versiones[$a.Id] = $Matches[1] }
            }
        } catch {
            Escribir "ADVERTENCIA al consultar winget list: $($_.Exception.Message)"
        }
    }

    # Complementa la deteccion de instalaciones no reconocidas por Winget.
    $nombres = @()
    foreach ($rama in @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )) {
        try {
            $nombres += @(Get-ItemProperty -Path $rama -ErrorAction SilentlyContinue |
                Where-Object { $_.DisplayName } | ForEach-Object { [string]$_.DisplayName })
        } catch { }
    }

    foreach ($a in $d.Catalogo) {
        $instalado = $false
        if ($a.Especial -eq 'OpenSSH') {
            try { $instalado = ((Get-WindowsCapability -Online -Name 'OpenSSH.Server~~~~0.0.1.0' -ErrorAction Stop).State -eq 'Installed') }
            catch { Escribir "ADVERTENCIA al detectar OpenSSH: $($_.Exception.Message)" }
        } elseif ($a.Especial -eq 'NetFx35') {
            try { $instalado = ((Get-WindowsOptionalFeature -Online -FeatureName NetFx3 -ErrorAction Stop).State -eq 'Enabled') }
            catch { Escribir "ADVERTENCIA al detectar .NET Framework 3.5: $($_.Exception.Message)" }
        } elseif ($a.Especial -eq 'VB6Controles') {
            try {
                foreach ($n in $nombres) {
                    if ($n -match '(?i)Visual\s+Basic\s*6') { $instalado = $true; break }
                }
            } catch { }
        } elseif ($ids.ContainsKey($a.Id)) {
            $instalado = $true
        } elseif ($a.Patron) {
            foreach ($n in $nombres) {
                if ($n -match $a.Patron) { $instalado = $true; break }
            }
        }
        $estados[$a.Id] = $instalado
    }

    # Actualizaciones disponibles: winget upgrade lista los Ids con version nueva.
    $actualizables = @{}
    foreach ($a in $d.Catalogo) { $actualizables[$a.Id] = $false }
    if ($d.Winget) {
        try {
            $mejoras = (& $d.Winget upgrade --source winget --accept-source-agreements --disable-interactivity 2>&1 | Out-String)
            for ($pasoOrigenes = 1; $pasoOrigenes -le 2 -and $mejoras -match '(?i)0x8a15000f|source reset'; $pasoOrigenes++) {
                Reparar-OrigenesRemoto $pasoOrigenes
                $mejoras = (& $d.Winget upgrade --source winget --accept-source-agreements --disable-interactivity 2>&1 | Out-String)
            }
            foreach ($a in $d.Catalogo) {
                if ($a.Especial) { continue }
                # Version instalada y disponible: los dos tokens numericos que
                # siguen al Id en la tabla de "winget upgrade" (Version y
                # Available). Si sale, la disponible manda sobre la instalada.
                $patronDoble = '(?<!\S)' + [regex]::Escape($a.Id) + '(?!\S)\s+([0-9][0-9A-Za-z.\-+]*)\s+([0-9][0-9A-Za-z.\-+]*)'
                if ($mejoras -match $patronDoble) {
                    $actualizables[$a.Id] = $true
                    $versiones[$a.Id] = $Matches[1]
                    $nuevas[$a.Id] = $Matches[2]
                }
            }
        } catch {
            Escribir "ADVERTENCIA al consultar winget upgrade: $($_.Exception.Message)"
        }
    }

    return @($estados, $actualizables, $versiones, $nuevas)
}

$script:EstadoDeteccion = @{ EnCurso = $false }
$script:MotorDeteccion = $null
$script:TrabajoDeteccion = $null
$script:InicioDeteccion = Get-Date
$timerDeteccion = New-Object System.Windows.Forms.Timer
$timerDeteccion.Interval = 700

# Mini spinner de texto para el contador mientras se detecta en segundo plano.
$script:CuadrosSpinner = @('|', '/', '-', '\')
$script:IndiceSpinner = 0
$timerSpinner = New-Object System.Windows.Forms.Timer
$timerSpinner.Interval = 150
$timerSpinner.Add_Tick({
    $script:IndiceSpinner = ($script:IndiceSpinner + 1) % $script:CuadrosSpinner.Count
    if ($script:EstadoDeteccion.EnCurso) { Actualizar-Contador }
})

function Iniciar-Deteccion([string]$Origen) {
    if ($script:EstadoDeteccion.EnCurso -or $script:EnCurso) { return }
    $script:EstadoDeteccion.EnCurso = $true
    $btnActualizar.Enabled = $false
    $lblEstado.Text = 'Comprobando aplicaciones instaladas (en segundo plano)...'
    Actualizar-Contador
    $timerSpinner.Start()
    Escribir-Log "Deteccion de aplicaciones iniciada ($Origen)."
    $datos = @{
        Catalogo = @($Catalogo | Select-Object Id, Especial, Patron)
        Winget = $WingetExe
        Log = $LogGeneral
    }
    $script:MotorDeteccion = [powershell]::Create()
    $script:TrabajoDeteccion = $script:MotorDeteccion.AddScript($guionDeteccion).AddArgument($datos).BeginInvoke()
    $script:InicioDeteccion = Get-Date
    $timerDeteccion.Start()
}

$timerDeteccion.Add_Tick({
    if (-not $script:TrabajoDeteccion) { $timerDeteccion.Stop(); return }
    if (-not $script:TrabajoDeteccion.IsCompleted) {
        if (((Get-Date) - $script:InicioDeteccion).TotalMinutes -gt 5) {
            $timerDeteccion.Stop()
            $script:MotorDeteccion.Stop()
            $script:MotorDeteccion.Dispose()
            $script:MotorDeteccion = $null
            $script:TrabajoDeteccion = $null
            $script:EstadoDeteccion.EnCurso = $false
            if (-not $script:EnCurso) { $btnActualizar.Enabled = $true }
            $lblEstado.Text = 'La deteccion ha tardado demasiado y se ha cancelado. Reintenta mas tarde.'
            Escribir-Log 'La deteccion de aplicaciones supero el tiempo maximo y fue cancelada.'
            Actualizar-Contador
        }
        return
    }
    $timerDeteccion.Stop()
    $estados = $null
    try {
        $salida = $script:MotorDeteccion.EndInvoke($script:TrabajoDeteccion)
        if ($salida -and $salida.Count -gt 0) { $estados = $salida[0] }
    } catch {
        Escribir-Log "ERROR en la deteccion: $($_.Exception.Message)"
    } finally {
        $script:MotorDeteccion.Dispose()
        $script:MotorDeteccion = $null
        $script:TrabajoDeteccion = $null
        $script:EstadoDeteccion.EnCurso = $false
        if (-not $script:EnCurso) { $btnActualizar.Enabled = $true }
    }
    if ($estados) {
        $mejoras = if ($salida -and $salida.Count -gt 1) { $salida[1] } else { $null }
        $versiones = if ($salida -and $salida.Count -gt 2) { $salida[2] } else { $null }
        $nuevas = if ($salida -and $salida.Count -gt 3) { $salida[3] } else { $null }
        foreach ($app in $Catalogo) {
            if ($estados.ContainsKey($app.Id)) { $app.Instalado = [bool]$estados[$app.Id] }
            $app.NecesitaActualizacion = ($mejoras -and $mejoras.ContainsKey($app.Id) -and [bool]$mejoras[$app.Id])
            $app.VersionInstalada = if ($versiones -and $versiones.ContainsKey($app.Id)) { [string]$versiones[$app.Id] } else { '' }
            $app.VersionNueva = if ($nuevas -and $nuevas.ContainsKey($app.Id)) { [string]$nuevas[$app.Id] } else { '' }
        }
        Repintar-Listas
        $conMejoras = @($Catalogo | Where-Object { $_.NecesitaActualizacion }).Count
        $lblEstado.Text = if ($WingetExe) {
            "Deteccion actualizada ($conMejoras con actualizacion disponible)."
        } else {
            'Deteccion actualizada. Instala App Installer para usar winget.'
        }
    } else {
        $lblEstado.Text = 'La deteccion no se pudo completar. Pulsa "Actualizar deteccion" para reintentar.'
        Actualizar-Contador
    }
})

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Instalador de software - Windows 11'
$form.ClientSize = New-Object System.Drawing.Size(850, 665)
$form.MinimumSize = New-Object System.Drawing.Size(760, 600)
$form.StartPosition = 'CenterScreen'
$form.Font = New-Object System.Drawing.Font('Segoe UI', 9)

$lblTitulo = New-Object System.Windows.Forms.Label
$lblTitulo.Text = 'Selecciona las aplicaciones que deseas instalar'
$lblTitulo.Font = New-Object System.Drawing.Font('Segoe UI', 13, [System.Drawing.FontStyle]::Bold)
$lblTitulo.SetBounds(18, 12, 790, 30)
$form.Controls.Add($lblTitulo)

$lblInfo = New-Object System.Windows.Forms.Label
$lblInfo.Text = 'Cada aplicacion muestra un tick verde si esta instalada (naranja si hay una version nueva disponible), su version en la columna Version y, si existe, la version disponible en la ultima columna.'
# Dos lineas de texto: altura suficiente para que no se corte el renglon inferior.
$lblInfo.SetBounds(20, 44, 805, 34)
$form.Controls.Add($lblInfo)

$panelSuperior = New-Object System.Windows.Forms.FlowLayoutPanel
$panelSuperior.SetBounds(16, 80, 810, 37)
$panelSuperior.Anchor = 'Top,Left,Right'
$form.Controls.Add($panelSuperior)

$btnTodos = New-Object System.Windows.Forms.Button
$btnTodos.Text = 'Seleccionar todo'
$btnTodos.Size = New-Object System.Drawing.Size(120, 30)
$panelSuperior.Controls.Add($btnTodos)

$btnNinguno = New-Object System.Windows.Forms.Button
$btnNinguno.Text = 'Limpiar seleccion'
$btnNinguno.Size = New-Object System.Drawing.Size(120, 30)
$panelSuperior.Controls.Add($btnNinguno)

$btnWinget = New-Object System.Windows.Forms.Button
$btnWinget.Text = 'Instalar winget'
$btnWinget.Size = New-Object System.Drawing.Size(130, 30)
$btnWinget.Visible = -not $WingetExe
$panelSuperior.Controls.Add($btnWinget)

$btnUpdate = New-Object System.Windows.Forms.Button
$btnUpdate.Text = 'Buscar actualizaciones'
$btnUpdate.Size = New-Object System.Drawing.Size(165, 30)
$panelSuperior.Controls.Add($btnUpdate)

$tabs = New-Object System.Windows.Forms.TabControl
$tabs.SetBounds(18, 125, 813, 337)
$tabs.Anchor = 'Top,Bottom,Left,Right'
$form.Controls.Add($tabs)

$Listas = @{}
$Categorias = @('Ofimatica','Multimedia','Utilidades','Administracion','Desarrollo','Frameworks','FG Tech')
# Fuente del tick verde (Segoe UI Symbol garantiza el glifo ✔) reutilizada en todas las listas.
$script:FuenteTick = New-Object System.Drawing.Font('Segoe UI Symbol', 10, [System.Drawing.FontStyle]::Bold)

function Ajustar-Columnas([System.Windows.Forms.ListView]$lista) {
    # La primera columna ocupa el espacio sobrante para que Instalado y
    # Actualizacion queden siempre en la misma posicion horizontal.
    if ($lista.Columns.Count -ge 4) {
        $lista.Columns[0].Width = [Math]::Max(200, $lista.ClientSize.Width - $lista.Columns[1].Width - $lista.Columns[2].Width - $lista.Columns[3].Width - 8)
    }
}

foreach ($categoria in $Categorias) {
    $tab = New-Object System.Windows.Forms.TabPage
    $tab.Text = $categoria
    $tabs.TabPages.Add($tab)

    # ListView en modo Detalles: columnas fijas (aplicacion / instalado /
    # actualizacion) y casillas de seleccion. Un CheckedListBox no soporta
    # columnas y por eso las etiquetas quedaban desalineadas.
    $lista = New-Object System.Windows.Forms.ListView
    $lista.View = 'Details'
    $lista.CheckBoxes = $true
    $lista.MultiSelect = $false
    $lista.FullRowSelect = $true
    $lista.GridLines = $true
    $lista.HeaderStyle = 'Nonclickable'
    $lista.Dock = 'Fill'
    $lista.Font = New-Object System.Drawing.Font('Segoe UI', 10)
    [void]$lista.Columns.Add('Aplicacion', 360, 'Left')
    [void]$lista.Columns.Add('Instalado', 90, 'Left')
    [void]$lista.Columns.Add('Version', 160, 'Left')
    [void]$lista.Columns.Add('Actualizacion', 200, 'Left')
    $lista.Add_Resize({ Ajustar-Columnas $this })
    $tab.Controls.Add($lista)
    $Listas[$categoria] = $lista

    # Categoria todavia sin aplicaciones (de momento 'FG Tech', reservada al
    # software propio de la empresa): nota centrada sobre la lista vacia para
    # que no parezca un error. Al aniadir apps con esa categoria al catalogo,
    # la nota deja de crearse y la lista se muestra con normalidad.
    if (@($Catalogo | Where-Object { $_.Categoria -eq $categoria }).Count -eq 0) {
        $notaVacia = New-Object System.Windows.Forms.Label
        $notaVacia.Text = 'Aun no hay aplicaciones disponibles en esta categoria.'
        $notaVacia.Dock = 'Fill'
        $notaVacia.TextAlign = 'MiddleCenter'
        $notaVacia.ForeColor = [System.Drawing.Color]::DimGray
        $tab.Controls.Add($notaVacia)
        $notaVacia.BringToFront()
    }
}

$lblSeleccion = New-Object System.Windows.Forms.Label
$lblSeleccion.SetBounds(20, 468, 700, 22)
$lblSeleccion.Anchor = 'Bottom,Left,Right'
$form.Controls.Add($lblSeleccion)

$progreso = New-Object System.Windows.Forms.ProgressBar
$progreso.SetBounds(20, 497, 808, 24)
$progreso.Anchor = 'Bottom,Left,Right'
$form.Controls.Add($progreso)

$lblEstado = New-Object System.Windows.Forms.Label
$lblEstado.Text = 'Preparado.'
$lblEstado.SetBounds(20, 530, 805, 40)
$lblEstado.Anchor = 'Bottom,Left,Right'
$form.Controls.Add($lblEstado)

$btnInstalar = New-Object System.Windows.Forms.Button
$btnInstalar.Text = 'Instalar seleccionados'
$btnInstalar.SetBounds(20, 587, 205, 36)
$btnInstalar.Anchor = 'Bottom,Left'
$form.Controls.Add($btnInstalar)

$btnActualizar = New-Object System.Windows.Forms.Button
$btnActualizar.Text = 'Actualizar deteccion'
$btnActualizar.SetBounds(235, 587, 165, 36)
$btnActualizar.Anchor = 'Bottom,Left'
$form.Controls.Add($btnActualizar)

$btnLogs = New-Object System.Windows.Forms.Button
$btnLogs.Text = 'Abrir carpeta de logs'
$btnLogs.SetBounds(410, 587, 165, 36)
$btnLogs.Anchor = 'Bottom,Left'
$form.Controls.Add($btnLogs)

$btnCerrar = New-Object System.Windows.Forms.Button
$btnCerrar.Text = 'Cerrar'
$btnCerrar.SetBounds(690, 587, 135, 36)
$btnCerrar.Anchor = 'Bottom,Right'
$form.Controls.Add($btnCerrar)
# Marca de pie del formulario: version y autor, abajo del todo.
$lblMarca = New-Object System.Windows.Forms.Label
$lblMarca.Text = "FG Tech Software V$Version"
$lblMarca.Font = New-Object System.Drawing.Font('Segoe UI', 7.5)
$lblMarca.ForeColor = [System.Drawing.Color]::DimGray
$lblMarca.TextAlign = 'MiddleCenter'
$lblMarca.SetBounds(20, 643, 810, 16)
$lblMarca.Anchor = 'Bottom,Left,Right'
$form.Controls.Add($lblMarca)

# Las listas (ListView en modo Detalles) guardan la aplicacion en Tag y pintan
# un tick verde en la columna Instalado y un aviso naranja en Actualizacion.
function Repintar-Listas {
    foreach ($categoria in $Categorias) {
        $lista = $Listas[$categoria]
        $seleccionados = @{}
        foreach ($item in $lista.CheckedItems) { $seleccionados[$item.Tag.Id] = $true }
        $lista.BeginUpdate()
        $lista.Items.Clear()
        foreach ($app in ($Catalogo | Where-Object Categoria -eq $categoria)) {
            $elemento = New-Object System.Windows.Forms.ListViewItem($app.Nombre)
            $elemento.Tag = $app
            $elemento.UseItemStyleForSubItems = $false
            [void]$elemento.SubItems.Add('')
            [void]$elemento.SubItems.Add('')
            [void]$elemento.SubItems.Add('')
            if ($app.NecesitaActualizacion) {
                # Tick naranja: instalada pero con version nueva disponible.
                $elemento.SubItems[1].Text = '✔'
                $elemento.SubItems[1].ForeColor = [System.Drawing.Color]::DarkOrange
                $elemento.SubItems[1].Font = $script:FuenteTick
                if ($app.VersionInstalada) {
                    $elemento.SubItems[2].Text = $app.VersionInstalada
                    $elemento.SubItems[2].ForeColor = [System.Drawing.Color]::DimGray
                }
                $elemento.SubItems[3].Text = if ($app.VersionNueva) { '↑ ' + $app.VersionNueva } else { '↑ hay actualizacion' }
                $elemento.SubItems[3].ForeColor = [System.Drawing.Color]::DarkOrange
            } elseif ($app.Instalado) {
                $elemento.SubItems[1].Text = '✔'
                $elemento.SubItems[1].ForeColor = [System.Drawing.Color]::ForestGreen
                $elemento.SubItems[1].Font = $script:FuenteTick
                if ($app.VersionInstalada) {
                    $elemento.SubItems[2].Text = $app.VersionInstalada
                    $elemento.SubItems[2].ForeColor = [System.Drawing.Color]::DimGray
                }
            }
            [void]$lista.Items.Add($elemento)
            if ($seleccionados.ContainsKey($app.Id)) { $elemento.Checked = $true }
        }
        $lista.EndUpdate()
    }
    Actualizar-Contador
}

function Obtener-Seleccionados {
    $eleccion = @()
    foreach ($categoria in $Categorias) {
        foreach ($item in $Listas[$categoria].CheckedItems) { $eleccion += $item.Tag }
    }
    return $eleccion
}

function Actualizar-Contador {
    $seleccionados = @(Obtener-Seleccionados)
    $instaladas = @($Catalogo | Where-Object { $_.Instalado }).Count
    $sinInstalar = $Catalogo.Count - $instaladas
    $actualizables = @($Catalogo | Where-Object { $_.NecesitaActualizacion }).Count
    $texto = ("Seleccionados: {0} | Instaladas: {1} | Sin instalar: {2} | Actualizaciones disponibles: {3} | Total catalogo: {4}" -f `
        $seleccionados.Count, $instaladas, $sinInstalar, $actualizables, $Catalogo.Count)
    # Mientras la deteccion corre en segundo plano, recuentos provisionales y spinner girando.
    if ($script:EstadoDeteccion.EnCurso) { $texto = "$texto  $($script:CuadrosSpinner[$script:IndiceSpinner])" }
    $lblSeleccion.Text = $texto
}

function Marcar-Todos([bool]$Seleccionar) {
    foreach ($categoria in $Categorias) {
        $lista = $Listas[$categoria]
        for ($i = 0; $i -lt $lista.Items.Count; $i++) {
            $item = $lista.Items[$i].Tag
            $marcar = $Seleccionar -and ((-not $item.Instalado) -or $item.NecesitaActualizacion)
            $lista.Items[$i].Checked = $marcar
        }
    }
    Actualizar-Contador
}

$script:Cola = New-Object 'System.Collections.Generic.Queue[object]'
$script:EnCurso = $false
$script:ProcesoActual = $null
$script:AppActual = $null
$script:AppReintento = $null
$script:OrigenesPaso = 0
$script:IndiceActual = 0
$script:TotalTrabajos = 0
$script:Fallos = New-Object 'System.Collections.Generic.List[string]'
$script:SalidaActual = ''
$script:ErrorActual = ''

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 550

function Habilitar-Controles([bool]$Habilitar) {
    foreach ($btn in @($btnTodos,$btnNinguno,$btnWinget,$btnInstalar,$btnActualizar,$btnUpdate,$btnCerrar)) {
        $btn.Enabled = $Habilitar
    }
    $tabs.Enabled = $Habilitar
}

function Ejecutar-WingetEsperando([string[]]$Argumentos, [int]$TopeMs) {
    # Ejecuta winget sin ventana y espera su fin con un tope de tiempo. Usa
    # ProcessStartInfo con UseShellExecute = $false porque Start-Process (que
    # pasa por ShellExecute) no entrega el ExitCode de los alias de
    # aplicaciones empaquetadas: sale $null y el resultado quedaria vacio.
    $proceso = $null
    $codigo = -1
    $salidaTexto = ''
    $errorTexto = ''
    try {
        $info = New-Object System.Diagnostics.ProcessStartInfo
        $info.FileName = $script:WingetExe
        $info.Arguments = ($Argumentos -join ' ')
        $info.UseShellExecute = $false
        $info.CreateNoWindow = $true
        $info.RedirectStandardOutput = $true
        $info.RedirectStandardError = $true
        $proceso = [System.Diagnostics.Process]::Start($info)
        $tareaSalida = $proceso.StandardOutput.ReadToEndAsync()
        $tareaError = $proceso.StandardError.ReadToEndAsync()
        if ($proceso.WaitForExit($TopeMs)) {
            $codigo = $proceso.ExitCode
        } else {
            try { $proceso.Kill() } catch { }
            Escribir-Log "winget $($Argumentos -join ' ') supero el tope de tiempo y fue cancelado."
        }
        try { $salidaTexto = $tareaSalida.Result.Trim() } catch { }
        try { $errorTexto = $tareaError.Result.Trim() } catch { }
    } catch {
        Escribir-Log "ERROR al ejecutar winget $($Argumentos -join ' '): $($_.Exception.Message)"
    } finally {
        if ($proceso) { $proceso.Dispose() }
    }
    if ($salidaTexto) { Escribir-Log ("winget $($Argumentos -join ' ') (salida): " + $salidaTexto.Substring(0, [Math]::Min(400, $salidaTexto.Length))) }
    if ($errorTexto) { Escribir-Log ("winget $($Argumentos -join ' ') (errores): " + $errorTexto.Substring(0, [Math]::Min(400, $errorTexto.Length))) }
    return $codigo
}

function Reparar-OrigenesWinget([int]$Paso) {
    # Reparacion escalonada del error 0x8a15000f ("Faltan los datos requeridos
    # por el origen"): el paquete de datos del origen winget no puede abrirse
    # para este usuario. Paso 1: restablecer los origenes (source reset
    # --force). Paso 2: reinstalar directamente el paquete de datos del origen
    # descargandolo del CDN oficial, solucion documentada cuando el reset no
    # basta. Si aun asi falla, la causa suele ser de red: DNS hacia
    # cdn.winget.microsoft.com, inspeccion SSL del firewall o una politica
    # (BlockNonAdminUserInstall).
    if (-not $script:WingetExe) { return }
    if ($Paso -eq 1) {
        $lblEstado.Text = 'Reparando los origenes de winget (source reset)...'
        $form.Refresh()
        Escribir-Log 'Reparacion 1/2: ejecutando "winget source reset --force".'
        $codigo = Ejecutar-WingetEsperando @('source', 'reset', '--force') 120000
        Escribir-Log "winget source reset --force termino con codigo $codigo."
    } elseif ($Paso -eq 2) {
        $lblEstado.Text = 'Reinstalando el paquete de datos del origen de winget (CDN)...'
        $form.Refresh()
        $origen = Join-Path ([IO.Path]::GetTempPath()) 'WingetSource.msix'
        Escribir-Log 'Reparacion 2/2: descargando el paquete de datos del origen desde cdn.winget.microsoft.com.'
        try {
            try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
            $cliente = New-Object System.Net.WebClient
            $cliente.Headers.Add('User-Agent', 'FGTech-Instalador-Actualizador')
            try { $cliente.DownloadFile('https://cdn.winget.microsoft.com/cache/source.msix', $origen) } finally { $cliente.Dispose() }
            $tamano = 0
            try { $tamano = (Get-Item -LiteralPath $origen).Length } catch { }
            Escribir-Log "Paquete de datos descargado ($tamano bytes). Registrandolo para este usuario."
            Add-AppxPackage -Path $origen -ErrorAction Stop
            Escribir-Log 'Paquete de datos del origen registrado (Add-AppxPackage).'
        } catch {
            Escribir-Log "ERROR al reinstalar el paquete de datos del origen: $($_.Exception.Message)"
        } finally {
            Remove-Item -LiteralPath $origen -Force -ErrorAction SilentlyContinue
        }
        $codigoUpdate = Ejecutar-WingetEsperando @('source', 'update', '--name', 'winget') 180000
        Escribir-Log "winget source update termino con codigo $codigoUpdate."
    }
}

function Lanzar-Siguiente {
    if ($script:AppReintento) {
        # La app anterior fallo por origenes de winget danados: se reintenta
        # tras la reparacion, sin gastar un puesto nuevo del progreso.
        $script:AppActual = $script:AppReintento
        $script:AppReintento = $null
        $lblEstado.Text = "Reintentando $($script:AppActual.Nombre) tras reparar los origenes de winget..."
    } elseif ($script:Cola.Count -eq 0) {
        $timer.Stop()
        $script:EnCurso = $false
        Habilitar-Controles $true
        $lblEstado.Text = "Finalizado. Correctos: $($script:TotalTrabajos - $script:Fallos.Count). Errores: $($script:Fallos.Count)."
        Escribir-Log $lblEstado.Text
        [System.Windows.Forms.MessageBox]::Show(
            "Instalacion terminada.`r`nErrores: $($script:Fallos.Count)`r`nLog: $LogGeneral",
            'Resultado', 'OK',
            $(if ($script:Fallos.Count -eq 0) { 'Information' } else { 'Warning' })
        ) | Out-Null
        return
    } else {
        $script:AppActual = $script:Cola.Dequeue()
        $script:IndiceActual++
        $lblEstado.Text = "[$($script:IndiceActual)/$($script:TotalTrabajos)] Instalando $($script:AppActual.Nombre)..."
    }
    Escribir-Log "INICIO: $($script:AppActual.Nombre) [$($script:AppActual.Id)]"

    $nombreFichero = ($script:AppActual.Id -replace '[^a-zA-Z0-9_.-]', '_')
    $prefijo = Join-Path $RutaLogs "${Sello}_${script:IndiceActual}_${nombreFichero}"
    $script:SalidaActual = "${prefijo}.stdout.log"
    $script:ErrorActual = "${prefijo}.stderr.log"

    try {
        if ($script:AppActual.Especial -eq 'OpenSSH') {
            $comando = @'
$ErrorActionPreference = 'Stop'
$cap = Get-WindowsCapability -Online -Name 'OpenSSH.Server~~~~0.0.1.0'
if ($cap.State -ne 'Installed') {
    Add-WindowsCapability -Online -Name 'OpenSSH.Server~~~~0.0.1.0' | Out-Host
}
Set-Service -Name sshd -StartupType Automatic
Start-Service -Name sshd
$rule = Get-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -ErrorAction SilentlyContinue
if ($rule) {
    Enable-NetFirewallRule -Name 'OpenSSH-Server-In-TCP'
} else {
    New-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -DisplayName 'OpenSSH Server (TCP 22)' -Direction Inbound -Protocol TCP -LocalPort 22 -Action Allow | Out-Null
}
'@
            $bytes = [System.Text.Encoding]::Unicode.GetBytes($comando)
            $encoded = [Convert]::ToBase64String($bytes)
            $ejecutable = (Join-Path $PSHOME 'powershell.exe')
            $argumentos = "-NoProfile -NonInteractive -EncodedCommand $encoded"
        } elseif ($script:AppActual.Especial -eq 'NetFx35') {
            $comando = @'
$ErrorActionPreference = 'Stop'
$feature = Get-WindowsOptionalFeature -Online -FeatureName NetFx3
if ($feature.State -ne 'Enabled') {
    Enable-WindowsOptionalFeature -Online -FeatureName NetFx3 -All -NoRestart | Out-Host
}
'@
            $bytes = [System.Text.Encoding]::Unicode.GetBytes($comando)
            $encoded = [Convert]::ToBase64String($bytes)
            $ejecutable = (Join-Path $PSHOME 'powershell.exe')
            $argumentos = "-NoProfile -NonInteractive -EncodedCommand $encoded"
        } elseif ($script:AppActual.Especial -eq 'VB6Controles') {
            $carpetaExtrasScript = Join-Path $PSScriptRoot 'Extras'
            $carpetaExtrasDatos = Join-Path (Split-Path $RutaLogs -Parent) 'Extras'
            $msiVB6 = @(Get-ChildItem -Path @($carpetaExtrasScript, $carpetaExtrasDatos) -Filter 'VB60SP6-KB2708437-*.msi' -ErrorAction SilentlyContinue)
            if ($msiVB6.Count -eq 0) {
                throw ("Falta el MSI de Visual Basic 6 SP6. Descarga VB60SP6-KB2708437-x86-ESN.msi de " +
                    "https://www.microsoft.com/es-co/download/details.aspx?id=7030 y guardalo en " +
                    "'$carpetaExtrasScript' o en '$carpetaExtrasDatos'.")
            }
            $ejecutable = (Join-Path $env:WinDir 'System32\msiexec.exe')
            $argumentos = "/i `"$($msiVB6[0].FullName)`" /qn /norestart"
        }
        else {
            if (-not $WingetExe) { throw 'Winget no esta disponible en esta sesion.' }
            $ejecutable = $WingetExe
            $argumentos = "install --id $($script:AppActual.Id) --exact --source winget --silent --accept-package-agreements --accept-source-agreements --disable-interactivity"
        }

        # Lanzamiento sin ventana con codigo de salida legible: Start-Process
        # (ShellExecute) no entrega el ExitCode de los alias de apps
        # empaquetadas (sale $null), asi que se lanza cmd.exe como envoltorio
        # con UseShellExecute = $false y la salida de winget redirigida por el
        # propio cmd a los ficheros de log de cada aplicacion.
        $envoltorio = New-Object System.Diagnostics.ProcessStartInfo
        $envoltorio.FileName = (Join-Path $env:WinDir 'System32\cmd.exe')
        $envoltorio.Arguments = '/c ""' + $ejecutable + '" ' + $argumentos + ' > "' + $script:SalidaActual + '" 2> "' + $script:ErrorActual + '""'
        $envoltorio.UseShellExecute = $false
        $envoltorio.CreateNoWindow = $true
        $script:ProcesoActual = [System.Diagnostics.Process]::Start($envoltorio)
    }
    catch {
        $mensaje = "$($script:AppActual.Nombre): $($_.Exception.Message)"
        $script:Fallos.Add($mensaje)
        Escribir-Log "ERROR: $mensaje"
        $progreso.Value = $script:IndiceActual
        Lanzar-Siguiente
    }
}

$timer.Add_Tick({
    if (-not $script:EnCurso -or $null -eq $script:ProcesoActual) { return }
    try {
        $script:ProcesoActual.Refresh()
        if (-not $script:ProcesoActual.HasExited) { return }
        $codigo = $script:ProcesoActual.ExitCode
        if ($codigo -eq 0 -or $codigo -eq 3010) {
            Escribir-Log "OK: $($script:AppActual.Nombre)"
            $script:AppActual.Instalado = $true
            $script:AppActual.NecesitaActualizacion = $false
            $script:AppActual.VersionInstalada = ''
            $script:AppActual.VersionNueva = ''
        } else {
            $detalle = ''
            if (Test-Path -LiteralPath $script:ErrorActual) {
                $detalle = ((Get-Content -LiteralPath $script:ErrorActual -Tail 4 -ErrorAction SilentlyContinue) -join ' ')
            }
            # Fallo por origenes de winget danados (0x8a15000f, "Faltan los
            # datos requeridos por el origen"): se reparan una sola vez y se
            # reintenta la misma aplicacion.
            $textoFallo = $detalle
            if (Test-Path -LiteralPath $script:SalidaActual) {
                $textoFallo += ' ' + ((Get-Content -LiteralPath $script:SalidaActual -Tail 20 -ErrorAction SilentlyContinue) -join ' ')
            }
            if ($textoFallo -match '(?i)0x8a15000f|source reset' -and $script:OrigenesPaso -lt 2) {
                $script:OrigenesPaso++
                Escribir-Log "ADVERTENCIA: $($script:AppActual.Nombre) fallo por los origenes de winget (0x8a15000f). Detalle: $detalle"
                Reparar-OrigenesWinget $script:OrigenesPaso
                $script:AppReintento = $script:AppActual
            } elseif ($textoFallo -match '(?i)0x8a15000f|source reset') {
                $mensaje = "$($script:AppActual.Nombre): codigo $codigo. $detalle. El origen de winget sigue sin datos tras las dos reparaciones (0x8a15000f). Comprueba la red y el DNS hacia cdn.winget.microsoft.com, la inspeccion SSL del firewall o la politica BlockNonAdminUserInstall."
                $script:Fallos.Add($mensaje)
                Escribir-Log "ERROR: $mensaje"
            } else {
                $mensaje = "$($script:AppActual.Nombre): codigo $codigo. $detalle"
                $script:Fallos.Add($mensaje)
                Escribir-Log "ERROR: $mensaje"
            }
        }
        $script:ProcesoActual.Dispose()
        $script:ProcesoActual = $null
        $progreso.Value = $script:IndiceActual
        Repintar-Listas
        Lanzar-Siguiente
    } catch {
        Escribir-Log "ERROR seguimiento: $($_.Exception.Message)"
        if ($script:ProcesoActual) { $script:ProcesoActual.Dispose(); $script:ProcesoActual = $null }
        $script:Fallos.Add("$($script:AppActual.Nombre): error de seguimiento")
        $progreso.Value = $script:IndiceActual
        Lanzar-Siguiente
    }
})

foreach ($categoria in $Categorias) {
    $Listas[$categoria].Add_ItemCheck({
        $form.BeginInvoke([Action]{ Actualizar-Contador }) | Out-Null
    })
}

$btnTodos.Add_Click({ Marcar-Todos $true })
$btnNinguno.Add_Click({ Marcar-Todos $false })
$btnWinget.Add_Click({
    try {
        Start-Process 'ms-windows-store://pdp/?ProductId=9NBLGGH4NNS1' -ErrorAction Stop
        [System.Windows.Forms.MessageBox]::Show(
            'Se ha abierto la ficha oficial de App Installer en Microsoft Store. Instala o actualiza la aplicacion y despues pulsa "Actualizar deteccion".',
            'Instalar winget'
        ) | Out-Null
    } catch {
        Escribir-Log "ERROR al abrir Microsoft Store para instalar App Installer: $($_.Exception.Message)"
        [System.Windows.Forms.MessageBox]::Show(
            "No se pudo abrir Microsoft Store. Instala App Installer desde https://apps.microsoft.com/detail/9nblggh4nns1.`r`n$($_.Exception.Message)",
            'No se pudo abrir Microsoft Store',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Error
        ) | Out-Null
    }
})
$btnActualizar.Add_Click({
    if ($script:EstadoDeteccion.EnCurso) {
        $lblEstado.Text = 'Ya hay una deteccion en marcha.'
        return
    }
    $wingetDisponible = Actualizar-Winget
    $btnWinget.Visible = -not $wingetDisponible
    if ($wingetDisponible) {
        Iniciar-Deteccion 'Manual'
    } else {
        $lblEstado.Text = 'winget no esta disponible. Registrando App Installer en segundo plano...'
        Lanzar-RegistroWinget 'Familia' 'SinStore'
    }
})
$btnLogs.Add_Click({ Start-Process explorer.exe -ArgumentList ('"' + $RutaLogs + '"') })
$btnUpdate.Add_Click({ Iniciar-Comprobacion 'Manual' })
$btnCerrar.Add_Click({ $form.Close() })

$btnInstalar.Add_Click({
    if ($script:EnCurso) { return }
    $seleccionados = @(Obtener-Seleccionados)
    $pendientes = @($seleccionados | Where-Object { (-not $_.Instalado) -or $_.NecesitaActualizacion })
    if ($pendientes.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show('No hay programas pendientes de instalar o actualizar.', 'Informacion') | Out-Null
        return
    }
    $wingetOk = Actualizar-Winget
    $btnWinget.Visible = -not $wingetOk
    if (-not $wingetOk -and @($pendientes | Where-Object { -not $_.Especial }).Count -gt 0) {
        $registrando = $false
        if ($script:ProcesoWinget) {
            $script:ProcesoWinget.Refresh()
            $registrando = -not $script:ProcesoWinget.HasExited
        }
        if ($registrando) {
            $transcurrido = [int]((Get-Date) - $script:InicioRegistroWinget).TotalSeconds
            $esperar = [System.Windows.Forms.MessageBox]::Show(
                "App Installer (winget) se esta registrando en segundo plano ($transcurrido s)." +
                "`r`nPuede tardar varios minutos si la Store acaba de actualizar el paquete." +
                "`r`n`r`n¿Si = seguir esperando (recomendado)? / ¿No = abrir Microsoft Store para instalarlo a mano?",
                'Winget preparandose', 'YesNo', 'Information')
            if ($esperar -ne [System.Windows.Forms.DialogResult]::Yes) {
                try {
                    Start-Process 'ms-windows-store://pdp/?ProductId=9NBLGGH4NNS1' -ErrorAction Stop
                    $lblEstado.Text = 'Abierta la ficha de App Installer en Microsoft Store. Instalalo/actualizalo y pulsa "Actualizar deteccion".'
                } catch {
                    Escribir-Log "ERROR al abrir Microsoft Store desde Instalar seleccionados: $($_.Exception.Message)"
                }
            }
        } else {
            Lanzar-RegistroWinget 'Familia' 'SinStore'
            [System.Windows.Forms.MessageBox]::Show(
                'winget no esta disponible y se ha iniciado su registro en segundo plano (App Installer).' +
                "`r`nSuele ocurrir porque App Installer se actualizo desde la Store y quedo sin registrar para este usuario." +
                "`r`nCuando termine se abrira un aviso; entonces vuelve a pulsar Instalar seleccionados." +
                "`r`nSi aun asi sigue fallando, reinicia el equipo.",
                'Winget no disponible', 'OK', 'Warning') | Out-Null
        }
        return
    }
    $confirmar = [System.Windows.Forms.MessageBox]::Show(
        "Se instalaran o actualizaran $($pendientes.Count) programas. Algunos pueden requerir reinicio o interaccion adicional. ¿Continuar?",
        'Confirmar instalacion', 'YesNo', 'Question'
    )
    if ($confirmar -ne [System.Windows.Forms.DialogResult]::Yes) { return }

    $script:Cola.Clear()
    foreach ($app in $pendientes) { $script:Cola.Enqueue($app) }
    $script:Fallos.Clear()
    $script:OrigenesPaso = 0
    $script:AppReintento = $null
    $script:IndiceActual = 0
    $script:TotalTrabajos = $pendientes.Count
    $script:EnCurso = $true
    $progreso.Minimum = 0
    $progreso.Maximum = $script:TotalTrabajos
    $progreso.Value = 0
    Habilitar-Controles $false
    Escribir-Log "Comienzo de instalacion: $($pendientes.Count) aplicaciones."
    Lanzar-Siguiente
    $timer.Start()
})

$form.Add_FormClosing({
    if ($script:EnCurso) {
        $_.Cancel = $true
        [System.Windows.Forms.MessageBox]::Show('Hay una instalacion en curso. Espera a que termine para cerrar.', 'Instalacion activa') | Out-Null
    }
})

Escribir-Log 'Aplicacion iniciada.'
Repintar-Listas
foreach ($lv in $Listas.Values) { Ajustar-Columnas $lv }
Iniciar-Deteccion 'Arranque'
if (-not $WingetExe) { Lanzar-RegistroWinget 'Familia' 'SinStore' }
# Comprobacion silenciosa al arrancar: si hay version nueva, avisa en el pie.
Iniciar-Comprobacion 'Silenciosa'
[void]$form.ShowDialog()
$timer.Dispose()
$timerWinget.Dispose()
$timerDeteccion.Dispose()
$timerSpinner.Dispose()
$timerInstalacionWinget.Dispose()
if ($script:MotorDeteccion) {
    $script:MotorDeteccion.Stop()
    $script:MotorDeteccion.Dispose()
    $script:MotorDeteccion = $null
}
if ($script:MotorInstalWinget) {
    $script:MotorInstalWinget.Stop()
    $script:MotorInstalWinget.Dispose()
    $script:MotorInstalWinget = $null
}
$form.Dispose()
