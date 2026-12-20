package g2x;

import cpp.Pointer;
import sdl.SDL_mixer;
import sdl.Mix_Chunk;
import sdl.Mix_Music;

/**
 * A sound or music file played through SDL2_mixer on Wii U.
 * Supports .wav, .ogg, .mp3 and the other formats SDL_mixer was built with.
 */
@:headerCode('
#include <SDL2/SDL_mixer.h>
static int citro_mix_open()
{
	if (Mix_OpenAudio(44100, AUDIO_S16SYS, 2, 2048) < 0)
		return -1;
	return 0;
}
')
class G2Sound {
	public var volume(get, set):Float;
	var mVolume:Float = 1.0;

	public var looped:Bool = false;
	public var isPlaying(default, null):Bool = false;
	public var path:String;

	var chunk:Pointer<Mix_Chunk>;
	var music:Pointer<Mix_Music>;
	var channel:Int = -1;
	var isMusic:Bool = false;

	static var initialized:Bool = false;

	public function new(path:String) {
		this.path = path;
		chunk = null;
		music = null;
	}

	function get_volume():Float return mVolume;
	function set_volume(value:Float):Float {
		mVolume = value < 0 ? 0 : (value > 1 ? 1 : value);
		if (isPlaying) {
			final v = Std.int(mVolume * 128);
			if (isMusic) SDL_mixer.volumeMusic(v);
			else if (channel >= 0) SDL_mixer.volume(channel, v);
		}
		return mVolume;
	}

	static function initAudio():Void {
		if (initialized) return;
		if (untyped __cpp__('citro_mix_open()') < 0) {
			trace("G2Sound: Mix_OpenAudio failed: " + SDL_mixer.getError());
			return;
		}
		initialized = true;
	}

	static function isMusicPath(path:String):Bool {
		final ext = path.split(".").pop().toLowerCase();
		return ext == "ogg" || ext == "mp3" || ext == "flac" || ext == "mod" ||
			ext == "xm" || ext == "s3m" || ext == "it" || ext == "mid";
	}

	public function load():Void {
		initAudio();
		if (chunk != null || music != null) return;

		path = G2.resolveAsset(path);
		isMusic = isMusicPath(path);
		if (isMusic) {
			music = SDL_mixer.loadMUS(path);
			if (music == null)
				trace('ERROR: Failed to load music "$path": ' + SDL_mixer.getError());
		} else {
			chunk = SDL_mixer.loadWAV(path);
			if (chunk == null)
				trace('ERROR: Failed to load sound "$path": ' + SDL_mixer.getError());
		}
	}

	public function play(?force:Bool = false):Void {
		if (isPlaying && !force) return;

		load();

		if (music != null) {
			if (isPlaying) SDL_mixer.haltMusic();
			SDL_mixer.volumeMusic(Std.int(mVolume * 128));
			SDL_mixer.playMusic(music, looped ? -1 : 0);
			isPlaying = true;
		} else if (chunk != null) {
			channel = SDL_mixer.playChannel(-1, chunk, looped ? -1 : 0);
			if (channel >= 0) {
				SDL_mixer.volume(channel, Std.int(mVolume * 128));
				isPlaying = true;
			}
		}
	}

	public function stop():Void {
		if (music != null) SDL_mixer.haltMusic();
		if (channel >= 0) {
			SDL_mixer.haltChannel(channel);
			channel = -1;
		}
		isPlaying = false;
	}

	public function pause():Void {
		if (music != null) SDL_mixer.pauseMusic();
		else if (channel >= 0) SDL_mixer.pause(channel);
		isPlaying = false;
	}

	public function resume():Void {
		if (music != null) SDL_mixer.resumeMusic();
		else if (channel >= 0) SDL_mixer.resume(channel);
		isPlaying = true;
	}

	public function update():Void {
		if (!isPlaying) return;
		if (isMusic) {
			if (SDL_mixer.playingMusic() == 0) isPlaying = false;
		} else if (channel >= 0) {
			if (SDL_mixer.playing(channel) == 0) isPlaying = false;
		}
	}
}
