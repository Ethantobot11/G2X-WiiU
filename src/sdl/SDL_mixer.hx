package sdl;

import cpp.ConstCharStar;
import cpp.Pointer;

@:include("SDL2/SDL_mixer.h")
extern class SDL_mixer {
	@:native("Mix_OpenAudio") public static function openAudio(frequency:Int, format:Int, channels:Int, chunksize:Int):Int;
	@:native("Mix_CloseAudio") public static function closeAudio():Void;

	@:native("Mix_LoadWAV") public static function loadWAV(file:ConstCharStar):Pointer<Mix_Chunk>;
	@:native("Mix_LoadMUS") public static function loadMUS(file:ConstCharStar):Pointer<Mix_Music>;
	@:native("Mix_FreeChunk") public static function freeChunk(chunk:Pointer<Mix_Chunk>):Void;
	@:native("Mix_FreeMusic") public static function freeMusic(music:Pointer<Mix_Music>):Void;

	@:native("Mix_PlayChannel") public static function playChannel(channel:Int, chunk:Pointer<Mix_Chunk>, loops:Int):Int;
	@:native("Mix_PlayMusic") public static function playMusic(music:Pointer<Mix_Music>, loops:Int):Int;
	@:native("Mix_HaltChannel") public static function haltChannel(channel:Int):Int;
	@:native("Mix_HaltMusic") public static function haltMusic():Int;
	@:native("Mix_Pause") public static function pause(channel:Int):Void;
	@:native("Mix_Resume") public static function resume(channel:Int):Void;
	@:native("Mix_PauseMusic") public static function pauseMusic():Void;
	@:native("Mix_ResumeMusic") public static function resumeMusic():Void;
	@:native("Mix_Volume") public static function volume(channel:Int, volume:Int):Int;
	@:native("Mix_VolumeMusic") public static function volumeMusic(volume:Int):Int;
	@:native("Mix_Playing") public static function playing(channel:Int):Int;
	@:native("Mix_PlayingMusic") public static function playingMusic():Int;

	@:native("Mix_GetError") public static function getError():ConstCharStar;
}
