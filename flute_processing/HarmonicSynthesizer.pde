// HarmonicSynthesizer.pde
// 複数Oscilを管理し倍音合成出力(Summer)を提供するクラス
// sousinn.ino の generatePianoWave() の Processing版
//   s(t) = (1/norm) * Σ h_k * sin(2π * f0*k * t)

class HarmonicSynthesizer {
  Oscil[] oscillators;
  float[] harmonicAmps;
  int     numHarmonics;
  Summer  summer;
  float   normFactor;       // Σ h_k (正規化係数)
  float   currentBaseFreq;

  HarmonicSynthesizer(float[] amps, AudioOutput out) {
    harmonicAmps = amps;
    numHarmonics = amps.length;
    summer = new Summer();

    normFactor = 0;
    for (float h : harmonicAmps) normFactor += h;
    if (normFactor == 0) normFactor = 1;

    oscillators = new Oscil[numHarmonics];
    for (int k = 0; k < numHarmonics; k++) {
      float a = harmonicAmps[k] / normFactor;
      oscillators[k] = new Oscil(440.0 * (k + 1), a, Waves.SINE);
      oscillators[k].patch(summer);
    }
  }

  // 基音周波数を設定 (各倍音オシレータの周波数を f0*k に更新)
  void setFrequency(float baseFreq) {
    currentBaseFreq = baseFreq;
    for (int k = 0; k < numHarmonics; k++) {
      oscillators[k].setFrequency(baseFreq * (k + 1));
    }
  }

  // 全体振幅スケールを設定 (a_k = h_k * amp / norm)
  void setAmplitude(float amp) {
    for (int k = 0; k < numHarmonics; k++) {
      oscillators[k].setAmplitude(harmonicAmps[k] * amp / normFactor);
    }
  }

  // Summerを返す (ADSRControllerへパッチするために使用)
  Summer getOutput() {
    return summer;
  }

  // 緊急停止: 全オシレータ振幅を0に
  void silence() {
    for (Oscil osc : oscillators) {
      osc.setAmplitude(0);
    }
  }
}
