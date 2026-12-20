package haxe3ds.services;

import g2x.G2Input;
import g2x.G2Button;

typedef TouchPosition = {
	var px:Int;
	var py:Int;
}

typedef CirclePosition = {
	var x:Int;
	var y:Int;
}

/**
   3DS-style key constants, kept so citro code can be compiled unchanged.
**/
class HIDKey {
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

/**
   Wii U replacement for the 3DS HID module - maps the GamePad to the
   3DS button layout used by citro.
**/
class HID {
	static function heldMask():Int {
		var mask = 0;
		if (G2Input.isHeld(G2Button.A)) mask |= HIDKey.A;
		if (G2Input.isHeld(G2Button.B)) mask |= HIDKey.B;
		if (G2Input.isHeld(G2Button.X)) mask |= HIDKey.X;
		if (G2Input.isHeld(G2Button.Y)) mask |= HIDKey.Y;
		if (G2Input.isHeld(G2Button.UP)) mask |= HIDKey.UP;
		if (G2Input.isHeld(G2Button.DOWN)) mask |= HIDKey.DOWN;
		if (G2Input.isHeld(G2Button.LEFT)) mask |= HIDKey.LEFT;
		if (G2Input.isHeld(G2Button.RIGHT)) mask |= HIDKey.RIGHT;
		if (G2Input.isHeld(G2Button.L)) mask |= HIDKey.L;
		if (G2Input.isHeld(G2Button.R)) mask |= HIDKey.R;
		if (G2Input.isHeld(G2Button.ZL)) mask |= HIDKey.ZL;
		if (G2Input.isHeld(G2Button.ZR)) mask |= HIDKey.ZR;
		if (G2Input.isHeld(G2Button.PLUS)) mask |= HIDKey.START;
		if (G2Input.isHeld(G2Button.MINUS)) mask |= HIDKey.SELECT;
		if (G2Input.touched) mask |= HIDKey.TOUCH;

		if (G2Input.leftStickX > 0.4) mask |= HIDKey.CPAD_RIGHT;
		if (G2Input.leftStickX < -0.4) mask |= HIDKey.CPAD_LEFT;
		if (G2Input.leftStickY > 0.4) mask |= HIDKey.CPAD_UP;
		if (G2Input.leftStickY < -0.4) mask |= HIDKey.CPAD_DOWN;
		if (G2Input.rightStickX > 0.4) mask |= HIDKey.CSTICK_RIGHT;
		if (G2Input.rightStickX < -0.4) mask |= HIDKey.CSTICK_LEFT;
		if (G2Input.rightStickY > 0.4) mask |= HIDKey.CSTICK_UP;
		if (G2Input.rightStickY < -0.4) mask |= HIDKey.CSTICK_DOWN;
		return mask;
	}

	static function pressedMask():Int {
		var mask = 0;
		if (G2Input.isPressed(G2Button.A)) mask |= HIDKey.A;
		if (G2Input.isPressed(G2Button.B)) mask |= HIDKey.B;
		if (G2Input.isPressed(G2Button.X)) mask |= HIDKey.X;
		if (G2Input.isPressed(G2Button.Y)) mask |= HIDKey.Y;
		if (G2Input.isPressed(G2Button.UP)) mask |= HIDKey.UP;
		if (G2Input.isPressed(G2Button.DOWN)) mask |= HIDKey.DOWN;
		if (G2Input.isPressed(G2Button.LEFT)) mask |= HIDKey.LEFT;
		if (G2Input.isPressed(G2Button.RIGHT)) mask |= HIDKey.RIGHT;
		if (G2Input.isPressed(G2Button.L)) mask |= HIDKey.L;
		if (G2Input.isPressed(G2Button.R)) mask |= HIDKey.R;
		if (G2Input.isPressed(G2Button.ZL)) mask |= HIDKey.ZL;
		if (G2Input.isPressed(G2Button.ZR)) mask |= HIDKey.ZR;
		if (G2Input.isPressed(G2Button.PLUS)) mask |= HIDKey.START;
		if (G2Input.isPressed(G2Button.MINUS)) mask |= HIDKey.SELECT;
		if (G2Input.touched) mask |= HIDKey.TOUCH;
		return mask;
	}

	public static inline function keyHeld(key:Int):Bool
		return (heldMask() & key) != 0;

	public static inline function keyPressed(key:Int):Bool
		return (pressedMask() & key) != 0;

	public static inline function keyReleased(key:Int):Bool
		return (G2Input.released & key) != 0;

	public static var touch(get, never):TouchPosition;
	static function get_touch():TouchPosition
		return { px: G2Input.touchX, py: G2Input.touchY };

	public static var circlePad(get, never):CirclePosition;
	static function get_circlePad():CirclePosition
		return { x: Std.int(G2Input.leftStickX * 156), y: Std.int(G2Input.leftStickY * 156) };

	public static var cStick(get, never):CirclePosition;
	static function get_cStick():CirclePosition
		return { x: Std.int(G2Input.rightStickX * 156), y: Std.int(G2Input.rightStickY * 156) };
}
