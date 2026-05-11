// flute_processing.pde  ── メインスケッチ
//
// 動作概要:
//   1. Arduinoからシリアルでノートデータ(<MIDI>,<duration>)を受信
//   2. フルートの倍音構造(8倍音)でMinimを使って音声合成
//   3. 楽器ごとのADSRエンベロープを適用して演奏
//   4. 合成音声バッファにFFTを実行してスペクトルアナライザを表示
//
// 必要ライブラリ: Minim (Processing Library Manager でインストール)
// シリアルポート: PORT_NAME を環境に合わせて変更してください
//
// キー操作:
//   [SPACE] 演奏の一時停止 / 再開
//   [R]     発音停止
//   [S]     プログラム終了
//   [任意]  起動後シリアル経由でArduinoにstart信号を送信

import ddf.minim.*;
import ddf.minim.ugens.*;
import ddf.minim.analysis.*;
import processing.serial.*;

// ─── グローバル定数 ───────────────────────────────────────────
final int   NUM_BANDS   = 16;
final int   BAUD_RATE   = 115200;
final int   BUFFER_SIZE = 1024;
final int   BPM         = 120;
final float MIN_DB      = -60.0;
final float MAX_DB      =  40.0;

// シリアルポート名: 環境に合わせて変更 (例: "COM3", "/dev/tty.usbmodem*")
// "" にすると Serial.list()[0] を自動選択する
final String PORT_NAME = "";

// ─── グローバル変数 ───────────────────────────────────────────
Minim            minim;
AudioOutput      out;
NoteReceiver     noteReceiver;
InstrumentPlayer instrPlayer;
FFTProcessor     fftProcessor;
PeakHolder       peakHolder;
SpectrumRenderer specRenderer;

NotePacket currentNote  = null;
boolean    isPlaying    = true;
String     statusMsg    = "Waiting for Arduino...";

// ─── setup() ─────────────────────────────────────────────────
void setup() {
  size(1200, 600);
  background(30);
  textFont(createFont("SansSerif", 12));

  // Minim初期化
  minim = new Minim(this);
  out   = minim.getLineOut(Minim.MONO, BUFFER_SIZE);

  // シリアルポートを開く
  String[] ports = Serial.list();
  println("[setup] 利用可能なシリアルポート:");
  printArray(ports);

  String portName = PORT_NAME;
  if (portName.length() == 0 && ports.length > 0) {
    portName = ports[0];
  }

  if (portName.length() > 0) {
    noteReceiver = new NoteReceiver(this, portName, BAUD_RATE);
    println("[setup] 接続ポート: " + portName);
  } else {
    println("[setup] シリアルポートが見つかりません。PORT_NAMEを設定してください。");
  }

  // 音声合成・FFT・描画クラスを初期化
  instrPlayer  = new InstrumentPlayer(minim, out, BPM);
  fftProcessor = new FFTProcessor(out, NUM_BANDS);
  peakHolder   = new PeakHolder(NUM_BANDS);
  specRenderer = new SpectrumRenderer(80, 90, 1080, 420, NUM_BANDS);
}

// ─── draw() ──────────────────────────────────────────────────
void draw() {
  background(30);

  // タイマ・FFT更新
  instrPlayer.update();
  fftProcessor.compute();
  peakHolder.update(fftProcessor.getBandValues());

  // ─ ステータス行 ─
  fill(255);
  textSize(15);
  textAlign(LEFT, BASELINE);
  text("FFT Spectrum Analyzer  ---  Flute System", 80, 32);

  fill(170);
  textSize(11);
  String noteStr = "---";
  if (currentNote != null && !currentNote.isRest()) {
    noteStr = "MIDI " + currentNote.midiNote
            + "  (" + nf(currentNote.toFrequency(), 1, 1) + " Hz)";
  }
  text("Instrument: Flute   BPM: " + BPM + "   Note: " + noteStr
       + "   " + (isPlaying ? "[PLAYING]" : "[PAUSED]"),
       80, 52);

  // ─ Y軸ラベル ─
  specRenderer.drawVerticalAxis();

  // ─ スペクトルバー ─
  specRenderer.drawSpectrum(fftProcessor.getBandValues(), peakHolder.getPeakValues());

  // ─ X軸周波数ラベル ─
  float[] freqs = new float[NUM_BANDS];
  for (int i = 0; i < NUM_BANDS; i++) freqs[i] = fftProcessor.getBandFreq(i);
  specRenderer.drawFrequencyLabels(freqs);

  // ─ 操作ガイド ─
  fill(90);
  textSize(10);
  textAlign(LEFT, BASELINE);
  text("[SPACE] 再生/停止   [R] 発音停止   [S] 終了   " +
       "[任意キー] Arduino スタート信号送信",
       80, height - 12);
}

// ─── serialEvent() ───────────────────────────────────────────
// シリアルデータ受信コールバック (bufferUntil('\n') で行単位に呼ばれる)
void serialEvent(Serial p) {
  if (noteReceiver == null) return;
  String line = p.readStringUntil('\n');
  if (line == null) return;

  NotePacket note = noteReceiver.parse(line);
  if (note == null) return;

  currentNote = note;
  if (isPlaying) {
    instrPlayer.playNote(note);
    statusMsg = "Playing: MIDI " + note.midiNote + "  dur=" + note.duration;
  }
}

// ─── keyPressed() ────────────────────────────────────────────
void keyPressed() {
  if (key == ' ') {
    isPlaying = !isPlaying;
    if (!isPlaying) instrPlayer.stopNote();
  } else if (key == 'r' || key == 'R') {
    instrPlayer.stopNote();
    peakHolder.reset();
  } else if (key == 's' || key == 'S') {
    instrPlayer.stopNote();
    delay(100);
    minim.stop();
    exit();
  } else {
    // 任意キー → Arduinoにスタート信号を送信
    if (noteReceiver != null && noteReceiver.port != null) {
      noteReceiver.port.write('S');
      println("[keyPressed] Arduino へスタート信号を送信しました");
    }
  }
}

// ─── stop() ──────────────────────────────────────────────────
void stop() {
  if (instrPlayer != null) instrPlayer.stopNote();
  if (noteReceiver != null) noteReceiver.close();
  if (minim != null) minim.stop();
  super.stop();
}
