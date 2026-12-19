package g2x;

import haxe.ds.StringMap;
import haxe.Json;
import sys.FileSystem;
import sys.io.File;

/**
   Small persistent key/value save file (JSON on the SD card).
**/
class G2Save {
	public var path:String;
	var data:StringMap<String>;
	var dirty:Bool = false;

	public function new(?file:String = "fs:/vol/external01/G2X/save.json") {
		path = file;
		data = new StringMap();
		load();
	}

	public function load():Void {
		if (!FileSystem.exists(path)) return;
		try {
			final parsed:Dynamic = Json.parse(File.getContent(path));
			if (parsed != null && Reflect.isObject(parsed)) {
				for (field in Reflect.fields(parsed))
					data.set(field, Std.string(Reflect.field(parsed, field)));
			}
		} catch (e:Dynamic) {
			trace("G2Save: could not read " + path + ": " + e);
		}
	}

	public function flush():Bool {
		if (!dirty) return true;
		try {
			final dir = haxe.io.Path.directory(path);
			if (dir != null && dir != "" && !FileSystem.exists(dir))
				FileSystem.createDirectory(dir);
			final obj:Dynamic = {};
			for (key in data.keys())
				Reflect.setField(obj, key, data.get(key));
			File.saveContent(path, Json.stringify(obj, null, "\t"));
			dirty = false;
			return true;
		} catch (e:Dynamic) {
			trace("G2Save: could not write " + path + ": " + e);
			return false;
		}
	}

	public function exists(key:String):Bool return data.exists(key);

	public function get(key:String, ?defaultValue:String = ""):String {
		final value = data.get(key);
		return value == null ? defaultValue : value;
	}

	public function getInt(key:String, ?defaultValue:Int = 0):Int {
		final value = data.get(key);
		return value == null ? defaultValue : Std.parseInt(value);
	}

	public function getFloat(key:String, ?defaultValue:Float = 0):Float {
		final value = data.get(key);
		return value == null ? defaultValue : Std.parseFloat(value);
	}

	public function getBool(key:String, ?defaultValue:Bool = false):Bool {
		final value = data.get(key);
		return value == null ? defaultValue : value == "true";
	}

	public function set(key:String, value:Dynamic):Void {
		data.set(key, Std.string(value));
		dirty = true;
	}

	public function remove(key:String):Void {
		data.remove(key);
		dirty = true;
	}

	public function clear():Void {
		data = new StringMap();
		dirty = true;
	}
}
