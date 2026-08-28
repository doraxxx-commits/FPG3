import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../core/game_engine.dart';

/// Offline snapshot całego świata gry.
///
/// V13 hardens persistence for beta use:
/// - zapis jest wykonywany najpierw do pliku tymczasowego,
/// - poprzedni poprawny zapis trafia do kopii .bak,
/// - uszkodzony zapis nie jest automatycznie uznawany za nowy stan,
/// - snapshot zawiera pełny terminarz, więc load nie zależy od bieżącego
///   sezonu wygenerowanego w konstruktorze.
class WorldSave {
  static const int schemaVersion = 13;
  static const String fileName = 'fpg_world_save.json';
  static const String backupFileName = 'fpg_world_save.json.bak';
  static const String tempFileName = 'fpg_world_save.json.tmp';

  static Future<Directory> _directory() => getApplicationDocumentsDirectory();

  static Future<File> _file() async {
    final dir = await _directory();
    return File('${dir.path}/$fileName');
  }

  static Future<File> _backupFile() async {
    final dir = await _directory();
    return File('${dir.path}/$backupFileName');
  }

  static Future<File> _tempFile() async {
    final dir = await _directory();
    return File('${dir.path}/$tempFileName');
  }

  static Future<bool> save(GameEngine engine) async {
    File? temp;
    try {
      final file = await _file();
      final backup = await _backupFile();
      temp = await _tempFile();

      final payload = <String, dynamic>{
        'schemaVersion': schemaVersion,
        'savedAt': DateTime.now().toUtc().toIso8601String(),
        'gameState': engine.state.toJson(),
        'players': engine.players.map((p) => p.toJson()).toList(),
        'clubs': engine.clubs.map((c) => c.toJson()).toList(),
        'worldEngine': engine.worldEngine.toJson(),
        'careerPlayer': engine.careerPlayer == null ? null : _careerJson(engine.careerPlayer!),
        'careerMatchSnapshot': engine.careerMatchSnapshot,
        'fixtures': engine.fixtures.map((f) => {
          'round': f.round,
          'homeClubId': f.homeClubId,
          'awayClubId': f.awayClubId,
          'year': f.year,
          'month': f.month,
          'day': f.day,
          'played': f.played,
          'homeGoals': f.homeGoals,
          'awayGoals': f.awayGoals,
          'resultSnapshot': f.resultSnapshot,
        }).toList(),
      };

      final encoded = jsonEncode(payload);
      // Flush before replacing the live file. If this fails, the old save is
      // left untouched and the caller receives false.
      await temp.writeAsString(encoded, flush: true);

      if (await file.exists()) {
        // Keep one known-good rollback point. Failure to create the backup is
        // not allowed to destroy the live save.
        await file.copy(backup.path);
      }

      if (await file.exists()) {
        await file.delete();
      }
      await temp.rename(file.path);
      temp = null;
      return true;
    } catch (_) {
      // Best effort cleanup; never report a successful save after an exception.
      try {
        if (temp != null && await temp.exists()) await temp.delete();
      } catch (_) {}
      return false;
    }
  }

  static Future<Map<String, dynamic>?> load() async {
    final primary = await _file();
    final backup = await _backupFile();

    final primaryMap = await _readValid(primary);
    if (primaryMap != null) return primaryMap;

    // A crash during replacement can leave the primary missing/corrupt. A
    // last-known-good backup is preferable to silently starting a new career.
    return _readValid(backup);
  }

  static Future<Map<String, dynamic>?> _readValid(File file) async {
    try {
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return null;
      final map = Map<String, dynamic>.from(decoded);
      final versionRaw = map['schemaVersion'];
      final version = versionRaw is num ? versionRaw.toInt() : 1;
      if (version > schemaVersion) return null;
      if (map['gameState'] is! Map) return null;
      if (map['fixtures'] != null && map['fixtures'] is! List) return null;
      return map;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> exists() async {
    final file = await _file();
    final backup = await _backupFile();
    return await file.exists() || await backup.exists();
  }

  static Map<String, dynamic> _careerJson(dynamic p) => {
    'id': p.id, 'firstName': p.firstName, 'lastName': p.lastName, 'nationality': p.nationality,
    'age': p.age, 'height': p.height, 'position': p.position.name, 'overall': p.overall,
    'potential': p.potential, 'pace': p.pace, 'shooting': p.shooting, 'passing': p.passing,
    'dribbling': p.dribbling, 'defending': p.defending, 'physical': p.physical, 'clubId': p.clubId,
    'shirtNumber': p.shirtNumber, 'fatigue': p.fatigue, 'fitness': p.fitness, 'form': p.form,
    'morale': p.morale, 'happiness': p.happiness,
    'fame': p.fame, 'reputation': p.reputation, 'fanSupport': p.fanSupport, 'mediaPressure': p.mediaPressure,
    'marketability': p.marketability, 'transferPull': p.transferPull,
    'sponsorInterest': p.sponsorInterest, 'sponsorTier': p.sponsorTier, 'sponsorIncome': p.sponsorIncome,
    'agentAttention': p.agentAttention, 'interviewInvites': p.interviewInvites, 'mediaAppearances': p.mediaAppearances,
    'shirtDemand': p.shirtDemand, 'coachPressure': p.coachPressure, 'fanMoments': p.fanMoments,
    'clubInterestLevel': p.clubInterestLevel, 'marketingValue': p.marketingValue, 'commercialEvents': p.commercialEvents,
    'managerRelationship': p.managerRelationship,
    'teamRelationship': p.teamRelationship, 'agentId': p.agentId, 'agentInfluence': p.agentInfluence,
    'transferRequest': p.transferRequest, 'internationalCaps': p.internationalCaps,
    'internationalGoals': p.internationalGoals, 'internationalAssists': p.internationalAssists,
    'nationalCallUps': p.nationalCallUps, 'lastNationalCallUpYear': p.lastNationalCallUpYear,
    'wageExpectation': p.wageExpectation, 'appearanceBonus': p.appearanceBonus, 'goalBonus': p.goalBonus,
    'assistBonus': p.assistBonus, 'trophyBonus': p.trophyBonus, 'releaseClause': p.releaseClause,
    'contractYearsRemaining': p.contractYearsRemaining, 'inMatchSquad': p.inMatchSquad,
    'isStarter': p.isStarter, 'isRegularStarter': p.isRegularStarter, 'squadStatus': p.squadStatus,
    'careerAppearances': p.careerAppearances, 'careerGoals': p.careerGoals, 'careerAssists': p.careerAssists,
    'matchStats': p.matchStats.toJson(),
  };
}
