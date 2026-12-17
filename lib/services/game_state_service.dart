
import 'package:flutter/foundation.dart';

import '../models/player_model.dart';
import '../models/summon_result_model.dart';
import 'save_service.dart';
import 'summon_service.dart';

class GameStateService extends ChangeNotifier {
  Player _player;

  final SaveService _saveService;
  final SummonService _summonService;

  GameStateService({
    required Player initialPlayer,
    SaveService? saveService,
    SummonService? summonService,
  })  : _player = initialPlayer,
        _saveService = saveService ?? SaveService(),
        _summonService = summonService ?? SummonService();

  Player get player => _player;

  Future<SummonResult> summon({
    required int quantity,
  }) async {
    final result = _summonService.summon(
      _player,
      quantity: quantity,
    );

    _player = result.updatedPlayer;

    notifyListeners();

    await _saveService.savePlayer(_player);

    return result;
  }

  Future<void> saveGame() async {
    await _saveService.savePlayer(_player);
  }
}
