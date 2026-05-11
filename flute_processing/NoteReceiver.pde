// NoteReceiver.pde
// シリアル受信・ノートデータ解析クラス
// フォーマット: "<MIDI>,<duration>\n"  例) "60,1.000"

class NoteReceiver {
  Serial port;

  NoteReceiver(PApplet app, String portName, int baud) {
    try {
      port = new Serial(app, portName, baud);
      port.bufferUntil('\n');
    } catch (Exception e) {
      println("[NoteReceiver] シリアルポートを開けませんでした: " + e.getMessage());
      println("  利用可能なポート: " + java.util.Arrays.toString(Serial.list()));
    }
  }

  // CSV行を解析してNotePacketを返す。解析失敗時はnull
  NotePacket parse(String line) {
    if (line == null) return null;
    line = trim(line);
    if (line.length() == 0) return null;

    String[] parts = split(line, ',');
    if (parts.length < 2) return null;

    try {
      int   midi = int(trim(parts[0]));
      float dur  = float(trim(parts[1]));
      if (dur <= 0) return null;
      return new NotePacket(midi, dur);
    } catch (Exception e) {
      return null;
    }
  }

  void close() {
    if (port != null) port.stop();
  }
}
