# Instalador

**Versión: 0.2.20261209** (definida en la variable `$Version` de `InstaladorSoftware.ps1`; el pie de la ventana la muestra automáticamente).

## ¿Qué es?

Este proyecto es una herramienta para preparar equipos con Windows 11. Ofrece una interfaz gráfica desde la que se pueden seleccionar e instalar varias aplicaciones y componentes habituales en una sola operación, sin tener que ejecutar cada instalador por separado.

## ¿Para qué sirve?

Está pensado para agilizar la configuración inicial de un equipo, por ejemplo, después de instalar Windows o al preparar un ordenador para un nuevo usuario. Agrupa el software por categorías y permite elegir aplicaciones individualmente o usar perfiles de selección. Antes de instalar, detecta los elementos que ya están presentes (tick verde —naranja si hay actualización— y versión instalada en la columna «Version») y las actualizaciones disponibles (mediante `winget upgrade`, versión nueva en la columna «Actualizacion» y contadas en la barra inferior); las instalaciones se realizan en secuencia y se registra su resultado en archivos de log. Al marcar una aplicación actualizable, el botón de instalación la actualiza con `winget`.

El catálogo incluye aplicaciones de ofimática, multimedia, utilidades, administración y desarrollo, además de la pestaña `Frameworks`, que ofrece Microsoft Visual C++ Redistributable 2015-2022 x64/x86, .NET Desktop Runtime 8 y 10, Java 8 (Oracle JRE), los controles legacy de Visual Basic 6 (SP6) y la opción de habilitar .NET Framework 3.5. La mayoría de los paquetes se instala mediante `winget`, que viene con App Installer. Si no está disponible, el programa intenta registrar App Installer y muestra un botón para abrir su ficha oficial de Microsoft Store. Tras instalarlo, pulsa `Actualizar detección`. Si winget falla porque sus orígenes están dañados (error `0x8a15000f` «Faltan los datos requeridos por el origen»), el programa aplica una reparación en dos pasos y reintenta: primero restablece los orígenes con `winget source reset --force` y, si persiste, reinstala el paquete de datos del origen descargándolo del CDN oficial (`cdn.winget.microsoft.com`). .NET Framework 3.5 se habilita mediante las características de Windows. La pestaña `FG Tech` está reservada al software propio de FG Tech: de momento se muestra vacía, con una nota en lugar de la lista, y se irá poblando con las aplicaciones de la empresa a medida que se añadan al catálogo (`Categoria='FG Tech'` en `$Catalogo`; hay una plantilla de ejemplo comentada junto al catálogo).

Los controles legacy de Visual Basic 6 (runtime y OCX como MSCOMCTL) no existen en winget: se instalan de forma silenciosa con `msiexec` a partir del MSI `VB60SP6-KB2708437-x86-ESN.msi`. Descárgalo una vez desde [Microsoft Download Center (id 7030)](https://www.microsoft.com/es-co/download/details.aspx?id=7030) y guárdalo en una carpeta `Extras` junto al script o en `%ProgramData%\InstaladorSoftware\Extras`. Si falta el MSI, la instalación lo indica con el enlace de descarga.

## Actualizador automático

El instalador se autocomprueba contra GitHub: al arrancar (en silencio) y con el botón `Buscar actualizaciones` consulta la API `https://api.github.com/repos/fgalian/Instalador/releases/latest` y compara el tag del último release (por ejemplo `v0.2.20261209`) con la variable `$Version` del script. Si la publicada es más nueva, ofrece descargar el zip del tag y reemplazar `InstaladorSoftware.ps1` y `instalar.bat` por los del repositorio, guardando antes una copia `.bak` de los actuales, y propone reiniciar la aplicación. Sin conexión o ante cualquier error, la comprobación se ignora y el instalador funciona con normalidad.

Para publicar una versión nueva: actualizar `$Version` (el pie de la ventana la usa automáticamente), subir los cambios y crear un release en GitHub con el tag `v$Version`. Los ficheros a distribuir van dentro del propio repositorio (no hace falta subir assets al release).

## Cómo ejecutarlo

Ejecuta `instalar.bat` para abrir el selector de aplicaciones. El lanzador solicita permisos de administrador mediante UAC y usa `-ExecutionPolicy Bypass` solo para el proceso de PowerShell que ejecuta el instalador; no cambia la politica permanente del equipo.

Debes aceptar el aviso de UAC y disponer de una cuenta con permisos de administrador. Una politica impuesta por la organizacion puede impedir la ejecucion incluso con este lanzador.

En las versiones modernas de Windows 11, .NET Framework 4.8.1 ya forma parte del sistema. El instalador no lo agrega como paquete independiente.