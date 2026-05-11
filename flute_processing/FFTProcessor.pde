// FFTProcessor.pde
// Processing内で合成した音声(AudioOutput)のバッファにFFTを実行し
// 16バンドのdB値を計算するクラス
//
// 設計書 2.3節 FFT処理 より
//   rms_i = sqrt( (1/K) * Σ|X[k]|^2 )
//   dB_i  = 20 * log10(rms_i)
// FFT入力はマイクではなく合成音声バッファ(out.mix)を使用する

class FFTProcessor {
  FFT          fft;
  AudioOutput  out;
  int          numBands;
  float[]      bandValues;
  final float  MIN_DB = -60.0;
  final float  MAX_DB =  40.0;

  FFTProcessor(AudioOutput out, int numBands) {
    this.out      = out;
    this.numBands = numBands;

    fft = new FFT(out.bufferSize(), out.sampleRate());
    fft.window(FFT.HAMMING);

    bandValues = new float[numBands];
    for (int i = 0; i < numBands; i++) bandValues[i] = MIN_DB;
  }

  // 合成音声バッファにFFTを実行しbandValues[]を更新する
  void compute() {
    fft.forward(out.mix);
    int binCount = fft.specSize();

    for (int i = 0; i < numBands; i++) {
      int lo = i * binCount / numBands;
      int hi = (i + 1) * binCount / numBands;
      if (hi <= lo) hi = lo + 1;

      float sumSq = 0;
      int   count = hi - lo;
      for (int k = lo; k < hi; k++) {
        float mag = fft.getBand(k);
        sumSq += mag * mag;
      }
      float rms = (count > 0) ? sqrt(sumSq / count) : 0;
      bandValues[i] = constrain(rmsToDb(rms), MIN_DB, MAX_DB);
    }
  }

  // RMS → dB変換 (rms=0の場合はMIN_DBを返す)
  float rmsToDb(float rms) {
    if (rms <= 0) return MIN_DB;
    return 20.0 * log(rms) / log(10.0);
  }

  float[] getBandValues() { return bandValues; }

  // バンドiの上限周波数 (Hz)
  float getBandFreq(int i) {
    return (float)(i + 1) * (out.sampleRate() / 2.0) / numBands;
  }
}
