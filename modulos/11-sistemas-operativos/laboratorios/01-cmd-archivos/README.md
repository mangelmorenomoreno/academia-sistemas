# Laboratorio 11.01 · CMD: procesamiento masivo de archivos

[← Laboratorios de sistemas operativos](../README.md) · [Capítulo 11](../../README.md)

> [!TIP]
> **Nueva edición ampliada:** [curso interactivo de 100 actividades](https://mangelmorenomoreno.github.io/academia-sistemas/modulos/11-sistemas-operativos/laboratorios/01-cmd-archivos/curso-100/index.html) · [descargar el paquete completo](curso-100/descargas/curso-cmd-100.zip) · [temario](curso-100/TEMARIO.md). Esta edición original de 10 puntos se conserva para no interrumpir prácticas ya iniciadas.

## Objetivo

Actúa como responsable de soporte de un sistema. Te entregaron registros, logs, lotes de pedidos y archivos temporales mezclados en una carpeta. Debes inventariarlos, inspeccionarlos, respaldarlos, clasificarlos por contenido, modificar los datos, renombrarlos y elaborar un reporte final usando **CMD de Windows**. La actividad se corrige automáticamente por resultados, no por los comandos específicos que elijas.

**Nivel:** básico a intermedio · **Duración sugerida:** 2 a 4 horas · **Calificación:** 100 puntos.

## Material de trabajo

- [Descargar archivos.zip](datos/archivos.zip): 160 archivos sintéticos; 100 `.txt`, 40 `.log`, 10 `.csv` y 10 `.tmp`. El ZIP contiene los originales y no se debe modificar.
- `preparar.bat`: inicializa una copia de trabajo descomprimiendo el ZIP. No ejecuta los ejercicios.
- `verificar.bat`: revisa los 10 puntos, señala el primer problema encontrado en cada punto y muestra la calificación. No escribe ni corrige los resultados.

Requisitos: Windows 10/11, Símbolo del sistema (`cmd.exe`) y Windows PowerShell incluido en Windows, utilizado **solo por las herramientas de preparación y evaluación**. La resolución se realiza en CMD, con sus comandos internos y utilidades de consola. Puedes crear tus propios `.bat` cuando lo consideres útil. No necesitas permisos de administrador, acceder a Internet ni instalar software.

## Preparación

Descarga o clona el repositorio y abre CMD dentro de la carpeta de este laboratorio (`modulos\11-sistemas-operativos\laboratorios\01-cmd-archivos`). Ejecuta:

```cmd
preparar.bat
```

Se creará `trabajo\entrada` con los 160 archivos originales. El programa no sobrescribe una práctica existente. Todos los ejercicios deben realizarse dentro de `trabajo`. Si necesitas comenzar de nuevo, renombra esa carpeta desde el Explorador o CMD para conservar tu avance y vuelve a ejecutar `preparar.bat`.

> Los archivos son ficticios. No ejecutes comandos de eliminación en otras carpetas. Antes de usar comodines comprueba el directorio actual y revisa qué archivos coinciden.

## Puntos de la actividad

Cada punto tiene 10 puntos. El resultado esperado es parte del enunciado; la guía explica la sintaxis de los comandos con ejemplos ajenos al conjunto de datos, sin entregar una secuencia que resuelva el ejercicio. Los nombres de archivos y carpetas requeridos forman parte del contrato del verificador.

### Punto 1 · Estructura e inventario inicial (10 puntos)

Crea la siguiente estructura de trabajo sin cambiar los nombres ni el contenido de los archivos de entrada. En `reportes\inventario.txt`, registra **todos** los nombres originales (incluidos los temporales), uno por línea y ordenados alfabéticamente. No agregues rutas, encabezados ni numeraciones.

```text
trabajo\
  entrada\
  respaldo\
  registros\
  errores\
  servicios\
  pedidos\
  reportes\
    inventario.txt
```

**Guía de comandos:**

| Comando o sintaxis | Para qué sirve | Ejemplo independiente |
|---|---|---|
| `cd [/d] ruta` | Cambia el directorio actual; `/d` permite cambiar también de unidad. | `cd /d C:\Practicas` |
| `mkdir carpeta` | Crea una carpeta. | `mkdir Imagenes` |
| `dir [ruta] [/b] [/a:-d]` | Lista archivos. `/b` muestra solo nombres; `/a:-d` excluye directorios. | `dir C:\Fotos /b /a:-d` |
| `sort` | Ordena alfabéticamente las líneas de su entrada; también acepta un archivo como argumento. | `sort nombres.txt` |
| `>` | Envía la salida de un comando a un archivo, creándolo o sobrescribiéndolo. | `echo Hola>saludo.txt` |
| `\|` | Conecta la salida de un comando a la entrada de otro. | `type ciudades.txt \| sort` |
| `tree [/f]` | Muestra una estructura de directorios; `/f` incorpora los archivos. | `tree C:\Fotos /f` |

### Punto 2 · Búsqueda de palabras clave (10 puntos)

Examina los archivos originales. Genera tres reportes dentro de `reportes` con los **nombres originales** de los archivos que cumplan las condiciones; un nombre por línea, en orden alfabético, sin ruta ni repeticiones:

| Reporte | Condición de búsqueda |
|---|---|
| `logs_error.txt` | Archivos `.log` con al menos una línea que contenga la palabra `ERROR`. |
| `prioridad_alta.txt` | Registros `.txt` con el campo `PRIORIDAD=ALTA`. |
| `pedidos_pendientes.txt` | Archivos `.csv` con al menos una fila cuyo estado sea `PENDIENTE`. |

La lista debe contener cada archivo una sola vez aunque coincidan varias líneas del mismo archivo. No modifiques la fuente todavía.

**Guía de comandos:**

| Comando o sintaxis | Para qué sirve | Ejemplo independiente |
|---|---|---|
| `type archivo` | Muestra el contenido de un archivo de texto. | `type notas.txt` |
| `find "texto" archivo` | Imprime líneas que contienen un texto. `/i` ignora mayúsculas; `/c` cuenta las líneas coincidentes. | `find /i "verde" colores.txt` |
| `findstr [/m] [/i] [/l] /c:"texto" archivos` | Busca texto en uno o varios archivos. `/m` devuelve los nombres, `/i` ignora mayúsculas y `/l` busca literalmente; `/c:` delimita una cadena de búsqueda. | `findstr /m /l /c:"reunion" *.txt` |
| `*` y `?` | Comodines de nombre: cero o más caracteres y un carácter, respectivamente. | `dir foto_*.jpg` |
| `sort` | Ordena líneas de texto. | `sort lista.txt` |
| `\|` y `>` | Enlazan comandos y guardan resultados respectivamente. | `type animales.txt \| sort` |

### Punto 3 · Respaldo de los originales (10 puntos)

Copia los 160 archivos a `trabajo\respaldo`, conservando sus nombres originales, extensiones y contenido exacto, incluidos los archivos `.tmp`. No modifiques ni borres la copia durante el resto del laboratorio. La comparación comprueba los bytes contra el ZIP original, no solo los nombres.

**Guía de comandos:**

| Comando o sintaxis | Para qué sirve | Ejemplo independiente |
|---|---|---|
| `copy origen destino` | Copia uno o varios archivos. La opción `/b` trabaja en modo binario. | `copy /b foto.jpg D:\Copias\` |
| `robocopy origen destino [filtro] [opciones]` | Utilidad de copia masiva. Sus orígenes y destinos son carpetas. `/r:n` limita reintentos y `/w:n` el tiempo de espera. | `robocopy C:\Fotos D:\Fotos *.jpg /r:1 /w:1` |
| `dir /b` | Inspecciona los nombres resultantes. | `dir D:\Copias /b` |
| `fc /b primer segundo` | Compara archivos byte por byte. | `fc /b foto.jpg D:\Copias\foto.jpg` |

Nota: `robocopy` puede devolver códigos distintos de cero por copias completadas correctamente; los códigos 8 o superiores indican un fallo de copia. Consulta `robocopy /?` antes de usar opciones que borren destinos.

### Punto 4 · Clasificar y mover los archivos (10 puntos)

Mueve los archivos productivos desde `entrada` a su carpeta de destino. De momento conserva sus nombres originales. La clasificación de los `.log` debe basarse en su contenido, no en una inspección manual de nombres aleatorios:

| Archivos | Destino dentro de `trabajo` |
|---|---|
| Todos los `.txt` | `registros` |
| `.log` que contenga `ERROR` | `errores` |
| `.log` sin `ERROR` | `servicios` |
| Todos los `.csv` | `pedidos` |
| Archivos `.tmp` | Déjalos en `entrada` hasta el punto 9. |

No pueden quedar archivos productivos en `entrada` ni duplicados en las carpetas de salida. El verificador admite también los nombres finales del punto 8 para que el punto 4 continúe aprobado después de renombrar.

**Guía de comandos:**

| Comando o sintaxis | Para qué sirve | Ejemplo independiente |
|---|---|---|
| `move origen destino` | Mueve archivos a otra ubicación. | `move imagen.png D:\Imagenes\` |
| `for %x in (conjunto) do comando` | Repite una operación por cada elemento que coincida con el conjunto. En un `.bat`, usa `%%x`. | `for %x in (*.png) do @echo %x` |
| `for /f "opciones" %x in (archivo) do comando` | Recorre líneas de texto. Por defecto omite líneas vacías y usa espacios/tabulaciones como separadores; `delims=` conserva la línea completa. | `for /f "delims=" %x in (ciudades.txt) do @echo %x` |
| `if errorlevel n comando` | Ejecuta una operación si el código de salida anterior es **mayor o igual** al número indicado. | `if errorlevel 1 echo Ocurrio un problema` |
| `findstr /m` | Localiza archivos por su contenido, no por su nombre. | `findstr /m /c:"factura" *.txt` |
| `&&` / `\|\|` | Ejecutan el comando siguiente si el anterior tuvo éxito o falló, respectivamente. | `dir ejemplo.txt && echo Existe` |

### Punto 5 · Agregar una marca a todos los registros (10 puntos)

Cada uno de los registros de `registros` debe conservar todas sus líneas originales, en su orden inicial, y tener **exactamente una** línea nueva al final:

```text
REVISION=REVISADO
```

El verificador compara los 100 registros contra su original. No reemplaces el contenido existente ni alteres los demás campos.

**Guía de comandos:**

| Comando o sintaxis | Para qué sirve | Ejemplo independiente |
|---|---|---|
| `echo texto` | Escribe texto en la salida estándar. | `echo Estado: aprobado` |
| `>>` | Agrega salida al final de un archivo; no elimina el contenido existente. | `echo Segunda linea>>nota.txt` |
| `>` | Sobrescribe un archivo completo. No equivale a `>>`. | `echo Inicio>prueba.txt` |
| `for %x in (...) do comando` | Permite repetir una operación sobre un conjunto de archivos. | `for %x in (*.csv) do @echo %x` |
| `type archivo` | Permite comprobar el contenido final. | `type nota.txt` |

### Punto 6 · Corrección de mensajes de error (10 puntos)

En los archivos clasificados en `errores`, sustituye **todas** las coincidencias literales de `Conexion rechazada` por `Error de red`. Conserva fechas, servicios, etiquetas de nivel, espacios internos y demás líneas en su orden. Los logs de `servicios` deben conservar el contenido original sin cambios.

CMD no dispone de un comando interno único de reemplazo masivo en archivos de texto. Practica la lectura de líneas, sustitución sobre variables y escritura en un archivo temporal. No hay que modificar el ZIP ni las copias del respaldo.

**Guía de comandos:**

| Comando o sintaxis | Para qué sirve | Ejemplo independiente |
|---|---|---|
| `set "variable=valor"` | Define una variable de entorno sin incluir espacios accidentales al final. | `set "color=azul"` |
| `%variable:antes=despues%` | Expande una variable sustituyendo las coincidencias de `antes` por `despues`; no edita por sí sola un archivo. | Con `color=azul`, `echo %color:azul=verde%` imprime `verde`. |
| `setlocal EnableDelayedExpansion` | Activa la expansión retardada en un `.bat`; así los valores dentro de bucles se leen al ejecutar cada iteración. En una consola interactiva puedes iniciar `cmd /v:on`. | `setlocal EnableDelayedExpansion` |
| `!variable!` / `!variable:antes=despues!` | Lee o sustituye una variable con expansión retardada. | `echo !color:azul=verde!` |
| `for /f "delims=" %%x in (archivo) do comando` | Recorre líneas en un `.bat`; omite las vacías. Estos datos no tienen líneas vacías. | `for /f "delims=" %%x in (frutas.txt) do echo %%x` |
| `echo(` | Escribe texto de forma útil cuando una variable puede estar vacía. | `echo(Hola` |
| `move /y origen destino` | Mueve archivos sin pedir confirmación de reemplazo. Usa la opción solo dentro de este laboratorio. | `move /y borrador.tmp nota.txt` |

Evita leer un archivo y redirigir simultáneamente la salida al mismo nombre: `>` lo vacía antes de que se complete la lectura. Trabaja con temporales y comprueba el resultado antes de reemplazar. `for /f` y la expansión retardada pueden exigir tratamiento adicional en archivos generales con líneas vacías, signos de exclamación o caracteres especiales; los datos de este laboratorio están preparados sin esas dificultades.

### Punto 7 · Actualización de estados en pedidos CSV (10 puntos)

Inspecciona los 10 CSV de `pedidos`. Cambia el estado `PENDIENTE` de cada fila a `PROCESADO`. Los estados `CANCELADO` y los ya procesados, identificadores, clientes, montos y cabeceras deben conservarse. No reorganices las filas ni cambies las comas delimitadoras.

**Guía de comandos:**

| Comando o sintaxis | Para qué sirve | Ejemplo independiente |
|---|---|---|
| `findstr /l /c:"texto" archivo` | Busca una cadena literal; puede servir para reconocer delimitadores. | `findstr /l /c:",ALTO," medidas.csv` |
| `for /f "tokens=... delims=..." %%x in (archivo) do comando` | Separa una línea en campos. `delims=,` identifica la coma como delimitador. Los CSV complejos con comillas y comas internas requieren un analizador CSV real. | `for /f "tokens=1,2 delims=," %%x in (ejemplo.csv) do echo %%x` |
| `set` y expansión de cadenas | Guardan una línea en una variable y permiten transformar coincidencias. | Si una variable contiene `ROJO`, una expansión de sustitución puede devolver `AZUL`. |
| `if /i "a"=="b" comando` | Compara dos cadenas ignorando mayúsculas/minúsculas. | `if /i "%color%"=="verde" echo Coincide` |
| `>` y `>>` | Permiten reconstruir un archivo nuevo sin perder el original durante la lectura. | `echo Columna>salida.csv` |
| `fc` | Compara dos archivos de texto para detectar diferencias. | `fc anterior.csv nuevo.csv` |

### Punto 8 · Renombrar de forma masiva (10 puntos)

Cambia los 150 nombres de archivos productivos ya organizados. Anteponles el prefijo correspondiente, conservando todo el nombre original y la extensión. No renombres los respaldos ni los reportes.

| Carpeta | Prefijo requerido |
|---|---|
| `registros` | `reg_` |
| `errores` | `err_` |
| `servicios` | `svc_` |
| `pedidos` | `ped_` |

Por ejemplo, en un caso ajeno al laboratorio, con prefijo `img_`, `foto.jpg` pasaría a ser `img_foto.jpg`.

**Guía de comandos:**

| Comando o sintaxis | Para qué sirve | Ejemplo independiente |
|---|---|---|
| `ren nombre nuevo_nombre` | Cambia el nombre de un archivo dentro de su directorio. No cambia de carpeta. | `ren notas.txt notas_antiguas.txt` |
| `for %x in (...) do comando` | Itera sobre archivos que coinciden con un patrón. | `for %x in (*.jpg) do @echo %x` |
| `%~nxf` | En un `for` interactivo con variable `%f`, devuelve el nombre y la extensión sin ruta; en un `.bat` se escribe `%%~nxf`. | `for %f in (C:\Fotos\*.jpg) do @echo %~nxf` |
| `%~nf` y `%~xf` | Con variable `%f`, los modificadores `n` y `x` seleccionan nombre sin extensión y extensión respectivamente. | `for %f in (*.jpg) do @echo %~nf %~xf` |
| `dir /b` | Revisa los nuevos nombres y evita agregar dos veces un prefijo. | `dir *.jpg /b` |

### Punto 9 · Limpieza y control de archivos temporales (10 puntos)

Elimina los 10 archivos `.tmp` que quedaron en `entrada`. Conserva `entrada` como carpeta vacía. Verifica que todos los archivos originales sigan en `respaldo` y que los 150 archivos productivos se encuentren organizados en su destino. No dejes archivos temporales de transformación en esas carpetas.

**Guía de comandos:**

| Comando o sintaxis | Para qué sirve | Ejemplo independiente |
|---|---|---|
| `del archivo` | Elimina un archivo sin enviarlo a la papelera. | `del borrador.tmp` |
| `del /p archivo` | Solicita confirmación antes de borrar cada archivo. | `del /p borrador.tmp` |
| `dir filtro /b` | Permite revisar las coincidencias de un comodín antes de eliminar. | `dir *.bak /b` |
| `rmdir carpeta` | Elimina una carpeta vacía; no lo necesitas para eliminar archivos. | `rmdir CarpetaVacia` |
| `if exist ruta comando` | Ejecuta un comando si existe un archivo o carpeta. | `if exist notas.txt echo Existe` |

### Punto 10 · Reporte consolidado (10 puntos)

Crea `reportes\resumen.txt` con siete líneas y los valores que obtengas al analizar el estado final. Cada línea tiene formato `CLAVE=NUMERO` (sin escribir literalmente `NUMERO` ni agregar encabezados). Usa las siguientes claves en este orden:

| Clave | Valor que debes calcular |
|---|---|
| `REGISTROS` | Número de archivos `.txt` en `registros`. |
| `ERRORES` | Número de archivos `.log` en `errores`. |
| `SERVICIOS` | Número de archivos `.log` en `servicios`. |
| `PEDIDOS` | Número de archivos `.csv` en `pedidos`. |
| `PENDIENTES` | Número de filas con estado `PENDIENTE` que quedan en todos los CSV. |
| `TEMPORALES_ELIMINADOS` | Diferencia entre los `.tmp` originales del respaldo y los que permanecen en `entrada`. |
| `TOTAL_PRODUCTIVOS` | Suma de archivos de las cuatro categorías productivas. |

Calcula los valores mediante comandos y, si lo deseas, automatízalos en tu propio `.bat`. El verificador exige tanto el resumen correcto como la integridad del estado final.

**Guía de comandos:**

| Comando o sintaxis | Para qué sirve | Ejemplo independiente |
|---|---|---|
| `dir /b /a:-d` | Produce una lista de archivos sin encabezados o totales. | `dir *.png /b /a:-d` |
| `find /c /v ""` | Cuenta líneas de la entrada estándar; `/v` invierte la coincidencia y la cadena vacía permite contar todas las líneas. | `type ciudades.txt \| find /c /v ""` |
| `findstr /l /c:"texto"` | Filtra antes de contar. | `findstr /l /c:"ACTIVO" estados.txt` |
| `for /f` | Captura la salida o procesa líneas; para un comando interno en comillas simples, consulta `for /?`. | `for /f %n in ('whoami') do @echo %n` |
| `set /a expresion` | Realiza operaciones aritméticas con enteros. | `set /a suma=3+5` |
| `echo` y redirecciones | Formatean y guardan resultados en archivos. | `echo CANTIDAD=3>ejemplo.txt` |
| `call archivo.bat` | Llama otro script y retorna al script que lo llamó. | `call copiar_fotos.bat` |

## Evaluación automática

Desde la carpeta del laboratorio (la que contiene los `.bat`), ejecuta en CMD en cualquier momento:

```cmd
verificar.bat
```

Si estás en `trabajo`, vuelve primero a la carpeta del laboratorio o usa `..\verificar.bat`. Verás una línea por punto, por ejemplo:

```text
[OK]   Punto 01 - Estructura e inventario (+10)
[FALTA] Punto 02 - Busquedas (+0): ...
...
Resultado: 10/100 (1/10 puntos aprobados)
```

El código de salida es `0` si todos los puntos están aprobados, `1` si falta completar alguno, y `2` si no se pudo iniciar la herramienta (por ejemplo, si no se ha preparado el entorno). Corrige los errores y vuelve a evaluar tantas veces como necesites. El verificador acepta finales de línea Windows o Unix en los resultados textuales, pero comprueba todas las líneas, valores, órdenes requeridos y nombres. En el respaldo se exige igualdad byte a byte. No reemplaza la revisión del procedimiento usado: conserva tus comandos o tu script como evidencia.

**Criterio de aprobación recomendado:** 100/100. Cada punto se aprueba completo; no hay notas parciales dentro del mismo punto.

## Referencia adicional

Usa `help comando` para los comandos internos de CMD o `comando /?` para consultar opciones. [Referencia A-Z de comandos de Windows (Microsoft Learn)](https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/windows-commands).

[← Volver a laboratorios](../README.md)
