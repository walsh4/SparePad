<img src="sparepad.svg" width="96" height="96" alt="SparePad logo">

# SparePad

[Español](README.es.md)

Turn a spare USB number pad into a panel of buttons for Windows. Each key does what you choose, and your main keyboard keeps typing as usual.

**SparePad is based on [AutoHotkey](https://www.autohotkey.com/)**, the free and open-source automation software for Windows. It is written in its language and runs on it. The download already includes it, so you do not have to install it.

> [!NOTE]
> **Testers wanted.** This is the first version, and it has only been tested on one Windows 11 PC with an iClever keypad. If you try it, [tell me how it went](https://github.com/walsh4/SparePad/issues), whether it works or fails: your feedback helps improve it. Please include your Windows version and keypad model.

![SparePad key map](docs/folleto/mapa-en.png)

- 36 actions: open programs and websites, sound, microphone, screenshots, saved texts, windows, brightness and more.
- Several profiles, and a second action on every key while you hold Num Lock.
- In English, Spanish, Ukrainian, Chinese and Russian.

**[Install](#install) · [Set up](#set-up) · [Uninstall](#uninstall) · [Full manual](docs/manual-en.md) · [PDF leaflet](docs/folleto/SparePad-en.pdf)**

## Before you start

You need:

- Windows 11, 64-bit. Windows 10 has not been tested.
- A separate number pad, connected by USB or through its own wireless adapter. Bluetooth pads, pads built into a laptop and pads that share a connection with a mouse **will not work**.
- To be able to accept the administrator prompt when you convert the keypad.

Keep in mind that:

- The converted keypad **stops typing numbers** until you change it back.
- It has only been tested with an iClever keypad. On other models, the map may not match your keys.

## Install

1. **Download** the `SparePad-….zip` file from the [latest release](https://github.com/walsh4/SparePad/releases/latest). Do not use "Source code": it does not contain `SparePad.exe`.
2. **Extract it** to a folder you will not move, such as `Documents`. Your profiles are saved there. Avoid `Program Files`, where Windows will not let it save them.
3. **Open `SparePad.exe`.** There is no installer and nothing else to install.
4. **If Windows says** it protected your PC, that is because the program is not signed. If you downloaded it from this page, choose **More info > Run anyway**.

## Set up

### 1. Convert the keypad

A setup window opens the first time. It is also in the menu, under **Keypad > Use a keypad with SparePad...**

1. Press **5** on the number pad. Nothing changes yet.
2. Press a letter on your normal keyboard, to check that you will not lose it.
3. Press **Convert** and accept the Windows prompt.
4. Press any key on the pad: it lights up on the map.

If the keypad will not work, the setup window says so and changes nothing.

> Always plug it into the same USB port. In another port, Windows treats it as a new device and you have to convert it again.

### 2. Choose what each key does

![Window for changing a key](docs/folleto/editor-en.png)

1. Click a free key on the map.
2. Search for the action, choose it and fill in what it asks for.
3. Press **Save**.

To change a key that already has an action, hold it down with the mouse or right-click it. A normal click uses it.

### 3. Make it yours

Click the profile name at the top of the map to open the menu:

- **Edit profiles**: create, duplicate, rename or delete.
- **Size** and **Idioma / Language**.
- **Start with Windows**: opens by itself when you turn on the PC.

The [manual](docs/manual-en.md) covers every action and what to do if something goes wrong.

## Update

Quit SparePad and extract the new version over the folder, accepting to replace the files. Your profiles, icons and settings are not in the ZIP, so they are kept.

## Uninstall

Follow this order. If you delete the folder first, the keypad will still not type numbers.

1. **Change the keypad back.** With the keypad connected, open the menu and choose **Keypad > Make it type numbers again...** Accept the Windows prompt and check that it types numbers. If it does not, unplug it and plug it in again.
2. **Turn off automatic start.** If **Start with Windows** is ticked in the menu, untick it.
3. **Close the program** with **Quit SparePad**, in the same menu. The X only hides the map.
4. **Delete the folder.** Your profiles are inside too; keep `presets` if you want to save them.

**SparePad will not start?** Do step 1 by opening `Deshacer.cmd` ("undo"), which is in the folder.

**Already deleted the folder?** Download the ZIP again, extract it and open `Deshacer.cmd`. If you had automatic start on, open Windows Task Scheduler and delete the `SparePad` task.

## What it changes on your PC

- **That keypad's driver.** It goes from the keyboard driver to WinUSB, which ships with Windows. No third-party driver is installed, and a copy of the previous setup is saved in `copia-driver`.
- **A startup task**, only if you turn on **Start with Windows**.
- **Nothing else is installed.** Your profiles and settings stay in the SparePad folder.

SparePad does not send your data anywhere. It goes online only to look for the icon of the websites you assign to a key.

## Use the source code

With [AutoHotkey v2](https://www.autohotkey.com/) 64-bit installed, download the code and open `SparePad.ahk`. The [technical part of the manual](docs/manual-en.md#how-it-works-inside) explains how it works and how to add a language. The code and its comments are in Spanish.

## License

SparePad is under the [MIT license](LICENSE): you can use, change and share it as long as you keep the copyright notice.

`SparePad.exe`, which is only in the download, is [AutoHotkey](https://www.autohotkey.com/) 2.0.24, unmodified and renamed. It is licensed under GPL v2, included in the download as `AutoHotkey-license.txt`. Its [source code](https://github.com/AutoHotkey/AutoHotkey/tree/v2.0.24) is public.
