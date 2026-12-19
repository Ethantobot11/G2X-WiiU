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

		touched = Input.touchPressed();
		if (touched) {
			// GamePad touch is in DRC (854x480) space - convert to logical space.
			touchX = Std.int(Input.touchX() * (G2.width / G2.DRC_WIDTH));
			touchY = Std.int(Input.touchY() * (G2.height / G2.DRC_HEIGHT));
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
}
