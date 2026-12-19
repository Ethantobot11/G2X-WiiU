package g2x.object;

import g2x.G2;
import g2x.math.G2Math;

/**
   Camera that moves the global G2 view. Create one, set x/y/zoom and call
   `apply()` (or `follow(target)` each frame).
**/
class G2Camera {
	public var x:Float = 0;
	public var y:Float = 0;
	public var zoom:Float = 1;
	public var minZoom:Float = 0.1;
	public var maxZoom:Float = 8;

	public function new(x:Float = 0, y:Float = 0) {
		this.x = x;
		this.y = y;
	}

	public function apply():Void {
		G2.cameraX = x;
		G2.cameraY = y;
		G2.cameraZoom = G2Math.clamp(zoom, minZoom, maxZoom);
	}

	/** Centers the camera on a target object (relative to its middle). */
	public function follow(target:G2Object, ?smooth:Float = 1):G2Camera {
		if (target == null) return this;
		final tx = target.x + target.width * target.scale.x / 2 - G2.width / (2 * zoom);
		final ty = target.y + target.height * target.scale.y / 2 - G2.height / (2 * zoom);
		if (smooth >= 1) {
			x = tx;
			y = ty;
		} else {
			x += (tx - x) * smooth;
			y += (ty - y) * smooth;
		}
		return this;
	}

	public function reset():Void {
		x = 0;
		y = 0;
		zoom = 1;
		G2.resetCamera();
	}
}
