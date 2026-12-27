package g2x;

import wiiu.Input;

/**
   Cross-controller input state, refreshed every frame by G2Game.
**/
class G2Input {
	public static var held(default, null):Int = 0;
	public static var pressed(default, null):Int = 0;
	public static var released(default, null):Int = 0;

	public static var touchX(default, null):Int = 0;
	public static var touchY(default, null):Int = 0;
	public static var touched(default, null):Bool = false;
	/** True only on the frame the finger goes down (a real "click"). */
	public static var touchDown(default, null):Bool = false;

	public static var leftStickX(default, null):Float = 0;
	public static var leftStickY(default, null):Float = 0;
	public static var rightStickX(default, null):Float = 0;
	public static var rightStickY(default, null):Float = 0;

	public static function update():Void {
		held = Input.gamepadHold();
		pressed = Input.gamepadPressed();
		released = Input.gamepadReleased();
		leftStickX = Input.leftStickX();
		leftStickY = Input.leftStickY();
		rightStickX = Input.rightStickX();
		rightStickY = Input.rightStickY();

		final nowTouched = Input.touchPressed();
		touchDown = nowTouched && !touched;
		touched = nowTouched;
		if (touched) {
			// Calibrated touch is in GamePad screen pixels (854x480); map it
			// to the logical screen space the game draws in. Account for
			// SDL_RenderSetLogicalSize letterboxing when aspects don't match.
			final scale = Math.min(G2.DRC_WIDTH / G2.width, G2.DRC_HEIGHT / G2.height);
			final offsetX = (G2.DRC_WIDTH - G2.width * scale) / 2;
			final offsetY = (G2.DRC_HEIGHT - G2.height * scale) / 2;
			touchX = Std.int((Input.touchX() - offsetX) / scale);
			touchY = Std.int((Input.touchY() - offsetY) / scale);
		}
	}

	public static inline function isHeld(button:G2Button):Bool
		return (held & (button : Int)) != 0;

	public static inline function isPressed(button:G2Button):Bool
		return (pressed & (button : Int)) != 0;

	public static inline function isReleased(button:G2Button):Bool
		return (released & (button : Int)) != 0;

	public static inline function anyPressed():Bool
		return pressed != 0;

	// ---- citro/3DS-compatible key helpers ----

	public static var touch(get, never):{px:Int, py:Int};
	static function get_touch():{px:Int, py:Int}
		return { px: touchX, py: touchY };

	static function keyMask(pressedOnly:Bool):Int {
		var mask = 0;
		final src = pressedOnly ? pressed : held;
		if ((src & (G2Button.A : Int)) != 0) mask |= G2Key.A;
		if ((src & (G2Button.B : Int)) != 0) mask |= G2Key.B;
		if ((src & (G2Button.X : Int)) != 0) mask |= G2Key.X;
		if ((src & (G2Button.Y : Int)) != 0) mask |= G2Key.Y;
		if ((src & (G2Button.UP : Int)) != 0) mask |= G2Key.UP;
		if ((src & (G2Button.DOWN : Int)) != 0) mask |= G2Key.DOWN;
		if ((src & (G2Button.LEFT : Int)) != 0) mask |= G2Key.LEFT;
		if ((src & (G2Button.RIGHT : Int)) != 0) mask |= G2Key.RIGHT;
		if ((src & (G2Button.L : Int)) != 0) mask |= G2Key.L;
		if ((src & (G2Button.R : Int)) != 0) mask |= G2Key.R;
		if ((src & (G2Button.ZL : Int)) != 0) mask |= G2Key.ZL;
		if ((src & (G2Button.ZR : Int)) != 0) mask |= G2Key.ZR;
		if ((src & (G2Button.PLUS : Int)) != 0) mask |= G2Key.START;
		if ((src & (G2Button.MINUS : Int)) != 0) mask |= G2Key.SELECT;
		// Holding the finger counts as "held"; only the frame it goes down
		// counts as "pressed" so buttons activate on a click, not on hover.
		if (pressedOnly ? touchDown : touched) mask |= G2Key.TOUCH;
		if (!pressedOnly) {
			// The left stick also acts as the D-pad so games written for
			// UP/DOWN/LEFT/RIGHT (like the 3DS circle pad) work unchanged.
			if (leftStickX > 0.4) mask |= G2Key.CPAD_RIGHT | G2Key.RIGHT;
			if (leftStickX < -0.4) mask |= G2Key.CPAD_LEFT | G2Key.LEFT;
			if (leftStickY > 0.4) mask |= G2Key.CPAD_UP | G2Key.UP;
			if (leftStickY < -0.4) mask |= G2Key.CPAD_DOWN | G2Key.DOWN;
			if (rightStickX > 0.4) mask |= G2Key.CSTICK_RIGHT;
			if (rightStickX < -0.4) mask |= G2Key.CSTICK_LEFT;
			if (rightStickY > 0.4) mask |= G2Key.CSTICK_UP;
			if (rightStickY < -0.4) mask |= G2Key.CSTICK_DOWN;
		}
		return mask;
	}

	public static function keyHeld(key:Int):Bool
		return (keyMask(false) & key) != 0;

	public static function keyPressed(key:Int):Bool
		return (keyMask(true) & key) != 0;

	public static function keyReleased(key:Int):Bool
		return (released & key) != 0;
}

/**
   3DS-style key constants, kept for citro-compatible code.
   Values are independent bit flags.
**/
class G2Key {
	public static inline var A:Int = 0x00000001;
	public static inline var B:Int = 0x00000002;
	public static inline var SELECT:Int = 0x00000004;
	public static inline var START:Int = 0x00000008;
	public static inline var DRIGHT:Int = 0x00000010;
	public static inline var DLEFT:Int = 0x00000020;
	public static inline var DUP:Int = 0x00000040;
	public static inline var DDOWN:Int = 0x00000080;
	public static inline var R:Int = 0x00000100;
	public static inline var L:Int = 0x00000200;
	public static inline var X:Int = 0x00000400;
	public static inline var Y:Int = 0x00000800;
	public static inline var ZL:Int = 0x00001000;
	public static inline var ZR:Int = 0x00002000;
	public static inline var TOUCH:Int = 0x00004000;
	public static inline var CSTICK_RIGHT:Int = 0x00008000;
	public static inline var CSTICK_LEFT:Int = 0x00010000;
	public static inline var CSTICK_UP:Int = 0x00020000;
	public static inline var CSTICK_DOWN:Int = 0x00040000;
	public static inline var CPAD_RIGHT:Int = 0x00080000;
	public static inline var CPAD_LEFT:Int = 0x00100000;
	public static inline var CPAD_UP:Int = 0x00200000;
	public static inline var CPAD_DOWN:Int = 0x00400000;
	public static inline var UP:Int = DUP;
	public static inline var DOWN:Int = DDOWN;
	public static inline var LEFT:Int = DLEFT;
	public static inline var RIGHT:Int = DRIGHT;
}
