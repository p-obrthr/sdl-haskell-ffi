#include <SDL2/SDL.h>
#include <stdbool.h>

void draw_rect(SDL_Renderer *renderer, int x, int y, int w, int h) {
  SDL_Rect r = {x, y, w, h};
  SDL_RenderFillRect(renderer, &r);
}
