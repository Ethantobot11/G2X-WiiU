package g2x.state;

import g2x.G2;

/**
   A state drawn on top of the current state (pause menu, dialog...).
**/
class G2SubState extends G2State {
	public function new() {
		super();
	}

	public function close():Void {
		destroy();
		if (G2.substate == this)
			G2.substate = null;
	}
}
