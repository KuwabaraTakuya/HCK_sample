// PeakHolder.pde
// 各バンドのピークdB値を保持し, 一定フレーム後にゆっくり下降させるクラス
// 設計書 クラス仕様: PeakHolder より

class PeakHolder {
  float[] peakValues;
  float[] peakHoldTimer;
  int     holdFrames  = 60;    // ピーク保持フレーム数 (約1秒@60fps)
  float   decayRate   = 0.08;  // 下降速度 (lerp係数)
  int     numBands;
  final float MIN_DB  = -60.0;

  PeakHolder(int numBands) {
    this.numBands = numBands;
    peakValues    = new float[numBands];
    peakHoldTimer = new float[numBands];
    reset();
  }

  // バンド値を元にピークとタイマーを更新する
  void update(float[] bandValues) {
    for (int i = 0; i < numBands; i++) {
      if (bandValues[i] > peakValues[i]) {
        peakValues[i]    = bandValues[i];
        peakHoldTimer[i] = holdFrames;
      } else if (peakHoldTimer[i] > 0) {
        peakHoldTimer[i]--;
      } else {
        // ゆっくり下降 (lerp)
        peakValues[i] = lerp(peakValues[i], MIN_DB, decayRate);
      }
    }
  }

  float[] getPeakValues() { return peakValues; }

  void reset() {
    for (int i = 0; i < numBands; i++) {
      peakValues[i]    = MIN_DB;
      peakHoldTimer[i] = 0;
    }
  }
}
