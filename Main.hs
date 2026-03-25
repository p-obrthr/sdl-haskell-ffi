{-# LANGUAGE ForeignFunctionInterface #-}
{-# LANGUAGE LambdaCase #-}

import Foreign
import Foreign.C.String
import Foreign.C.Types
import System.Exit (exitSuccess)

data SDLRenderer

data SDLWindow

data SDLEvent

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

foreign import ccall "SDL_PollEvent"
  sdlPollEvent :: Ptr SDLEvent -> IO CInt

foreign import ccall "SDL_RenderClear"
  sdlRenderClear :: Ptr SDLRenderer -> IO ()

foreign import ccall "draw_rect"
  drawRect :: Ptr SDLRenderer -> CInt -> CInt -> CInt -> CInt -> IO ()

data Color = White | Black

data Result = Default | StateChange | Exit

data Peek = EventType | KeyCode

type State = [(CInt, CInt, CInt)]

width, height, pixelRow, pixelCol :: CInt
width = 640
height = width
pixelCol = 32
pixelRow = pixelCol

colorInt :: Color -> CInt
colorInt White = 255
colorInt Black = 0

peekByte :: Peek -> Ptr SDLEvent -> IO CInt
peekByte EventType ptr = peekByteOff ptr 0
peekByte KeyCode ptr = peekByteOff ptr 20

handleEvents :: Ptr SDLEvent -> IO Result
handleEvents eventPtr =
  sdlPollEvent eventPtr >>= \case
    0 -> return Default
    _ ->
      peekByte EventType eventPtr >>= \etype ->
        case fromIntegral etype :: Int of
          768 -> do
            peekByte KeyCode eventPtr >>= \x ->
              case fromIntegral x :: Int of
                99 -> return StateChange -- 'c'
                113 -> return Exit -- 'q'
                _ -> return Default
          _ -> return Default

renderLoop :: Ptr SDLRenderer -> Ptr SDLEvent -> State -> IO ()
renderLoop renderer eventPtr state = do
  sdlDelay 16
  renderProcess state renderer
  handleEvents eventPtr >>= \case
    Exit -> exitSuccess
    Default -> do
      renderLoop renderer eventPtr state
    StateChange -> do
      renderLoop renderer eventPtr newState
      where
        newState = changeState state
        props = map calcProps newState

renderProcess :: State -> Ptr SDLRenderer -> IO ()
renderProcess state renderer = do
  sdlRenderClear renderer
  renderPixels state renderer
  sdlRenderPresent renderer

renderPixels :: State -> Ptr SDLRenderer -> IO ()
renderPixels [] _ = pure ()
renderPixels (x : xs) ptr = do
  render' props ptr
  renderPixels xs ptr
  where
    props = calcProps x
    render' (x, y, width, height, color) renderer = do
      sdlSetRenderDrawColor renderer colorX colorX colorX 255
      drawRect renderer x y width height
      where
        colorIntVal = if color == 0 then White else Black
        colorX = colorInt colorIntVal

calcProps :: (CInt, CInt, CInt) -> (CInt, CInt, CInt, CInt, CInt)
calcProps (row, col, b) =
  (row * pixelWidth, col * pixelHeight, pixelWidth, pixelHeight, b)
  where
    pixelWidth = width `div` pixelCol
    pixelHeight = height `div` pixelRow

changeState :: State -> State
changeState = map (\(x, y, z) -> (x, y, if z == 1 then 0 else 1))

main :: IO ()
main = do
  sdlInit 0

  title <- newCString "sdl with haskell ffi"
  window <- sdlCreateWindow title 100 100 width height 0
  renderer <- sdlCreateRenderer window (-1) 0

  eventPtr <- mallocBytes 128

  let initState :: State = [(x, y, (x + y) `mod` 2) | x <- [0 .. pixelCol - 1], y <- [0 .. pixelRow - 1]]

  renderLoop renderer eventPtr initState
