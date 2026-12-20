package g2x;

import cpp.UInt16;
import g2x.G2State;
import g2x.G2Color;

enum abstract G2Axes(Int) {
	var X;
	var Y;
	var XY;
}

typedef G2Acceleration = {
	/**
	 * The current X's acceleration.
	 */
	var x:Float;

	/**
	 * The current Y's acceleration.
	 */
	var y:Float;

	/**
	 * The current Angular's acceleration.
	 */
	var angle:Float;
}
class G2Object {
	/**
	 * A typedef for the Acceleration, containing 3 variables.
	 */
	public var acceleration:G2Acceleration = {x: 0, y: 0, angle: 0};

	/**
	 * Current Object's Transparency, 0 being transparent and 1 being Opaque. 
	 */
	public var alpha:Float = 1;

	/**
	 * Angular rotation for the current object in degrees.
	 */
	public var angle:Float = 0;

	/**
	 * Should the Object Render in the Bottom Screen Instead?
	 * 
	 * If this is `true`, then functions such as `G2.isTouching` will be compatible.
	 */
	public var bottom:Bool = false;

	/**
	 * Hex color in 0xAARRGGBB.
	 */
	public var color:G2Color = 0xFFFFFFFF;

	/**
	 * The current height for the current object.
	 */
	public var height(default, null):Float = 0;

	/**
	 * The current index of this object from the State / Substate, returns -1 if it's not added.
	 * 
	 * You can also set the Index too, by doing `this.index = number`, this removes and adds to another index.
	 */
	public var index(get, set):UInt16;

	function get_index():UInt16 {
		final pos = G2.state.members.indexOf(this);
		if (pos == -1 && G2.substate != null) {
			return G2.substate.members.indexOf(this);
		}

		return pos;
	}

	function set_index(index:UInt16):UInt16 {
		var state:G2State = G2.state;
		if (!G2.state.members.contains(this)) {
			if (G2.substate == null || !G2.substate.members.contains(this)) {
				return -1;
			}

			state = G2.substate;
		}

		state.remove(this);
		state.insert(index, this);
		return index;
	}

	/**
	 * Checker if this object is destroyed or not.
	 */
	@:noCompletion
	public var isDestroyed(default, null):Bool = false;

	/**
	 * Whether this object currently exists and should be updated/rendered.
	 */
	public var exists:Bool = true;

	/**
	 * Current scale for the current object.
	 */
	public var scale:G2Vector2D = new G2Vector2D();

	/**
	 * Whetever or not if this object is currently visible or not.
	 */
	public var visible:Bool = true;

	/**
	 * The current width for the current object.
	 */
	public var width(default, null):Float = 0;

	/**
	 * Current X (Horizontal) position for this object in the Top Left World Screen.
	 */
	public var x:Float = 0;

	/**
	 * Current Y (Vertical) position for this object in the Top Left World Screen.
	 */
	public var y:Float = 0;

	/**
	 * This should not be used, if you want a usable version use `G2Sprite` or `G2Text`
	 */
	public function new() {}

	/**
	 * Destroys the current object and frees up memory.
	 */
	public function destroy() {
		isDestroyed = true;
		exists = false;
		acceleration = null;
		scale = null;
	}

	/**
	 * Updates and renders this object.
	 * @return `false` if sprite can be rendered, true if cannot.
	 */
	public function update():Bool {
		if (isDestroyed) return false;

		G2.bottom = bottom;
		if (acceleration != null) {
			x += acceleration.x;
			y += acceleration.y;
			angle += acceleration.angle;
		}
		return isOnScreen() || isDestroyed;
	};

	/**
	 * Screen centers the current object.
	 * @param pos Current axes to use as, can be X, Y or XY.
	 */
	public function screenCenter(pos:G2Axes = XY) {
		final newW:Float = width * scale.x;
		final newX:Float = bottom ? (G2.BOTTOM_WIDTH - newW) / 2 : (G2.WIDTH - newW) / 2;
		final newY:Float = (G2.HEIGHT - (height * scale.y)) / 2;

		switch(pos) {
			case X:  x = newX;
			case Y:  y = newY;
			case XY: x = newX; y = newY;
		}
	}
	
	/**
	 * Checks if the current object is in the screen or not.
	 * @return true if currently visible in screen, false if not visible or not in screen, useful if you don't want it render offscreen to save CPU cycles.
	 */
	public function isOnScreen():Bool {
        if (!visible || alpha <= 0) return false; 
        if (scale == null) return false; 
        return x + (width * scale.x) > 0 &&
               x < (bottom ? G2.BOTTOM_WIDTH : G2.WIDTH) &&
               y + (height * scale.y) > 0 &&
               y < G2.HEIGHT;
    }
}
