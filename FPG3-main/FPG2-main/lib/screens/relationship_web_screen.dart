import 'package:flutter/material.dart';
import '../core/game_engine.dart';
import '../core/fpg_theme.dart';

class RelationshipWebScreen extends StatefulWidget {
  final GameEngine engine;
  const RelationshipWebScreen({super.key, required this.engine});
  @override State<RelationshipWebScreen> createState() => _RelationshipWebScreenState();
}

class _RelationshipWebScreenState extends State<RelationshipWebScreen> {
  GameEngine get engine => widget.engine;

  dynamic get player {
    final career = engine.careerPlayer;
    if (career == null) return null;
    return engine.players.where((p) => p.id == career.id).firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final p = player;
    if (p == null) return const Scaffold(body: Center(child: Text('Brak aktywnej kariery.')));
    final web = engine.worldEngine.relationshipWebEngine;
    final r = web.forPlayer(p);

    return Scaffold(
      backgroundColor: FPGTheme.bg,
      appBar: AppBar(title: const Text('RELACJE'), actions: [
        IconButton(
          tooltip: 'Odśwież',
          onPressed: () => setState(() {}),
          icon: const Icon(Icons.tune_rounded),
        ),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          _hero(p, r),
          const SizedBox(height: 16),
          const Text('TWOJA SIEĆ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.4, color: Colors.white70)),
          const SizedBox(height: 10),
          _relationCard('TRENER', Icons.sports_soccer, r.coach, 'Zaufanie, rola i decyzje szkoleniowca.'),
          _relationCard('KLUB', Icons.stadium_outlined, r.club, 'Zarząd, kontrakt i Twoja pozycja w klubie.'),
          _relationCard('AGENT', Icons.business_center_outlined, r.agent, 'Negocjacje, rynek i plan kariery.'),
          _relationCard('KIBICE', Icons.groups_outlined, r.fans, 'Wsparcie trybun i reputacja wśród fanów.'),
          _relationCard('MEDIA', Icons.newspaper_outlined, r.media, 'Narracja medialna i presja wokół zawodnika.'),
          const SizedBox(height: 16),
          Row(children: [
            const Expanded(child: Text('OSTATNIE ZMIANY', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.4, color: Colors.white70))),
            Text('${r.history.length} zapisów', style: const TextStyle(color: FPGTheme.muted, fontSize: 10, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 10),
          if (r.history.isEmpty)
            _emptyHistory()
          else
            ...r.history.reversed.take(10).map(_historyTile),
        ],
      ),
    );
  }

  Widget _hero(dynamic p, dynamic r) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF183B56), Color(0xFF24153D)]),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white10),
      boxShadow: const [BoxShadow(color: Color(0x331B9CFF), blurRadius: 26, offset: Offset(0, 8))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('RELATIONSHIP WEB', style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
      const SizedBox(height: 7),
      Text(p.fullName, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 4),
      const Text('Każda decyzja zostawia ślad w świecie.', style: TextStyle(color: Colors.white70)),
      const SizedBox(height: 16),
      Row(children: [
        _mini('TRENER', r.coach), _mini('KLUB', r.club), _mini('AGENT', r.agent),
      ]),
    ]),
  );

  Widget _mini(String label, int value) => Expanded(child: Container(
    margin: const EdgeInsets.only(right: 8),
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(color: Colors.white.withOpacity(.07), borderRadius: BorderRadius.circular(13)),
    child: Column(children: [Text('$value', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)), const SizedBox(height: 2), Text(label, style: const TextStyle(fontSize: 8, color: Colors.white60, fontWeight: FontWeight.w800))]),
  ));

  Widget _relationCard(String title, IconData icon, int value, String description) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(15),
    decoration: FPGDecor.glowCard(),
    child: Column(children: [
      Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0x221B9CFF), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: Colors.lightBlueAccent)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
          const SizedBox(height: 3),
          Text(description, style: const TextStyle(color: FPGTheme.muted, fontSize: 11)),
        ])),
        Text('$value', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
      ]),
      const SizedBox(height: 11),
      ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: value / 100, minHeight: 7, backgroundColor: Colors.white10)),
    ]),
  );

  Widget _historyTile(dynamic h) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      leading: Icon(h.delta >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded, color: h.delta >= 0 ? Colors.lightBlueAccent : Colors.redAccent),
      title: Text('${h.target.toUpperCase()}  ${h.delta > 0 ? '+' : ''}${h.delta}', style: const TextStyle(fontWeight: FontWeight.w900)),
      subtitle: Text(h.reason, style: const TextStyle(color: Colors.white60)),
    ),
  );

  Widget _emptyHistory() => Container(
    padding: const EdgeInsets.all(24),
    decoration: FPGDecor.glowCard(),
    child: const Column(children: [Icon(Icons.hub_outlined, size: 38, color: FPGTheme.muted), SizedBox(height: 10), Text('BRAK ZMIAN'), SizedBox(height: 5), Text('Podejmuj decyzje i obserwuj, jak świat reaguje.', textAlign: TextAlign.center, style: TextStyle(color: FPGTheme.muted))]),
  );
}

extension _FirstOrNull<T> on Iterable<T> { T? get firstOrNull => isEmpty ? null : first; }
