package g2x;

class G2SoundSystem
{
	public var volume:Float = 1.0;
	public var muted:Bool = false;
	public var activeSounds:Array<G2Sound> = [];
	public var currentMusic:G2Sound = null;

	public function new()
	{
	}

	public function playMusic(path:String, ?vol:Float = 1.0, ?looped:Bool = true):Void
	{
		if (currentMusic != null && currentMusic.path == path && currentMusic.isPlaying && currentMusic.looped == looped)
		{
			return;
		}
		stopMusic();
		currentMusic = new G2Sound(path);
		currentMusic.volume = muted ? 0.0 : (vol != null ? vol : this.volume);
		currentMusic.looped = looped;
		currentMusic.play();
		activeSounds.push(currentMusic);
	}

	public function stopMusic():Void
	{
		if (currentMusic != null)
		{
			currentMusic.stop();
			activeSounds.remove(currentMusic);
			currentMusic = null;
		}
	}

	public function play(path:String, ?vol:Float = 1.0, ?looped:Bool = false):G2Sound
	{
		var sound = new G2Sound(path);
		sound.volume = muted ? 0.0 : (vol != null ? vol : this.volume);
		sound.looped = looped;
		sound.play();
		activeSounds.push(sound);
		return sound;
	}

	public function load(path:String):G2Sound
	{
		var sound = new G2Sound(path);
		sound.volume = muted ? 0.0 : this.volume;
		activeSounds.push(sound);
		return sound;
	}

	public function setMusicVolume(vol:Float):Void
	{
		this.volume = vol;
		if (currentMusic != null)
		{
			currentMusic.volume = muted ? 0.0 : vol;
		}
	}

	public function setSoundVolume(vol:Float):Void
	{
		for (sound in activeSounds)
		{
			if (sound != currentMusic)
			{
				sound.volume = muted ? 0.0 : vol;
			}
		}
	}

	public function update():Void
	{
		for (sound in activeSounds)
		{
			sound.update();
		}
	}
}
