package g2x;

import g2x.G2;
import g2x.G2Object;

class G2Group extends G2Object
{
    public var members:Array<G2Object>;
    public var length(get, never):Int;

    public function new(MaxSize:Int = 0) 
    {
        super();
        members = [];
        if (MaxSize > 0) {
            for (i in 0...MaxSize) {
                members.push(new G2Object());
                members[i].exists = false;
            }
        }
    }

    public function add(Object:G2Object):G2Object 
    {
        if (members.indexOf(Object) == -1) {
            members.push(Object);
        }
        Object.exists = true;
        return Object;
    }

    public function remove(Object:G2Object, Splice:Bool = false):G2Object 
    {
        Object.exists = false;
        if (Splice) {
            members.remove(Object);
        }
        return Object;
        }

    public function recycle(ObjectClass:Class<G2Object>):G2Object 
    {
        for (member in members) {
            if (!member.exists) {
                member.exists = true;
                return member;
            }
        }
        var newObj = Type.createInstance(ObjectClass, []);
        return add(newObj);
    }

    public function forEach(Action:G2Object->Void, Recurse:Bool = false):Void 
    {
        for (member in members) {
            if (member.exists) Action(member);
        }
    }

    public function countAlive():Int 
    {
        var count = 0;
        for (member in members) if (member.exists) count++;
        return count;
    }

    override public function update():Bool 
    {
        for (member in members) {
            if (member.exists && !member.isDestroyed) {
                member.update();
            }
        }
        return super.update();
    }

    inline function get_length():Int return members.length;
}
