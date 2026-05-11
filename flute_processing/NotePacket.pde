// NotePacket.pde
// Arduinoから受信したノートデータを格納するデータクラス

class NotePacket {
  int   midiNote;   // MIDIノート番号 (0 = 休符)
  float duration;   // 音符長 (拍数, 4分音符=1.0)

  NotePacket(int midi, float dur) {
    midiNote = midi;
    duration = dur;
  }

  // MIDIノート番号 → 周波数 (Hz)
  // f = 440 * 2^((note - 69) / 12)
  float toFrequency() {
    if (midiNote <= 0) return 0;
    return 440.0 * pow(2.0, (midiNote - 69) / 12.0);
  }

  boolean isRest() {
    return midiNote <= 0;
  }
}
