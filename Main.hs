{-# LANGUAGE ForeignFunctionInterface #-}

import Foreign
import Foreign.C.String
import Foreign.C.Types

data SDLRenderer

data SDLWindow

foreign import ccall "SDL_Init"
  sdlInit :: CUInt -> IO CInt

foreign import ccall "SDL_CreateWindow"
  sdlCreateWindow :: CString -> CInt -> CInt -> CInt -> CInt -> CUInt -> IO (Ptr SDLWindow)

foreign import ccall "SDL_CreateRenderer"
  sdlCreateRenderer :: Ptr SDLWindow -> CInt -> CUInt -> IO (Ptr SDLRenderer)

foreign import ccall "SDL_RenderPresent"
  sdlRenderPresent :: Ptr SDLRenderer -> IO ()

foreign import ccall "SDL_Delay"
  sdlDelay :: CUInt -> IO ()

foreign import ccall "SDL_SetRenderDrawColor"
  sdlSetRenderDrawColor :: Ptr SDLRenderer -> CInt -> CInt -> CInt -> CInt -> IO ()

foreign import ccall "draw_rect"
  drawRect :: Ptr SDLRenderer -> CInt -> CInt -> CInt -> CInt -> IO ()

data Color = White | Black

nextColor :: Color -> Color
nextColor White = Black
nextColor Black = White

colorInt :: Color -> CInt
colorInt White = 255
colorInt Black = 0

renderLoop :: Ptr SDLRenderer -> Color -> IO ()
renderLoop renderer color = do
  sdlSetRenderDrawColor renderer x x x 0
  drawRect renderer 0 0 600 600
  sdlRenderPresent renderer
  sdlDelay 500
  renderLoop renderer (nextColor color)
  where
    x = colorInt color

main :: IO ()
main = do
  sdlInit 0
  title <- newCString "sdl with haskell ffi"
  window <- sdlCreateWindow title 0 0 600 600 0
  renderer <- sdlCreateRenderer window (-1) 0
  renderLoop renderer White
