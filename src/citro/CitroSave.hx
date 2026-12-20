package citro;

import haxe.Json;
import sys.FileSystem;
import sys.io.File;

enum CitroSaveStatus {
	SUCCESSFUL;
	FS_ERROR;
	USES_3DSX;
}

class CitroSave {
	public var status(default, null):CitroSaveStatus;
	public var data:Dynamic = {};
	private var savePath:String = "fs:/vol/external01/DELTASHIT/save.json";

	public function new(files:Int = 16, dirs:Int = 1) {
		try {
			final dir = haxe.io.Path.directory(savePath);
			if (dir != null && dir != "" && !FileSystem.exists(dir))
				FileSystem.createDirectory(dir);

			if (FileSystem.exists(savePath)) {
				var content = File.getContent(savePath);
				if (content != null && content.length > 0) {
					data = Json.parse(content);
				}
			}
			status = SUCCESSFUL;
		} catch (e:Dynamic) {
			trace("Error: Failed to read Save Data: " + e);
			status = FS_ERROR;
		}
	}

	public function flush():Bool {
		if (status != SUCCESSFUL) return false;

		try {
			File.saveContent(savePath, Json.stringify(data));
			return true;
		} catch (e:Dynamic) {
			trace("Failed to flush save: " + e);
			return false;
		}
	}

	public function delete(alsoResetData:Bool = true):Bool {
		if (status != SUCCESSFUL) return false;

		if (alsoResetData) data = {};

		try {
			if (FileSystem.exists(savePath)) {
				FileSystem.deleteFile(savePath);
			}
			return true;
		} catch (e:Dynamic) {
			return false;
		}
	}
}
