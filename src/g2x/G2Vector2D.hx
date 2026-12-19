package g2x;

class G2Vector2D {
	public var x:Float = 1;
	public var y:Float = 1;

	public function new(x:Float = 1, y:Float = 1) {
		this.x = x;
		this.y = y;
	}

	public function set(x:Float, y:Float):Void {
		this.x = x;
		this.y = y;
	}

	public function copy():G2Vector2D
		return new G2Vector2D(x, y);

	public function toString():String
		return '($x, $y)';
}
