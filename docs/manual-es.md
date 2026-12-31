# Manual de SparePad

[English version](manual-en.md)

SparePad convierte un teclado numérico USB de sobra en un panel de botones para Windows. Cada tecla hace lo que tú elijas y tu teclado principal sigue escribiendo como siempre.

![Mapa de teclas de SparePad](folleto/mapa-es.png)

## Qué necesitas

- Windows 11. En Windows 10 no se ha probado, y grabar la pantalla es solo de Windows 11.
- Un teclado numérico aparte, conectado por USB o con su adaptador inalámbrico. No sirven los Bluetooth, los integrados en un portátil ni los que comparten conexión con un ratón.
- Nada más que instalar: la descarga ya incluye AutoHotkey, el programa que ejecuta SparePad.
- Permiso de administrador, solo para convertir el teclado o devolverlo a la normalidad.

## Primeros pasos

1. Abre `SparePad.exe`. La primera vez aparece el asistente. También está en el menú, en **Teclado > Usar un teclado con SparePad...**
2. Pulsa el **5** del teclado numérico que quieres convertir. Todavía no cambia nada.
3. Pulsa una letra en tu teclado normal. Así SparePad comprueba que no te vas a quedar sin él.
4. Pulsa **Convertir** y acepta el permiso de Windows. Se guarda una copia de la configuración anterior.
5. Pulsa cualquier tecla numérica: se ilumina en el mapa.

El teclado convertido deja de escribir números. Para que vuelva a hacerlo, usa **Teclado > Volver a escribir números con él...** o abre `Deshacer.cmd`, que funciona aunque SparePad no arranque.

**Si lo cambias de puerto USB**, Windows lo trata como otro aparato y hay que convertirlo otra vez.

## Usar el mapa con el ratón

| Gesto | Tecla con acción | Tecla libre |
| --- | --- | --- |
| Un clic | Hace lo mismo que la tecla de verdad | Abre la ventana para asignarle una acción |
| Mantener pulsado medio segundo | Abre la ventana para cambiarla | Abre la ventana para asignarle una acción |
| Clic derecho | Abre la ventana para cambiarla | Abre la ventana para asignarle una acción |
| Arrastrar a otra tecla | Intercambia las dos | No hace nada |
| Soltar encima un archivo o programa | Pasa a abrirlo | Pasa a abrirlo |

Hacer clic en el mapa no quita el foco al programa que estás usando. Por eso un texto guardado o un atajo llega donde estabas escribiendo.

Dos teclas se comportan distinto con el ratón:

- **Bloquear** bloquea Windows con un solo clic. En el teclado hay que mantenerla 3 segundos.
- **Volumen y brillo** dan un paso por clic. En el teclado se repiten mientras mantienes la tecla.

Para mover el mapa, arrástralo por el fondo. Para cambiar su tamaño, estira un borde o usa **Tamaño** en el menú. Al abrirlo otra vez, vuelve al mismo sitio y tamaño.

## Dos teclas especiales

**BloqNum** funciona como Alt y da una segunda acción a cada tecla.

- Mantén BloqNum y pulsa otra tecla para usar su segunda acción.
- Con el ratón, un clic en BloqNum deja puesta la segunda capa y otro la quita.
- Mantenla 3 segundos para ocultar el mapa. Con el mapa oculto, un toque lo enseña.

**Siguiente perfil** está en `/` al empezar. Ocupa el mismo sitio en todos los perfiles, para que siempre puedas volver. Si la mueves, se mueve en todos.

## Cambiar una tecla

![Ventana para cambiar una tecla](folleto/editor-es.png)

1. Abre la ventana de la tecla y escribe en el buscador, por ejemplo «brillo». No hace falta poner acentos.
2. Elige la acción y completa lo que pida.
3. Si quieres, pulsa **Cambiar icono...** para poner una imagen PNG, JPG o ICO.
4. Pulsa **Guardar**.

El color indica a qué afecta: azul verdoso, el sonido de todo Windows; verde, solo Spotify; rojo, el micrófono silenciado.

## Todas las acciones

| Grupo | Acción | Qué hace |
| --- | --- | --- |
| Abrir | Programa, archivo o web | Abre lo que elijas aquí abajo. |
|  | Abrir Claude | Abre Claude o lo trae delante. |
|  | WhatsApp | Abre WhatsApp; si ya está delante, lo minimiza. |
| Sonido | Volumen y multimedia | Controla el sonido y la reproducción de todo Windows. |
|  | Volumen del programa | Cambia solo el sonido de la ventana que tienes delante. |
|  | Spotify | Controla solo Spotify, aunque suene otra cosa. |
|  | Cambiar la salida de sonido | Pasa el sonido de los altavoces a los auriculares y al revés. |
|  | Mezclador de volumen | Abre el mezclador de Windows; otra pulsación lo cierra. |
|  | Micrófono | Silencia o activa todos los micrófonos a la vez. Silenciados, siempre se ve el micro tachado. |
| Hablar | Hablar con Claude | Empieza la conversación de voz; otra pulsación la cuelga. |
|  | Hablar con Antigravity | Empieza la conversación de voz; otra pulsación la cuelga. |
| Capturar | Recorte de pantalla | Eliges un trozo de la pantalla y se copia como imagen. |
|  | Copiar texto de la pantalla | Eliges un trozo de la pantalla y se copia el texto que haya, aunque sea una imagen. |
|  | Grabar la pantalla | Abre la grabadora de Windows 11 para que elijas qué grabar. |
| Escribir | Atajo de teclado | Pulsa por ti una combinación de teclas. |
|  | Escribir un texto guardado | Escribe por ti una firma, una dirección o una respuesta. |
|  | Pegar sin formato | Pega solo el texto, sin colores, tamaños ni enlaces. |
|  | Historial del portapapeles | Enseña lo último que has copiado para volver a pegarlo. |
|  | Emojis y símbolos | Abre el panel de emojis de Windows donde estés escribiendo. |
|  | Dictado por voz | Lo que digas se escribe donde esté el cursor. |
| Ventanas | Ver el escritorio | Minimiza todo; otra pulsación devuelve las ventanas. |
|  | Vista de tareas | Enseña todas las ventanas abiertas y los escritorios. |
|  | Mover a la otra pantalla | Pasa la ventana que estás usando a la siguiente pantalla. |
|  | Media pantalla, izquierda | Coloca la ventana en la mitad izquierda. |
|  | Media pantalla, derecha | Coloca la ventana en la mitad derecha. |
|  | Siempre encima | Deja la ventana por encima de las demás; otra pulsación lo quita. |
|  | Cerrar la ventana | Cierra la ventana que estás usando. Si hay algo sin guardar, el programa pregunta. |
| Sistema | Bloquear / pánico | Mantenida 3 segundos bloquea Windows. Cuatro toques seguidos cierran Chrome. |
|  | Suspender | Pone el PC a dormir. |
|  | Apagar la pantalla | Apaga las pantallas sin suspender el PC. Vuelven al mover el ratón. |
|  | Administrador de tareas | Enseña qué está gastando el PC y permite cerrar lo que se cuelga. |
|  | Brillo de la pantalla | Sube o baja el brillo de las pantallas que lo permitan. |
|  | Modo claro / oscuro | Cambia Windows entre colores claros y oscuros. |
|  | Luz nocturna | Pone la pantalla más cálida para cansar menos la vista. |
|  | Vaciar la papelera | Borra para siempre lo que haya en la papelera. Windows pregunta antes. |
| SparePad | Siguiente perfil | Pasa al siguiente mapa de teclas. Está en el mismo sitio en todos los perfiles. |
|  | Nada | La tecla no hace nada. |

A tener en cuenta:

- **Bloquear / pánico:** los cuatro toques cierran Chrome de golpe. Se pierde lo que no estuviera guardado en sus pestañas.
- **Escribir un texto guardado:** no guardes contraseñas. El texto queda a la vista en el archivo del perfil.
- **Micrófono:** silencia en Windows todas las entradas de sonido activas, no solo la predeterminada, y otra pulsación las activa todas, aunque alguna ya estuviera silenciada antes. El micro tachado sale solo cuando Windows confirma que todas están silenciadas. No sustituye al botón de silencio de tu micrófono o de la llamada: SparePad no puede ver ese botón, y algún driver o programa podría no respetar el silencio de Windows.
- **Brillo:** depende de que tu pantalla lo permita.
- **Luz nocturna y cambio de salida de sonido:** usan vías que Microsoft no documenta. Una actualización de Windows podría romperlas.
- **Hablar con Claude o Antigravity:** busca el botón de voz en la ventana. Hace falta tener un chat abierto.

## Perfiles

Un perfil es un mapa completo de teclas, por ejemplo uno para el trabajo y otro para editar vídeo. Se cambian con la tecla **Siguiente perfil** o desde el menú, que se abre pulsando el nombre del perfil. En **Editar perfiles** puedes crear, duplicar, cambiar el nombre y eliminar. Los eliminados van a la Papelera.

## Si algo no va

| Qué pasa | Qué hacer |
| --- | --- |
| «No encuentro el teclado» | Comprueba el adaptador y las pilas. Si lo has cambiado de puerto, vuelve al de antes o conviértelo otra vez |
| El mapa no se ve | Toca BloqNum o haz clic en el icono junto al reloj |
| Un atajo no hace nada | Si el programa en uso se abrió como administrador, Windows no deja que SparePad le envíe teclas |
| La tecla de voz no encuentra el botón | Abre un chat en esa aplicación y prueba otra vez |
| Quiero dejar de usar SparePad | Devuelve antes el teclado a la normalidad; después cierra el programa y borra la carpeta |

---

# Cómo funciona por dentro

## Las piezas

| Archivo | Para qué |
| --- | --- |
| `SparePad.exe` | AutoHotkey 2.0.24 de 64 bits sin modificar, con otro nombre. Al abrirlo ejecuta `SparePad.ahk`. Solo está en la descarga |
| `SparePad.ahk` | El programa: lee el teclado, dibuja el mapa y ejecuta las acciones |
| `driver.ps1` | Cambia el driver de un teclado y lo devuelve a la normalidad |
| `Deshacer.cmd` | Atajo para devolverlo sin abrir SparePad |
| `leer-texto.ps1` | Lee el texto de una captura con el reconocimiento de Windows |
| `iconos.ahk` | Saca los iconos de los programas en un proceso aparte, para no frenar el mapa |
| `idiomas\*.txt` | Traducciones |
| `sonidos\*.wav` | Sonidos; se pueden sustituir por otros con el mismo nombre |
| `presets\*.ini` | Un archivo por perfil. **Son tus datos** |
| `iconos\` | Iconos guardados. **Son tus datos** |
| `macros.ini` | Perfil activo, idioma, tamaño y posición. **Son tus datos** |
| `copia-driver\` | Copia de seguridad del driver de tu teclado. **Son tus datos** |

## Por qué no escribe números

Windows usa el driver `HidUsb` para los teclados. `driver.ps1` asigna WinUSB, un driver genérico que Windows ya trae, solo al aparato elegido. Windows deja de verlo como teclado y SparePad lee directamente sus informes: 8 bytes con los modificadores y hasta seis teclas a la vez. No se instala ningún driver de terceros.

El cambio lleva una marca propia (`{7B0C5B0E-3C55-4E0B-9E0C-1C1E5E2A4101}`). SparePad encuentra el teclado por ella, sea del modelo que sea, y al deshacer solo toca los aparatos que la tienen.

```powershell
.\driver.ps1 -Accion Estado              # lista los teclados convertidos, sin cambiar nada
.\driver.ps1 -Accion Ensayo -Id "USB\…"  # comprueba si uno sirve, sin cambiar nada
.\driver.ps1 -Accion Deshacer            # devuelve todos a la normalidad
```

## Formato de un perfil

Cada sección es el código USB de la tecla en hexadecimal. Con BloqNum, el código suma `100`.

```ini
[59]
tipo=20
valor=|Un saludo,\nAna|
icono=

[159]
tipo=6
valor=3
```

`59` es la tecla 1. `159` es la misma con BloqNum. `tipo` es el número de la acción en la lista `TIPOS` de `SparePad.ahk`, empezando por 1.

## Añadir un idioma

1. Copia `idiomas\en.txt` con el código del idioma, por ejemplo `fr.txt`.
2. Traduce lo que hay a la derecha de ` = ` en cada línea y conserva `{1}`: ahí va un nombre o un dato.
3. Guárdalo en UTF-8 con BOM. Aparece solo en el menú.

## Comprobaciones

```powershell
& "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" /ErrorStdOut SparePad.ahk test
```

Comprueba el formato de los perfiles, los iconos, las traducciones y el reconocimiento de teclas sin tocar tus datos. Termina con código 0 si todo va bien.

`SparePad.ahk voz` dice qué botones de voz encuentra, sin pulsarlos.

## Límites conocidos

- El mapa siempre dibuja la distribución del teclado con el que se creó, con 18 teclas y `+` normal.
- Solo admite un teclado convertido a la vez.
- El botón del pánico siempre cierra Chrome, y la voz solo conoce Claude y Antigravity.
- No se ha probado en Windows 10, en otro PC ni con otros modelos de teclado.
