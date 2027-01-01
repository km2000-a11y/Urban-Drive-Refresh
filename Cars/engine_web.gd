class_name EngineWeb
extends RefCounted
## Plays engine loops in a browser. Godot repeats a sound there by starting it again when it
## ends, which leaves a gap every second, so the loops are handed to the browser, which can
## repeat them without one. engine_audio.gd sends each car's levels once a frame.

const SCRIPT := """
(function () {
	if (window.udEngines) return;
	var ctx = new (window.AudioContext || window.webkitAudioContext)(), cars = {}, sounds = {};
	document.addEventListener('visibilitychange', function () { if (document.hidden) ctx.suspend(); else ctx.resume(); });
	var STEP = [0.75, -0.75, 2.5, -2.5, 4.5, -4.5, 7, -7], TABLE = [];
	for (var s = 0; s < 16; s++) TABLE.push(STEP.map(function (q) {
		var v = Math.round(Math.pow(s + 1, 2.75)) * q;
		return v < 0 ? -Math.round(-v) : Math.round(v);
	}));
	// The sounds are stored as QOA (qoaformat.org), one channel.
	function decode(text) {
		var raw = atob(text), bytes = new Uint8Array(raw.length);
		for (var i = 0; i < raw.length; i++) bytes[i] = raw.charCodeAt(i);
		var d = new DataView(bytes.buffer), total = d.getUint32(4), at = 8, done = 0;
		var buffer = ctx.createBuffer(1, total, d.getUint32(8) & 0xffffff), out = buffer.getChannelData(0);
		var h = [0, 0, 0, 0], w = [0, 0, 0, 0];
		while (done < total) {
			var count = d.getUint16(at + 4);
			if (!count) break;
			at += 8;
			for (i = 0; i < 4; i++) { h[i] = d.getInt16(at + i * 2); w[i] = d.getInt16(at + 8 + i * 2); }
			at += 16;
			for (var n = 0; n < count; n += 20, at += 8) {
				var hi = d.getUint32(at), lo = d.getUint32(at + 4), table = TABLE[hi >>> 28];
				for (var k = 0; k < 20 && n + k < count; k++) {
					var bit = 57 - k * 3, code = bit >= 32 ? hi >>> (bit - 32) : bit > 29 ? (hi << (32 - bit)) | (lo >>> bit) : lo >>> bit;
					var r = table[code & 7];
					var v = Math.floor((w[0] * h[0] + w[1] * h[1] + w[2] * h[2] + w[3] * h[3]) / 8192) + r;
					v = v < -32768 ? -32768 : v > 32767 ? 32767 : v;
					var move = r >> 4;
					for (i = 0; i < 4; i++) w[i] += h[i] < 0 ? -move : move;
					h[0] = h[1]; h[1] = h[2]; h[2] = h[3]; h[3] = v;
					out[done++] = v / 32768;
				}
			}
		}
		return buffer;
	}
	window.udEngines = {
		context: ctx, cars: cars, sounds: sounds,
		knows: function (key) { return key in sounds; },
		store: function (key, text) { sounds[key] = decode(text); },
		add: function (id, keys) {
			var car = { out: ctx.createGain(), pan: ctx.createStereoPanner ? ctx.createStereoPanner() : null, loops: [] };
			car.out.gain.value = 0;
			if (car.pan) { car.out.connect(car.pan); car.pan.connect(ctx.destination); } else car.out.connect(ctx.destination);
			var start = ctx.currentTime + 0.05;
			keys.split(',').forEach(function (key) {
				var source = ctx.createBufferSource(), gain = ctx.createGain();
				source.buffer = sounds[key]; source.loop = true; gain.gain.value = 0;
				source.connect(gain); gain.connect(car.out); source.start(start);
				car.loops.push([source.playbackRate, gain.gain, source]);
			});
			cars[id] = car;
		},
		// level, pan, then speed and level of every loop
		levels: function (id, text) {
			var car = cars[id], v = text.split(','), now = ctx.currentTime;
			if (!car) return;
			car.out.gain.setTargetAtTime(+v[0], now, 0.02);
			if (car.pan) car.pan.pan.setTargetAtTime(+v[1], now, 0.03);
			car.loops.forEach(function (loop, i) {
				loop[0].setTargetAtTime(+v[2 + i * 2], now, 0.012);
				loop[1].setTargetAtTime(+v[3 + i * 2], now, 0.012);
			});
		},
		quiet: function (id) { if (cars[id]) cars[id].out.gain.setTargetAtTime(0, ctx.currentTime, 0.02); },
		remove: function (id) {
			var car = cars[id];
			if (!car) return;
			car.loops.forEach(function (loop) { loop[2].stop(); loop[2].disconnect(); });
			car.out.disconnect(); if (car.pan) car.pan.disconnect();
			delete cars[id];
			if (!Object.keys(cars).length) for (var key in sounds) delete sounds[key];
		}
	};
})();
"""

var _engines: JavaScriptObject
var _id := ""


func _init(id: int, keys: PackedStringArray, loops: Array[AudioStreamWAV]) -> void:
	JavaScriptBridge.eval(SCRIPT, true)
	_engines = JavaScriptBridge.get_interface("udEngines")
	_id = str(id)
	for i in keys.size():
		if not _engines.knows(keys[i]):
			_engines.store(keys[i], Marshalls.raw_to_base64(loops[i].data))
	_engines.add(_id, ",".join(keys))


func update(level: float, pan: float, loops: PackedFloat32Array) -> void:
	var text := PackedStringArray(["%.4f" % level, "%.3f" % pan])
	for v in loops:
		text.append("%.4f" % v)
	_engines.levels(_id, ",".join(text))


func quiet() -> void:
	_engines.quiet(_id)


func remove() -> void:
	_engines.remove(_id)
