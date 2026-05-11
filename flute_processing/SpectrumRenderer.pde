// SpectrumRenderer.pde
// 16バンドのスペクトルバー（ブロック積み上げ）・ピークライン・軸ラベルを描画するクラス
// 設計書 クラス仕様: SpectrumRenderer より

class SpectrumRenderer {
  int   graphX, graphY, graphWidth, graphHeight;
  int   numBands, numBlocks;
  float minDB    = -60.0;
  float maxDB    =  40.0;
  color barColor  = color(12, 164, 0, 210);
  color peakColor = color(255, 255, 0);

  SpectrumRenderer(int x, int y, int w, int h, int bands) {
    graphX      = x;
    graphY      = y;
    graphWidth  = w;
    graphHeight = h;
    numBands    = bands;
    numBlocks   = 20;
  }

  // スペクトルバーとピークラインを描画する
  void drawSpectrum(float[] bands, float[] peaks) {
    // グラフ背景
    fill(20, 20, 20);
    noStroke();
    rect(graphX, graphY, graphWidth, graphHeight);

    drawGrid();

    float barWidth    = (float)graphWidth  / numBands;
    float blockHeight = (float)graphHeight / numBlocks;

    for (int i = 0; i < numBands; i++) {
      drawBar(i, bands[i], peaks[i], barWidth, blockHeight);
    }
  }

  // 1バンドのブロックバーを描画する (内部使用)
  void drawBar(int i, float dbVal, float peakDb, float barWidth, float blockHeight) {
    float level     = map(dbVal,  minDB, maxDB, 0, numBlocks);
    float peakLevel = map(peakDb, minDB, maxDB, 0, numBlocks);
    int   blocks    = (int)level;

    float x = graphX + i * barWidth;

    // ブロック積み上げ (緑)
    fill(barColor);
    noStroke();
    for (int b = 0; b < blocks; b++) {
      float by = graphY + graphHeight - (b + 1) * blockHeight;
      rect(x + 2, by + 1, barWidth - 4, blockHeight - 2);
    }

    // ピークライン (黄)
    if (peakLevel > 0) {
      float py = graphY + graphHeight - peakLevel * blockHeight;
      stroke(peakColor);
      strokeWeight(2);
      line(x + 2, py, x + barWidth - 2, py);
    }

    // dB数値テキスト (バー上端)
    if (blocks > 0) {
      fill(220);
      noStroke();
      textSize(8);
      textAlign(CENTER, BOTTOM);
      float ty = graphY + graphHeight - level * blockHeight - 2;
      text(nf(dbVal, 1, 0), x + barWidth / 2, ty);
    }
  }

  // グリッド線を描画する (内部使用)
  void drawGrid() {
    stroke(60);
    strokeWeight(1);
    int gridLines = 5;
    for (int i = 1; i <= gridLines; i++) {
      float y = graphY + (float)graphHeight * i / (gridLines + 1);
      line(graphX, y, graphX + graphWidth, y);
    }
    stroke(90);
    noFill();
    rect(graphX, graphY, graphWidth, graphHeight);
  }

  // X軸の周波数ラベルを描画する
  void drawFrequencyLabels(float[] freqs) {
    fill(140);
    noStroke();
    textSize(8);
    float barWidth = (float)graphWidth / numBands;
    for (int i = 0; i < numBands; i++) {
      float x = graphX + i * barWidth + barWidth / 2;
      pushMatrix();
      translate(x, graphY + graphHeight + 10);
      rotate(radians(40));
      textAlign(LEFT, CENTER);
      text(nf(freqs[i], 1, 0) + "Hz", 0, 0);
      popMatrix();
    }
  }

  // Y軸のdBスケールとグリッドを描画する
  void drawVerticalAxis() {
    textSize(9);
    textAlign(RIGHT, CENTER);
    int numLabels = 6;
    for (int i = 0; i <= numLabels; i++) {
      float db = minDB + (maxDB - minDB) * i / numLabels;
      float y  = graphY + graphHeight - map(db, minDB, maxDB, 0, graphHeight);
      // グリッド線
      stroke(50);
      strokeWeight(1);
      line(graphX, y, graphX + graphWidth, y);
      // ラベル
      fill(140);
      noStroke();
      text(nf(db, 1, 0) + "dB", graphX - 5, y);
    }
  }
}
