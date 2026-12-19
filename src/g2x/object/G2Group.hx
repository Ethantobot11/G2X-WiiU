package g2x.object;

/**
   A group of objects that update/draw together.
**/
class G2Group extends G2Object {
	public var members(default, null):Array<G2Object> = [];

	public function new(x:Float = 0, y:Float = 0) {
		super();
		this.x = x;
		this.y = y;
	}

	public function add(member:G2Object):G2Object {
		if (member == null) return null;
		members.push(member);
		return member;
	}

	public function remove(member:G2Object):Bool
		return members.remove(member);

	public function clear():Void
		members.splice(0, members.length);

	override function update():Bool {
		if (isDestroyed) return false;
		for (member in members) {
			if (member == null) continue;
			if (member.isDestroyed) {
				members.remove(member);
				continue;
			}
			member.update();
		}
		return true;
	}

	override public function destroy():Void {
		for (member in members)
			if (member != null) member.destroy();
		members.splice(0, members.length);
		super.destroy();
	}
}
