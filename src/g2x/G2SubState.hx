package g2x;

//import CrashHandler;
import g2x.G2Color;
import g2x.G2Object;
import g2x.G2Sprite;

/**
 * Subclass for G2State but instead creates another instance of this state.
 */
class G2SubState extends G2State {
	/**
	 * Handler for opening new substates.
	 * @param color Color to use as it's substate (or pause), leave empty for invisible.
	 */
	public function new(color:G2Color = 0x0) {
		super();

		// Cover both logical screens (TV and GamePad share the same logical size).
		for (i in 0...2) {
			var col:G2Sprite = new G2Sprite();
			col.makeGraphic(G2.WIDTH, G2.HEIGHT, color);
			col.bottom = i == 1;
			add(col);
		}
	}

	override function destroy() {
		super.destroy();
	}

	/**
	 * Forcefully closes this substate and goes back to the current state.
	 */
	public function close() {
		destroy();
		G2.substate = null;
	}

	override function openSubstate(substate:G2SubState) {
		return;
		super.openSubstate(substate);
	}

	override function add(member:G2Object) {
		super.add(member);
	}

	override function create() {
		super.create();
	}

	override function insert(index:Int, member:G2Object) {
		super.insert(index, member);
	}

	override function update(delta:Int) {
            super.update(delta);
	}
}
