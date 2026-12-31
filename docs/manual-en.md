# SparePad manual

[Versión en español](manual-es.md)

SparePad turns a spare USB number pad into a panel of buttons for Windows. Each key does what you choose, and your main keyboard keeps typing as usual.

![SparePad key map](folleto/mapa-en.png)

## What you need

- Windows 11. Windows 10 has not been tested, and screen recording is Windows 11 only.
- A separate number pad, connected by USB or through its wireless adapter. Bluetooth pads, pads built into a laptop and pads that share a connection with a mouse will not work.
- Nothing else to install: the download includes AutoHotkey, the program that runs SparePad.
- Administrator permission, only to convert the keypad or change it back.

## Getting started

1. Open `SparePad.exe`. The setup window appears the first time. It is also in the menu, under **Keypad > Use a keypad with SparePad...**
2. Press **5** on the number pad you want to convert. Nothing changes yet.
3. Press a letter on your normal keyboard. This is how SparePad checks that you will not lose it.
4. Press **Convert** and accept the Windows prompt. A copy of the previous setup is saved.
5. Press any key on the pad: it lights up on the map.

The converted pad stops typing numbers. To get them back, use **Keypad > Make it type numbers again...** or open `Deshacer.cmd`, which works even if SparePad does not start.

**If you move it to another USB port**, Windows treats it as a new device and you have to convert it again.

## Using the map with the mouse

| Gesture | Key with an action | Free key |
| --- | --- | --- |
| Click | Does the same as the real key | Opens the window to give it an action |
| Hold for half a second | Opens the window to change it | Opens the window to give it an action |
| Right-click | Opens the window to change it | Opens the window to give it an action |
| Drag onto another key | Swaps the two | Does nothing |
| Drop a file or program on it | Now opens it | Now opens it |

Clicking the map does not take focus away from the program you are using. A saved text or a shortcut lands where you were typing.

Two keys behave differently with the mouse:

- **Lock** locks Windows with a single click. On the pad you hold it for 3 seconds.
- **Volume and brightness** move one step per click. On the pad they repeat while you hold the key.

Drag the background to move the map. Pull an edge or use **Size** in the menu to resize it. It reopens in the same place, at the same size.

## Two special keys

**Num Lock** works like Alt and gives every key a second action.

- Hold Num Lock and press another key to use its second action.
- With the mouse, click Num Lock to keep the second layer on, and click again to turn it off.
- Hold it for 3 seconds to hide the map. When the map is hidden, one tap shows it.

**Next profile** starts on `/`. It sits in the same place in every profile, so you can always get back. If you move it, it moves in all of them.

## Changing a key

![Window for changing a key](folleto/editor-en.png)

1. Open the key's window and type in the search box, for example "brightness".
2. Choose the action and fill in anything it asks for.
3. If you like, press **Change icon...** to use a PNG, JPG or ICO image.
4. Press **Save**.

The color shows what a key affects: teal is sound for all of Windows, green is Spotify only, and red is a muted microphone.

## Every action

| Group | Action | What it does |
| --- | --- | --- |
| Open | Program, file or website | Opens whatever you choose below. |
|  | Open Claude | Opens Claude or brings it to the front. |
|  | WhatsApp | Opens WhatsApp; if it is already in front, minimizes it. |
| Sound | Volume and media | Controls sound and playback for all of Windows. |
|  | App volume | Changes only the sound of the window in front. |
|  | Spotify | Controls only Spotify, even if something else is playing. |
|  | Switch sound output | Switches the sound between speakers and headphones. |
|  | Volume mixer | Opens the Windows mixer; press again to close it. |
|  | Microphone | Mutes or unmutes every microphone at once. While they are muted, a crossed-out mic is always shown. |
| Talk | Talk to Claude | Starts the voice conversation; press again to hang up. |
|  | Talk to Antigravity | Starts the voice conversation; press again to hang up. |
| Capture | Screenshot | Pick part of the screen and it is copied as an image. |
|  | Copy text from screen | Pick part of the screen and its text is copied, even from an image. |
|  | Record the screen | Opens the Windows 11 recorder so you can choose what to record. |
| Write | Keyboard shortcut | Presses a key combination for you. |
|  | Type a saved text | Types a signature, an address or a reply for you. |
|  | Paste as plain text | Pastes only the text, without colors, sizes or links. |
|  | Clipboard history | Shows what you copied recently so you can paste it again. |
|  | Emojis and symbols | Opens the Windows emoji panel where you are typing. |
|  | Voice typing | What you say is typed where the cursor is. |
| Windows | Show desktop | Minimizes everything; press again to restore the windows. |
|  | Task view | Shows all open windows and desktops. |
|  | Move to other screen | Moves the window you are using to the next screen. |
|  | Left half of screen | Places the window on the left half. |
|  | Right half of screen | Places the window on the right half. |
|  | Always on top | Keeps the window above the others; press again to undo. |
|  | Close the window | Closes the window you are using. If something is unsaved, the program asks. |
| System | Lock / panic | Hold for 3 seconds to lock Windows. Four quick taps close Chrome. |
|  | Sleep | Puts the PC to sleep. |
|  | Turn off the screen | Turns off the screens without sleeping. Move the mouse to bring them back. |
|  | Task Manager | Shows what is using the PC and lets you close what hangs. |
|  | Screen brightness | Raises or lowers the brightness of screens that allow it. |
|  | Light / dark mode | Switches Windows between light and dark colors. |
|  | Night light | Makes the screen warmer to ease your eyes. |
|  | Empty the Recycle Bin | Permanently deletes what is in the Recycle Bin. Windows asks first. |
| SparePad | Next profile | Goes to the next key map. It is in the same place in every profile. |
|  | Nothing | The key does nothing. |

Worth knowing:

- **Lock / panic:** four taps force Chrome to close. Anything not saved in its tabs is lost.
- **Type a saved text:** do not store passwords. The text is readable in the profile file.
- **Microphone:** mutes every active sound input in Windows, not only the default one, and the next press turns them all on, even any that were already muted. The crossed-out mic shows only when Windows confirms that all of them are muted. It does not replace the mute button on your microphone or in the call: SparePad cannot see that button, and some drivers or programs may not respect the Windows mute.
- **Brightness:** depends on whether your screen allows it.
- **Night light and switching sound output:** these use routes Microsoft does not document. A Windows update could break them.
- **Talk to Claude or Antigravity:** looks for the voice button in the app window. You need a chat open.

## Profiles

A profile is a complete key map, such as one for work and one for video editing. Switch with the **Next profile** key or from the menu, which opens when you press the profile name. Under **Edit profiles** you can create, duplicate, rename and delete them. Deleted profiles go to the Recycle Bin.

## If something goes wrong

| What happens | What to do |
| --- | --- |
| "Keypad not found" | Check the adapter and the batteries. If you changed ports, go back to the old one or convert it again |
| The map is not showing | Tap Num Lock or click the icon next to the clock |
| A shortcut does nothing | If the program in use was opened as administrator, Windows stops SparePad from sending it keys |
| The voice key cannot find the button | Open a chat in that app and try again |
| You want to stop using SparePad | Change the keypad back first, then close the program and delete the folder |

---

# How it works inside

## The parts

| File | Purpose |
| --- | --- |
| `SparePad.exe` | AutoHotkey 2.0.24, 64-bit, unmodified and renamed. Opening it runs `SparePad.ahk`. Only in the download |
| `SparePad.ahk` | The program: reads the keypad, draws the map and runs the actions |
| `driver.ps1` | Changes a keypad's driver and changes it back |
| `Deshacer.cmd` | Shortcut to change it back without opening SparePad |
| `leer-texto.ps1` | Reads the text in a screenshot with Windows' own recognition |
| `iconos.ahk` | Extracts program icons in a separate process, so the map stays fast |
| `idiomas\*.txt` | Translations |
| `sonidos\*.wav` | Sounds; replace them with others of the same name |
| `presets\*.ini` | One file per profile. **This is your data** |
| `iconos\` | Saved icons. **This is your data** |
| `macros.ini` | Active profile, language, size and position. **This is your data** |
| `copia-driver\` | Backup of your keypad's driver. **This is your data** |

The code, its comments and the interface's source text are in Spanish.

## Why it stops typing numbers

Windows uses the `HidUsb` driver for keyboards. `driver.ps1` assigns WinUSB, a generic driver that ships with Windows, to the chosen device only. Windows no longer sees it as a keyboard, and SparePad reads its reports directly: 8 bytes with the modifiers and up to six keys at once. No third-party driver is installed.

The change carries its own mark (`{7B0C5B0E-3C55-4E0B-9E0C-1C1E5E2A4101}`). SparePad uses it to find the keypad, whatever the model, and undoing only touches devices that have it.

```powershell
.\driver.ps1 -Accion Estado              # lists converted keypads, changes nothing
.\driver.ps1 -Accion Ensayo -Id "USB\…"  # checks whether one will work, changes nothing
.\driver.ps1 -Accion Deshacer            # changes them all back
```

## Profile format

Each section is the key's USB code in hexadecimal. With Num Lock, the code adds `100`.

```ini
[59]
tipo=20
valor=|Thanks,\nAnna|
icono=

[159]
tipo=6
valor=3
```

`59` is the 1 key. `159` is the same key with Num Lock. `tipo` is the action's number in the `TIPOS` list in `SparePad.ahk`, counting from 1.

## Adding a language

1. Copy `idiomas\en.txt` and name it with the language code, for example `fr.txt`.
2. Translate what is to the right of ` = ` on each line and keep `{1}`: a name or value goes there.
3. Save it as UTF-8 with BOM. It appears in the menu by itself.

## Checks

```powershell
& "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" /ErrorStdOut SparePad.ahk test
```

Checks the profile format, icons, translations and key recognition without touching your data. It exits with code 0 when everything passes.

`SparePad.ahk voz` reports which voice buttons it can find, without pressing them.

## Known limits

- The map always draws the layout of the keypad it was built with: 18 keys and a normal-size `+`.
- Only one converted keypad at a time.
- The panic key always closes Chrome, and voice only knows Claude and Antigravity.
- Not tested on Windows 10, on another PC or with other keypad models.
