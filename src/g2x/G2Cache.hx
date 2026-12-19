package g2x;

import cpp.Pointer;
import sdl.SDL;
import sdl.SDL_Texture;

/**
   Texture + metadata cache, the Wii U equivalent of `citro.backend.CitroCache`.
**/
class G2Cache {
	var textures:Map<String, Pointer<SDL_Texture>>;
	var meta:Map<String, Dynamic>;

	public function new() {
		textures = new Map();
		meta = new Map();
	}

	public function exists(path:String):Bool
		return textures.exists(path) || meta.exists(path);

	/** Loads (once) and returns the texture for an image path. */
	public function getTexture(path:String):Pointer<SDL_Texture> {
		if (textures.exists(path))
			return textures.get(path);
		final texture = G2.loadTexture(path);
		if (texture != null)
			textures.set(path, texture);
		return texture;
	}

	public function hasTexture(path:String):Bool
		return textures.exists(path);

	public function setMeta(key:String, value:Dynamic):Void
		meta.set(key, value);

	public function getMeta(key:String):Dynamic
		return meta.get(key);

	public function set(key:String, value:Dynamic):Void
		meta.set(key, value);

	public function get(key:String):Dynamic
		return meta.get(key);

	public function remove(key:String):Void {
		textures.remove(key);
		meta.remove(key);
	}

	public function clear():Void {
		for (texture in textures)
			if (texture != null) SDL.destroyTexture(texture);
		textures.clear();
		meta.clear();
	}
}
