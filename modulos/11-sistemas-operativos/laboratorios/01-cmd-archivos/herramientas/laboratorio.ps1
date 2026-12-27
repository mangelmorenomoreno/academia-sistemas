param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('Preparar','Verificar')]
    [string]$Modo
)
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
$trabajo = Join-Path $raiz 'trabajo'
$zipPath = Join-Path $raiz 'datos\archivos.zip'
$entrada = Join-Path $trabajo 'entrada'
$reportes = Join-Path $trabajo 'reportes'
$respaldo = Join-Path $trabajo 'respaldo'
$carpetas = @('registros','errores','servicios','pedidos')

function Require([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}
function Is-File([string]$Path) {
    return (Test-Path -LiteralPath $Path -PathType Leaf)
}
function Is-Directory([string]$Path) {
    return (Test-Path -LiteralPath $Path -PathType Container)
}
function Normalize-Text([string]$Text) {
    $value = $Text.Replace("`r`n","`n").Replace("`r","`n").TrimEnd([char[]]@([char]10))
    return (($value -split "`n" | ForEach-Object { $_.TrimEnd([char[]]@([char]32,[char]9)) }) -join "`n")
}
function Read-Text([string]$Path) {
    Require (Is-File $Path) "No existe el archivo: $([IO.Path]::GetFileName($Path))"
    return (Normalize-Text ([IO.File]::ReadAllText($Path)))
}
function List-Items([string]$Path) {
    Require (Is-Directory $Path) "No existe la carpeta: $([IO.Path]::GetFileName($Path))"
    Get-ChildItem -LiteralPath $Path -Force
}
function Assert-Report([string]$Name, [string[]]$Expected) {
    $path = Join-Path $reportes $Name
    Require (Is-File $path) "No existe el reporte $Name."
    $actual = @(Get-Content -LiteralPath $path | ForEach-Object { $_.Trim() })
    Require ($actual.Count -eq $Expected.Count) "El reporte $Name tiene una cantidad incorrecta de lineas (actual: $($actual.Count))."
    Require (($actual -join "`n") -ieq ($Expected -join "`n")) "El reporte $Name contiene nombres incorrectos, duplicados o fuera de orden."
}
function Assert-Text([string]$Path, [string]$Expected) {
    $actual = Read-Text $Path
    Require ($actual -ceq (Normalize-Text $Expected)) "Contenido incorrecto en $([IO.Path]::GetFileName($Path)). Revisa todas sus lineas y conserva los datos restantes."
}
function Output-Path($Item) {
    $folder = Join-Path $trabajo $Item.Group
    $original = Join-Path $folder $Item.Name
    $renamed = Join-Path $folder ($Item.Prefix + $Item.Name)
    $old = Is-File $original
    $new = Is-File $renamed
    Require ($old -xor $new) "Falta $($Item.Name) en $($Item.Group) o existen dos versiones del mismo archivo."
    if ($new) { return $renamed }
    return $original
}
function Assert-Backup {
    $items = @(List-Items $respaldo)
    Require ($items.Count -eq $originales.Count) "El respaldo no contiene exactamente todos los originales."
    foreach ($item in $originales) {
        $path = Join-Path $respaldo $item.Name
        Require (Is-File $path) "Falta $($item.Name) en el respaldo."
        $actual = [Convert]::ToBase64String([IO.File]::ReadAllBytes($path))
        Require ($actual -ceq $item.Bytes) "El respaldo $($item.Name) no es identico al original."
    }
}
function Assert-Organization([bool]$FinalNames) {
    foreach ($folder in $carpetas) {
        $groupItems = @($productivos | Where-Object { $_.Group -eq $folder })
        $actual = @(List-Items (Join-Path $trabajo $folder))
        Require ($actual.Count -eq $groupItems.Count) "Cantidad de archivos incorrecta en $folder. Elimina duplicados o clasifica los archivos faltantes."
        foreach ($item in $groupItems) {
            if ($FinalNames) {
                $path = Join-Path (Join-Path $trabajo $folder) ($item.Prefix + $item.Name)
                Require (Is-File $path) "Falta el nombre definitivo de $($item.Name) en $folder."
            } else { $null = Output-Path $item }
            Require (-not (Test-Path -LiteralPath (Join-Path $entrada $item.Name))) "El original $($item.Name) sigue en entrada: debes moverlo, no copiarlo."
        }
    }
}
function Assert-Records {
    foreach ($item in $registros) {
        Assert-Text (Output-Path $item) ($item.Text + "`nREVISION=REVISADO")
    }
}
function Assert-Logs {
    foreach ($item in $logsError) {
        Assert-Text (Output-Path $item) ($item.Text.Replace('Conexion rechazada','Error de red'))
    }
    foreach ($item in $logsServicio) { Assert-Text (Output-Path $item) $item.Text }
}
function Assert-Orders {
    foreach ($item in $pedidos) {
        Assert-Text (Output-Path $item) ($item.Text.Replace(',PENDIENTE,',',PROCESADO,'))
    }
}
function Assert-Clean {
    Require (@(List-Items $entrada).Count -eq 0) 'La carpeta entrada debe existir y quedar vacia.'
    Assert-Backup
    Assert-Organization $false
}
function Check-Point([int]$N, [string]$Name, [scriptblock]$Test) {
    try {
        & $Test
        $script:aprobados++
        Write-Host ('[OK]    Punto {0:00} - {1} (+10)' -f $N,$Name) -ForegroundColor Green
    } catch {
        Write-Host ('[FALTA] Punto {0:00} - {1} (+0): {2}' -f $N,$Name,$_.Exception.Message) -ForegroundColor Yellow
    }
}

try {
    Require (Is-File $zipPath) 'Falta datos\archivos.zip. Descarga los materiales originales.'
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead($zipPath)
    try {
        $originales = @(foreach ($entry in $archive.Entries) {
            Require ($entry.FullName -ceq $entry.Name -and $entry.Name -cmatch '^[a-z]+_[0-9]{4}\.(txt|log|csv|tmp)$') 'El ZIP contiene una ruta o archivo inesperado.'
            $memory = New-Object IO.MemoryStream
            $stream = $entry.Open()
            try { $stream.CopyTo($memory); $bytes = $memory.ToArray() } finally { $stream.Dispose(); $memory.Dispose() }
            $text = Normalize-Text ([Text.Encoding]::ASCII.GetString($bytes))
            $group = ''; $prefix = ''
            switch ([IO.Path]::GetExtension($entry.Name)) {
                '.txt' { $group = 'registros'; $prefix = 'reg_' }
                '.log' {
                    if ($text -cmatch '\bERROR\b') { $group = 'errores'; $prefix = 'err_' }
                    else { $group = 'servicios'; $prefix = 'svc_' }
                }
                '.csv' { $group = 'pedidos'; $prefix = 'ped_' }
                '.tmp' { $group = 'temporal' }
            }
            [PSCustomObject]@{ Name=$entry.Name; Group=$group; Prefix=$prefix; Text=$text; Bytes=[Convert]::ToBase64String($bytes) }
        })
    } finally { $archive.Dispose() }
    Require ($originales.Count -eq 160 -and @($originales.Name | Sort-Object -Unique).Count -eq 160) 'El ZIP original debe contener 160 nombres unicos.'
    $registros = @($originales | Where-Object Group -eq 'registros')
    $logsError = @($originales | Where-Object Group -eq 'errores')
    $logsServicio = @($originales | Where-Object Group -eq 'servicios')
    $pedidos = @($originales | Where-Object Group -eq 'pedidos')
    $temporales = @($originales | Where-Object Group -eq 'temporal')
    $productivos = @($originales | Where-Object Group -ne 'temporal')
    Require ($registros.Count -eq 100 -and $logsError.Count -eq 20 -and $logsServicio.Count -eq 20 -and $pedidos.Count -eq 10 -and $temporales.Count -eq 10) 'Las categorias del ZIP original no coinciden con el laboratorio.'

    if ($Modo -eq 'Preparar') {
        Require (-not (Test-Path -LiteralPath $trabajo)) 'Ya existe trabajo. Renombralo para conservar tu avance antes de preparar otra vez.'
        [void](New-Item -Path $trabajo -ItemType Directory)
        [IO.Compression.ZipFile]::ExtractToDirectory($zipPath,$entrada)
        Write-Host 'Listo: 160 archivos originales extraidos en trabajo\entrada.' -ForegroundColor Green
        Write-Host 'Abre README.md y empieza el punto 1. Usa verificar.bat cuando quieras evaluar tu avance.'
        exit 0
    }

    Require (Is-Directory $trabajo) 'Ejecuta preparar.bat primero.'
    Require (Is-Directory $entrada) 'No existe trabajo\entrada; restaura la carpeta vacia sin borrar tu trabajo.'
    $aprobados = 0
    Write-Host 'ACADEMIA SISTEMAS - Laboratorio 11.01 CMD'
    Write-Host ('-' * 60)
    Check-Point 1 'Estructura e inventario' {
        foreach ($name in (@('entrada','respaldo','reportes') + $carpetas)) {
            Require (Is-Directory (Join-Path $trabajo $name)) "Falta la carpeta $name."
        }
        Assert-Report 'inventario.txt' @($originales.Name | Sort-Object)
    }
    Check-Point 2 'Busquedas' {
        Assert-Report 'logs_error.txt' @($logsError.Name | Sort-Object)
        Assert-Report 'prioridad_alta.txt' @($registros | Where-Object { $_.Text -cmatch '(?m)^PRIORIDAD=ALTA$' } | ForEach-Object { $_.Name } | Sort-Object)
        Assert-Report 'pedidos_pendientes.txt' @($pedidos | Where-Object { $_.Text.Contains(',PENDIENTE,') } | ForEach-Object { $_.Name } | Sort-Object)
    }
    Check-Point 3 'Respaldo' { Assert-Backup }
    Check-Point 4 'Clasificacion y movimiento' { Assert-Organization $false }
    Check-Point 5 'Revision de registros' { Assert-Records }
    Check-Point 6 'Correccion de logs' { Assert-Logs }
    Check-Point 7 'Estados de pedidos' { Assert-Orders }
    Check-Point 8 'Renombrado masivo' { Assert-Organization $true }
    Check-Point 9 'Limpieza' { Assert-Clean }
    Check-Point 10 'Reporte consolidado' {
        Assert-Organization $true
        Assert-Records
        Assert-Logs
        Assert-Orders
        Assert-Clean
        $pendientes = 0
        foreach ($item in $pedidos) {
            $pendientes += @((Read-Text (Output-Path $item)) -split "`n" | Where-Object { $_ -cmatch ',PENDIENTE,' }).Count
        }
        $resumen = @(
            "REGISTROS=$($registros.Count)"
            "ERRORES=$($logsError.Count)"
            "SERVICIOS=$($logsServicio.Count)"
            "PEDIDOS=$($pedidos.Count)"
            "PENDIENTES=$pendientes"
            "TEMPORALES_ELIMINADOS=$($temporales.Count)"
            "TOTAL_PRODUCTIVOS=$($productivos.Count)"
        ) -join "`n"
        Assert-Text (Join-Path $reportes 'resumen.txt') $resumen
    }
    Write-Host ('-' * 60)
    Write-Host ("Resultado: {0}/100 ({1}/10 puntos aprobados)" -f ($aprobados * 10),$aprobados)
    if ($aprobados -eq 10) { Write-Host 'Actividad completada correctamente.' -ForegroundColor Green; exit 0 }
    exit 1
} catch {
    Write-Host ("No se pudo iniciar el laboratorio: {0}" -f $_.Exception.Message) -ForegroundColor Red
    exit 2
}
