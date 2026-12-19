package g2x;

/**
   Event/signal dispatcher - the Wii U equivalent of `citro.util.CitroSignal`.
**/
class G2Signal<T> {
	var listeners:Array<T->Void> = [];

	public function new() {}

	public function connect(listener:T->Void):T->Void {
		if (listener == null) return null;
		listeners.push(listener);
		return listener;
	}

	public function disconnect(listener:T->Void):Bool
		return listeners.remove(listener);

	public function emit(value:T):Void {
		for (listener in listeners)
			if (listener != null) listener(value);
	}

	public function clear():Void
		listeners.splice(0, listeners.length);

	public function count():Int
		return listeners.length;
}
