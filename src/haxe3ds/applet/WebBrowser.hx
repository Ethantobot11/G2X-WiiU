package haxe3ds.applet;

import haxe3ds.types.Result;

using StringTools;

/**
   Wii U internet browser applet. The browser is a separate system app on
   Wii U, so launching a URL from inside a running app is not supported.
**/
class WebBrowser {
	public static inline var MAX_LENGTH:Int = 1024;

	public static function isRestricted():Bool
		return false;

	public static function isURLValid(url:String):Bool {
		if (url == null) return false;
		final trimmed = StringTools.trim(url);
		return trimmed.length > 0 && trimmed.length <= MAX_LENGTH &&
			(trimmed.startsWith("http://") || trimmed.startsWith("https://"));
	}

	public static function launchURL(url:String):Result {
		trace("WebBrowser is not available on Wii U: " + url);
		return -1;
	}
}
