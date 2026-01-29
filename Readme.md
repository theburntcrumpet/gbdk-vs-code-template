This template is modified from the GBDK 2020 template with subfolders, with some changes to make it work well with Code OSS out of the box.

Pre-requisites:
- clangd
- zsh (you can alter this in the .vscode/tasks.json)
- mgba-qt (if you change the EMULATOR variable in the make file you can use another emulator)
- clangd VS Code extension

Usage:
Before building, configure the GBDK_HOME env var to be your GBDK_HOME.

If using clangd, generate the config for this using `make clangd`. This will generate .clangd and compile_commands.json, which configures clangd for the project.

Running `make` or `make all` will build the project.

Running `make all run` will build the project and open it in your configured emulator.

Note, I'm not a C developer and I'm new to Gameboy dev. There are definitely improvements that can be made to this - I just wanted a quick base to build gameboy games from in VS Code.

== Sprite and Background tiles from: ==

https://sondanielson.itch.io/gameboy-simple-rpg-tileset
"Licence is under CCA so you can use these assets both privately and commercially"
"You are free to use them as is or modify them to your liking. All i ask is you credit me if you do use them please :)"

