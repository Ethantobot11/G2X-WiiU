package citro;

import citro.backend.CitroTimer;
import citro.backend.CitroTween;
import citro.state.CitroState;
import g2x.G2Game;

/**
 * Sets up citro on Wii U and runs the main loop.
 */
class CitroGame {
	@:noCompletion
	public static var _shouldQuit:Bool = false;

	static function renderState(state:CitroState) {
		for (member in state.members) {
			if (member == null) continue;
			if (member.isDestroyed) {
				state.members.remove(member);
				continue;
			}
			member.update();
		}
	}

	public static function start(state:CitroState) {
		if (state == null) {
			return;
		}

		(CitroG.state = state).create();

		G2Game.run(
			function(delta:Int) {
				CitroG.deltaTime = delta;
				CitroTween.update();
				CitroTimer.update();
				CitroG.sound.update();

				CitroG.state.update(delta);
				if (CitroG.substate != null) {
					CitroG.substate.update(delta);
				}
			},
			function() {
				renderState(CitroG.state);
				if (CitroG.substate != null) {
					renderState(CitroG.substate);
				}

				if (CitroG.globalOverlay != null && !CitroG.globalOverlay.isDestroyed)
					CitroG.globalOverlay.update();
				if (CitroG.globalOverlay2 != null && !CitroG.globalOverlay2.isDestroyed)
					CitroG.globalOverlay2.update();
			}
		);
	}
}
