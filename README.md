### About
- this project demonstrates how to use Haskells Foreign Function Interface (FFI) to interact with SDL2 for basic graphics rendering keeping as much of the logic as possible in Haskell itself as a proof of concept
- creates a simple window, renders pixels and handels user input by pressing keys like 'c' for state change or 'q' for quit

### Run
Requires GHC and C compiler and SDL2 development library
```bash
gcc -c board.c && ghc Main.hs board.o -lSDL2 && ./Main
```
