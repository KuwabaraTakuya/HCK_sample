// InstrumentPlayer.pde
// フルートの倍音合成・ADSRエンベロープ・タイマを統合して発音を管理するクラス
//
// フルートの倍音振幅比 (設計書 Table: フルートの倍音振幅比 より)
//   出典: Fletcher & Rossing (1998) The Physics of Musical Instruments. Springer.
//         Risset & Wessel (1999) The Psychology of Music. Academic Press.
//   h1=1.00, h2=0.70, h3=0.50, h4=0.30, h5=0.15, h6=0.08, h7=0.04, h8=0.02
//
// フルートADSRパラメータ (設計書 Table: 楽器別ADSRエンベロープパラメータ より)
//   Attack=30ms, Decay=20ms, Sustain=0.85, Release=80ms

class InstrumentPlayer {
  // ---- フルート倍音振幅比 ----
  final float[] FLUTE_HARMONICS = {1.00, 0.70, 0.50, 0.30, 0.15, 0.08, 0.04, 0.02};

  // ---- フルートADSRパラメータ ----
  final float FLUTE_MAX_AMP     = 0.70;  // ピーク振幅
  final float FLUTE_ATTACK      = 0.030; // 30ms
  final float FLUTE_DECAY       = 0.020; // 20ms
  final float FLUTE_SUSTAIN     = 0.85;  // サステイン比率
  final float FLUTE_RELEASE     = 0.080; // 80ms

  HarmonicSynthesizer synth;
  ADSRController      adsr;
  NoteScheduler       scheduler;

  InstrumentPlayer(Minim minim, AudioOutput out, float bpm) {
    synth     = new HarmonicSynthesizer(FLUTE_HARMONICS, out);
    adsr      = new ADSRController(FLUTE_MAX_AMP, FLUTE_ATTACK, FLUTE_DECAY,
                                   FLUTE_SUSTAIN, FLUTE_RELEASE);

    // シグナルチェーン: oscillators → Summer → ADSR → AudioOutput
    adsr.patchInput(synth.getOutput());   // summer.patch(adsr)
    adsr.getADSR().patch(out);            // adsr.patch(out)

    scheduler = new NoteScheduler(bpm);
  }

  // ノートを発音する
  void playNote(NotePacket note) {
    scheduler.cancel();

    if (note.isRest()) {
      // 休符: リリース開始
      adsr.noteOff();
      return;
    }

    // 周波数設定後にアタック開始
    synth.setFrequency(note.toFrequency());
    adsr.noteOn();
    scheduler.schedule(note.duration, adsr);
  }

  // 発音停止 (リリース開始)
  void stopNote() {
    adsr.noteOff();
    scheduler.cancel();
  }

  // 毎フレーム呼び出し (draw()内)
  void update() {
    scheduler.update();
  }
}
