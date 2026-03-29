class_name Glbl
extends Node

## Central enum registry for the race game.
## Do not extend this script — enums cannot be overridden.
## Add new music tracks, levels, or SFX here as the game grows.


enum LEVELS {
	MAIN_MENU,
	DESERT,
	TOWN,
}

enum SOUND_TYPES {
	MUSIC,
	AMBIENCE,
	SFX,
}

enum MUSIC {
	NONE,
	ITS_SAX,
	ITS_SAX_8_BIT,
	CARNELIA,
	SHIFTING_LOSS,
}

enum AMBIENCES {
	NONE,
	FOGHORN,
	LOST,
}

enum SFX {
	BLIP,
	NJB,
}

enum WINDOW_MODES {
	FULLSCREEN,
	BORDERLESS,
	WINDOWED_MED,
	WINDOWED_SMALL,
}

enum SHADERS {
	BLUR,
	COLOR_PRECISION,
	CRT,
	GRAIN,
	PSX_DITHER,
	SHARPNESS,
	VHS,
	GLITCH,
}
