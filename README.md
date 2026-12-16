# Rogue 3.4 JEC

Rogue 3.4 JEC is a modern macOS, Linux, and Windows port of the 1981
Berkeley Rogue 3.4, with Japanese and English support.

It is based on [RogueForge's reconstructed Rogue 3.4 source](https://github.com/rogueforge/rogue3.4).
This reconstruction was made from historical materials and is not the
original 1981 source code.

[日本語版 README](README_ja.md)

## Building

On macOS/Linux, the build uses the system C compiler (`cc`) by default.
Run `make` in `src/` to build `rogue`; no `./configure` step is required.
Windows builds use MSYS2 UCRT64, as described below.

### macOS

Install Apple's Command Line Tools if they are not already available:

```sh
xcode-select --install
```

Then build and run:

```sh
cd src
make clean
make
./rogue
```

### Linux (Debian / Ubuntu)

Install the compiler, make, and development libraries:

```sh
sudo apt update
sudo apt install build-essential libncurses-dev libcrypt-dev
```

Then, from the extracted project directory:

```sh
cd src
make clean
make
./rogue
```

`libncurses-dev` provides curses headers and the ncurses link library;
`libcrypt-dev` is needed for the game's `crypt()` usage and `-lcrypt` link.

### Raspberry Pi OS

Raspberry Pi OS is Debian-based and uses the same build dependencies:

```sh
sudo apt update
sudo apt install build-essential libncurses-dev libcrypt-dev
```

Build and run in the same way:

```sh
cd src
make clean
make
./rogue
```

### Other Linux distributions

Install a C11-capable C compiler, `make`, ncurses development headers/library,
and the libcrypt development library using your distribution's package manager.
Then run `make` in `src/`. The Makefile selects `-lcurses` on macOS and
`-lncursesw -lcrypt` on Linux, based on the host OS. If needed, explicitly
select a compiler with `make CC=clang` or `make CC=gcc`.

### Windows (MSYS2 UCRT64)

Build in the MSYS2 UCRT64 shell with PDCursesMod VT and the required compiler installed:

```sh
cd src
make PROGRAM=rogue34
./rogue34.exe
```

To create the Windows binary distribution, install `zip` and UCRT64 binutils:

```sh
pacman -S --needed zip mingw-w64-ucrt-x86_64-binutils
make dist.win
```

The resulting `rogue34_jec_windows.zip` contains `rogue34.exe`,
Japanese/English READMEs, guides in both languages (TXT and HTML), and
`LICENSE.txt` inside `Rogue 3.4/`.
The Windows version supports UTF-8 filenames and an
80×24 display; when launched by double-click with a default save present, it offers a resume menu.

### Build-time executable and data-file names

Use `PROG` or `PROGRAM` to set the executable name (`PROG` wins if both are set).
The default save and score filenames are `$(PROG).save` and `$(PROG).scr`.

```sh
make PROGRAM=rogue34
make PROG=rogue34 SAVEFILE=custom.save SCOREFILE=custom.scr
make PROGRAM=rogue34 FILEDIR='~/Documents'
```

Save and score files normally go to the working directory at launch. `FILEDIR` sets a
shared directory; `SAVEDIR` and `SCOREDIR` override it individually. A leading `~/`
refers to the running user's home directory. Create any requested directory beforehand.
The save filename can also be changed at runtime.

### Installing (macOS / Linux / Raspberry Pi OS)

From `src/`, install the executable, manual pages, and bilingual guides:

```sh
sudo make install
man rogue34
```

The installed command is `rogue34` by default (ordinary `make` still builds
`rogue`). `make install PROG=customname` or `make install PROGRAM=customname`
selects another name. `PREFIX` (default `/usr/local`), `BINDIR`, `MANDIR`,
`DOCDIR`, and `DESTDIR` can change the installation paths. 
To remove the installed executable and documentation, use `sudo make uninstall`
(specifying the same variables if they were changed during installation).
Save and score files are not removed. If an absolute `FILEDIR`, `SAVEDIR`, or
`SCOREDIR` is specified, `make install` creates that directory; relative or
`~/` paths are left for the player to create. On Windows use `make dist.win`
instead of `make install`.

The game requires a terminal at least **80 columns by 24 rows**. Its
internal dungeon remains 80×24 when the terminal is larger. When the
terminal becomes smaller during play, the game pauses until it is enlarged.

## Playing, saving and scores

For detailed instructions, see *A Guide to the Dungeons of Doom*:
[TXT](src/rogue_en.txt), [HTML](src/rogue_en.html), or
[Markdown](src/rogue_en.md).
It explains the goal of the game, screen symbols, commands, items, and combat.

| Action | Command |
| --- | --- |
| Start a new game | `./rogue` |
| Show in-game help | `?` |
| Move | `h`, `j`, `k`, `l` (diagonals: `y`, `u`, `b`, `n`) |
| Show inventory | `i` |
| Open options | `o` |
| Save and exit | `S`: `y` saves under the shown name; `n` prompts for another filename (Escape cancels) |
| Resume the default save | `./rogue -r` |
| Resume a named save | `./rogue /path/to/savefile` |
| Show scores | `./rogue -s` |
| Quit normally | `Q` |
| Suspend and resume | `Ctrl-Z`, then `fg` in the shell |
| Open an interactive shell | `!`, then `exit` to return |

Default save and score locations:

- Save: `./rogue.save` (the working directory at launch)
- Scores: `./rogue.scr` (the working directory at launch; not a hidden file)
- A successful restore displays the saved filename and modification time, then removes the save file.
