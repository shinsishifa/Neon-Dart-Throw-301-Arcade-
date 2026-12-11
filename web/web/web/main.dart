import 'dart:html';
import 'dart:math';

enum AimState { aimingX, aimingY, thrown }

class DartHit {
  final double x;
  final double y;
  final int points;
  DartHit(this.x, this.y, this.points);
}

void main() {
  final canvas = querySelector('#dartCanvas') as CanvasElement;
  final ctx = canvas.context2D;

  final scoreDisplay = querySelector('#scoreDisplay')!;
  final dartsDisplay = querySelector('#dartsDisplay')!;
  final bestDisplay = querySelector('#bestDisplay')!;
  final statusText = querySelector('#statusText')!;

  final startScreen = querySelector('#startScreen')!;
  final gameOverScreen = querySelector('#gameOverScreen')!;
  final overText = querySelector('#overText')!;
  final startBtn = querySelector('#startBtn')!;
  final restartBtn = querySelector('#restartBtn')!;

  final double centerX = canvas.width! / 2;
  final double centerY = canvas.height! / 2;
  final double boardRadius = 180.0;

  // Standard Dartboard sector order clockwise starting from top (20)
  const List<int> sectors = [
    20, 1, 18, 4, 13, 6, 10, 15, 2, 17,
    3, 19, 7, 16, 8, 11, 14, 9, 12, 5
  ];

  int currentScore = 301;
  int dartsThrown = 0;
  int? bestDarts = int.tryParse(window.localStorage['neonDart_best'] ?? '');

  if (bestDarts != null) {
    bestDisplay.text = '$bestDarts';
  }

  AimState aimState = AimState.aimingX;
  bool gameRunning = false;

  double aimX = centerX;
  double aimY = centerY;
  double dirX = 1;
  double dirY = 1;
  double speed = 4.2;

  List<DartHit> hits = [];

  int calculatePoints(double x, double y) {
    final dx = x - centerX;
    final dy = y - centerY;
    final dist = sqrt(dx * dx + dy * dy);

    if (dist > boardRadius) return 0; // Miss
    if (dist <= 12) return 50; // Double Bullseye
    if (dist <= 26) return 25; // Single Bullseye

    // Angle in radians from top (-pi/2), normalized [0, 2*pi)
    double angle = atan2(dy, dx) + pi / 2 + (pi / 20);
    if (angle < 0) angle += 2 * pi;
    if (angle >= 2 * pi) angle -= 2 * pi;

    final int sectorIndex = (angle / (2 * pi / 20)).floor() % 20;
    final int baseScore = sectors[sectorIndex];

    // Ring multipliers
    if (dist >= 100 && dist <= 116) return baseScore * 3; // Triple ring
    if (dist >= 164 && dist <= 180) return baseScore * 2; // Double ring

    return baseScore;
  }

  void resetGame() {
    currentScore = 301;
    dartsThrown = 0;
    hits.clear();
    aimState = AimState.aimingX;
    aimX = centerX;
    aimY = centerY;
    speed = 4.2;

    scoreDisplay.text = '$currentScore';
    dartsDisplay.text = '$dartsThrown';
    statusText.text = 'Click or Press SPACE to lock X-axis!';

    startScreen.classes.add('hidden');
    gameOverScreen.classes.add('hidden');
    gameRunning = true;
  }

  void handleAction() {
    if (!gameRunning) return;

    if (aimState == AimState.aimingX) {
      aimState = AimState.aimingY;
      statusText.text = 'Now lock Y-axis to throw!';
    } else if (aimState == AimState.aimingY) {
      dartsThrown++;
      dartsDisplay.text = '$dartsThrown';

      final int points = calculatePoints(aimX, aimY);
      hits.add(DartHit(aimX, aimY, points));

      if (currentScore - points < 0) {
        statusText.text = 'BUST! ($points pts too high) — Score stays $currentScore';
      } else if (currentScore - points == 0) {
        currentScore = 0;
        scoreDisplay.text = '0';
        gameRunning = false;

        if (bestDarts == null || dartsThrown < bestDarts!) {
          bestDarts = dartsThrown;
          window.localStorage['neonDart_best'] = '$bestDarts';
          bestDisplay.text = '$bestDarts';
        }

        overText.innerHtml = 'Checkout in <b>$dartsThrown</b> darts!';
        gameOverScreen.classes.remove('hidden');
        return;
      } else {
        currentScore -= points;
        scoreDisplay.text = '$currentScore';
        statusText.text = points == 0 ? 'MISSED BOARD! (0 pts)' : 'HIT! -$points pts';
      }

      // Reset crosshair for next throw
      aimState = AimState.aimingX;
      speed = min(7.5, 4.2 + (dartsThrown * 0.1));
    }
  }

  void drawBoard() {
    ctx.clearRect(0, 0, canvas.width!, canvas.height!);

    // Outer Glow Rim
    ctx.beginPath();
    ctx.arc(centerX, centerY, boardRadius + 18, 0, 2 * pi);
    ctx.fillStyle = '#070a18';
    ctx.fill();
    ctx.lineWidth = 2;
    ctx.strokeStyle = '#00f0ff';
    ctx.stroke();

    // Draw 20 Alternating Slices
    final double sliceAngle = (2 * pi) / 20;
    for (int i = 0; i < 20; i++) {
      final double startAngle = -pi / 2 - (sliceAngle / 2) + (i * sliceAngle);
      final double endAngle = startAngle + sliceAngle;

      // Main slice
      ctx.beginPath();
      ctx.moveTo(centerX, centerY);
      ctx.arc(centerX, centerY, boardRadius, startAngle, endAngle);
      ctx.closePath();
      ctx.fillStyle = i.isEven ? '#0d1326' : '#161c36';
      ctx.fill();
      ctx.strokeStyle = 'rgba(0, 240, 255, 0.25)';
      ctx.lineWidth = 1;
      ctx.stroke();

      // Double Ring (outer)
      ctx.beginPath();
      ctx.arc(centerX, centerY, 172, startAngle, endAngle);
      ctx.lineWidth = 16;
      ctx.strokeStyle = i.isEven ? 'rgba(255, 0, 85, 0.65)' : 'rgba(0, 240, 255, 0.55)';
      ctx.stroke();

      // Triple Ring (inner)
      ctx.beginPath();
      ctx.arc(centerX, centerY, 108, startAngle, endAngle);
      ctx.lineWidth = 16;
      ctx.strokeStyle = i.isEven ? 'rgba(255, 0, 85, 0.65)' : 'rgba(0, 240, 255, 0.55)';
      ctx.stroke();

      // Sector Numbers
      final double textAngle = startAngle + (sliceAngle / 2);
      final double textX = centerX + cos(textAngle) * (boardRadius + 9);
      final double textY = centerY + sin(textAngle) * (boardRadius + 9) + 4;

      ctx.fillStyle = '#00f0ff';
      ctx.font = 'bold 11px Segoe UI';
      ctx.textAlign = 'center';
      ctx.fillText('${sectors[i]}', textX, textY);
    }

    // Outer Bullseye (25)
    ctx.beginPath();
    ctx.arc(centerX, centerY, 26, 0, 2 * pi);
    ctx.fillStyle = '#00f0ff';
    ctx.fill();

    // Inner Bullseye (50)
    ctx.beginPath();
    ctx.arc(centerX, centerY, 12, 0, 2 * pi);
    ctx.fillStyle = '#ff0055';
    ctx.fill();

    // Draw Past Dart Hits
    for (final hit in hits) {
      ctx.beginPath();
      ctx.arc(hit.x, hit.y, 4, 0, 2 * pi);
      ctx.fillStyle = '#ffe600';
      ctx.shadowBlur = 8;
      ctx.shadowColor = '#ffe600';
      ctx.fill();
      ctx.shadowBlur = 0;
    }

    // Draw Moving Crosshairs
    if (gameRunning) {
      ctx.strokeStyle = '#00ff66';
      ctx.lineWidth = 2;
      ctx.shadowBlur = 10;
      ctx.shadowColor = '#00ff66';

      // Vertical Aim Line
      ctx.beginPath();
      ctx.moveTo(aimX, 15);
      ctx.lineTo(aimX, canvas.height! - 15);
      ctx.stroke();

      // Horizontal Aim Line (visible once X is locked)
      if (aimState == AimState.aimingY) {
        ctx.beginPath();
        ctx.moveTo(15, aimY);
        ctx.lineTo(canvas.width! - 15, aimY);
        ctx.stroke();
      }

      ctx.shadowBlur = 0;
    }
  }

  void loop(num _) {
    if (gameRunning) {
      if (aimState == AimState.aimingX) {
        aimX += speed * dirX;
        if (aimX >= centerX + boardRadius + 10 || aimX <= centerX - boardRadius - 10) {
          dirX *= -1;
        }
      } else if (aimState == AimState.aimingY) {
        aimY += speed * dirY;
        if (aimY >= centerY + boardRadius + 10 || aimY <= centerY - boardRadius - 10) {
          dirY *= -1;
        }
      }
    }

    drawBoard();
    window.requestAnimationFrame(loop);
  }

  // Event Listeners
  startBtn.onClick.listen((_) => resetGame());
  restartBtn.onClick.listen((_) => resetGame());
  canvas.onClick.listen((_) => handleAction());

  window.onKeyDown.listen((KeyboardEvent e) {
    if (e.code == 'Space') {
      e.preventDefault();
      handleAction();
    }
  });

  window.requestAnimationFrame(loop);
}