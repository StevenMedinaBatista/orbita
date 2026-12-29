<div align="center">

# 🪐 Órbita

**CMD y Windows PowerShell con colores pastel en Windows Terminal y Visual Studio Code.**

<!-- Adjuntar el instalador como Orbita-Windows.zip en cada release estable. -->
<a href="https://github.com/StevenMedinaBatista/orbita/releases/latest/download/Orbita-Windows.zip"><img src="docs/descargar.svg" alt="Descargar instalador de Órbita para Windows (ZIP)" width="340"></a>

[Última versión estable](https://github.com/StevenMedinaBatista/orbita/releases/latest) · [Windows Terminal](#windows-terminal) · [VS Code](#visual-studio-code) · [Personalización](#personalización) · [Desinstalación](#desinstalación)

</div>

![Vista de Órbita CMD con Saturno, saludo en píxeles y cambios pendientes y preparados](docs/cmd.svg)

Órbita te saluda por tu nombre, muestra la fecha en español y deja la línea de comandos libre para escribir. Al entrar en un repositorio, la ruta se acompaña de la rama actual y de los archivos que faltan por preparar o confirmar.

## Instalación

Necesitas Windows PowerShell 5.1 y conexión a Internet para la primera descarga de Clink. Para ver el estado del repositorio, instala [Git para Windows](https://gitforwindows.org/) antes de ejecutar el instalador.

[Descarga el instalador de la última versión estable](https://github.com/StevenMedinaBatista/orbita/releases/latest/download/Orbita-Windows.zip) y extrae todo el ZIP. Revisa los scripts y elige dónde instalar. Puedes ejecutar ambos por separado, sin permisos de administrador.

| Destino | Haz doble clic en | Resultado |
| --- | --- | --- |
| Windows Terminal | `install.cmd` | Añade los dos perfiles a Windows Terminal. |
| Visual Studio Code | `install-vscode.cmd` | Añade los dos perfiles al selector de VS Code. |

### Visual Studio Code

![Órbita CMD en el panel Terminal de VS Code con el tema Bearded Theme Arc Blueberry, la rama main y los contadores de Git](docs/vscode.svg)

¿Quieres la misma paleta pastel en el editor? [Instala Órbita Theme desde Visual Studio Marketplace](https://marketplace.visualstudio.com/items?itemName=StevenMedinaBatista.orbita-theme) y selecciona **Órbita — Pastel Night**. Es opcional y puedes seguir usando tu tema actual con ambos perfiles.

Abre **VS Code estable** en Windows al menos una vez. Ejecuta `install-vscode.cmd` y abre el panel **Terminal**. Pulsa la flecha junto a **+** y selecciona **Órbita CMD** u **Órbita PowerShell**. Tus terminales abiertas y los perfiles habituales siguen disponibles.

Para que **+** abra Órbita CMD de forma predeterminada, ejecuta este comando desde la carpeta extraída.

```powershell
.\install-vscode.cmd -Default CMD
```

Puedes cambiarlo en cualquier momento con **Terminal: Select Default Profile** en la paleta de comandos. Si el espacio de trabajo define su propio perfil predeterminado, esa selección tiene prioridad.

El saludo y el prompt usan colores RGB propios. El fondo y la fuente siguen los ajustes de VS Code. El instalador solo modifica los perfiles de terminal y, si lo solicitas, el perfil predeterminado en `%APPDATA%\Code\User\settings.json`. No cambia el tema del editor ni la configuración de Windows Terminal. La integración está pensada para el perfil de usuario predeterminado y terminales locales de Windows.

### Windows Terminal

1. Abre Windows Terminal estable al menos una vez.
2. Revisa los scripts y haz doble clic en **`install.cmd`**. No requiere permisos de administrador.
3. En Windows Terminal, abre el menú junto a **+** y selecciona **Órbita CMD** u **Órbita PowerShell**.

Si ya usas Git, también puedes instalar desde CMD o PowerShell.

```shell
git clone https://github.com/StevenMedinaBatista/orbita.git
cd orbita
.\install.cmd
```

## Personalización

Por defecto, Órbita usa el primer componente de tu nombre de usuario de Windows y conserva tu perfil predeterminado. Puedes volver a ejecutar el instalador para cambiar ambos ajustes.

```powershell
.\install.cmd -Name Steven -Default CMD
```

| Opción | Valores |
| --- | --- |
| `-Name` | Nombre de hasta 30 caracteres. Usa comillas si incluye espacios. |
| `-Default` | `Keep` conserva la selección actual. `CMD` o `PowerShell` eligen el perfil de Órbita que se abrirá al iniciar. |

La bienvenida usa letras de píxeles para nombres de la A a la Z. Los nombres con tildes, números o espacios se muestran como texto para conservar su escritura. Si la ventana es estrecha, el saludo se compacta. Amplíala para ver Saturno.

![Vista de Órbita PowerShell con el repositorio limpio y el comando git log](docs/powershell.svg)

## Git de un vistazo

El indicador se actualiza después de cada comando. Fuera de un repositorio solo verás la ruta.

| Indicador | Qué significa |
| --- | --- |
| `⑂ main` | Rama activa. En modo HEAD separado aparece el identificador corto del commit. |
| `● 2 pendientes` | Hay dos archivos nuevos, modificados o eliminados sin preparar. |
| `● 1 listo para commit` | Hay un archivo preparado con `git add`. |
| `! 1 conflicto` | Git necesita que resuelvas un conflicto. |
| `✓ sin cambios` | El índice y el directorio de trabajo están limpios. |

Un archivo preparado que vuelvas a editar aparecerá en ambos contadores. Para ver los nombres, ejecuta `git status --short`. En repositorios grandes, contar todos los archivos nuevos puede demorar la aparición del prompt.

## Qué instala

- Dos perfiles independientes, la paleta [Órbita Pastel](src/palette.json) y la fuente Cascadia Mono configurada en Windows Terminal.
- [Clink portátil 1.9.38](https://github.com/chrisant996/clink/releases/tag/v1.9.38) solo para Órbita CMD. El instalador valida el SHA-256 del ZIP antes de extraerlo. El historial en disco y la actualización automática de Clink quedan desactivados para este perfil.
- Los archivos se guardan en `%LOCALAPPDATA%\OrbitaTerminal`. Cada actualización usa una carpeta nueva para no interrumpir las sesiones abiertas.

El instalador guarda una copia de `settings.json` junto al original antes de reemplazarlo. Los perfiles de PowerShell usan `-NoProfile` y `RemoteSigned` para el proceso de Órbita. Tu archivo `$PROFILE` y la política permanente de Windows no se modifican.

## Desinstalación

Desde la carpeta extraída, usa el comando del destino que quieras retirar.

```powershell
# Solo VS Code
.\install-vscode.cmd -Uninstall

# Solo Windows Terminal
.\install.cmd -Uninstall
```

Se retiran los perfiles del destino elegido. Si Órbita era el perfil predeterminado, se recupera la selección anterior. Las copias de seguridad quedan junto a cada `settings.json`. Solo después de desinstalar ambos destinos y cerrar sus pestañas puedes borrar la caché y los archivos compartidos en `%LOCALAPPDATA%\OrbitaTerminal`.

## Solución de problemas

- **Windows bloquea un script descargado.** Revisa el código y usa la opción de clonar con Git. Si el equipo está administrado, consulta la política de tu organización.
- **Error al leer la configuración de Windows Terminal.** Se requiere JSON válido con `profiles.list`. VS Code admite comentarios y comas finales en sus propios ajustes.
- **Falta el indicador de Git.** Comprueba `git --version` desde una pestaña nueva y repite la instalación si instalaste Git después de Órbita.
- **No aparece el perfil.** Comprueba que usas Windows Terminal estable y que tu menú de pestañas incluye los perfiles restantes.

---

Creado por [Steven Medina Batista](https://github.com/StevenMedinaBatista). Las vistas previas son ilustraciones vectoriales basadas en la salida del tema.
