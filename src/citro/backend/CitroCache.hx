package citro.backend;

import cpp.Pointer;
import sdl.SDL_Texture;
import g2x.G2;

/**
 * Texture/metadata cache for citro on Wii U.
 *
 * Textures are kept alive for the whole session (freeing them while sprites
 * still point at them would be a use-after-free), metadata is cleared with
 * the cache.
 */
class CitroCache {
	public var meta:Map<String, Int> = new Map();

	public function new() {}

	public function exists(path:String):Bool
		return G2.caches.hasTexture(path) || meta.exists(path);

	public function getTexture(path:String):Pointer<SDL_Texture>
		return G2.caches.getTexture(path);

	public function get(path:String):Dynamic
		return G2.caches.hasTexture(path) ? G2.caches.getTexture(path) : G2.caches.getMeta(path);

	public function set(path:String, value:Dynamic):Void {
		if (value == null) return;
		G2.caches.set(path, value);
	}

	public function getMeta(path:String):Null<Int> {
		final v = meta.get(path);
		if (v != null) return v;
		final m:Dynamic = G2.caches.getMeta(path);
		return m == null ? null : Std.int(m);
	}

	public function setMeta(path:String, value:Int):Void {
		meta.set(path, value);
		G2.caches.setMeta(path, value);
	}

	public function remove(path:String):Void {
		G2.caches.remove(path);
		meta.remove(path);
	}

	public function keyValueIterator():Iterator<{key:String, value:Int}>
		return meta.keyValueIterator();

	public function clear():Void {
		meta.clear();
	}
}
