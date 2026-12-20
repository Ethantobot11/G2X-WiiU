package g2x;

import g2x.G2Object;
import g2x.G2Text;

class G2State {
    public static var fpsText:G2Text;
    public var members:Array<G2Object> = [];

    public function new() {};

    public function create() {
    };

    public function update(delta:Int) {
    };

    /**
     * Updates and draws every member (called by G2Game after update).
     */
    public function draw():Void {
        // Snapshot: members can be removed (or added) by update().
        for (member in members.copy()) {
            if (member == null) continue;
            if (member.isDestroyed) {
                members.remove(member);
                continue;
            }
            member.update();
        }
    }

    public function destroy() {
        for (member in members) {
            if (member != null) member.destroy();
        }
        members.splice(0, members.length);
    }

    function check(member:G2Object):Bool {
        if (member == null) return true;
        if (members.indexOf(member) > -1) return true;
        return false;
    }

    public function add(member:G2Object) {
        if (check(member)) return;
        final index:Int = members.indexOf(null);
        if (index != -1) {
            members[index] = member;
            return;
        }
        members.push(member);
    }

    public function insert(index:Int, member:G2Object) {
        if (check(member)) return;
        if (index < members.length && members[index] == null) {
            members[index] = member;
            return;
        }
        members.insert(index, member);
    }

    public function remove(member:G2Object, once:Bool = true) {
        while (members.remove(member) && once) {}
    }

    public function openSubstate(substate:G2SubState) {
        if (G2.substate != null) {
            return;
        }
        G2.substate = substate;
        substate.create();
    }
}
