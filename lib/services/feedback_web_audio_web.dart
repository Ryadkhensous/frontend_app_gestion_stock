import 'dart:js_interop';

@JS('eval')
external void _evalJs(JSString script);

void playWebAudioBeep({required bool isError}) {
  final freq = isError ? 420 : 1760;
  final duration = isError ? 0.22 : 0.08;
  final type = isError ? 'sawtooth' : 'sine';
  final jsCode = '''
(function() {
  try {
    var AudioCtx = window.AudioContext || window.webkitAudioContext;
    if (!AudioCtx) return;
    if (!window._stockioAudioCtx) {
      window._stockioAudioCtx = new AudioCtx();
    }
    var ctx = window._stockioAudioCtx;
    if (ctx.state === 'suspended') {
      ctx.resume();
    }
    var osc = ctx.createOscillator();
    var gain = ctx.createGain();
    osc.type = '$type';
    osc.frequency.setValueAtTime($freq, ctx.currentTime);
    gain.gain.setValueAtTime(0.12, ctx.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + $duration);
    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start();
    osc.stop(ctx.currentTime + $duration);
  } catch(e) {}
})();
''';
  _evalJs(jsCode.toJS);
}
