<img src="sparepad.svg" width="96" height="96" alt="Logo de SparePad">

# SparePad

[English](README.md)

Convierte un teclado numérico USB de sobra en un panel de botones para Windows. Cada tecla hace lo que tú elijas y tu teclado principal sigue escribiendo como siempre.

**SparePad está basado en [AutoHotkey](https://www.autohotkey.com/)**, el software libre de automatización para Windows. Está programado en su lenguaje y funciona gracias a él. La descarga ya lo incluye, así que no tienes que instalarlo.

> [!NOTE]
> **Se buscan personas que lo prueben.** Es la primera versión y solo se ha probado en un PC con Windows 11 y un teclado iClever. Si lo pruebas, [cuéntame cómo te ha ido](https://github.com/walsh4/SparePad/issues), tanto si funciona como si falla: tus comentarios ayudan a mejorarlo. Indica tu versión de Windows y el modelo de tu teclado.

![Mapa de teclas de SparePad](docs/folleto/mapa-es.png)

- 36 acciones: abrir programas y webs, sonido, micrófono, capturas, textos guardados, ventanas, brillo y más.
- Varios perfiles, y una segunda acción en cada tecla al mantener BloqNum.
- En español, inglés, ucraniano, chino y ruso.

**[Instalar](#instalar) · [Configurar](#configurar) · [Desinstalar](#desinstalar) · [Manual completo](docs/manual-es.md) · [Folleto en PDF](docs/folleto/SparePad-es.pdf)**

## Antes de empezar

Necesitas:

- Windows 11 de 64 bits. En Windows 10 no se ha probado.
- Un teclado numérico aparte, conectado por USB o con su propio adaptador inalámbrico. **No sirven** los Bluetooth, los integrados en un portátil ni los que comparten conexión con un ratón.
- Poder aceptar el permiso de administrador al convertir el teclado.

Ten en cuenta que:

- El teclado convertido **deja de escribir números** hasta que lo devuelvas a la normalidad.
- Solo se ha probado con un teclado iClever. En otros modelos, el dibujo del mapa puede no coincidir con tus teclas.

## Instalar

1. **Descarga** el archivo `SparePad-….zip` de la [última versión](https://github.com/walsh4/SparePad/releases/latest). No uses «Source code»: ese no lleva `SparePad.exe`.
2. **Descomprímelo** en una carpeta que no vayas a mover, por ejemplo `Documentos`. Ahí se guardan tus perfiles. Evita `Archivos de programa`, donde Windows no deja guardarlos.
3. **Abre `SparePad.exe`.** No hay instalador ni hace falta nada más.
4. **Si Windows avisa** de que ha protegido el equipo, es porque el programa no está firmado. Si lo has descargado de esta página, pulsa **Más información > Ejecutar de todas formas**.

## Configurar

### 1. Convierte el teclado

La primera vez se abre un asistente. También está en el menú, en **Teclado > Usar un teclado con SparePad...**

1. Pulsa el **5** del teclado numérico. Todavía no cambia nada.
2. Pulsa una letra en tu teclado normal, para comprobar que no te quedas sin él.
3. Pulsa **Convertir** y acepta el permiso de Windows.
4. Pulsa cualquier tecla numérica: se ilumina en el mapa.

Si el teclado no sirve, el asistente lo dice y no cambia nada.

> Conéctalo siempre en el mismo puerto USB. En otro puerto, Windows lo trata como un aparato nuevo y hay que convertirlo otra vez.

### 2. Elige qué hace cada tecla

![Ventana para cambiar una tecla](docs/folleto/editor-es.png)

1. Haz clic en una tecla libre del mapa.
2. Busca la acción, elígela y completa lo que pida.
3. Pulsa **Guardar**.

Para cambiar una tecla que ya tiene acción, mantenla pulsada con el ratón o haz clic derecho. Un clic normal la usa.

### 3. Déjalo a tu gusto

Haz clic en el nombre del perfil, arriba en el mapa, para abrir el menú:

- **Editar perfiles**: crea, duplica, cambia el nombre o elimina.
- **Tamaño** e **Idioma / Language**.
- **Iniciar con Windows**: se abre solo al encender el PC.

El [manual](docs/manual-es.md) explica todas las acciones y qué hacer si algo no va.

## Actualizar

Cierra SparePad y descomprime la versión nueva encima de la carpeta, aceptando reemplazar los archivos. Tus perfiles, iconos y ajustes no vienen en el ZIP, así que se conservan.

## Desinstalar

Sigue este orden. Si borras la carpeta primero, el teclado seguirá sin escribir números.

1. **Devuelve el teclado a la normalidad.** Con el teclado conectado, abre el menú y elige **Teclado > Volver a escribir números con él...** Acepta el permiso de Windows y comprueba que ya escribe números. Si no, desconéctalo y vuelve a conectarlo.
2. **Quita el arranque automático.** Si **Iniciar con Windows** está marcado en el menú, desmárcalo.
3. **Cierra el programa** con **Cerrar SparePad**, en el mismo menú. La X solo oculta el mapa.
4. **Borra la carpeta.** Dentro están también tus perfiles; guarda `presets` si los quieres conservar.

**¿SparePad no arranca?** Haz el paso 1 abriendo `Deshacer.cmd`, que está en la carpeta.

**¿Ya habías borrado la carpeta?** Descarga otra vez el ZIP, descomprímelo y abre `Deshacer.cmd`. Si tenías el arranque automático, abre el Programador de tareas de Windows y elimina la tarea `SparePad`.

## Qué cambia en tu PC

- **El driver de ese teclado.** Pasa del driver de teclado a WinUSB, que ya viene con Windows. No se instala ningún driver de terceros y se guarda una copia de la configuración anterior en `copia-driver`.
- **Una tarea de inicio**, solo si activas **Iniciar con Windows**.
- **Nada más se instala.** Tus perfiles y ajustes se quedan en la carpeta de SparePad.

SparePad no envía tus datos a ningún sitio. Se conecta a internet solo para buscar el icono de las webs que asignes a una tecla.

## Usar el código

Con [AutoHotkey v2](https://www.autohotkey.com/) de 64 bits instalado, descarga el código y abre `SparePad.ahk`. La [parte técnica del manual](docs/manual-es.md#cómo-funciona-por-dentro) explica cómo funciona y cómo añadir un idioma.

## Licencia

SparePad tiene [licencia MIT](LICENSE): puedes usarlo, cambiarlo y compartirlo si conservas el aviso de autoría.

`SparePad.exe`, que solo va en la descarga, es [AutoHotkey](https://www.autohotkey.com/) 2.0.24 sin modificar, con otro nombre. Tiene licencia GPL v2, incluida en la descarga como `AutoHotkey-license.txt`. Su [código fuente](https://github.com/AutoHotkey/AutoHotkey/tree/v2.0.24) es público.
