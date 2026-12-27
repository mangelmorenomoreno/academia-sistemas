param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('Preparar','Verificar')][string]$Modo,
    [string]$Actividad='todas'
)
$ErrorActionPreference='Stop'
$raiz=Split-Path -Parent $PSScriptRoot
$trabajo=Join-Path $raiz 'trabajo'
$zipPath=Join-Path $raiz 'datos\inicial.zip'
$criterios=Join-Path $PSScriptRoot 'criterios.json'
function Require([bool]$test,[string]$message) { if (-not $test) { throw $message } }
function IsFile([string]$p) { return (Test-Path -LiteralPath $p -PathType Leaf) }
function IsDir([string]$p) { return (Test-Path -LiteralPath $p -PathType Container) }
function Normalize([string]$s) {
    $s=$s.Replace("`r`n","`n").Replace("`r","`n").TrimEnd([char[]]@([char]10))
    return (($s -split "`n" | ForEach-Object { $_.TrimEnd([char[]]@([char]32,[char]9)) }) -join "`n")
}
function ReadText([string]$p) {
    Require (IsFile $p) "Falta el archivo $([IO.Path]::GetFileName($p))."
    return (Normalize ([IO.File]::ReadAllText($p)))
}
function Hash([string]$p) {
    Require (IsFile $p) "Falta el archivo $([IO.Path]::GetFileName($p))."
    return (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash
}
function NormPath([string]$s,[string]$base) {
    $s=$s.Trim().Trim('"').Replace('\','/')
    $root=$base.Replace('\','/').TrimEnd('/')+'/'
    if ($s.StartsWith($root,[StringComparison]::OrdinalIgnoreCase)) { return $s.Substring($root.Length) }
    if ($s.StartsWith('./')) { return $s.Substring(2) }
    return $s
}
function SameSet($actual,$expected) {
    return ((@($actual | Sort-Object) -join "`n") -ieq (@($expected | Sort-Object) -join "`n"))
}
function Evaluate($r,[string]$base) {
    $p=Join-Path $base $r.path
    $tag=$r.path
    switch ($r.kind) {
        'dir' { Require (IsDir $p) "Falta la carpeta $tag." }
        'file' { Require (IsFile $p) "Falta $tag." }
        'absent' { Require (-not (Test-Path -LiteralPath $p)) "Todavia existe $tag." }
        'text' { Require ((ReadText $p) -ceq (Normalize $r.value)) "El contenido de $tag no coincide. Revisa las lineas y su orden." }
        'sha256' { Require ((Hash $p) -ieq $r.value) "El contenido original de $tag ha cambiado." }
        'names' {
            Require (IsDir $p) "Falta la carpeta $tag."
            $entries=@(Get-ChildItem -LiteralPath $p -Force)
            Require (SameSet $entries.Name @($r.values)) "Los elementos de $tag no coinciden; revisa archivos faltantes, extra o duplicados."
        }
        'count' {
            Require (IsDir $p) "Falta la carpeta $tag."
            Require (@(Get-ChildItem -LiteralPath $p -Force).Count -eq $r.value) "Cantidad de elementos incorrecta en $tag."
        }
        'lineset' {
            $actual=@((ReadText $p) -split "`n" | ForEach-Object { if ($r.unquote) { $_.Trim().Trim('"') } else { $_.Trim() } })
            Require (SameSet $actual @($r.values)) "Revisa los nombres, repeticiones o lineas de $tag."
        }
        'paths' {
            $actual=@((ReadText $p) -split "`n" | ForEach-Object { NormPath $_ $base })
            if ($r.ordered) { Require (($actual -join "`n") -ieq (@($r.values) -join "`n")) "Revisa rutas y orden de $tag." }
            else { Require (SameSet $actual @($r.values)) "Revisa las rutas de $tag; deben estar completas o ser relativas a la actividad." }
        }
        'suffix' {
            $value=(ReadText $p).Trim().Replace('\','/')
            Require ($value.EndsWith([string]$r.value,[StringComparison]::OrdinalIgnoreCase) -and -not $value.Contains("`n") -and [IO.Path]::IsPathRooted($value)) "La ruta escrita en $tag no coincide con la ubicacion solicitada."
        }
        'contains' {
            $value=ReadText $p
            foreach ($v in $r.values) { Require ($value.IndexOf([string]$v,[StringComparison]::OrdinalIgnoreCase) -ge 0) "Falta informacion requerida en $tag." }
        }
        'attribute' {
            Require (IsFile $p) "Falta $tag."
            $flag=[IO.FileAttributes][Enum]::Parse([IO.FileAttributes],[string]$r.value)
            $enabled=(([IO.File]::GetAttributes($p) -band $flag) -ne 0)
            Require ($enabled -eq [bool]$r.enabled) "El atributo $($r.value) de $tag no es correcto."
        }
        'oneof' {
            $alt=Join-Path $base $r.alternative
            Require ((IsFile $p) -xor (IsFile $alt)) "Falta, o esta duplicado, $tag (se admite su nombre definitivo)."
        }
        'eithertext' {
            $alt=Join-Path $base $r.alternative
            Require ((IsFile $p) -xor (IsFile $alt)) "Falta, o esta duplicado, $tag."
            if (IsFile $alt) { $p=$alt }
            Require ((ReadText $p) -ceq (Normalize $r.value)) "Contenido incorrecto de $([IO.Path]::GetFileName($p))."
        }
        'zip' {
            Require (IsFile $p) "Falta $tag."
            $archive=[IO.Compression.ZipFile]::OpenRead($p)
            try {
                $expected=@($r.entries.PSObject.Properties)
                $items=@($archive.Entries | Where-Object { $_.Name -ne '' })
                Require ($items.Count -eq $expected.Count) "Cantidad de archivos incorrecta en $tag."
                foreach ($e in $expected) {
                    $matched=@($items | Where-Object { $_.FullName.Replace('\','/').TrimStart([char[]]@([char]46,[char]47)) -ceq $e.Name })
                    Require ($matched.Count -eq 1) "Nombre o ruta incorrecta en el ZIP $tag."
                    $stream=$matched[0].Open()
                    $alg=[Security.Cryptography.SHA256]::Create()
                    try { $actual=[BitConverter]::ToString($alg.ComputeHash($stream)).Replace('-','') }
                    finally { $stream.Dispose(); $alg.Dispose() }
                    Require ($actual -ieq [string]$e.Value) "Contenido incorrecto de $($e.Name) en $tag."
                }
            } finally { $archive.Dispose() }
        }
        default { throw "Tipo de criterio desconocido: $($r.kind)." }
    }
}
try {
    Require (IsFile $zipPath) 'Falta datos\inicial.zip. Descarga y descomprime el paquete completo.'
    Require (IsFile $criterios) 'Falta el archivo de criterios del curso.'
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $config=Get-Content -LiteralPath $criterios -Raw | ConvertFrom-Json
    Require (@($config.activities).Count -eq 100) 'El curso debe tener 100 actividades.'
    if ($Modo -eq 'Preparar') {
        if (IsDir $trabajo) { Write-Host 'El area trabajo ya existe: se conserva tu avance.'; exit 0 }
        Require (-not (Test-Path -LiteralPath $trabajo)) 'Existe un archivo llamado trabajo; cambiale el nombre antes de comenzar.'
        # Extract to an unused directory, then rename it only after success.
        $tmp=Join-Path $raiz ('.preparacion-'+[Guid]::NewGuid().ToString('N'))
        $archive=[IO.Compression.ZipFile]::OpenRead($zipPath)
        try {
            $root=[IO.Path]::GetFullPath($tmp).TrimEnd('\')+'\'
            foreach ($e in $archive.Entries) {
                $dest=[IO.Path]::GetFullPath((Join-Path $tmp $e.FullName))
                Require ($dest.StartsWith($root,[StringComparison]::OrdinalIgnoreCase)) 'El ZIP contiene una ruta no permitida.'
            }
        } finally { $archive.Dispose() }
        try {
            [IO.Compression.ZipFile]::ExtractToDirectory($zipPath,$tmp)
            Move-Item -LiteralPath $tmp -Destination $trabajo
        } catch {
            if (IsDir $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
            throw
        }
        Write-Host 'Curso preparado. Se crearon los espacios de trabajo 001 a 090 y proyecto.' -ForegroundColor Green
        exit 0
    }
    Require (IsDir $trabajo) 'Ejecuta INICIAR.bat primero.'
    $selected=0
    if ($Actividad -ne 'todas' -and $Actividad -ne '') {
        Require ([int]::TryParse($Actividad,[ref]$selected)) 'Usa VERIFICAR 001 o VERIFICAR sin argumentos.'
        Require ($selected -ge 1 -and $selected -le 100) 'El numero de actividad debe estar entre 1 y 100.'
    }
    $results=@(foreach ($a in $config.activities) {
        $ok=$true; $message='Resultado correcto.'
        try {
            $base=Join-Path $trabajo $a.folder
            Require (IsDir $base) "Falta el espacio de trabajo $($a.folder)."
            foreach ($r in $a.checks) { Evaluate $r $base }
        } catch { $ok=$false; $message=$_.Exception.Message }
        [PSCustomObject]@{id=[int]$a.id;title=$a.title;passed=$ok;message=$message}
    })
    $passed=@($results | Where-Object passed).Count
    $report=[PSCustomObject]@{version=$config.version;total=100;passed=$passed;generatedAt=(Get-Date).ToString('o');results=$results}
    $json=$report | ConvertTo-Json -Depth 5
    [IO.File]::WriteAllText((Join-Path $raiz 'progreso.json'),$json,(New-Object Text.UTF8Encoding($false)))
    Write-Host 'ACADEMIA SISTEMAS | CMD - 100 ACTIVIDADES' -ForegroundColor Cyan
    foreach ($result in $results) {
        if ($selected -ne 0 -and $result.id -ne $selected) { continue }
        if ($result.passed) { Write-Host ('[OK]    {0:000} - {1}' -f $result.id,$result.title) -ForegroundColor Green }
        else { Write-Host ('[FALTA] {0:000} - {1}: {2}' -f $result.id,$result.title,$result.message) -ForegroundColor Yellow }
    }
    Write-Host "Avance general: $passed/100 actividades. Se actualizo progreso.json."
    Write-Host 'Importa progreso.json en la pagina del curso para visualizar tu avance.'
    if ($selected -ne 0) { if ($results[$selected-1].passed) { exit 0 } else { exit 1 } }
    if ($passed -eq 100) { exit 0 }
    exit 1
} catch {
    Write-Host ("Error: "+$_.Exception.Message) -ForegroundColor Red
    exit 2
}
