### About
- this project demonstrates how to use Haskells Foreign Function Interface (FFI) to interact with SDL2 for basic graphics rendering keeping as much of the logic as possible in Haskell itself
- creates a simple window and changes background color in a loop using minimal C functions for drawing

### Run
Requires GHC and C compiler and SDL2 development library
```bash
gcc -c board.c && ghc Main.hs board.o -lSDL2 && ./Main
```
