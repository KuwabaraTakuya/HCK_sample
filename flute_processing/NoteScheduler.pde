// NoteScheduler.pde
// 指定時間後にnoteOff()を自動発火するタイマクラス
// draw()内でupdate()を毎フレーム呼び出す

class NoteScheduler {
  long             noteOffTime;   // noteOff を発火するmillis()値
  ADSRController   adsr;
  boolean          active;
  float            bpm;

  NoteScheduler(float bpm) {
    this.bpm = bpm;
    active   = false;
  }

  // durationBeats拍後にadsr.noteOff()を予約する
  // 実際には音符長の90%のタイミングでnoteOffし, Releaseで自然消音させる
  void schedule(float durationBeats, ADSRController adsr) {
    this.adsr = adsr;
    long durationMs  = (long)(durationBeats * 60000.0 / bpm);
    long noteOffDelay = (long)(durationMs * 0.9);
    noteOffTime = millis() + noteOffDelay;
    active = true;
  }

  // 毎フレーム呼び出し: 時刻に達したらnoteOff()を発火
  void update() {
    if (!active) return;
    if (millis() >= noteOffTime) {
      adsr.noteOff();
      active = false;
    }
  }

  void cancel() {
    active = false;
  }
}
