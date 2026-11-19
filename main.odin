package main

import "core:fmt"
import sdl "vendor:sdl3"

WINDOW_WIDTH :: BOARD_SIZE_IN_PIXELS
WINDOW_HEIGHT :: BOARD_SIZE_IN_PIXELS
BOARD_SIZE_IN_PIXELS :: 800
BOARD_GRID_WIDTH :: 4
CELL_PADDING :: 20

Board_set :: bit_set[0..=24;u32]

Board :: struct {
	x,o : Board_set
}

main :: proc() {

	if !sdl.Init({.VIDEO}) {
		panic("cannot init SDL3")
	}
	defer sdl.Quit()

	window := sdl.CreateWindow("5x5 tic tac toe", WINDOW_WIDTH, WINDOW_HEIGHT, {})
	if window == nil {
		panic("cannot create window")
	}
	defer sdl.DestroyWindow(window)

	renderer := sdl.CreateRenderer(window, nil)
	if renderer == nil {
		panic("cannot create renderer")
	}
	defer sdl.DestroyRenderer(renderer)

	texture_x := load_texture_from_file(renderer, "./assets/x.png")
	texture_o := load_texture_from_file(renderer, "./assets/o.png")

	board := Board{
		x = {0,4, 11, 12, 7,9},
		o = {2,22,14, 13 ,10},
	}

	running := true
	for running {

		// event handling:
		event : sdl.Event
		for sdl.PollEvent(&event) {
			#partial switch event.type {
				case sdl.EventType.QUIT: running = false
				case sdl.EventType.KEY_DOWN : {
					if event.key.scancode == sdl.Scancode.ESCAPE {
						running = false
					}
				}
			}
				

		}

		// update:


		// redner:
		sdl.SetRenderDrawColor(renderer, 0xDE, 0xDE, 0xDE, 0xFF)
		sdl.RenderClear(renderer)

		draw_board_grid(renderer)

		for i in 0..=24  {
			if i in board.x {
				draw_board_mark(i, renderer, texture_x, X_COLOR)
			}
			if i in board.o {
				draw_board_mark(i, renderer, texture_o, O_COLOR)
			}
		}


		sdl.RenderPresent(renderer)

	}




}

Color :: [3]u8

X_COLOR :: Color{0x10, 0x40, 0x70}
O_COLOR :: Color{0xBB, 0x77, 0x10}

draw_board_mark :: proc(cell : int, renderer: ^sdl.Renderer, texture: ^sdl.Texture, color: Color) {

	sdl.SetTextureColorMod(texture, color[0], color[1], color[2])
	rect := sdl.FRect{
		w = BOARD_SIZE_IN_PIXELS/5  - 2*CELL_PADDING,
		h = BOARD_SIZE_IN_PIXELS/5  - 2*CELL_PADDING,
		x = f32 ( (cell%5) * (BOARD_SIZE_IN_PIXELS/5)+ CELL_PADDING),
		y = f32 ( (cell/5) * (BOARD_SIZE_IN_PIXELS/5) + CELL_PADDING)
	}
	sdl.RenderTexture(renderer, texture, nil, &rect)
}

load_texture_from_file :: proc(renderer: ^sdl.Renderer, filename : cstring) -> ^sdl.Texture {
	surface := sdl.LoadPNG(filename)
	if surface == nil {
		panic(fmt.tprintf("cannot load file %s", filename))
	}
	texture := sdl.CreateTextureFromSurface(renderer, surface)
	if texture == nil {
		panic(fmt.tprintf("cannot create texture from surface for file &s", filename))
	}
	return texture
}

draw_board_grid :: proc(renderer : ^sdl.Renderer) {
	sdl.SetRenderDrawColor(renderer, 0x44, 0x44, 0x44, 0xFF)
	for i:= 1; i<5; i+=1 {
		rect := sdl.FRect{
			x = f32 ((i*BOARD_SIZE_IN_PIXELS/5) - (BOARD_GRID_WIDTH/2)),
			y = 0,
			w = f32(BOARD_GRID_WIDTH),
			h = BOARD_SIZE_IN_PIXELS
		}
		sdl.RenderFillRect(renderer, &rect)

		rect = sdl.FRect{
			y = f32 ((i*BOARD_SIZE_IN_PIXELS/5) - (BOARD_GRID_WIDTH/2)),
			x = 0,
			h = f32(BOARD_GRID_WIDTH),
			w = BOARD_SIZE_IN_PIXELS
		}
		sdl.RenderFillRect(renderer, &rect)
	}
} 