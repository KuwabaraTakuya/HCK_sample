# Flute System — Arduino + Processing

ArduinoとProcessingを使ったフルート音声合成システムです。  
Arduinoが楽譜データをシリアル送信し、Processingがフルートの倍音構造で音声合成 + FFTスペクトラムアナライザを表示します。

## 構成

```
sample/
├── flute_arduino/
│   └── flute_arduino.ino   # 楽譜データをシリアル送信するArduinoスケッチ
└── flute_processing/
    ├── flute_processing.pde  # メインスケッチ（シリアル受信・描画）
    ├── NoteReceiver.pde      # シリアル受信・パース
    ├── NotePacket.pde        # ノートデータ構造
    ├── NoteScheduler.pde     # ノートスケジューリング
    ├── InstrumentPlayer.pde  # 楽器演奏制御
    ├── HarmonicSynthesizer.pde # フルート倍音合成
    ├── ADSRController.pde    # ADSRエンベロープ
    ├── FFTProcessor.pde      # FFT処理
    ├── PeakHolder.pde        # ピーク保持
    └── SpectrumRenderer.pde  # スペクトル描画
```

## 動作概要

1. ArduinoがMIDIノート番号と音符長をシリアルで送信 (`<MIDI>,<duration>\n`)
2. ProcessingがMinimライブラリを使いフルートの8倍音構造で音声合成
3. ADSRエンベロープを適用して演奏
4. 合成音声バッファにFFTを実行してスペクトラムアナライザを表示

## セットアップ

### 必要環境

- Arduino IDE
- Processing 4.x
- Processing ライブラリ: **Minim**（Processing Library Manager からインストール）

### Arduino

1. `flute_arduino/flute_arduino.ino` をArduinoに書き込む
2. ボード: Arduino Uno / Nano 等
3. シリアル通信: **115200 bps**

### Processing

1. `flute_processing/` ディレクトリをProcessingで開く
2. `flute_processing.pde` 内の `PORT_NAME` を使用するシリアルポートに変更  
   （空文字列にすると `Serial.list()[0]` を自動選択）
3. スケッチを実行

## キー操作

| キー | 動作 |
|------|------|
| `SPACE` | 演奏の一時停止 / 再開 |
| `R` | 発音停止 |
| `S` | プログラム終了 |
| 任意キー | Arduinoへスタート信号送信 |

## シリアルプロトコル

```
<MIDI番号>,<音符長>\n
例) 60,1.000   → C4 (261.63 Hz)、4分音符
    0,2.000    → 休符、2拍
```

- BPM: 120（Arduino / Processing ともに設定）
- 音符長: 4分音符 = 1.0、2分音符 = 2.0、全音符 = 4.0

## デモ曲

「カエルの歌」4小節（17ノート）
