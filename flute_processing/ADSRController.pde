// ADSRController.pde
// Minim ADSR UGenのラッパクラス
// sousinn.ino の updateADSR() の Processing版
//
// フルートパラメータ (設計書 Table: 楽器別ADSRエンベロープパラメータ より)
//   Attack : 30ms  (息の立ち上がり)
//   Decay  : 20ms
//   Sustain: 0.85  (maxAmpに対する比率)
//   Release: 80ms
//
// 出典: Roads (1996) The Computer Music Tutorial. MIT Press.
//       Luce & Clark (1965) JASA vol.38.

class ADSRController {
  ADSR  adsr;
  float attackSec;
  float decaySec;
  float sustainRatio;   // 0.0〜1.0 (maxAmpに対する比率)
  float releaseSec;
  float maxAmp;

  // maxAmp      : ピーク振幅
  // attackSec   : アタック時間(秒)
  // decaySec    : ディケイ時間(秒)
  // sustainRatio: サステインレベル比率(0〜1)
  // releaseSec  : リリース時間(秒)
  ADSRController(float maxAmp, float attackSec, float decaySec,
                 float sustainRatio, float releaseSec) {
    this.maxAmp       = maxAmp;
    this.attackSec    = attackSec;
    this.decaySec     = decaySec;
    this.sustainRatio = sustainRatio;
    this.releaseSec   = releaseSec;

    // Minim ADSR(maxAmplitude, attackTime, decayTime, sustainLevel, releaseTime)
    // sustainLevel は絶対値なので maxAmp * sustainRatio で計算
    adsr = new ADSR(maxAmp, attackSec, decaySec, maxAmp * sustainRatio, releaseSec);
  }

  // ATTACK 開始
  void noteOn() {
    adsr.noteOn();
  }

  // RELEASE 開始
  void noteOff() {
    adsr.noteOff();
  }

  // Minim ADSR オブジェクトを取得 (パッチ接続用)
  ADSR getADSR() {
    return adsr;
  }

  // 入力UGenをADSRの前段に接続 (src → adsr)
  void patchInput(UGen src) {
    src.patch(adsr);
  }
}
