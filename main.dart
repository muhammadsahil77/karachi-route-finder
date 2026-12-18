import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const KarachiRouteFinderApp());

class BusStop {
  final int order;
  final String name;
  final String? nameUr;
  BusStop({required this.order, required this.name, this.nameUr});
  factory BusStop.fromJson(Map<String, dynamic> json) => BusStop(
    order: (json['order'] as num?)?.toInt() ?? 0,
    name: (json['name'] ?? '').toString(),
    nameUr: json['name_ur']?.toString(),
  );
}

class BusRoute {
  final String number;
  final String start;
  final String end;
  final String? startUr;
  final String? endUr;
  final List<BusStop> stops;
  BusRoute({required this.number, required this.start, required this.end,
    this.startUr, this.endUr, required this.stops});
  factory BusRoute.fromJson(Map<String, dynamic> json) => BusRoute(
    number: (json['bus_number'] ?? json['route_id'] ?? '').toString(),
    start: (json['starting_point'] ?? '').toString(),
    end: (json['ending_point'] ?? '').toString(),
    startUr: json['starting_point_ur']?.toString(),
    endUr: json['ending_point_ur']?.toString(),
    stops: ((json['stops'] as List?) ?? [])
      .map((e) => BusStop.fromJson(Map<String, dynamic>.from(e))).toList(),
  );
}

class KarachiRouteFinderApp extends StatefulWidget {
  const KarachiRouteFinderApp({super.key});
  @override
  State<KarachiRouteFinderApp> createState() => _KarachiRouteFinderAppState();
}

class _KarachiRouteFinderAppState extends State<KarachiRouteFinderApp> {
  bool urdu = false;
  late Future<List<BusRoute>> routesFuture;

  @override
  void initState() { super.initState(); routesFuture = loadRoutes(); }

  Future<List<BusRoute>> loadRoutes() async {
    final raw = await rootBundle.loadString('assets/routes.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return (data['routes'] as List)
      .map((e) => BusRoute.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  String t(String en, String urText) => urdu ? urText : en;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Karachi Route Finder',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087F72)),
      useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF5F7F7)),
    home: FutureBuilder<List<BusRoute>>(
      future: routesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Scaffold(body: Center(child: Text('Could not load bus routes.')));
        }
        return HomeScreen(routes: snapshot.data!, urdu: urdu,
          onLanguageChanged: (value) => setState(() => urdu = value));
      },
    ),
  );
}

class HomeScreen extends StatefulWidget {
  final List<BusRoute> routes;
  final bool urdu;
  final ValueChanged<bool> onLanguageChanged;
  const HomeScreen({super.key, required this.routes, required this.urdu, required this.onLanguageChanged});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String query = '';
  String t(String en, String ur) => widget.urdu ? ur : en;

  @override
  Widget build(BuildContext context) {
    final filtered = widget.routes.where((r) =>
      r.number.toLowerCase().contains(query.toLowerCase()) ||
      r.start.toLowerCase().contains(query.toLowerCase()) ||
      r.end.toLowerCase().contains(query.toLowerCase()) ||
      r.stops.any((s) => s.name.toLowerCase().contains(query.toLowerCase()) || (s.nameUr ?? '').contains(query))
    ).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Karachi Route Finder', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [Padding(padding: const EdgeInsets.only(right: 12), child: SegmentedButton<bool>(
          segments: const [ButtonSegment(value: false, label: Text('EN')), ButtonSegment(value: true, label: Text('اردو'))],
          selected: {widget.urdu}, onSelectionChanged: (s) => widget.onLanguageChanged(s.first),
        ))]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF087F72), Color(0xFF075B55)]),
          borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('Find your bus route', 'اپنا بس روٹ تلاش کریں'), style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6), Text(t('Search by bus number, stop or destination', 'بس نمبر، اسٹاپ یا منزل سے تلاش کریں'), style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 16), TextField(onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(hintText: t('e.g. D-7 or Saddar', 'مثلاً D-7 یا صدر'), prefixIcon: const Icon(Icons.search),
                filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
          ])),
        const SizedBox(height: 22),
        Row(children: [Expanded(child: Text(t('Available bus routes', 'دستیاب بس روٹس'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold))),
          Text('${filtered.length} ${t('routes', 'روٹس')}', style: TextStyle(color: Colors.grey.shade600))]),
        const SizedBox(height: 10),
        if (filtered.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(t('No matching bus route found.', 'کوئی متعلقہ بس روٹ نہیں ملا۔'))),
        ...filtered.map((route) => Card(margin: const EdgeInsets.only(bottom: 12), elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
          child: InkWell(borderRadius: BorderRadius.circular(16), onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => RouteDetailScreen(route: route, urdu: widget.urdu))), child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
              Container(width: 58, height: 58, decoration: BoxDecoration(color: const Color(0xFFE0F2EF), borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.directions_bus, color: Color(0xFF087F72), size: 30)),
              const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(route.number, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4), Text('${route.start}  →  ${route.end}', maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade700)),
                const SizedBox(height: 5), Text('${route.stops.length} ${t('stops', 'اسٹاپس')}', style: const TextStyle(color: Color(0xFF087F72), fontWeight: FontWeight.w600)),
              ])), const Icon(Icons.chevron_right)]))))),
        const SizedBox(height: 18), Center(child: Text(t('More Karachi routes will be added soon.', 'مزید کراچی بس روٹس جلد شامل کیے جائیں گے۔'), style: TextStyle(color: Colors.grey.shade600, fontSize: 12))),
      ]),
    );
  }
}

class RouteDetailScreen extends StatelessWidget {
  final BusRoute route;
  final bool urdu;
  const RouteDetailScreen({super.key, required this.route, required this.urdu});
  String t(String en, String ur) => urdu ? ur : en;
  String stopName(BusStop stop) => (urdu && stop.nameUr != null && stop.nameUr!.isNotEmpty) ? stop.nameUr! : stop.name;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${t('Bus Route', 'بس روٹ')} ${route.number}')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Card(elevation: 0, child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(route.number, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF087F72))),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.trip_origin, color: Colors.green), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t('Starting point', 'آغاز'), style: const TextStyle(color: Colors.grey)), Text(urdu && route.startUr != null ? route.startUr! : route.start, style: const TextStyle(fontWeight: FontWeight.w600))]))]),
        const Padding(padding: EdgeInsets.only(left: 10), child: SizedBox(height: 22, child: VerticalDivider(width: 1))),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.location_on, color: Colors.red), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t('Ending point', 'آخری منزل'), style: const TextStyle(color: Colors.grey)), Text(urdu && route.endUr != null ? route.endUr! : route.end, style: const TextStyle(fontWeight: FontWeight.w600))]))]),
        const SizedBox(height: 14), Text('${route.stops.length} ${t('total stops', 'کل اسٹاپس')}', style: const TextStyle(color: Color(0xFF087F72), fontWeight: FontWeight.bold)),
      ]))),
      const SizedBox(height: 14), Text(t('All stops in order', 'تمام اسٹاپ ترتیب وار'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Card(elevation: 0, child: Column(children: route.stops.map((stop) => ListTile(
        dense: true, leading: CircleAvatar(radius: 15, backgroundColor: const Color(0xFFE0F2EF), child: Text('${stop.order}', style: const TextStyle(fontSize: 12, color: Color(0xFF087F72), fontWeight: FontWeight.bold))),
        title: Text(stopName(stop)), trailing: stop.order == 1 ? const Icon(Icons.trip_origin, color: Colors.green, size: 18) : stop.order == route.stops.length ? const Icon(Icons.flag, color: Colors.red, size: 18) : null,
      )).toList())),
      Padding(padding: const EdgeInsets.all(12), child: Text(t('Route information is based on the details provided. Please verify with the bus operator before travelling.', 'یہ روٹ فراہم کردہ معلومات پر مبنی ہے۔ سفر سے پہلے بس آپریٹر سے تصدیق کرلیں۔'), style: TextStyle(color: Colors.grey.shade600, fontSize: 12))),
    ]),
  );
}
