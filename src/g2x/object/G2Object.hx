package g2x.object;

import cpp.UInt16;
import g2x.G2;
import g2x.G2Color;
import g2x.G2Vector2D;
import g2x.state.G2State;

enum abstract G2Axes(Int) {
	var X;
	var Y;
	var XY;
}

typedef G2Acceleration = {
	var x:Float;
	var y:Float;
	var angle:Float;
}

/**
   Base drawable object - the Wii U port of `citro.object.CitroObject`.
**/
class G2Object {
	public var acceleration:G2Acceleration = {x: 0, y: 0, angle: 0};

	/** 0 = fully transparent, 1 = opaque. */
	public var alpha:Float = 1;

	public var angle:Float = 0;

	public var color:G2Color = 0xFFFFFFFF;

	public var height(default, null):Float = 0;

	public var width(default, null):Float = 0;

	@:noCompletion
	public var isDestroyed(default, null):Bool = false;

	public var exists:Bool = true;

	public var scale:G2Vector2D = new G2Vector2D();

	public var visible:Bool = true;

	public var x:Float = 0;

	public var y:Float = 0;

	public var index(get, set):UInt16;

	function get_index():UInt16 {
		if (G2.state != null) {
			final pos = G2.state.members.indexOf(this);
			if (pos != -1) return pos;
		}
		if (G2.substate != null)
			return G2.substate.members.indexOf(this);
		return -1;
	}

	function set_index(index:UInt16):UInt16 {
		var target:G2State = G2.state;
		if (target == null || !target.members.contains(this)) {
			if (G2.substate == null || !G2.substate.members.contains(this))
				return -1;
			target = G2.substate;
		}
		target.remove(this);
		target.insert(index, this);
		return index;
	}

	public function new() {}

	public function destroy():Void {
		isDestroyed = true;
		exists = false;
		acceleration = null;
		scale = null;
	}

	/** Updates (and for drawables, draws) this object. */
	public function update():Bool {
		if (isDestroyed) return false;
		if (acceleration == null)
			acceleration = {x: 0, y: 0, angle: 0};
		x += acceleration.x;
		y += acceleration.y;
		angle += acceleration.angle;
		return isOnScreen() || isDestroyed;
	}

	public function screenCenter(pos:G2Axes = XY):Void {
		final newW = width * scale.x;
		final newX = (G2.width - newW) / 2;
		final newY = (G2.height - height * scale.y) / 2;
		switch (pos) {
			case X: x = newX;
			case Y: y = newY;
			case XY: x = newX; y = newY;
		}
	}

	public function isOnScreen():Bool {
		if (!visible || alpha <= 0) return false;
		if (scale == null) return false;
		return x + (width * scale.x) > 0 &&
		       x < G2.width &&
		       y + (height * scale.y) > 0 &&
		       y < G2.height;
	}
}
