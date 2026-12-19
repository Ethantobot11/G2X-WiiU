import g2x.G2;
import g2x.G2Color;
import g2x.G2Game;
import g2x.G2Input;
import g2x.G2Button;
import g2x.object.G2Sprite;
import g2x.object.G2Text;
import g2x.state.G2State;

class Main {
	static function main() {
		G2Game.start(new HelloState());
	}
}

class HelloState extends G2State {
	var box:G2Sprite;
	var title:G2Text;
	var hint:G2Text;
	var hue:Float = 0;

	override function create() {
		title = new G2Text(40, 40, "Hello Wii U from G2X!");
		title.textScale = 3;
		title.color = G2Color.WHITE;
		add(title);

		box = new G2Sprite(480, 300);
		box.makeGraphic(160, 120, G2Color.fromRGB(220, 50, 90));
		add(box);

		hint = new G2Text(40, 640, "Left stick: move  A: recolor  MINUS: quit");
		hint.textScale = 2;
		hint.color = G2Color.GRAY;
		add(hint);
	}

	override function update(delta:Int) {
		box.x += G2Input.leftStickX * 10;
		box.y -= G2Input.leftStickY * 10;

		if (G2Input.isHeld(G2Button.A)) {
			hue = (hue + delta * 0.2) % 360;
			box.color = G2Color.fromHSV(hue, 0.8, 0.9);
		}

		if (G2Input.isPressed(G2Button.MINUS))
			G2.exitGame();

		if (G2Input.touched) {
			box.x = G2Input.touchX - box.width / 2;
			box.y = G2Input.touchY - box.height / 2;
		}
	}
}
