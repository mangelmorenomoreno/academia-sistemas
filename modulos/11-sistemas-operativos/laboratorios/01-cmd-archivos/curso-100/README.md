# CMD · 100 actividades prácticas

Curso autocontenido en Windows 10/11. Aprende un comando por vez y luego combina herramientas para resolver casos de archivos, texto, búsquedas, CSV, automatización y respaldo.

- [Abrir el curso web](https://mangelmorenomoreno.github.io/academia-sistemas/modulos/11-sistemas-operativos/laboratorios/01-cmd-archivos/curso-100/index.html)
- [Descargar el paquete completo (ZIP)](https://raw.githubusercontent.com/mangelmorenomoreno/academia-sistemas/main/modulos/11-sistemas-operativos/laboratorios/01-cmd-archivos/curso-100/descargas/curso-cmd-100.zip)
- [Temario: las 100 actividades](TEMARIO.md)

## Comenzar sin clonar

1. Descarga el ZIP y extrae todo su contenido.
2. Ejecuta **INICIAR.bat** desde la carpeta descomprimida. Se abrirán la página del curso sin Internet y CMD en la primera actividad; los datos se preparan una sola vez.
3. En CMD escribe **IR 003** para abrir la actividad 003 (o cambia el número al que quieras hacer). IR es una ayuda propia del curso y únicamente cambia a la carpeta de trabajo. No necesitas copiar rutas largas.
4. Lee los ejemplos antes de resolver el reto: cada uno muestra la situación inicial con un árbol visual de carpetas, nombres de archivos y previsualización de sus contenidos, el comando, lo que hace, el resultado y los cambios en los archivos; las opciones adicionales están desplegables. Cuando intervienen varios comandos u operadores, aparece una sección **Combina los comandos**: explica cada parte, muestra el comando o script completo y su resultado final. Los 86 ejemplos combinados también muestran los archivos antes y después, y utilizan situaciones diferentes a los retos; no son soluciones. La guía indica si se trata de CMD interactivo o del contenido de un archivo BAT. Los retos de un solo comando conservan el flujo breve.
5. Al finalizar, ejecuta **VERIFICAR 001** (o el número correspondiente) desde esa consola. Para evaluar las 100 actividades, ejecuta **VERIFICAR**.
6. Importa `progreso.json` en la página para actualizar el avance visual. El navegador no lee automáticamente tus archivos locales; requiere que selecciones el informe.

IR y VERIFICAR son ayudas propias de este curso. Si abriste CMD por tu cuenta, vuelve a abrir INICIAR.bat para que estén disponibles.

**Actualización de la edición anterior:** descomprime el nuevo paquete sobre la carpeta del curso existente y reemplaza sus archivos de programa. No borres ni reemplaces `trabajo` ni `progreso.json`. Los 100 ejercicios y sus criterios de evaluación permanecen iguales. No se requiere administrador, Git, Internet ni software extra; las herramientas de evaluación usan Windows PowerShell incorporado.

## Ruta de aprendizaje

| Actividades | Tema |
|---|---|
| 001–010 | Primeros pasos |
| 011–020 | Rutas y atributos |
| 021–030 | Texto y evidencias |
| 031–040 | Búsqueda y orden |
| 041–050 | Operaciones masivas |
| 051–060 | Variables y decisiones |
| 061–070 | Automatización BAT |
| 071–080 | Procesamiento de datos |
| 081–090 | Administración y control |
| 091–100 | Proyecto integrador de 160 archivos |

Los primeros 90 retos son independientes. Los diez últimos comparten la carpeta `trabajo\proyecto`. El conjunto completo tiene 308 archivos de entrada, incluidos los 160 del proyecto final. La evaluación comprueba los resultados, no el método específico ni el historial de comandos; la práctica debe resolverse honestamente en CMD. El verificador no ejecuta los scripts del estudiante, solo comprueba su presencia y las evidencias generadas.

## Seguridad y repetición

Trabaja exclusivamente en las carpetas del curso. No edita datos del equipo fuera de ellas. Antes de ejecutar DEL o RMDIR, comprueba las rutas y comodines. INICIAR conserva una carpeta trabajo existente; si deseas reiniciar, cierra la consola, renombra esa carpeta (para preservar el avance) y abre INICIAR de nuevo. No modifiques `datos` ni `herramientas`.

VERIFICAR devuelve 0 si aprobaste lo evaluado, 1 si falta algo y 2 si no pudo iniciar. Cada actividad vale un punto. Puedes verificar tantas veces como quieras. El informe de progreso no contiene los archivos de práctica, únicamente el estado y los mensajes de evaluación.
