package g2x.state;

import g2x.G2;
import g2x.object.G2Object;
import g2x.object.G2Text;

/**
   A game state (menu, gameplay, ...) - the Wii U port of `citro.state.CitroState`.
   A state owns a list of members that are updated and drawn each frame.
**/
class G2State {
	public static var fpsText:G2Text;

	public var members:Array<G2Object> = [];

	public function new() {}

	public function create():Void {}

	public function update(delta:Int):Void {}

	/** Updates and draws every member. Override for custom rendering. */
	public function draw():Void {
		for (member in members) {
			if (member == null) continue;
			if (member.isDestroyed) {
				members.remove(member);
				continue;
			}
			member.update();
		}
	}

	public function destroy():Void {
		for (member in members)
			if (member != null) member.destroy();
		members.splice(0, members.length);
	}

	function check(member:G2Object):Bool {
		if (member == null) return true;
		return members.indexOf(member) > -1;
	}

	public function add(member:G2Object):Void {
		if (check(member)) return;
		final index = members.indexOf(null);
		if (index != -1) {
			members[index] = member;
			return;
		}
		members.push(member);
	}

	public function insert(index:Int, member:G2Object):Void {
		if (check(member)) return;
		if (index < members.length && members[index] == null) {
			members[index] = member;
			return;
		}
		members.insert(index, member);
	}

	public function remove(member:G2Object, once:Bool = true):Void {
		while (members.remove(member) && once) {}
	}

	public function openSubstate(substate:G2SubState):Void {
		if (G2.substate != null) return;
		G2.substate = substate;
		substate.create();
	}
}
