import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'atlas_favorites.dart';
import 'histology.dart';
import 'deep_dive.dart';
import 'smart_study.dart';
import 'games_v2.dart';
import 'content_expansion.dart';
import 'release_center.dart';
import 'learning_path.dart';
import 'exam_pro.dart';

void main() => runApp(const HumanBodyApp());

class HumanBodyApp extends StatelessWidget {
  const HumanBodyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF5B4BCE), brightness: Brightness.light);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'edu_01',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFF7F7FC),
        cardTheme: CardThemeData(
          elevation: 0,
          color: const Color(0xFFFFFFFF),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleTextStyle: TextStyle(color: Color(0xFF191923), fontSize: 24, fontWeight: FontWeight.w900),
        ),
        navigationBarTheme: const NavigationBarThemeData(height: 72, elevation: 0, backgroundColor: Colors.white),
      ),
      home: const MainShell(),
    );
  }
}

class BodySystem {
  final String name, emoji, subtitle;
  final List<String> parts;
  const BodySystem(this.name, this.emoji, this.subtitle, this.parts);
}

const systems = <BodySystem>[
  BodySystem('Scheletrico','🦴','206 ossa · articolazioni · legamenti',['Cranio','Colonna vertebrale','Gabbia toracica','Bacino','Arti superiori','Arti inferiori']),
  BodySystem('Muscolare','💪','120+ muscoli e gruppi',['Deltoide','Bicipite','Tricipite','Pettorale','Retto addominale','Quadricipite','Ischiocrurali','Gastrocnemio']),
  BodySystem('Nervoso','🧠','SNC · SNP · nervi cranici e spinali',['Cervello','Cervelletto','Tronco encefalico','Midollo spinale','Nervi periferici']),
  BodySystem('Cardiovascolare','❤️','Cuore · arterie · vene · capillari',['Cuore','Aorta','Carotidi','Vene cave','Coronarie']),
  BodySystem('Respiratorio','🫁','Vie aeree · polmoni · alveoli',['Naso','Faringe','Laringe','Trachea','Bronchi','Polmoni','Alveoli']),
  BodySystem('Digerente','🍎','Digestione e assorbimento',['Bocca','Esofago','Stomaco','Fegato','Pancreas','Intestino tenue','Colon']),
  BodySystem('Urinario','💧','Reni · nefroni · vie urinarie',['Reni','Ureteri','Vescica','Uretra','Nefrone']),
  BodySystem('Immunitario','🛡️','Linfa · difesa · ematopoiesi',['Timo','Milza','Linfonodi','Midollo osseo']),
  BodySystem('Endocrino','⚗️','Ormoni e omeostasi',['Ipofisi','Tiroide','Paratiroidi','Surreni','Pancreas endocrino']),
  BodySystem('Tegumentario','🖐️','Cute e annessi',['Epidermide','Derma','Ipoderma','Peli','Unghie','Ghiandole']),
  BodySystem('Riproduttivo','🧬','Anatomia riproduttiva',['Utero','Ovaie','Tube uterine','Testicoli','Prostata']),
];

const advanced = <Map<String,String>>[
  {'e':'💀','t':'Suture craniche','s':'Coronale · sagittale · lambdoidea · squamosa'},
  {'e':'⭕','t':'Forami cranici','s':'Forame magno · canale ottico · ovale · rotondo · giugulare'},
  {'e':'🦴','t':'Colonna vertebrale','s':'C1 Atlante · C2 Epistrofeo · C3-C7 · T1-T12 · L1-L5 · sacro · coccige'},
  {'e':'✋','t':'Mano','s':'8 carpali · 5 metacarpali · 14 falangi · tunnel carpale'},
  {'e':'🦶','t':'Piede','s':'7 tarsali · 5 metatarsali · 14 falangi · fascia plantare'},
  {'e':'🧵','t':'Legamenti e fasce','s':'LCA · LCP · collaterali · ileofemorale · deltoideo · fascia toracolombare'},
  {'e':'🧠','t':'12 nervi cranici','s':'I olfattivo · II ottico · III oculomotore · IV trocleare · V trigemino · VI abducente · VII faciale · VIII vestibolococleare · IX glossofaringeo · X vago · XI accessorio · XII ipoglosso'},
  {'e':'⚡','t':'Plessi nervosi','s':'Cervicale · brachiale · lombare · sacrale'},
  {'e':'🔴','t':'Albero arterioso','s':'Aorta · carotidi · succlavie · viscerali · iliache · femorali'},
  {'e':'🔵','t':'Sistema venoso','s':'Cave · giugulari · succlavie · porta · femorali · safene'},
];

const physiology = <Map<String,String>>[
  {'e':'🩸','t':'Il viaggio del sangue','s':'Tessuti|Cuore destro|Polmoni|Cuore sinistro|Aorta'},
  {'e':'🌬️','t':'Il percorso dell’aria','s':'Naso|Faringe|Laringe|Trachea|Bronchi|Alveoli'},
  {'e':'🍎','t':'Il viaggio del cibo','s':'Bocca|Esofago|Stomaco|Duodeno|Intestino tenue|Colon'},
  {'e':'💧','t':'Come lavora il nefrone','s':'Glomerulo|Capsula di Bowman|Tubulo prossimale|Ansa di Henle|Tubulo distale|Dotto collettore'},
  {'e':'⚡','t':'Impulso nervoso','s':'Riposo|Soglia|Depolarizzazione|Ripolarizzazione|Iperpolarizzazione'},
  {'e':'🔗','t':'Trasmissione sinaptica','s':'Potenziale d’azione|Ingresso Ca²⁺|Vescicole|Fessura sinaptica|Recettori'},
  {'e':'💪','t':'Contrazione muscolare','s':'Motoneurone|ACh|Ca²⁺|Troponina|Actina e miosina|Accorciamento'},
  {'e':'❤️','t':'Ciclo cardiaco','s':'Riempimento|Sistole atriale|Contrazione isovolumetrica|Eiezione|Rilasciamento'},
  {'e':'⚗️','t':'Asse endocrino','s':'Ipotalamo|Ipofisi|Ormone trofico|Ghiandola bersaglio|Feedback negativo'},
];

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;
  final StudyProgressStore studyStore = StudyProgressStore();

  @override
  void initState() {
    super.initState();
    studyStore.addListener(_onStudyChange);
    studyStore.initialize();
  }

  void _onStudyChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    studyStore.removeListener(_onStudyChange);
    studyStore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      TodayPage(
        studyStore: studyStore,
        openStudy: () => setState(() => tab = 3),
        openAtlas: () => setState(() => tab = 2),
      ),
      LearnPage(studyStore: studyStore),
      AtlasPage(studyStore: studyStore),
      SmartStudyV2Page(store: studyStore),
      ProfilePage(answered: studyStore.totalAnswers, correct: studyStore.totalCorrect, studyStore: studyStore),
    ];
    return Scaffold(
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today_outlined), selectedIcon: Icon(Icons.today), label: 'Oggi'),
          NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school), label: 'Impara'),
          NavigationDestination(icon: Icon(Icons.accessibility_new_outlined), selectedIcon: Icon(Icons.accessibility_new), label: 'Atlante'),
          NavigationDestination(icon: Icon(Icons.psychology_outlined), selectedIcon: Icon(Icons.psychology), label: 'Studio'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profilo'),
        ],
      ),
    );
  }
}

class TodayPage extends StatelessWidget {
  final StudyProgressStore studyStore;
  final VoidCallback openStudy;
  final VoidCallback? openAtlas;
  const TodayPage({
    super.key,
    required this.studyStore,
    required this.openStudy,
    this.openAtlas,
  });

  // Entry-page palette only; the atlas, study and other routes stay unchanged.
  static const _paper = Color(0xFFF7F2E8);
  static const _ink = Color(0xFF173047);
  static const _rule = Color(0xFFD8CCB8);
  static const _soft = Color(0xFFECE4D5);

  void _explore(BuildContext context) {
    final callback = openAtlas;
    if (callback != null) {
      callback();
    } else {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => AtlasPage(studyStore: studyStore),
      ));
    }
  }

  void _quiz(BuildContext context) {
    if (!studyStore.initialized) return;
    final questions = studyQuestionBank.toList()..shuffle(Random());
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => StudyQuizSession(
        store: studyStore,
        questions: questions.take(10).toList(),
        title: 'Quiz rapido',
      ),
    ));
  }

  Widget _entryAction({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: const Color(0xFFFFFCF6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: _rule),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        minTileHeight: 64,
        enabled: onTap != null,
        leading: Icon(icon, color: onTap == null ? Colors.grey : _ink),
        title: Text(title, style: const TextStyle(
          color: _ink, fontWeight: FontWeight.w700,
        )),
        subtitle: subtitle == null ? null : Text(subtitle, style: const TextStyle(color: _ink)),
        trailing: const Icon(Icons.chevron_right, color: _ink),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final answered = studyStore.totalAnswers;
    final correct = studyStore.totalCorrect;
    final ready = studyStore.initialized;
    final completed = studyStore.todayCount >= studyStore.dailyGoal;
    final goalLabel = ready
        ? 'Obiettivo di oggi: ${studyStore.todayCount}/${studyStore.dailyGoal} risposte'
        : 'Caricamento dei progressi…';
    final acc = answered == 0 ? '—' : (correct * 100 ~/ answered).toString() + '%';
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _paper,
        foregroundColor: _ink,
        title: const Text('Oggi', style: TextStyle(
          color: _ink, fontWeight: FontWeight.w700,
        )),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF6),
              border: Border.all(color: _rule),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ATLANTE • STUDIO • RIPASSO', style: TextStyle(
                  color: _ink, fontSize: 11,
                  fontWeight: FontWeight.w700, letterSpacing: 1.3,
                )),
                const SizedBox(height: 10),
                const Text('Corpo Umano', style: TextStyle(
                  fontFamily: 'serif', color: _ink, fontSize: 37,
                  height: 1.1, fontWeight: FontWeight.w600,
                )),
                const SizedBox(height: 8),
                const Text('Esplora anatomia, tessuti e cellule.',
                  style: TextStyle(color: _ink, fontSize: 16, height: 1.35)),
                const SizedBox(height: 16),
                // Original abstract symbols, not an anatomical illustration
                // or an asserted microscope scale.
                const ExcludeSemantics(child: Row(children: [
                  Icon(Icons.accessibility_new, size: 44, color: _ink),
                  Expanded(child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    child: Divider(color: _rule),
                  )),
                  CircleAvatar(
                    radius: 25, backgroundColor: _soft,
                    child: Icon(Icons.biotech, size: 31, color: _ink),
                  ),
                ])),
                const SizedBox(height: 18),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => _explore(context),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('Esplora atlante'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _soft, border: Border.all(color: _rule),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Continua lo studio', style: TextStyle(
                color: _ink, fontSize: 20, fontWeight: FontWeight.w700,
              )),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: ready ? studyStore.dailyProgress : null,
                minHeight: 8,
                color: _ink,
                backgroundColor: Colors.white70,
                semanticsLabel: 'Progresso giornaliero',
                semanticsValue: ready ? '${(studyStore.dailyProgress * 100).round()}%' : null,
              ),
              const SizedBox(height: 8),
              Text(goalLabel, style: const TextStyle(color: _ink)),
              if (ready && completed)
                const Text('Obiettivo raggiunto!', style: TextStyle(
                  color: _ink, fontWeight: FontWeight.w700,
                )),
              const SizedBox(height: 6),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: _ink),
                onPressed: openStudy,
                child: const Text('Continua'),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          const Text('Ripassa', style: TextStyle(
            fontFamily: 'serif', color: _ink, fontSize: 24,
            fontWeight: FontWeight.w600,
          )),
          const SizedBox(height: 10),
          _entryAction(
            icon: Icons.quiz_outlined,
            title: 'Quiz',
            subtitle: '10 domande miste',
            onTap: ready ? () => _quiz(context) : null,
          ),
          const SizedBox(height: 8),
          _entryAction(
            icon: Icons.style_outlined,
            title: 'Flashcard',
            subtitle: 'Ripassa errori e domande non ancora viste',
            onTap: ready ? () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => SmartFlashcardsPage(store: studyStore),
            )) : null,
          ),
          const SizedBox(height: 18),
          const Text('Approfondisci', style: TextStyle(
            fontFamily: 'serif', color: _ink, fontSize: 24,
            fontWeight: FontWeight.w600,
          )),
          const SizedBox(height: 10),
          _entryAction(
            icon: Icons.favorite_border,
            title: 'Fisiologia interattiva',
            subtitle: '9 processi spiegati passo-passo',
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => const PhysiologyPage(),
            )),
          ),
          const SizedBox(height: 8),
          _entryAction(
            icon: Icons.extension_outlined,
            title: 'Anatomy Games',
            subtitle: 'Riconoscimento anatomico e sfide',
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => const GamesHubPage(),
            )),
          ),
          const SizedBox(height: 24),
          const Text('In numeri', style: TextStyle(
            fontFamily: 'serif', color: _ink, fontSize: 24,
            fontWeight: FontWeight.w600,
          )),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (value, label) in [
                (answered.toString(), 'Risposte'), (acc, 'Precisione'), ('206', 'Ossa'),
              ])
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFCF6),
                    border: Border.all(color: _rule),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('$value · $label', style: const TextStyle(
                    color: _ink, fontWeight: FontWeight.w600,
                  )),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class LearnPage extends StatelessWidget {
  final StudyProgressStore studyStore;
  const LearnPage({super.key,required this.studyStore});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Impara')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18,4,18,32),
        children: [
          FeatureCard(color:const Color(0xFFDDF3FF),emoji:'🫀',title:'Fisiologia interattiva',subtitle:'Cuore, respirazione, digestione, rene, neuroni e muscoli',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const PhysiologyPage()))),
          const SizedBox(height:10),
          FeatureCard(color:const Color(0xFFFFE5E4),emoji:'🎮',title:'Anatomy Games',subtitle:'Impara giocando con il database anatomico',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const GamesHubPage()))),
          const SizedBox(height:10),
          FeatureCard(color:const Color(0xFFE8F0FF),emoji:'🧬',title:'Anatomia avanzata',subtitle:'Cranio, colonna, mano, piede, legamenti, nervi e vasi',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AdvancedPage()))),
          const SizedBox(height:10),
          FeatureCard(color:const Color(0xFFE5F7F2),emoji:'🔬',title:'Istologia & cellule',subtitle:'Tessuti, cellule, organelli e percorsi corpo → organo → cellula',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const HistologyHubPage()))),
          const SizedBox(height:10),
          FeatureCard(color:const Color(0xFFF0E8FF),emoji:'🔎',title:'Deep Dive anatomico',subtitle:'Entra dentro cuore, cervello, polmoni, reni, fegato e altri organi',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const DeepDiveHubPage()))),
          const SizedBox(height:10),
          FeatureCard(color:const Color(0xFFFFF0DD),emoji:'📚',title:'Catalogo completo',subtitle:'Muscoli, articolazioni, legamenti, linfatico, riproduttivo e dentizione decidua',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ExpandedContentPage()))),
          const SizedBox(height:10),
          FeatureCard(
            color:const Color(0xFFE2F4F4),
            emoji:'🧭',
            title:'Learning Path',
            subtitle:'Percorso Base → Intermedio → Avanzato con prerequisiti e checkpoint',
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>LearningPathPage(
              studyStore:studyStore,
              openAtlasRegion:(region)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AtlasPage(studyStore:studyStore,initialRegion:region))),
            ))),
          ),
          const SizedBox(height:10),
          FeatureCard(color:const Color(0xFFE8E7FF),emoji:'🎓',title:'Exam & Study Pro',subtitle:'Esami 10/20/50/100, timer, storico, mastery ed Error Notebook',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ExamProPage(store:studyStore)))),
          const SizedBox(height:24),
          const Text('11 sistemi del corpo',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),
          const SizedBox(height:10),
          ...systems.map((s)=>Padding(
            padding: const EdgeInsets.only(bottom:8),
            child: Card(child:ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: Text(s.emoji,style:const TextStyle(fontSize:34)),
              title: Text(s.name,style:const TextStyle(fontWeight:FontWeight.w900)),
              subtitle: Text(s.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SystemDetail(system:s))),
            )),
          )),
          const SizedBox(height:8),
          Card(child:ListTile(
            contentPadding:const EdgeInsets.all(16),
            leading:const Text('🦷',style:TextStyle(fontSize:34)),
            title:const Text('I 32 denti permanenti',style:TextStyle(fontWeight:FontWeight.w900)),
            subtitle:const Text('Numerazione FDI · anatomia interna'),
            trailing:const Icon(Icons.chevron_right),
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const TeethPage())),
          )),
        ],
      ),
    );
  }
}

class SystemDetail extends StatelessWidget {
  final BodySystem system;
  const SystemDetail({super.key, required this.system});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:AppBar(title:Text(system.emoji + ' ' + system.name)),
      body:ListView(
        padding:const EdgeInsets.all(18),
        children:[
          Container(
            padding:const EdgeInsets.all(22),
            decoration:BoxDecoration(color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(28)),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(system.emoji,style:const TextStyle(fontSize:54)),
              const SizedBox(height:8),
              Text(system.name,style:const TextStyle(fontSize:27,fontWeight:FontWeight.w900)),
              const SizedBox(height:6),
              Text(system.subtitle),
            ]),
          ),
          const SizedBox(height:22),
          const Text('Strutture principali',style:TextStyle(fontSize:21,fontWeight:FontWeight.w900)),
          const SizedBox(height:8),
          ...system.parts.map((o)=>Card(child:ListTile(
            leading:Text(system.emoji),
            title:Text(o,style:const TextStyle(fontWeight:FontWeight.w800)),
            subtitle:const Text('Struttura inclusa nel catalogo anatomico edu_01.'),
          ))),
        ],
      ),
    );
  }
}

class AtlasPage extends StatefulWidget {
  final StudyProgressStore studyStore;
  final String? initialRegion;
  const AtlasPage({super.key,required this.studyStore,this.initialRegion});
  @override
  State<AtlasPage> createState() => _AtlasPageState();
}

class AtlasLayerData {
  final String id, label, emoji, assetPath, credit;
  final double aspectRatio;
  final List<AtlasHotspot> hotspots;
  const AtlasLayerData({
    required this.id,
    required this.label,
    required this.emoji,
    required this.assetPath,
    required this.credit,
    required this.aspectRatio,
    required this.hotspots,
  });
}

class AtlasHotspot {
  final String name, subtitle, emoji;
  final double x, y;
  const AtlasHotspot(this.name, this.subtitle, this.emoji, this.x, this.y);
}

class _AtlasPageState extends State<AtlasPage> {
  int layerIndex = 0;
  bool showLabels = true;
  bool studyMode = false;
  bool _studySaving = false;
  int studyScore = 0;
  int studyRounds = 0;
  String query = '';
  String? isolatedName;
  AtlasHotspot? studyTarget;
  String activeRegion='Intero';
  final AtlasFavoritesStore _favoriteStore=AtlasFavoritesStore();
  Set<String> get favorites=>_favoriteStore.favorites;
  final TransformationController _transform = TransformationController();
  Size _canvasSize = const Size(360, 600);

  @override
  void initState() {
    super.initState();
    _favoriteStore.addListener(_favoritesChanged);
    _favoriteStore.reload();
    WidgetsBinding.instance.addPostFrameCallback((_){
      if(widget.initialRegion!=null){
        _applyRegion(widget.initialRegion!);
      }
    });
  }

  void _favoritesChanged() {
    if(mounted)setState((){});
  }

  void _focusFavorite(String name) {
    for(var i=0;i<layers.length;i++){
      for(final h in layers[i].hotspots){
        if(h.name==name){
          _focusHotspot(i,h);
          return;
        }
      }
    }
  }

  static const layers = <AtlasLayerData>[
    AtlasLayerData(
      id:'organs', label:'Organi', emoji:'🫀',
      assetPath:'assets/anatomy/organs.svg',
      credit:'Mikael Häggström · pubblico dominio',
      aspectRatio:1.124,
      hotspots:[
        AtlasHotspot('Cervello','Sistema nervoso','🧠',.50,.105),
        AtlasHotspot('Tiroide','Sistema endocrino','🦋',.50,.235),
        AtlasHotspot('Polmone destro','Sistema respiratorio','🫁',.43,.345),
        AtlasHotspot('Polmone sinistro','Sistema respiratorio','🫁',.57,.345),
        AtlasHotspot('Cuore','Sistema cardiovascolare','❤️',.52,.405),
        AtlasHotspot('Fegato','Sistema digerente','🟤',.42,.515),
        AtlasHotspot('Stomaco','Sistema digerente','🥣',.58,.535),
        AtlasHotspot('Milza','Sistema immunitario','🛡️',.64,.525),
        AtlasHotspot('Pancreas','Sistema digerente/endocrino','🟡',.53,.575),
        AtlasHotspot('Rene destro','Sistema urinario','🫘',.43,.59),
        AtlasHotspot('Rene sinistro','Sistema urinario','🫘',.57,.59),
        AtlasHotspot('Intestino tenue','Sistema digerente','➰',.50,.70),
        AtlasHotspot('Colon','Sistema digerente','🟫',.50,.745),
        AtlasHotspot('Vescica','Sistema urinario','💧',.50,.87),
        AtlasHotspot('Ipofisi','Sistema endocrino','⚗️',.50,.095),
        AtlasHotspot('Trachea','Sistema respiratorio','🌬️',.50,.265),
        AtlasHotspot('Esofago','Sistema digerente','🍎',.50,.31),
        AtlasHotspot('Duodeno','Sistema digerente','➰',.55,.59),
        AtlasHotspot('Appendice','Sistema digerente','➰',.57,.735),
      ],
    ),
    AtlasLayerData(
      id:'skeleton', label:'Scheletro', emoji:'🦴',
      assetPath:'assets/anatomy/skeleton.svg',
      credit:'Human body diagrams · Wikimedia Commons',
      aspectRatio:.720,
      hotspots:[
        AtlasHotspot('Cranio','Scheletro assile','💀',.50,.085),
        AtlasHotspot('Mandibola','Cranio viscerale','🦴',.50,.135),
        AtlasHotspot('Clavicola','Cintura scapolare','🦴',.50,.205),
        AtlasHotspot('Scapola','Cintura scapolare','🦴',.36,.235),
        AtlasHotspot('Sterno','Scheletro assile','🦴',.50,.285),
        AtlasHotspot('Coste','Gabbia toracica','🦴',.50,.315),
        AtlasHotspot('Colonna cervicale','C1-C7','🦴',.50,.18),
        AtlasHotspot('Colonna toracica','T1-T12','🦴',.50,.34),
        AtlasHotspot('Colonna lombare','L1-L5','🦴',.50,.49),
        AtlasHotspot('Omero','Arto superiore','🦴',.28,.34),
        AtlasHotspot('Radio','Avambraccio','🦴',.19,.46),
        AtlasHotspot('Ulna','Avambraccio','🦴',.22,.46),
        AtlasHotspot('Carpo','8 ossa per mano','✋',.13,.56),
        AtlasHotspot('Metacarpo','5 ossa per mano','✋',.12,.59),
        AtlasHotspot('Falangi mano','14 per mano','✋',.11,.63),
        AtlasHotspot('Bacino','Cintura pelvica','🦴',.50,.57),
        AtlasHotspot('Sacro','Colonna sacrale','🦴',.50,.59),
        AtlasHotspot('Femore','Coscia','🦴',.43,.70),
        AtlasHotspot('Rotula','Ginocchio','🦴',.43,.79),
        AtlasHotspot('Tibia','Gamba','🦴',.43,.865),
        AtlasHotspot('Fibula','Gamba','🦴',.39,.865),
        AtlasHotspot('Tarso','7 ossa per piede','🦶',.41,.955),
        AtlasHotspot('Metatarso','5 ossa per piede','🦶',.40,.975),
        AtlasHotspot('Frontale','Cranio','🦴',.50,.065),
        AtlasHotspot('Parietale','Cranio','🦴',.47,.075),
        AtlasHotspot('Osso temporale','Cranio','🦴',.44,.105),
        AtlasHotspot('Occipitale','Cranio','🦴',.50,.115),
        AtlasHotspot('Mascella','Cranio viscerale','🦴',.50,.118),
        AtlasHotspot('Scafoide','Carpo','🦴',.125,.555),
        AtlasHotspot('Semilunare','Carpo','🦴',.135,.558),
        AtlasHotspot('Piramidale','Carpo','🦴',.145,.56),
        AtlasHotspot('Pisiforme','Carpo','🦴',.152,.562),
        AtlasHotspot('Osso trapezio','Carpo','🦴',.118,.57),
        AtlasHotspot('Osso trapezoide','Carpo','🦴',.128,.572),
        AtlasHotspot('Capitato','Carpo','🦴',.138,.574),
        AtlasHotspot('Uncinato','Carpo','🦴',.148,.576),
        AtlasHotspot('Astragalo','Tarso','🦴',.405,.945),
        AtlasHotspot('Calcagno','Tarso','🦴',.395,.962),
        AtlasHotspot('Navicolare piede','Tarso','🦴',.414,.958),
        AtlasHotspot('Cuboide','Tarso','🦴',.389,.969),
        AtlasHotspot('Cuneiforme mediale','Tarso','🦴',.418,.969),
        AtlasHotspot('Cuneiforme intermedio','Tarso','🦴',.426,.97),
        AtlasHotspot('Cuneiforme laterale','Tarso','🦴',.434,.971),
      ],
    ),
    AtlasLayerData(
      id:'muscles', label:'Muscoli', emoji:'💪',
      assetPath:'assets/anatomy/muscles.svg',
      credit:'OpenStax + Tomáš Kebert / umimeto.org · CC BY-SA 4.0',
      aspectRatio:1.148,
      hotspots:[
        AtlasHotspot('Sternocleidomastoideo','Collo anteriore','💪',.245,.18),
        AtlasHotspot('Deltoide','Spalla','💪',.175,.245),
        AtlasHotspot('Grande pettorale','Torace anteriore','💪',.25,.31),
        AtlasHotspot('Bicipite brachiale','Braccio anteriore','💪',.15,.37),
        AtlasHotspot('Retto dell’addome','Addome','💪',.25,.46),
        AtlasHotspot('Obliquo esterno','Addome laterale','💪',.18,.47),
        AtlasHotspot('Quadricipite','Coscia anteriore','💪',.22,.69),
        AtlasHotspot('Tibiale anteriore','Gamba anteriore','💪',.22,.86),
        AtlasHotspot('Trapezio','Dorso','💪',.74,.235),
        AtlasHotspot('Deltoide posteriore','Spalla','💪',.83,.25),
        AtlasHotspot('Tricipite brachiale','Braccio posteriore','💪',.85,.37),
        AtlasHotspot('Gran dorsale','Dorso','💪',.74,.40),
        AtlasHotspot('Erettori spinali','Dorso profondo','💪',.75,.46),
        AtlasHotspot('Grande gluteo','Regione glutea','💪',.74,.59),
        AtlasHotspot('Ischiocrurali','Coscia posteriore','💪',.76,.70),
        AtlasHotspot('Gastrocnemio','Polpaccio','💪',.76,.86),
        AtlasHotspot('Massetere','Testa','💪',.23,.125),
        AtlasHotspot('Muscolo temporale','Testa','💪',.25,.10),
        AtlasHotspot('Dentato anteriore','Torace laterale','💪',.18,.34),
        AtlasHotspot('Brachiale','Braccio anteriore','💪',.16,.39),
        AtlasHotspot('Pronatore rotondo','Avambraccio','💪',.14,.445),
        AtlasHotspot('Flessori del carpo','Avambraccio','💪',.13,.48),
        AtlasHotspot('Trasverso dell’addome','Addome profondo','💪',.25,.50),
        AtlasHotspot('Sartorio','Coscia anteriore','💪',.20,.68),
        AtlasHotspot('Vasto mediale','Coscia anteriore','💪',.235,.72),
        AtlasHotspot('Vasto laterale','Coscia anteriore','💪',.205,.72),
        AtlasHotspot('Tibiale anteriore','Gamba anteriore','💪',.22,.86),
        AtlasHotspot('Soleo','Polpaccio','💪',.75,.89),
        AtlasHotspot('Medio gluteo','Regione glutea','💪',.73,.56),
        AtlasHotspot('Bicipite femorale','Coscia posteriore','💪',.78,.70),
      ],
    ),
    AtlasLayerData(
      id:'nervous', label:'Nervi', emoji:'⚡',
      assetPath:'assets/anatomy/nervous.svg',
      credit:'Medium69 / Jmarchn · Wikimedia Commons',
      aspectRatio:.456,
      hotspots:[
        AtlasHotspot('Cervello','Sistema nervoso centrale','🧠',.50,.08),
        AtlasHotspot('Cervelletto','Sistema nervoso centrale','🧠',.50,.12),
        AtlasHotspot('Midollo spinale','Sistema nervoso centrale','⚡',.50,.34),
        AtlasHotspot('Plesso cervicale','C1-C4','⚡',.50,.20),
        AtlasHotspot('Plesso brachiale','C5-T1','⚡',.40,.28),
        AtlasHotspot('Nervo radiale','Arto superiore','⚡',.25,.40),
        AtlasHotspot('Nervo mediano','Arto superiore','⚡',.31,.43),
        AtlasHotspot('Nervo ulnare','Arto superiore','⚡',.34,.46),
        AtlasHotspot('Plesso lombare','L1-L4','⚡',.48,.54),
        AtlasHotspot('Plesso sacrale','L4-S4','⚡',.50,.60),
        AtlasHotspot('Nervo sciatico','Arto inferiore','⚡',.43,.73),
        AtlasHotspot('Nervo tibiale','Gamba','⚡',.43,.86),
        AtlasHotspot('Nervo faciale','Nervo cranico VII','⚡',.46,.12),
        AtlasHotspot('Nervo trigemino','Nervo cranico V','⚡',.54,.12),
        AtlasHotspot('Nervo vago','Nervo cranico X','⚡',.52,.20),
        AtlasHotspot('Nervo ascellare','Spalla','⚡',.35,.31),
        AtlasHotspot('Nervo muscolocutaneo','Braccio','⚡',.31,.35),
        AtlasHotspot('Nervo femorale','Coscia anteriore','⚡',.44,.68),
        AtlasHotspot('Nervo otturatorio','Coscia mediale','⚡',.48,.67),
        AtlasHotspot('Nervo peroniero comune','Ginocchio/Gamba','⚡',.39,.80),
        AtlasHotspot('Nervo plantare mediale','Piede','⚡',.43,.95),
      ],
    ),
    AtlasLayerData(
      id:'vascular', label:'Vasi', emoji:'🩸',
      assetPath:'assets/anatomy/vascular.svg',
      credit:'LadyofHats / P.gibellini · pubblico dominio',
      aspectRatio:.663,
      hotspots:[
        AtlasHotspot('Carotide comune','Testa e collo','🔴',.47,.17),
        AtlasHotspot('Giugulare interna','Testa e collo','🔵',.53,.17),
        AtlasHotspot('Succlavia','Arto superiore','🔴',.40,.24),
        AtlasHotspot('Cuore','Pompa centrale','❤️',.50,.34),
        AtlasHotspot('Aorta ascendente','Torace','🔴',.52,.345),
        AtlasHotspot('Arco aortico','Torace','🔴',.52,.31),
        AtlasHotspot('Aorta toracica','Torace','🔴',.52,.41),
        AtlasHotspot('Vena cava superiore','Torace','🔵',.47,.31),
        AtlasHotspot('Aorta addominale','Addome','🔴',.52,.50),
        AtlasHotspot('Vena cava inferiore','Addome','🔵',.47,.50),
        AtlasHotspot('Arteria renale','Reni','🔴',.50,.54),
        AtlasHotspot('Iliaca comune','Pelvi','🔴',.50,.61),
        AtlasHotspot('Arteria femorale','Coscia','🔴',.43,.72),
        AtlasHotspot('Grande safena','Arto inferiore','🔵',.57,.77),
        AtlasHotspot('Arteria tibiale','Gamba','🔴',.43,.87),
        AtlasHotspot('Arteria brachiale','Braccio','🔴',.35,.36),
        AtlasHotspot('Arteria radiale','Avambraccio','🔴',.29,.46),
        AtlasHotspot('Arteria ulnare','Avambraccio','🔴',.33,.46),
        AtlasHotspot('Arco palmare','Mano','🔴',.28,.56),
        AtlasHotspot('Tronco celiaco','Addome','🔴',.52,.47),
        AtlasHotspot('Mesenterica superiore','Addome','🔴',.52,.52),
        AtlasHotspot('Vena porta epatica','Fegato','🔵',.48,.50),
        AtlasHotspot('Vena femorale','Coscia','🔵',.57,.72),
        AtlasHotspot('Poplitea','Ginocchio','🔴',.45,.80),
        AtlasHotspot('Arco plantare','Piede','🔴',.44,.95),
      ],
    ),
  ];


  String _regionFor(AtlasHotspot h){
    if(h.y<.20)return 'Testa';
    if(h.y>=.68)return 'Arto inferiore';
    if((h.x<.34||h.x>.66)&&h.y<.68)return 'Arto superiore';
    if(h.y<.43)return 'Torace';
    if(h.y<.60)return 'Addome';
    if(h.y<.68)return 'Pelvi';
    return 'Intero';
  }

  void _applyRegion(String region){
    setState(()=>activeRegion=region);
    switch(region){
      case 'Testa':
        _quickZoom(.50,.12,3.2);
        break;
      case 'Torace':
        _quickZoom(.50,.33,2.7);
        break;
      case 'Addome':
        _quickZoom(.50,.53,2.8);
        break;
      case 'Pelvi':
        _quickZoom(.50,.62,3.0);
        break;
      case 'Mano':
        _quickZoom(.13,.58,4.2);
        break;
      case 'Piede':
        _quickZoom(.41,.95,4.0);
        break;
      case 'Arto superiore':
        _quickZoom(.24,.42,2.8);
        break;
      case 'Arto inferiore':
        _quickZoom(.44,.78,2.8);
        break;
      default:
        _transform.value=Matrix4.identity();
    }
  }

  void _startStudy(){
    final pool=layers[layerIndex].hotspots;
    if(pool.isEmpty)return;
    setState((){
      studyMode=true;
      showLabels=false;
      isolatedName=null;
      studyTarget=pool[Random().nextInt(pool.length)];
    });
  }

  Future<void> _answerStudy(AtlasHotspot tapped) async {
    final target=studyTarget;
    if(!studyMode||target==null||_studySaving)return;
    final ok=tapped.name==target.name;
    final region=_regionFor(target);
    _studySaving=true;
    try{
      await widget.studyStore.recordAtlasAnswer(region,target.name,ok);
    }catch(_){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content:Text('Salvataggio non confermato. Nessun avanzamento.')),
      );
      return;
    }finally{_studySaving=false;}
    if(!mounted||!studyMode||!identical(studyTarget,target))return;
    setState((){
      studyRounds++;
      if(ok)studyScore++;
      final pool=layers[layerIndex].hotspots;
      studyTarget=pool[Random().nextInt(pool.length)];
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      duration:const Duration(milliseconds:650),
      content:Text(ok?'Corretto ✅':'Era: '+target.name),
    ));
  }


  @override
  void dispose() {
    _favoriteStore.removeListener(_favoritesChanged);
    _favoriteStore.dispose();
    _transform.dispose();
    super.dispose();
  }

  List<(int, AtlasHotspot)> get _searchResults {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final result = <(int, AtlasHotspot)>[];
    for (var i=0; i<layers.length; i++) {
      for (final h in layers[i].hotspots) {
        if ((h.name+' '+h.subtitle).toLowerCase().contains(q)) {
          result.add((i,h));
        }
      }
    }
    return result.take(8).toList();
  }

  void _focusHotspot(int newLayer, AtlasHotspot h) {
    setState(() {
      layerIndex = newLayer;
      query = '';
      isolatedName = h.name;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      const scale = 2.7;
      final dx = _canvasSize.width/2 - h.x*_canvasSize.width*scale;
      final dy = _canvasSize.height/2 - h.y*_canvasSize.height*scale;
      _transform.value = Matrix4.identity()
        ..translate(dx,dy)
        ..scale(scale);
    });
  }

  void _quickZoom(double x,double y,double scale) {
    final dx = _canvasSize.width/2 - x*_canvasSize.width*scale;
    final dy = _canvasSize.height/2 - y*_canvasSize.height*scale;
    _transform.value = Matrix4.identity()
      ..translate(dx,dy)
      ..scale(scale);
  }

  @override
  Widget build(BuildContext context) {
    final layer = layers[layerIndex];
    final results = _searchResults;
    return Scaffold(
      appBar: AppBar(
        title: Text(studyMode?'Trova nell’Atlante':'Atlante anatomico'),
        actions: [
          IconButton(
            tooltip:studyMode?'Termina studio':'Trova nell’Atlante',
            onPressed:(){
              if(studyMode){
                setState((){
                  studyMode=false;
                  studyTarget=null;
                  showLabels=true;
                });
              }else{
                _startStudy();
              }
            },
            icon:Icon(studyMode?Icons.stop_circle_outlined:Icons.quiz_outlined),
          ),
          IconButton(
            tooltip:'Anatomy Lab',
            onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AtlasLabPage())),
            icon:const Icon(Icons.layers_outlined),
          ),
          if(isolatedName!=null)
            IconButton(
              tooltip:'Mostra tutte le strutture',
              onPressed:()=>setState(()=>isolatedName=null),
              icon:const Icon(Icons.filter_center_focus),
            ),
          IconButton(
            tooltip: showLabels ? 'Nascondi etichette' : 'Mostra etichette',
            onPressed: ()=>setState(()=>showLabels=!showLabels),
            icon: Icon(showLabels?Icons.label:Icons.label_off_outlined),
          ),
          IconButton(
            tooltip:'Reset zoom',
            onPressed:()=>_transform.value=Matrix4.identity(),
            icon:const Icon(Icons.center_focus_strong),
          ),
        ],
      ),
      body: Column(children:[
        if(studyMode&&studyTarget!=null)
          Container(
            width:double.infinity,
            margin:const EdgeInsets.fromLTRB(12,2,12,8),
            padding:const EdgeInsets.all(14),
            decoration:BoxDecoration(
              color:Theme.of(context).colorScheme.tertiaryContainer,
              borderRadius:BorderRadius.circular(20),
            ),
            child:Row(children:[
              const Text('🎯',style:TextStyle(fontSize:26)),
              const SizedBox(width:10),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                const Text('Trova questa struttura',style:TextStyle(fontWeight:FontWeight.w800)),
                Text(studyTarget!.name,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900)),
              ])),
              Text(studyScore.toString()+'/'+studyRounds.toString(),style:const TextStyle(fontWeight:FontWeight.w900)),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12,2,12,6),
          child: SearchBar(
            hintText:'Cerca femore, cuore, sciatico...',
            leading:const Icon(Icons.search),
            trailing: query.isEmpty ? null : [
              IconButton(icon:const Icon(Icons.close),onPressed:()=>setState(()=>query=''))
            ],
            onChanged:(v)=>setState(()=>query=v),
          ),
        ),
        if(results.isNotEmpty)
          Container(
            constraints:const BoxConstraints(maxHeight:190),
            margin:const EdgeInsets.symmetric(horizontal:12),
            decoration:BoxDecoration(
              color:Colors.white,
              borderRadius:BorderRadius.circular(18),
              boxShadow:const [BoxShadow(color:Color(0x22000000),blurRadius:10)],
            ),
            child:ListView(
              shrinkWrap:true,
              children:results.map((r)=>ListTile(
                dense:true,
                leading:Text(r.$2.emoji),
                title:Text(r.$2.name,style:const TextStyle(fontWeight:FontWeight.w800)),
                subtitle:Text(layers[r.$1].label+' · '+r.$2.subtitle),
                onTap:()=>_focusHotspot(r.$1,r.$2),
              )).toList(),
            ),
          ),
        if(_favoriteStore.failed)
          TextButton.icon(
            onPressed:_favoriteStore.busy?null:()=>_favoriteStore.reload(),
            icon:const Icon(Icons.sync_problem),
            label:const Text('Preferiti non verificati · Rileggi'),
          )
        else if(!_favoriteStore.ready)
          const LinearProgressIndicator(minHeight:2)
        else if(favorites.isNotEmpty)
          SizedBox(
            height:42,
            child:ListView(
              scrollDirection:Axis.horizontal,
              padding:const EdgeInsets.symmetric(horizontal:12),
              children:[
                const Padding(
                  padding:EdgeInsets.only(right:6),
                  child:Chip(avatar:Icon(Icons.star,size:16),label:Text('Preferiti')),
                ),
                ...favorites.map((name)=>Padding(
                  padding:const EdgeInsets.only(right:6),
                  child:ActionChip(label:Text(name),onPressed:()=>_focusFavorite(name)),
                )),
              ],
            ),
          ),
        SizedBox(
          height:50,
          child:ListView.separated(
            padding:const EdgeInsets.symmetric(horizontal:12,vertical:4),
            scrollDirection:Axis.horizontal,
            itemCount:layers.length,
            separatorBuilder:(_,__)=>const SizedBox(width:6),
            itemBuilder:(_,i)=>ChoiceChip(
              selected:layerIndex==i,
              label:Text(layers[i].emoji+' '+layers[i].label),
              onSelected:(_){
                setState(()=>layerIndex=i);
                _transform.value=Matrix4.identity();
              },
            ),
          ),
        ),
        SizedBox(
          height:42,
          child:ListView(
            scrollDirection:Axis.horizontal,
            padding:const EdgeInsets.symmetric(horizontal:12),
            children:[
              _ZoomChip('Intero',Icons.accessibility_new,()=>_applyRegion('Intero')),
              _ZoomChip('Cranio',Icons.face,()=>_applyRegion('Testa')),
              _ZoomChip('Torace',Icons.favorite_outline,()=>_applyRegion('Torace')),
              _ZoomChip('Addome',Icons.circle_outlined,()=>_applyRegion('Addome')),
              _ZoomChip('Pelvi',Icons.change_history,()=>_applyRegion('Pelvi')),
              _ZoomChip('Mano',Icons.pan_tool_alt_outlined,()=>_applyRegion('Mano')),
              _ZoomChip('Piede',Icons.directions_walk,()=>_applyRegion('Piede')),
              _ZoomChip('Arto sup.',Icons.pan_tool_alt_outlined,()=>_applyRegion('Arto superiore')),
              _ZoomChip('Arto inf.',Icons.directions_walk,()=>_applyRegion('Arto inferiore')),
              if(layer.id=='muscles') _ZoomChip('Anteriore',Icons.person_outline,()=>_quickZoom(.25,.50,1.75)),
              if(layer.id=='muscles') _ZoomChip('Posteriore',Icons.person_2_outlined,()=>_quickZoom(.75,.50,1.75)),
            ],
          ),
        ),
        Expanded(
          child:LayoutBuilder(
            builder:(context,constraints){
              final width=constraints.maxWidth-20;
              final height=width/layer.aspectRatio;
              _canvasSize=Size(width,height);
              return Container(
                margin:const EdgeInsets.symmetric(horizontal:10,vertical:6),
                clipBehavior:Clip.antiAlias,
                decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(24)),
                child:InteractiveViewer(
                  transformationController:_transform,
                  minScale:.65,
                  maxScale:7,
                  boundaryMargin:const EdgeInsets.all(260),
                  child:SizedBox(
                    width:width,
                    height:height,
                    child:Stack(
                      fit:StackFit.expand,
                      children:[
                        SvgPicture.asset(
                          layer.assetPath,
                          fit:BoxFit.contain,
                          semanticsLabel:layer.label,
                          placeholderBuilder:(_)=>const Center(child:CircularProgressIndicator()),
                        ),
                        ...layer.hotspots.where((h)=>isolatedName==null||h.name==isolatedName).map((h)=>_AtlasHotspotWidget(
                          hotspot:h,
                          showLabel:showLabels,
                          onTap:()=>studyMode?_answerStudy(h):_showHotspot(h,layer),
                        )),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding:const EdgeInsets.fromLTRB(16,4,16,10),
          child:Row(children:[
            const Icon(Icons.offline_bolt_outlined,size:16),
            const SizedBox(width:6),
            const Text('Offline',style:TextStyle(fontSize:11,fontWeight:FontWeight.w900)),
            const SizedBox(width:10),
            Expanded(child:Text(layer.credit,style:const TextStyle(fontSize:10,color:Colors.black54))),
            Text(layer.hotspots.length.toString()+' hotspot',style:const TextStyle(fontSize:10,fontWeight:FontWeight.w800)),
          ]),
        ),
      ]),
    );
  }

  Future<void> _showHotspot(AtlasHotspot h, AtlasLayerData layer) {
    return showModalBottomSheet<void>(
      context:context,
      showDragHandle:true,
      builder:(sheet)=>SafeArea(
        child:Padding(
          padding:const EdgeInsets.fromLTRB(22,4,22,28),
          child:Column(
            mainAxisSize:MainAxisSize.min,
            crossAxisAlignment:CrossAxisAlignment.start,
            children:[
              Row(children:[
                Text(h.emoji,style:const TextStyle(fontSize:46)),
                const SizedBox(width:14),
                Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text(h.name,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900)),
                  Text(h.subtitle,style:TextStyle(color:Theme.of(context).colorScheme.primary,fontWeight:FontWeight.w800)),
                ])),
              ]),
              const SizedBox(height:18),
              Text('Layer: '+layer.label,style:const TextStyle(fontWeight:FontWeight.w800)),
              const SizedBox(height:8),
              const Text('Questa struttura è collegata all’Atlante e può essere usata come punto di partenza per ricerca, quiz e approfondimenti anatomici.',style:TextStyle(height:1.45)),
              const SizedBox(height:12),
              Wrap(
                spacing:8,
                runSpacing:8,
                children:[
                  AtlasFavoriteButton(store:_favoriteStore,name:h.name),
                  OutlinedButton.icon(
                    onPressed:(){
                      Navigator.pop(sheet);
                      _focusHotspot(layerIndex,h);
                    },
                    icon:const Icon(Icons.filter_center_focus),
                    label:const Text('Isola struttura'),
                  ),
                ],
              ),
              const SizedBox(height:12),
              Row(children:[
                Expanded(child:OutlinedButton.icon(
                  onPressed:(){
                    Navigator.pop(sheet);
                    final deep=DeepDiveRegistry.find(h.name);
                    if(deep!=null){
                      Navigator.push(context,MaterialPageRoute(builder:(_)=>DeepDiveDetailPage(root:deep)));
                    }else{
                      Navigator.push(context,MaterialPageRoute(builder:(_)=>const AdvancedPage()));
                    }
                  },
                  icon:const Icon(Icons.menu_book_outlined),
                  label:const Text('Approfondisci'),
                )),
                const SizedBox(width:8),
                Expanded(child:FilledButton.icon(
                  onPressed:(){
                    Navigator.pop(sheet);
                    Navigator.push(context,MaterialPageRoute(builder:(_)=>const GamesHubPage()));
                  },
                  icon:const Icon(Icons.quiz_outlined),
                  label:const Text('Allenati'),
                )),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoomChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _ZoomChip(this.label,this.icon,this.onTap);
  @override
  Widget build(BuildContext context) => Padding(
    padding:const EdgeInsets.only(right:6),
    child:ActionChip(
      avatar:Icon(icon,size:16),
      label:Text(label),
      onPressed:onTap,
    ),
  );
}

class _AtlasHotspotWidget extends StatelessWidget {
  final AtlasHotspot hotspot;
  final bool showLabel;
  final VoidCallback onTap;
  const _AtlasHotspotWidget({required this.hotspot,required this.showLabel,required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment:Alignment(hotspot.x*2-1,hotspot.y*2-1),
      child:GestureDetector(
        onTap:onTap,
        child:Column(mainAxisSize:MainAxisSize.min,children:[
          Container(
            width:28,height:28,alignment:Alignment.center,
            decoration:BoxDecoration(
              color:Colors.white,
              shape:BoxShape.circle,
              border:Border.all(color:const Color(0xFF6755E7),width:2),
              boxShadow:const [BoxShadow(color:Color(0x33000000),blurRadius:6)],
            ),
            child:Text(hotspot.emoji,style:const TextStyle(fontSize:13)),
          ),
          if(showLabel)
            Container(
              constraints:const BoxConstraints(maxWidth:105),
              margin:const EdgeInsets.only(top:2),
              padding:const EdgeInsets.symmetric(horizontal:5,vertical:2),
              decoration:BoxDecoration(
                color:Colors.white.withValues(alpha:.93),
                borderRadius:BorderRadius.circular(7),
              ),
              child:Text(
                hotspot.name,
                textAlign:TextAlign.center,
                style:const TextStyle(fontSize:8.5,fontWeight:FontWeight.w900),
              ),
            ),
        ]),
      ),
    );
  }
}


class AtlasLabPage extends StatefulWidget {
  const AtlasLabPage({super.key});
  @override
  State<AtlasLabPage> createState()=>_AtlasLabPageState();
}

class _AtlasLabPageState extends State<AtlasLabPage> {
  final Set<String> enabled={'skeleton','organs'};
  final Map<String,double> opacity={
    'skeleton':.90,
    'muscles':.72,
    'organs':.88,
    'nervous':.85,
    'vascular':.85,
  };
  final Set<String> selectedStructures={};
  bool showLabels=true;
  bool showSurface=true;
  bool isolateSelection=false;

  AtlasLayerData _layer(String id)=>_AtlasPageState.layers.firstWhere((e)=>e.id==id);

  @override
  Widget build(BuildContext context){
    final active=_AtlasPageState.layers.where((l)=>enabled.contains(l.id)).toList();
    return Scaffold(
      appBar:AppBar(
        title:const Text('Anatomy Lab'),
        actions:[
          IconButton(
            tooltip:'Seleziona strutture',
            onPressed:_pickStructures,
            icon:Badge(
              isLabelVisible:selectedStructures.isNotEmpty,
              label:Text(selectedStructures.length.toString()),
              child:const Icon(Icons.add_location_alt_outlined),
            ),
          ),
          IconButton(
            tooltip:showLabels?'Nascondi etichette':'Mostra etichette',
            onPressed:()=>setState(()=>showLabels=!showLabels),
            icon:Icon(showLabels?Icons.label_outline:Icons.label_off_outlined),
          ),
        ],
      ),
      body:Column(children:[
        SizedBox(
          height:54,
          child:ListView(
            scrollDirection:Axis.horizontal,
            padding:const EdgeInsets.symmetric(horizontal:12,vertical:5),
            children:[
              FilterChip(
                selected:showSurface,
                label:const Text('🧍 Superficie'),
                onSelected:(v)=>setState(()=>showSurface=v),
              ),
              const SizedBox(width:6),
              ..._AtlasPageState.layers.map((l)=>Padding(
                padding:const EdgeInsets.only(right:6),
                child:FilterChip(
                  selected:enabled.contains(l.id),
                  label:Text(l.emoji+' '+l.label),
                  onSelected:(v)=>setState((){
                    if(v){
                      enabled.add(l.id);
                    }else{
                      enabled.remove(l.id);
                    }
                  }),
                ),
              )),
            ],
          ),
        ),
        if(active.isNotEmpty)
          SizedBox(
            height:66,
            child:ListView(
              scrollDirection:Axis.horizontal,
              padding:const EdgeInsets.symmetric(horizontal:12),
              children:active.map((l)=>Container(
                width:180,
                margin:const EdgeInsets.only(right:8),
                padding:const EdgeInsets.symmetric(horizontal:12,vertical:5),
                decoration:BoxDecoration(
                  color:Theme.of(context).colorScheme.surfaceContainerLow,
                  borderRadius:BorderRadius.circular(18),
                ),
                child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text(l.label,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w900)),
                  Slider(
                    value:opacity[l.id]??.8,
                    min:.10,
                    max:1,
                    onChanged:(v)=>setState(()=>opacity[l.id]=v),
                  ),
                ]),
              )).toList(),
            ),
          ),
        if(selectedStructures.isNotEmpty)
          Container(
            margin:const EdgeInsets.fromLTRB(12,4,12,6),
            padding:const EdgeInsets.all(10),
            decoration:BoxDecoration(
              color:Theme.of(context).colorScheme.secondaryContainer,
              borderRadius:BorderRadius.circular(18),
            ),
            child:Row(children:[
              Expanded(child:Text(
                selectedStructures.take(3).join(' · ')+(selectedStructures.length>3?' +'+(selectedStructures.length-3).toString():''),
                maxLines:2,
                overflow:TextOverflow.ellipsis,
                style:const TextStyle(fontWeight:FontWeight.w800),
              )),
              const SizedBox(width:8),
              FilterChip(
                selected:isolateSelection,
                label:const Text('Isola'),
                onSelected:(v)=>setState(()=>isolateSelection=v),
              ),
              IconButton(
                tooltip:'Svuota selezione',
                onPressed:()=>setState((){
                  selectedStructures.clear();
                  isolateSelection=false;
                }),
                icon:const Icon(Icons.clear),
              ),
            ]),
          ),
        Expanded(
          child:Container(
            margin:const EdgeInsets.fromLTRB(10,4,10,10),
            clipBehavior:Clip.antiAlias,
            decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(26)),
            child:InteractiveViewer(
              minScale:.7,
              maxScale:6,
              boundaryMargin:const EdgeInsets.all(220),
              child:AspectRatio(
                aspectRatio:.72,
                child:Stack(
                  fit:StackFit.expand,
                  children:[
                    if(showSurface)
                      CustomPaint(painter:_SurfaceOutlinePainter()),
                    ...active.map((l)=>Opacity(
                      opacity:opacity[l.id]??.8,
                      child:SvgPicture.asset(
                        l.assetPath,
                        fit:BoxFit.contain,
                        semanticsLabel:l.label,
                      ),
                    )),
                    ..._labMarkers(active),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding:const EdgeInsets.fromLTRB(16,0,16,12),
          child:Row(children:[
            const Icon(Icons.layers_outlined,size:17),
            const SizedBox(width:6),
            Expanded(child:Text(
              active.isEmpty
                  ?'Attiva almeno un layer.'
                  :'Layer attivi: '+active.map((e)=>e.label).join(', '),
              style:const TextStyle(fontSize:11),
            )),
          ]),
        ),
      ]),
    );
  }

  List<Widget> _labMarkers(List<AtlasLayerData> active){
    final widgets=<Widget>[];
    for(final layer in active){
      for(final h in layer.hotspots){
        final selected=selectedStructures.contains(h.name);
        if(isolateSelection&&!selected)continue;
        if(!showLabels&&!selected)continue;
        widgets.add(Align(
          alignment:Alignment(h.x*2-1,h.y*2-1),
          child:Container(
            constraints:const BoxConstraints(maxWidth:105),
            padding:EdgeInsets.symmetric(horizontal:selected?7:5,vertical:selected?5:3),
            decoration:BoxDecoration(
              color:selected
                  ?Theme.of(context).colorScheme.primaryContainer
                  :Colors.white.withValues(alpha:.86),
              borderRadius:BorderRadius.circular(9),
              border:selected?Border.all(color:Theme.of(context).colorScheme.primary,width:2):null,
            ),
            child:Text(
              h.name,
              textAlign:TextAlign.center,
              style:TextStyle(
                fontSize:selected?9.5:8,
                fontWeight:selected?FontWeight.w900:FontWeight.w700,
              ),
            ),
          ),
        ));
      }
    }
    return widgets;
  }

  Future<void> _pickStructures() async {
    final all=<({AtlasLayerData layer,AtlasHotspot hotspot})>[];
    for(final l in _AtlasPageState.layers){
      for(final h in l.hotspots){
        all.add((layer:l,hotspot:h));
      }
    }
    String q='';
    await showModalBottomSheet<void>(
      context:context,
      isScrollControlled:true,
      showDragHandle:true,
      builder:(sheet)=>StatefulBuilder(
        builder:(context,setSheet)=>SafeArea(
          child:SizedBox(
            height:MediaQuery.of(context).size.height*.78,
            child:Column(children:[
              Padding(
                padding:const EdgeInsets.symmetric(horizontal:16),
                child:SearchBar(
                  hintText:'Cerca struttura...',
                  leading:const Icon(Icons.search),
                  onChanged:(v)=>setSheet(()=>q=v.toLowerCase()),
                ),
              ),
              const SizedBox(height:8),
              Expanded(child:ListView(
                padding:const EdgeInsets.fromLTRB(12,0,12,18),
                children:all
                    .where((e)=>q.isEmpty||(e.hotspot.name+' '+e.hotspot.subtitle).toLowerCase().contains(q))
                    .map((e){
                      final checked=selectedStructures.contains(e.hotspot.name);
                      return CheckboxListTile(
                        value:checked,
                        secondary:Text(e.hotspot.emoji),
                        title:Text(e.hotspot.name,style:const TextStyle(fontWeight:FontWeight.w800)),
                        subtitle:Text(e.layer.label+' · '+e.hotspot.subtitle),
                        onChanged:(v){
                          setState((){
                            if(v==true){
                              selectedStructures.add(e.hotspot.name);
                              enabled.add(e.layer.id);
                            }else{
                              selectedStructures.remove(e.hotspot.name);
                            }
                          });
                          setSheet((){});
                        },
                      );
                    }).toList(),
              )),
            ]),
          ),
        ),
      ),
    );
  }
}

class _SurfaceOutlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas,Size size){
    final paint=Paint()
      ..color=const Color(0xFFE7E8EE)
      ..style=PaintingStyle.fill;
    final stroke=Paint()
      ..color=const Color(0xFFB7BAC8)
      ..style=PaintingStyle.stroke
      ..strokeWidth=1.6;

    final cx=size.width/2;
    final head=Rect.fromCenter(
      center:Offset(cx,size.height*.09),
      width:size.width*.16,
      height:size.height*.12,
    );
    canvas.drawOval(head,paint);
    canvas.drawOval(head,stroke);

    final torso=RRect.fromRectAndRadius(
      Rect.fromCenter(
        center:Offset(cx,size.height*.33),
        width:size.width*.31,
        height:size.height*.34,
      ),
      Radius.circular(size.width*.12),
    );
    canvas.drawRRect(torso,paint);
    canvas.drawRRect(torso,stroke);

    for(final side in [-1.0,1.0]){
      final shoulder=Offset(cx+side*size.width*.17,size.height*.22);
      final hand=Offset(cx+side*size.width*.34,size.height*.58);
      canvas.drawLine(shoulder,hand,stroke..strokeWidth=size.width*.075);
      final hip=Offset(cx+side*size.width*.09,size.height*.49);
      final foot=Offset(cx+side*size.width*.12,size.height*.96);
      canvas.drawLine(hip,foot,stroke..strokeWidth=size.width*.09);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}

class StudyPage extends StatefulWidget {
  final int answered,correct;
  final ValueChanged<bool> onAnswer;
  const StudyPage({super.key,required this.answered,required this.correct,required this.onAnswer});
  @override State<StudyPage> createState()=>_StudyPageState();
}

class _StudyPageState extends State<StudyPage>{
  int index=0;
  int? selected;
  bool locked=false;
  final questions = const <QuizItem>[
    QuizItem('Quante ossa contiene convenzionalmente lo scheletro adulto?',['106','206','306','406'],1,'Il conteggio convenzionale dell’adulto è 206.'),
    QuizItem('Quale camera pompa il sangue nella circolazione sistemica?',['Atrio destro','Ventricolo destro','Atrio sinistro','Ventricolo sinistro'],3,'Il ventricolo sinistro espelle sangue nell’aorta.'),
    QuizItem('Dove avviene principalmente lo scambio gassoso?',['Trachea','Bronchi','Alveoli','Pleura'],2,'Gli alveoli sono la principale superficie di scambio.'),
    QuizItem('Quale nervo cranico è il X?',['Trigemino','Vago','Faciale','Ipoglosso'],1,'Il X nervo cranico è il nervo vago.'),
    QuizItem('Quale struttura appartiene al nefrone?',['Glomerulo','Alveolo','Sarcomero','Sinusoide splenico'],0,'Il glomerulo è la rete capillare del corpuscolo renale.'),
    QuizItem('Quale osso è C1?',['Epistrofeo','Atlante','Sacro','Coccige'],1,'C1 è l’Atlante.'),
    QuizItem('Quale struttura attraversa il canale ottico?',['Nervo ottico','Nervo vago','Nervo faciale','Nervo accessorio'],0,'Il nervo ottico II attraversa il canale ottico.'),
    QuizItem('Quale proteina lega Ca²⁺ nella contrazione muscolare?',['Cheratina','Troponina','Collagene','Albumina'],1,'Il calcio si lega alla troponina.'),
    QuizItem('Quale vaso porta sangue dal tratto gastrointestinale al fegato?',['Vena porta','Aorta','Vena cava superiore','Arteria renale'],0,'La vena porta epatica trasporta sangue al fegato.'),
    QuizItem('Quale osso è il più grande del piede?',['Astragalo','Calcagno','Navicolare','Cuboide'],1,'Il calcagno è il più grande osso del piede.'),
  ];
  @override
  Widget build(BuildContext context){
    final q=questions[index%questions.length];
    final acc=widget.answered==0?'—':(widget.correct*100~/widget.answered).toString()+'%';
    return Scaffold(
      appBar:AppBar(title:const Text('Smart Study')),
      body:ListView(
        padding:const EdgeInsets.fromLTRB(18,4,18,32),
        children:[
          Container(
            padding:const EdgeInsets.all(20),
            decoration:BoxDecoration(color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(28)),
            child:Row(children:[
              const Text('🧠',style:TextStyle(fontSize:48)),
              const SizedBox(width:14),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                const Text('La tua preparazione',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900)),
                Text(widget.answered.toString()+' risposte · precisione '+acc),
              ])),
            ]),
          ),
          const SizedBox(height:20),
          const Text('Quiz rapido',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),
          const SizedBox(height:10),
          Card(child:Padding(
            padding:const EdgeInsets.all(18),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(q.question,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),
              const SizedBox(height:14),
              ...List.generate(q.answers.length,(i){
                Color? bg;
                if(locked && i==q.correct) bg=Colors.green.withValues(alpha:.15);
                else if(locked && selected==i) bg=Colors.red.withValues(alpha:.12);
                return Padding(
                  padding:const EdgeInsets.only(bottom:8),
                  child:Material(
                    color:bg??Theme.of(context).colorScheme.surfaceContainerLow,
                    borderRadius:BorderRadius.circular(16),
                    child:ListTile(
                      title:Text(q.answers[i],style:const TextStyle(fontWeight:FontWeight.w700)),
                      onTap:locked?null:(){
                        final ok=i==q.correct;
                        widget.onAnswer(ok);
                        setState((){selected=i;locked=true;});
                      },
                    ),
                  ),
                );
              }),
              if(locked)...[
                const SizedBox(height:6),
                Text(q.explanation,style:const TextStyle(height:1.4)),
                const SizedBox(height:12),
                SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>setState((){index++;selected=null;locked=false;}),child:const Text('Prossima domanda'))),
              ],
            ]),
          )),
          const SizedBox(height:20),
          ActionCard(emoji:'🦴',title:'Osteologia',subtitle:'206 ossa · colonna · cranio · mano · piede',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AdvancedPage()))),
          const SizedBox(height:8),
          ActionCard(emoji:'⚡',title:'Neurologia',subtitle:'12 nervi cranici · 31 paia spinali · plessi',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AdvancedPage()))),
          const SizedBox(height:8),
          ActionCard(emoji:'🩸',title:'Vasi',subtitle:'Arterie e vene principali',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AdvancedPage()))),
        ],
      ),
    );
  }
}

class QuizItem {
  final String question, explanation;
  final List<String> answers;
  final int correct;
  const QuizItem(this.question,this.answers,this.correct,this.explanation);
}

class ProfilePage extends StatelessWidget {
  final int answered,correct;
  final StudyProgressStore studyStore;
  const ProfilePage({super.key,required this.answered,required this.correct,required this.studyStore});
  @override
  Widget build(BuildContext context){
    final acc=answered==0?'—':(correct*100~/answered).toString()+'%';
    return Scaffold(
      appBar:AppBar(title:const Text('Profilo')),
      body:ListView(
        padding:const EdgeInsets.fromLTRB(18,4,18,32),
        children:[
          Container(
            padding:const EdgeInsets.all(22),
            decoration:BoxDecoration(color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(30)),
            child:const Row(children:[
              CircleAvatar(radius:34,child:Text('18',style:TextStyle(fontSize:24,fontWeight:FontWeight.w900))),
              SizedBox(width:16),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text('edu_01 · v0.32.0',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),
                Text('Atlante umano interattivo'),
              ])),
            ]),
          ),
          const SizedBox(height:24),
          const Text('Statistiche',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),
          const SizedBox(height:10),
          GridView.count(
            crossAxisCount:2,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),childAspectRatio:1.7,crossAxisSpacing:8,mainAxisSpacing:8,
            children:[
              Stat(value:answered.toString(),label:'Risposte'),
              Stat(value:acc,label:'Precisione'),
              const Stat(value:'206',label:'Ossa'),
              const Stat(value:'11',label:'Sistemi'),
              const Stat(value:'32',label:'Denti'),
              const Stat(value:'12',label:'Nervi cranici'),
            ],
          ),
          const SizedBox(height:20),
          Card(child:ListTile(
            leading:const Icon(Icons.verified_outlined),
            title:const Text('Release Center',style:TextStyle(fontWeight:FontWeight.w900)),
            subtitle:const Text('Versione, qualità, licenze e gestione progressi'),
            trailing:const Icon(Icons.chevron_right),
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ReleaseCenterPage(studyStore:studyStore))),
          )),
          const SizedBox(height:8),
          const Card(child:ListTile(leading:Icon(Icons.info_outline),title:Text('Build consolidata',style:TextStyle(fontWeight:FontWeight.w900)),subtitle:Text('edu_01 0.32.0+32 · Atlas Accuracy + Anatomy Lab + Atlas Study'))),
        ],
      ),
    );
  }
}

class PhysiologyPage extends StatelessWidget {
  const PhysiologyPage({super.key});
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Fisiologia interattiva')),
    body:ListView(
      padding:const EdgeInsets.all(18),
      children:[
        Container(
          padding:const EdgeInsets.all(22),
          decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF287EAE),Color(0xFF54A6C9)]),borderRadius:BorderRadius.circular(30)),
          child:const Row(children:[Text('🫀',style:TextStyle(fontSize:52)),SizedBox(width:14),Expanded(child:Text('Guarda il corpo funzionare',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900)))]),
        ),
        const SizedBox(height:18),
        ...physiology.map((p)=>Padding(padding:const EdgeInsets.only(bottom:8),child:Card(child:ListTile(
          contentPadding:const EdgeInsets.all(14),
          leading:Text(p['e']!,style:const TextStyle(fontSize:34)),
          title:Text(p['t']!,style:const TextStyle(fontWeight:FontWeight.w900)),
          subtitle:Text(p['s']!.replaceAll('|',' → ')),
          trailing:const Icon(Icons.play_circle_outline),
          onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>PhysiologyDetail(data:p))),
        )))),
      ],
    ),
  );
}

class PhysiologyDetail extends StatefulWidget {
  final Map<String,String> data;
  const PhysiologyDetail({super.key,required this.data});
  @override State<PhysiologyDetail> createState()=>_PhysiologyDetailState();
}

class _PhysiologyDetailState extends State<PhysiologyDetail> {
  int step=0;
  late final List<String> parts=widget.data['s']!.split('|');
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.data['e']!+' '+widget.data['t']!)),
    body:Padding(
      padding:const EdgeInsets.all(20),
      child:Column(children:[
        LinearProgressIndicator(value:(step+1)/parts.length,minHeight:8,borderRadius:BorderRadius.circular(20)),
        const SizedBox(height:28),
        Expanded(child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
          Text(widget.data['e']!,style:const TextStyle(fontSize:78)),
          const SizedBox(height:20),
          Text(parts[step],textAlign:TextAlign.center,style:const TextStyle(fontSize:28,fontWeight:FontWeight.w900)),
          const SizedBox(height:14),
          Text('Step '+(step+1).toString()+' di '+parts.length.toString(),style:TextStyle(color:Theme.of(context).colorScheme.primary,fontWeight:FontWeight.w800)),
          const SizedBox(height:20),
          Container(
            padding:const EdgeInsets.all(16),
            decoration:BoxDecoration(color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(20)),
            child:const Text('Osserva come questa fase si collega alla precedente e alla successiva: struttura anatomica e funzione lavorano insieme per mantenere l’omeostasi.',textAlign:TextAlign.center,style:TextStyle(height:1.5)),
          ),
        ]))),
        Row(children:[
          Expanded(child:OutlinedButton(onPressed:step>0?()=>setState(()=>step--):null,child:const Text('Indietro'))),
          const SizedBox(width:10),
          Expanded(child:FilledButton(onPressed:step<parts.length-1?()=>setState(()=>step++):()=>Navigator.pop(context),child:Text(step<parts.length-1?'Continua':'Completa'))),
        ]),
      ]),
    ),
  );
}

class AdvancedPage extends StatefulWidget {
  const AdvancedPage({super.key});
  @override State<AdvancedPage> createState()=>_AdvancedPageState();
}

class _AdvancedPageState extends State<AdvancedPage> {
  String query='';
  @override
  Widget build(BuildContext context){
    final list=advanced.where((e)=>(e['t']!+' '+e['s']!).toLowerCase().contains(query.toLowerCase())).toList();
    return Scaffold(
      appBar:AppBar(title:const Text('Anatomia avanzata')),
      body:Column(children:[
        Padding(padding:const EdgeInsets.all(18),child:SearchBar(hintText:'Cerca struttura...',leading:const Icon(Icons.search),onChanged:(v)=>setState(()=>query=v))),
        Expanded(child:ListView(
          padding:const EdgeInsets.fromLTRB(18,0,18,32),
          children:list.map((e)=>Card(child:ListTile(
            contentPadding:const EdgeInsets.all(14),
            leading:Text(e['e']!,style:const TextStyle(fontSize:32)),
            title:Text(e['t']!,style:const TextStyle(fontWeight:FontWeight.w900)),
            subtitle:Text(e['s']!),
            trailing:const Icon(Icons.chevron_right),
            onTap:()=>showModalBottomSheet(context:context,showDragHandle:true,builder:(_)=>Padding(
              padding:const EdgeInsets.fromLTRB(22,4,22,28),
              child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(e['e']!,style:const TextStyle(fontSize:48)),
                const SizedBox(height:8),
                Text(e['t']!,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900)),
                const SizedBox(height:10),
                Text(e['s']!,style:const TextStyle(height:1.5)),
                const SizedBox(height:12),
                const Text('Catalogo avanzato v0.22 · collegato ad Atlante, Deep Dive e Smart Study 2.0.',style:TextStyle(fontWeight:FontWeight.w700)),
              ]),
            )),
          ))).toList(),
        )),
      ]),
    );
  }
}

class TeethPage extends StatelessWidget {
  const TeethPage({super.key});
  @override
  Widget build(BuildContext context){
    final names=<String>[];
    const types=['Incisivo centrale','Incisivo laterale','Canino','Primo premolare','Secondo premolare','Primo molare','Secondo molare','Terzo molare'];
    for(final q in <int>[1,2,3,4]){ for(int p=1;p<=8;p++){names.add('FDI '+q.toString()+p.toString()+' · '+types[p-1]);}}
    return Scaffold(
      appBar:AppBar(title:const Text('🦷 I 32 denti permanenti')),
      body:GridView.builder(
        padding:const EdgeInsets.all(16),
        gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:1.3,crossAxisSpacing:8,mainAxisSpacing:8),
        itemCount:names.length,
        itemBuilder:(_,i)=>Card(child:Center(child:Padding(padding:const EdgeInsets.all(10),child:Column(mainAxisSize:MainAxisSize.min,children:[
          const Text('🦷',style:TextStyle(fontSize:32)),
          Text(names[i],textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w800)),
        ])))),
      ),
    );
  }
}

class GamesPage extends StatefulWidget {
  const GamesPage({super.key});
  @override State<GamesPage> createState()=>_GamesPageState();
}

class _GamesPageState extends State<GamesPage> {
  int score=0,round=0;
  late List<String> options;
  late BodySystem system;
  late String target;
  final rng=Random();
  @override void initState(){super.initState();_next();}
  void _next(){
    system=systems[rng.nextInt(systems.length)];
    target=system.parts[rng.nextInt(system.parts.length)];
    final pool=systems.expand((s)=>s.parts).where((x)=>x!=target).toList()..shuffle(rng);
    options=<String>[target,...pool.take(3)]..shuffle(rng);
  }
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Anatomy Games')),
    body:Padding(
      padding:const EdgeInsets.all(20),
      child:Column(children:[
        Container(
          padding:const EdgeInsets.all(20),
          decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFEF6A72),Color(0xFFF89A62)]),borderRadius:BorderRadius.circular(28)),
          child:Row(children:[
            const Text('🎮',style:TextStyle(fontSize:52)),
            const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              const Text('Trova la struttura',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900)),
              Text('Punti '+score.toString()+' · Round '+round.toString(),style:const TextStyle(color:Colors.white70)),
            ])),
          ]),
        ),
        const SizedBox(height:24),
        Text(system.emoji,style:const TextStyle(fontSize:58)),
        const SizedBox(height:10),
        Text('Quale struttura appartiene al sistema '+system.name+'?',textAlign:TextAlign.center,style:const TextStyle(fontSize:21,fontWeight:FontWeight.w900)),
        const SizedBox(height:20),
        Expanded(child:ListView.separated(
          itemCount:options.length,
          separatorBuilder:(_,__)=>const SizedBox(height:8),
          itemBuilder:(_,i)=>FilledButton.tonal(
            onPressed:(){
              final ok=options[i]==target;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(milliseconds:500),content:Text(ok?'Corretto ✅':'Risposta: '+target)));
              setState((){round++;if(ok){score+=100;}else{score=max(0,score-20);}_next();});
            },
            child:Padding(padding:const EdgeInsets.symmetric(vertical:16),child:Text(options[i])),
          ),
        )),
        const SizedBox(height:10),
        const Text('Nel progetto sono previste anche memory anatomico, sfida a tempo e ricostruzione dello scheletro.',textAlign:TextAlign.center),
      ]),
    ),
  );
}

class ActionCard extends StatelessWidget {
  final String emoji,title,subtitle;
  final VoidCallback onTap;
  const ActionCard({super.key,required this.emoji,required this.title,required this.subtitle,required this.onTap});
  @override Widget build(BuildContext context)=>Card(child:ListTile(contentPadding:const EdgeInsets.all(16),leading:Text(emoji,style:const TextStyle(fontSize:34)),title:Text(title,style:const TextStyle(fontWeight:FontWeight.w900)),subtitle:Text(subtitle),trailing:const Icon(Icons.chevron_right),onTap:onTap));
}

class FeatureCard extends StatelessWidget {
  final Color color;
  final String emoji,title,subtitle;
  final VoidCallback onTap;
  const FeatureCard({super.key,required this.color,required this.emoji,required this.title,required this.subtitle,required this.onTap});
  @override Widget build(BuildContext context)=>Material(color:color,borderRadius:BorderRadius.circular(28),child:InkWell(borderRadius:BorderRadius.circular(28),onTap:onTap,child:Padding(padding:const EdgeInsets.all(20),child:Row(children:[
    Text(emoji,style:const TextStyle(fontSize:46)),
    const SizedBox(width:14),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),const SizedBox(height:4),Text(subtitle)])),
    const Icon(Icons.chevron_right),
  ]))));
}

class Metric extends StatelessWidget {
  final String value,label,emoji;
  const Metric({super.key,required this.value,required this.label,required this.emoji});
  @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(vertical:16,horizontal:8),decoration:BoxDecoration(color:Theme.of(context).colorScheme.surfaceContainerLow,borderRadius:BorderRadius.circular(20)),child:Column(children:[Text(emoji,style:const TextStyle(fontSize:24)),Text(value,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),Text(label,style:const TextStyle(fontSize:11))]));
}

class Stat extends StatelessWidget {
  final String value,label;
  const Stat({super.key,required this.value,required this.label});
  @override Widget build(BuildContext context)=>Container(decoration:BoxDecoration(color:Theme.of(context).colorScheme.surfaceContainerLow,borderRadius:BorderRadius.circular(20)),alignment:Alignment.center,child:Column(mainAxisSize:MainAxisSize.min,children:[Text(value,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900)),Text(label)]));
}
