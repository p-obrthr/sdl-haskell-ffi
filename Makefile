Main: Main.hs
	gcc -c board.c && ghc Main.hs board.o -lSDL2
