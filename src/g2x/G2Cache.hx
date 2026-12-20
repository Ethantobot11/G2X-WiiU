package g2x;

import cpp.Pointer;
import sdl.SDL;
import sdl.SDL_Texture;
import g2x.G2;

/**
   Texture + metadata cache.

   Textures stay alive for the whole session - freeing them while sprites
   still hold a pointer would be a use-after-free. Metadata is cleared with
   the cache.
**/
class G2Cache {
	public var textures:Map<String, Pointer<SDL_Texture>>;
	public var meta:Map<String, Dynamic>;

	public function new() {
		textures = new Map();
		meta = new Map();
	}

	public function exists(path:String):Bool
		return textures.exists(path) || meta.exists(path);

	/** Loads (once) and returns the texture for an image path. */
	public function getTexture(path:String, ?bottom:Bool = false):Pointer<SDL_Texture> {
		final key = bottom ? path + "|drc" : path;
		if (textures.exists(key))
			return textures.get(key);
		final texture = G2.loadTexture(path, bottom);
		if (texture != null)
			textures.set(key, texture);
		return texture;
	}

	public function hasTexture(path:String, ?bottom:Bool = false):Bool
		return textures.exists(bottom ? path + "|drc" : path);

	public function get(path:String):Dynamic
		return textures.exists(path) ? textures.get(path) : meta.get(path);

	public function set(path:String, value:Dynamic):Void {
		if (value != null) meta.set(path, value);
	}

	public function getMeta(path:String):Dynamic
		return meta.get(path);

	public function setMeta(path:String, value:Dynamic):Void
		meta.set(path, value);

	public function remove(path:String):Void {
		textures.remove(path);
		meta.remove(path);
	}

	public function keyValueIterator():Iterator<{key:String, value:Dynamic}>
		return meta.keyValueIterator();

	public function clear():Void {
		// textures are intentionally kept alive
		meta.clear();
	}
}
