package citro;

import citro.backend.CitroCache;
import citro.backend.CitroSoundSystem;
import citro.backend.CitroTimer;
import citro.backend.CitroTween;
import citro.math.CitroRandom;
import citro.object.CitroObject;
import citro.state.CitroState;
import citro.state.CitroSubState;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import haxe3ds.services.HID.TouchPosition;
import haxe3ds.types.Result;

/**
 * The main class for all of your Game Utility Needs and Handlings.
 *
 * On Wii U the screen sizes are the TV (1280x720) and the GamePad
 * (854x480), which is the touch screen.
 */
class CitroG {
	/**
	 * Current width of the TV screen.
	 */
	public static inline var WIDTH:Int = 1280;

	/**
	 * Current height of the TV screen.
	 */
	public static inline var HEIGHT:Int = 720;

	/**
	 * Current width of the GamePad (touch) screen.
	 */
	public static inline var BOTTOM_WIDTH:Int = 854;

	/**
	 * Current height of the GamePad (touch) screen.
	 */
	public static inline var BOTTOM_HEIGHT:Int = 480;

	/**
	 * Variable for generating a pseudorandom number, array, color, and more!
	 */
	public static var random:CitroRandom = new CitroRandom();

	/**
	 * The state that's currently running.
	 */
	public static var state:CitroState;

	/**
	 * Citro's Sub State, for pauses and such.
	 */
	public static var substate:CitroSubState;

	/**
	 * Variable for Save Data Management, saved as a `.json` file on the SD card.
	 */
	public static var save:CitroSave = new CitroSave();

	/**
	 * Variable for the current Delta Time in milliseconds.
	 */
	public static var deltaTime:Int = 16;

	/**
	 * Variable for caching certain data using a Map.
	 */
	public static var caches:CitroCache = new CitroCache();

	/**
	 * Target frame rate. 60 = uncapped (vsync).
	 */
	public static var targetFps:Int = 60;

	/**
	 * A global overlay object that persists across state switches and renders
	 * on top of everything.
	 */
	public static var globalOverlay:citro.object.CitroObject;
	public static var globalOverlay2:citro.object.CitroObject;

	/**
	 * Global sound manager, similar to FlxG.sound in HaxeFlixel.
	 */
	public static var sound:CitroSoundSystem = new CitroSoundSystem();

	/**
	 * Checks if two objects are overlapping.
	 */
	public static function overlaps(obj1:CitroObject, obj2:CitroObject):Bool {
		if (obj1 == null || obj2 == null || !obj1.visible || !obj2.visible) {
			return false;
		}

		return obj1.x < obj2.x + (obj2.width * obj2.scale.x) &&
			   obj1.x + (obj1.width * obj1.scale.x) > obj2.x &&
			   obj1.y < obj2.y + (obj2.height * obj2.scale.y) &&
			   obj1.y + (obj1.height * obj1.scale.y) > obj2.y;
	}

	/**
	 * Checks if the object is touched on the GamePad screen.
	 */
	public static function isTouching(obj:CitroObject):Bool {
		if (obj == null || !obj.visible || !HID.keyHeld(HIDKey.TOUCH)) {
			return false;
		}

		final t:TouchPosition = HID.touch;
		return (obj.x < t.px) &&
			   (obj.x + (obj.width * obj.scale.x) > t.px) &&
			   (obj.y < t.py) &&
			   (obj.y + (obj.height * obj.scale.y) > t.py);
	}

	/**
	 * Filters objects that are currently touched.
	 */
	public static function scanObjectsTouched(objects:Array<CitroObject> = null):Array<CitroObject> {
		if (objects == null) {
			objects = substate == null ? state.members : substate.members;
		}

		return objects.filter(object -> return isTouching(object));
	}

	/**
	 * Opens a URL. On Wii U the Internet Browser is a separate app, so this
	 * only logs the request.
	 */
	public static function openURL(url:String):Result {
		return haxe3ds.applet.WebBrowser.launchURL(url);
	}

	/**
	 * Switches state, clearing timers, tweens and caches.
	 */
	public static function switchState(State:CitroState) {
		if (State == null) return;

		CitroTimer.reset();
		CitroTween.cta.splice(0, CitroTween.cta.length);

		state.destroy();
		caches.clear();
		(state = State).create();
	}

	/**
	 * Switches state but keeps the cache.
	 */
	public static function switchStateKeepCache(State:CitroState) {
		if (State == null) return;
		CitroTimer.reset();
		CitroTween.cta.splice(0, CitroTween.cta.length);
		if (state != null) state.destroy();
		(state = State).create();
	}

	/**
	 * Cleans up and exits the game.
	 */
	public static function exitGame() {
		if (CitroGame._shouldQuit) {
			return;
		}

		CitroGame._shouldQuit = true;
		g2x.G2Game.shouldQuit = true;
		if (substate != null) substate.close();
		if (state != null) state.destroy();

		save.flush();

		caches.clear();
	}
}
