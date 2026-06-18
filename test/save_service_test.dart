import 'package:flutter_test/flutter_test.dart';
import 'package:fusion_stack/src/game_state.dart';
import 'package:fusion_stack/src/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('round-trips game state', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final service = SaveService(prefs);

    final state = GameState();
    state.startRun();
    state.coins = 99;
    state.upgradeLevels['coin_bonus'] = 2;

    await service.save(state);
    final loaded = await service.load();

    expect(loaded.coins, 99);
    expect(loaded.upgradeLevel('coin_bonus'), 2);
    expect(loaded.board.hasActivePiece, isTrue);
  });
}
