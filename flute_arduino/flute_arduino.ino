// flute_arduino.ino
// 楽譜データをMIDIノート番号と音符長（拍数）でシリアル送信する
// フォーマット: <MIDI>,<duration>\n   例) 60,1.000
// 休符: MIDI=0

const int BPM = 120;

// カエルの歌 4小節 (MIDI番号, 0=休符)
const int TOTAL_NOTES = 17;
const int melody[TOTAL_NOTES] = {
  60, 62, 64, 65, 64, 62, 60,  0,
  64, 65, 67,  0,
  67, 65, 64, 62, 60
};
// 音符長 (4分音符=1.0, 2分音符=2.0, 全音符=4.0)
const float durations[TOTAL_NOTES] = {
  1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0,
  1.0, 1.0, 2.0, 2.0,
  1.0, 1.0, 1.0, 1.0, 4.0
};

const int START_BTN = 2;  // スタートボタン (INPUT_PULLUP)

int noteIndex = 0;
bool started = false;
unsigned long nextNoteTime = 0;

void setup() {
  Serial.begin(115200);
  pinMode(START_BTN, INPUT_PULLUP);
}

void loop() {
  if (!started) {
    // ボタン押下またはProcessingからの任意文字でスタート
    if (digitalRead(START_BTN) == LOW || Serial.available()) {
      while (Serial.available()) Serial.read();  // 受信バッファをクリア
      started = true;
      noteIndex = 0;
      nextNoteTime = millis() + 500;  // 500ms後に演奏開始
      delay(200);  // チャタリング防止
    }
    return;
  }

  if (noteIndex >= TOTAL_NOTES) {
    // 演奏終了 → リセット待ち
    started = false;
    return;
  }

  if (millis() >= nextNoteTime) {
    // ノートデータ送信: "<MIDI>,<duration>\n"
    Serial.print(melody[noteIndex]);
    Serial.print(",");
    Serial.println(durations[noteIndex], 3);

    // 次ノートの送信時刻を計算 (1拍 = 60000ms / BPM)
    unsigned long waitMs = (unsigned long)(durations[noteIndex] * 60000.0 / BPM);
    nextNoteTime = millis() + waitMs;
    noteIndex++;
  }
}
