package g2x;

import wiiu.Input;
import wiiu.ProcUI;
import wiiu.Time;

/**
   Runs the game: sets up G2, input and (for non-SDL builds) ProcUI, then
   loops until the app exits.

   When SDL is used, SDL's Wii U video driver already owns WHB/ProcUI - the
   loop just polls SDL events instead of touching ProcUI again.
**/
class G2Game {
	public static var shouldQuit:Bool = false;

	/** citro-compatible alias for `shouldQuit`. */
	public static var _shouldQuit(get, set):Bool;
	static function get__shouldQuit():Bool return shouldQuit;
	static function set__shouldQuit(value:Bool):Bool return shouldQuit = value;

	/** Boots the framework and runs the given state until the app exits. */
	public static function start(initial:G2State):Void {
		if (initial == null) return;
		if (!G2.init()) return;

		if (G2.showBootScreen) G2.drawBootScreen();
		G2.bootLog("G2Game.start: creating state " + Type.getClassName(Type.getClass(initial)));
		(G2.state = initial).create();
		G2.bootLog("G2Game.start: state created");
		if (G2.showBootScreen) G2.drawBootScreen(["state created - starting loop"]);

		run(
			function(delta) {
				if (G2.state != null) G2.state.update(delta);
				if (G2.substate != null) G2.substate.update(delta);
			},
			function() {
				if (G2.state != null) G2.state.draw();
				if (G2.substate != null) G2.substate.draw();
				if (G2.globalOverlay != null && !G2.globalOverlay.isDestroyed) G2.globalOverlay.update();
				if (G2.globalOverlay2 != null && !G2.globalOverlay2.isDestroyed) G2.globalOverlay2.update();
			}
		);
	}

	/**
	   Generic Wii U main loop: calls `update(delta)` and `draw()` every frame
	   until `shouldQuit` is set or the system asks the app to exit.
	**/
	public static function run(?update:Int->Void, ?draw:Void->Void):Void {
		if (!G2.init()) return;

		#if !sdl
		G2.bootLog("G2Game.run: ProcUIInit");
		ProcUI.init();
		#end
		G2.bootLog("G2Game.run: Input init");
		Input.init();
		G2.bootLog("G2Game.run: loop start");

		var last = Time.millis();
		var fpsTime = 0.0;
		var fpsFrames = 0;
		#if !sdl
		var lastStatus = -1;
		#end

		while (true) {
			#if sdl
			// SDL's Wii U backend processes WHB/ProcUI itself and posts SDL_QUIT.
			if (sdl.SDLUtil.pollQuit()) break;
			#else
			final status = ProcUI.processMessages(true);
			if (status != lastStatus) {
				G2.bootLog("ProcUI status " + status);
				lastStatus = status;
			}
			if (status == ProcUI.STATUS_EXITING) break;
			if (status == ProcUI.STATUS_RELEASE_FOREGROUND) {
				ProcUI.drawDoneRelease();
				continue;
			}
			if (status != ProcUI.STATUS_IN_FOREGROUND) {
				Time.sleep(0.05);
				continue;
			}
			#end

			final now = Time.millis();
			var delta = Std.int(now - last);
			last = now;
			if (delta < 1) delta = 1;
			if (delta > 100) delta = 100;

			G2.deltaTime = delta;
			G2.elapsedTime += delta / 1000.0;

			Input.update();
			G2Input.update();
			G2Timer.update();
			G2Tween.update();
			if (G2.sound != null) G2.sound.update();

			if (update != null) update(delta);

			G2.beginFrame();
			if (draw != null) {
				// First pass: everything on the TV.
				G2.forceBottom = 0;
				draw();
				// Second pass: the same frame on the GamePad. Time is frozen
				// and input effects are suppressed so nothing updates twice.
				if (G2.hasDrc() && G2.drcEnabled) {
					G2.drcFrameCounter++;
					if (G2.drcSkipFrames == 0 || G2.drcFrameCounter % (G2.drcSkipFrames + 1) == 0) {
						final dt = G2.deltaTime;
						G2.deltaTime = 0;
						G2.mirrorPass = true;
						G2.forceBottom = 1;
						draw();
						G2.mirrorPass = false;
						G2.deltaTime = dt;
					}
				}
				G2.forceBottom = -1;
			}
			if (G2.inputDebug) G2.drawInputDebug();
			G2.endFrame();

			fpsFrames++;
			fpsTime += delta;
			if (fpsTime >= 500) {
				G2.measuredFps = fpsFrames * 1000.0 / fpsTime;
				fpsFrames = 0;
				fpsTime = 0;
			}

			if (shouldQuit) break;

			final target = G2.targetFps > 0 ? 1000.0 / G2.targetFps : 0;
			final spent = Time.millis() - now;
			if (target > 0 && spent < target)
				Time.sleep((target - spent) / 1000.0);
		}

		Input.shutdown();
		#if !sdl
		ProcUI.shutdown();
		#end
		G2.shutdown();
	}
}
