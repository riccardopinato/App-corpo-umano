import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:edu_01/main.dart' show TodayPage;
import 'package:flutter_test/flutter_test.dart';
import 'package:edu_01/content_expansion.dart';
import 'package:edu_01/deep_dive.dart';
import 'package:edu_01/games_v2.dart';
import 'package:edu_01/histology.dart';
import 'package:edu_01/learning_path.dart';
import 'package:edu_01/exam_pro.dart';
import 'package:edu_01/smart_study.dart';
import 'package:edu_01/release_center.dart';

import 'catalog_search_performance_fixture.dart';
import 'package:edu_01/atlas_favorites.dart';

void main() {
  registerCatalogSearchPerformanceFixtureTests();
  testWidgets('Memory reveals both selected cards and blocks a third until resolution', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: MemoryGamePage()));
    final hidden = find.text('?');
    expect(hidden, findsNWidgets(12));
    await tester.tap(hidden.first);
    await tester.pump();
    expect(hidden, findsNWidgets(11));
    final firstLabel = gameItems.singleWhere(
      (item) => find.text(item.name).evaluate().isNotEmpty,
    ).name;
    await tester.tap(hidden.first);
    await tester.pump();
    // Must reveal the second label immediately, even if the pair differs.
    expect(hidden, findsNWidgets(10));
    final isMatch = find.text(firstLabel).evaluate().length == 2;
    expect(find.text('Mosse 1'), findsOneWidget);
    expect(find.text('0 pt'), findsOneWidget);
    await tester.tap(hidden.first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(hidden, findsNWidgets(10));
    expect(find.text('Mosse 1'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    // Both stay visible after a match, or both hide after a mismatch.
    expect(hidden, findsNWidgets(isMatch ? 10 : 12));
    expect(find.text(isMatch ? '100 pt' : '0 pt'), findsOneWidget);
    await tester.tap(hidden.first);
    await tester.pump();
    expect(hidden, findsNWidgets(isMatch ? 9 : 11));
    expect(tester.takeException(), isNull);
  });
  test('Learning Path never unlocks after an unconfirmed write', () async {
    String? stored;
    var fail=true;
    final store=LearningPathStore(read:() async=>stored,write:(value) async{
      if(fail)return false;
      stored=value;
      return true;
    });
    final first=learningLessons.first.id;
    await store.initialize();
    await expectLater(store.complete(first),throwsStateError);
    expect(store.completed,isEmpty);
    expect(store.isUnlocked(1),isFalse);
    fail=false;
    await store.complete(first);
    expect(store.completed,{first});
    expect(store.isUnlocked(1),isTrue);
    final reopened=LearningPathStore(read:() async=>stored);
    await reopened.initialize();
    expect(reopened.completed,{first});
    store.dispose();
    reopened.dispose();
  });

  test('Learning Path serializes completion and reconciles ambiguous writes', () async {
    String? stored=jsonEncode(['legacy-id']);
    var writes=0;
    final store=LearningPathStore(read:() async=>stored,write:(value) async{
      writes++;
      stored=value;
      if(writes==1)throw StateError('write reported failure after persisting');
      return true;
    });
    final first=learningLessons[0].id;
    final second=learningLessons[1].id;
    await Future.wait([store.complete(first),store.complete(first),store.complete(second)]);
    expect(writes,2);
    expect(store.completed,{'legacy-id',first,second});
    expect(store.progress,2/learningLessons.length);
    final reopened=LearningPathStore(read:() async=>stored);
    await reopened.initialize();
    expect(reopened.completed,store.completed);
    store.dispose();
    reopened.dispose();
  });

  test('Learning Path serializes disposed and newly opened stores sharing storage', () async {
    final first=learningLessons[0].id;
    final second=learningLessons[1].id;
    final third=learningLessons[2].id;
    // Keep an old out-of-order completion: two distinct missing lessons
    // are eligible, making a stale overwrite deterministically observable.
    String? stored=jsonEncode([second]);
    final queue=LearningPathWriteQueue();
    final writeStarted=Completer<void>();
    final allowFirstWrite=Completer<void>();
    var writes=0;
    Future<bool> write(String value) async {
      writes++;
      if(writes==1){
        writeStarted.complete();
        await allowFirstWrite.future;
      }
      stored=value;
      return true;
    }
    final old=LearningPathStore(read:() async=>stored,write:write,writeQueue:queue);
    await old.initialize();
    final oldSaving=old.complete(first);
    await writeStarted.future;
    old.dispose();
    final reopened=LearningPathStore(read:() async=>stored,write:write,writeQueue:queue);
    await reopened.initialize();
    final newSaving=reopened.complete(third);
    await Future<void>.delayed(Duration.zero);
    expect(writes,1);
    allowFirstWrite.complete();
    await Future.wait([oldSaving,newSaving]);
    expect(writes,2);
    expect(reopened.completed,{first,second,third});
    final verified=LearningPathStore(read:() async=>stored);
    await verified.initialize();
    expect(verified.completed,{first,second,third});
    reopened.dispose();
    verified.dispose();
  });

  test('Learning Path refuses malformed storage rather than replacing it', () async {
    String? stored='not-json';
    var writes=0;
    final store=LearningPathStore(read:() async=>stored,write:(value) async{
      writes++;
      stored=value;
      return true;
    });
    await store.initialize();
    expect(store.loadFailed,isTrue);
    await expectLater(store.complete(learningLessons.first.id),throwsStateError);
    expect(writes,0);
    expect(stored,'not-json');
    stored='[]';
    await store.retryInitialize();
    expect(store.initialized,isTrue);
    expect(store.loadFailed,isFalse);
    store.dispose();
  });

  testWidgets('Learning Path preserves passed checkpoint when save fails', (tester) async {
    final lesson=learningLessons.first;
    var calls=0;
    final result=Completer<void>();
    await tester.pumpWidget(MaterialApp(home:Builder(builder:(context)=>Scaffold(
      body:FilledButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(
        builder:(_)=>LearningLessonPage(lesson:lesson,onPassed:() async{
          calls++;
          if(calls==1){await result.future;throw StateError('failed');}
        }))),child:const Text('Apri lezione')),
    ))));
    await tester.tap(find.text('Apri lezione'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Checkpoint'),200);
    await tester.tap(find.text('Checkpoint'));
    await tester.pumpAndSettle();
    for(final q in lesson.checkpoint){
      await tester.tap(find.text(q.answers[q.correct]));
      await tester.pumpAndSettle();
      final advance=tester.widget<FilledButton>(find.widgetWithText(FilledButton,'Continua')).onPressed!;
      advance();advance();
      await tester.pumpAndSettle();
    }
    expect(calls,1);
    expect(find.text('Salvataggio…'),findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton,'Salvataggio…')).onPressed,isNull);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Checkpoint superato.'),findsOneWidget);
    result.complete();
    await tester.pumpAndSettle();
    expect(find.text('Salvataggio non confermato. Riprova senza perdere il risultato.'),findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Salvataggio non confermato. Riprova senza perdere il risultato.'),findsOneWidget);
    await tester.tap(find.text('Esci senza salvare'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();
    expect(calls,1);
    final retry=tester.widget<FilledButton>(find.widgetWithText(FilledButton,'Riprova il salvataggio')).onPressed!;
    retry();retry();
    await tester.pumpAndSettle();
    expect(calls,2);
    expect(find.text('Checkpoint superato. Progresso salvato.'),findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton,'Continua il percorso'));
    await tester.pumpAndSettle();
    expect(calls,2);
    expect(find.text('Apri lezione'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });

  testWidgets('Learning Path saves automatically and back preserves reopened progress', (tester) async {
    final lesson=learningLessons.first;
    String? stored;
    var writes=0;
    final store=LearningPathStore(read:() async=>stored,write:(value) async{
      writes++;stored=value;return true;
    });
    await store.initialize();
    await tester.pumpWidget(MaterialApp(home:Builder(builder:(context)=>Scaffold(
      body:FilledButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(
        builder:(_)=>LearningLessonPage(lesson:lesson,onPassed:()=>store.complete(lesson.id)))),
        child:const Text('Apri lezione')),
    ))));
    await tester.tap(find.text('Apri lezione'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Checkpoint'),200);
    await tester.tap(find.text('Checkpoint'));
    await tester.pumpAndSettle();
    for(final q in lesson.checkpoint){
      await tester.tap(find.text(q.answers[q.correct]));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton,'Continua'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Checkpoint superato. Progresso salvato.'),findsOneWidget);
    expect(writes,1);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Apri lezione'),findsOneWidget);
    store.dispose();
    final reopened=LearningPathStore(read:() async=>stored);
    await reopened.initialize();
    expect(reopened.completed,{lesson.id});
    expect(reopened.isUnlocked(1),isTrue);
    expect(writes,1);
    reopened.dispose();
    expect(tester.takeException(),isNull);
  });

  test('education content baselines are populated', () {
    expect(histologyEntries.length, greaterThanOrEqualTo(30));
    expect(histologyPaths.length, greaterThanOrEqualTo(7));
    expect(DeepDiveRegistry.roots.length, greaterThanOrEqualTo(9));
    expect(studyQuestionBank.length, greaterThanOrEqualTo(36));
    expect(gameItems.length, greaterThanOrEqualTo(30));
    expect(expandedContent.length, greaterThanOrEqualTo(90));
    expect(learningLessons.length, greaterThanOrEqualTo(18));
    expect(ExamQuestionFactory.buildPool().length, greaterThanOrEqualTo(100));
  });

  test('ExamPro analysis includes already recorded generated questions without widening Smart Study', () async {
    final pool=ExamQuestionFactory.buildPool();
    final expanded=pool.firstWhere((q)=>q.id.startsWith('auto_content_'));
    final histology=pool.firstWhere((q)=>q.id.startsWith('auto_histology_'));
    final store=StudyProgressStore(writeString:(key,value) async=>true);
    addTearDown(store.dispose);
    await store.recordAnswer(expanded,false);
    await store.recordAnswer(expanded,true);
    await store.recordAnswer(histology,false);
    expect(store.wrongQuestionsFor(pool).map((q)=>q.id),[histology.id,expanded.id]);
    expect(store.wrongQuestions,isEmpty);
    expect(store.masteryFor(expanded.category,questions:pool),50);
    expect(store.masteryFor(expanded.category),0);
    expect(store.masteryFor(histology.category,questions:pool),0);
  });

  testWidgets('ExamPro reflects confirmed history and reopens generated question from Error Notebook', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    addTearDown(()=>tester.binding.setSurfaceSize(null));
    final pool=ExamQuestionFactory.buildPool();
    final generated=pool.firstWhere((q)=>q.id.startsWith('auto_histology_'));
    final store=StudyProgressStore(writeString:(key,value) async=>true);
    addTearDown(store.dispose);
    await tester.pumpWidget(MaterialApp(home:ExamProPage(store:store)));
    await tester.scrollUntilVisible(find.text('Nessun esame completato'),300);
    expect(find.text('Nessun esame completato'),findsOneWidget);
    await store.recordAnswer(generated,false);
    await store.recordExam(67);
    await tester.pumpAndSettle();
    expect(find.text('Nessun esame completato'),findsNothing);
    expect(find.text('67%'),findsWidgets);
    final notebook=find.text('Error Notebook');
    await tester.scrollUntilVisible(notebook,500,maxScrolls:50);
    await tester.tap(notebook);
    await tester.pumpAndSettle();
    final quiz=tester.widget<StudyQuizSession>(find.byType(StudyQuizSession));
    expect(quiz.questions.map((q)=>q.id),[generated.id]);
    expect(tester.takeException(),isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('expanded catalog includes all major v0.24 families', () {
    final types = expandedContent.map((e) => e.type).toSet();
    expect(types.contains(ExpandedContentType.muscle), isTrue);
    expect(types.contains(ExpandedContentType.joint), isTrue);
    expect(types.contains(ExpandedContentType.ligament), isTrue);
    expect(types.contains(ExpandedContentType.lymphatic), isTrue);
    expect(types.contains(ExpandedContentType.reproductive), isTrue);
    expect(types.contains(ExpandedContentType.primaryTooth), isTrue);
  });

  test('atlas study mastery math and error notebook state', () {
    final store = StudyProgressStore();
    store.atlasRegionAttempts['Testa'] = 4;
    store.atlasRegionCorrect['Testa'] = 3;
    store.atlasStructureErrors['Cranio'] = 2;
    expect(store.atlasMasteryFor('Testa'), 75);
    expect(store.atlasErrorNames.first, 'Cranio');
  });
  testWidgets('Editorial home preserves entry actions and real study routes', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final store = StudyProgressStore()..initialized = true;
    addTearDown(store.dispose);
    var atlas = 0;
    var study = 0;
    await tester.pumpWidget(MaterialApp(home: TodayPage(
      studyStore: store,
      openAtlas: () => atlas++,
      openStudy: () => study++,
    )));
    expect(find.text('Corpo Umano'), findsOneWidget);
    await tester.tap(find.text('Esplora atlante'));
    expect(atlas, 1);
    await tester.scrollUntilVisible(find.text('Continua'), 120);
    await tester.tap(find.text('Continua'));
    expect(study, 1);
    await tester.scrollUntilVisible(find.text('Quiz'), 120);
    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.byType(StudyQuizSession), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Flashcard'), 120);
    expect(find.text('Ripassa errori e domande non ancora viste'), findsOneWidget);
    await tester.tap(find.text('Flashcard'));
    await tester.pumpAndSettle();
    expect(find.byType(SmartFlashcardsPage), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Home shows only actual daily progress and completion', (tester) async {
    final store=StudyProgressStore()..initialized=true;
    final now=DateTime.now();
    final day='${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
    Future<void> render() => tester.pumpWidget(MaterialApp(home:TodayPage(studyStore:store,openStudy:(){})));
    await render();
    expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value,0.0);
    expect(find.text('Obiettivo di oggi: 0/10 risposte'),findsOneWidget);
    store.dailyCount[day]=5;
    await render();
    expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value,0.5);
    store.dailyCount[day]=12;
    await render();
    expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value,1.0);
    expect(find.text('Obiettivo raggiunto!'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  testWidgets('quiz ignores duplicate stale answer callbacks while saving', (tester) async {
    final store=_DeferredProgress();
    await tester.pumpWidget(MaterialApp(home:StudyQuizSession(store:store,questions:const [_question],title:'Quiz')));
    final tap=tester.widget<ListTile>(find.widgetWithText(ListTile,'Corretta')).onTap!;
    tap();tap();await tester.pump();
    expect(store.recorded,['synthetic']);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton,'Risultato')).onPressed,isNull);
    store.answerGate.complete();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton,'Risultato'));
    await tester.pumpAndSettle();
    expect(find.text('100%'),findsOneWidget);
    expect(store.recorded,['synthetic']);
    expect(tester.takeException(),isNull);
  });
  testWidgets('Study exam freezes selection and saves one final result', (tester) async {
    final store=_DeferredProgress();
    await tester.pumpWidget(MaterialApp(home:StudyQuizSession(store:store,questions:const [_question],title:'Esame',examMode:true)));
    await tester.tap(find.text('Corretta'));await tester.pump();
    final submit=tester.widget<FilledButton>(find.widgetWithText(FilledButton,'Risultato')).onPressed!;
    submit();submit();await tester.pump();
    expect(store.recorded,['synthetic']);expect(store.examResults,isEmpty);
    store.answerGate.complete();await tester.pump();await tester.pump(const Duration(milliseconds:1));await tester.pump();
    expect(store.examResults,[100]);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton,'Termina')).onPressed,isNull);
    store.resultGate.complete();await tester.pumpAndSettle();
    expect(find.text('100%'),findsOneWidget);expect(store.examResults,[100]);expect(tester.takeException(),isNull);
  });
  testWidgets('ExamPro waits for submitted answer during timeout and never scores twice', (tester) async {
    final store=_DeferredProgress();
    await tester.pumpWidget(MaterialApp(home:ExamProSession(store:store,questions:const [_question,_second],title:'Esame Pro',duration:const Duration(seconds:1))));
    await tester.tap(find.text('Corretta'));await tester.pump();
    final submit=tester.widget<FilledButton>(find.widgetWithText(FilledButton,'Prossima')).onPressed!;
    submit();submit();await tester.pump();expect(store.recorded,['synthetic']);
    await tester.pump(const Duration(seconds:1));expect(find.text('Risultato esame'),findsNothing);expect(store.examResults,isEmpty);
    store.answerGate.complete();await tester.pump();await tester.pump(const Duration(milliseconds:1));await tester.pump();
    expect(store.examResults,[50]);expect(find.text('50%'),findsOneWidget);
    expect(find.text('Esame terminato prima del completamento: 1 risposte registrate.'),findsOneWidget);
    store.resultGate.complete();await tester.pumpAndSettle();
    expect(store.examResults,[50]);expect(store.recorded,['synthetic']);expect(tester.takeException(),isNull);
  });
  testWidgets('ExamPro timeout without submitted answer records zero', (tester) async {
    final store=_DeferredProgress();
    await tester.pumpWidget(MaterialApp(home:ExamProSession(store:store,questions:const [_question],title:'Esame Pro',duration:const Duration(seconds:1))));
    await tester.tap(find.text('Corretta'));await tester.pump();await tester.pump(const Duration(seconds:1));await tester.pump(const Duration(milliseconds:1));
    expect(store.recorded,isEmpty);expect(store.examResults,[0]);
    expect(find.text('Esame terminato prima del completamento: 0 risposte registrate.'),findsOneWidget);
    store.resultGate.complete();await tester.pumpAndSettle();
    expect(store.examResults,[0]);expect(tester.takeException(),isNull);
  });
  testWidgets('ExamPro timeout closes only exit dialog and persists one result', (tester) async {
    final store=_DeferredProgress();
    await tester.pumpWidget(MaterialApp(home:Builder(builder:(context)=>Scaffold(body:FilledButton(
      onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>ExamProSession(store:store,questions:const [_question],title:'Esame Pro',duration:const Duration(seconds:3)))),
      child:const Text('Apri esame'),
    )))));
    await tester.tap(find.text('Apri esame'));await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));await tester.pumpAndSettle();
    expect(find.text('Uscire dall’esame?'),findsOneWidget);
    await tester.pump(const Duration(seconds:3));
    await tester.pump(const Duration(milliseconds:1));await tester.pumpAndSettle();
    expect(find.text('Uscire dall’esame?'),findsNothing);
    expect(find.text('Risultato esame'),findsOneWidget);
    expect(find.text('Tempo scaduto.'),findsOneWidget);
    expect(store.recorded,isEmpty);expect(store.examResults,[0]);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton,'Termina')).onPressed,isNull);
    store.resultGate.complete();await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds:1));
    expect(store.examResults,[0]);expect(tester.takeException(),isNull);
    await tester.tap(find.text('Termina'));await tester.pumpAndSettle();
    expect(find.text('Apri esame'),findsOneWidget);
  });
  testWidgets('ExamPro explicit confirmed exit before timeout saves no result', (tester) async {
    final store=_DeferredProgress();
    await tester.pumpWidget(MaterialApp(home:Builder(builder:(context)=>Scaffold(body:FilledButton(
      onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>ExamProSession(store:store,questions:const [_question],title:'Esame Pro',duration:const Duration(seconds:5)))),
      child:const Text('Apri esame'),
    )))));
    await tester.tap(find.text('Apri esame'));await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));await tester.pumpAndSettle();
    await tester.tap(find.text('Esci'));await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds:5));
    expect(find.text('Apri esame'),findsOneWidget);
    expect(find.text('Risultato esame'),findsNothing);
    expect(store.examResults,isEmpty);expect(store.recorded,isEmpty);expect(tester.takeException(),isNull);
  });
  testWidgets('Quiz uncertain write is not retried automatically', (tester) async {
    final store=_DeferredProgress();
    await tester.pumpWidget(MaterialApp(home:StudyQuizSession(store:store,questions:const [_question],title:'Quiz')));
    final tap=tester.widget<ListTile>(find.widgetWithText(ListTile,'Corretta')).onTap!;
    tap();await tester.pump();store.answerGate.completeError(StateError('synthetic write failure'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Salvataggio non confermato'),findsOneWidget);
    tap();await tester.pump();expect(store.recorded,['synthetic']);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton,'Risultato')).onPressed,isNull);
    expect(tester.takeException(),isNull);
  });
  testWidgets('Release Center reset handles failure and repaints confirmed progress', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var writes=0;
    Completer<bool>? gate;
    final store=StudyProgressStore(writeString:(key,value) async {
      writes++;
      return gate==null?true:await gate!.future;
    });
    addTearDown(store.dispose);
    await store.recordAnswer(_question,true);
    await tester.pumpWidget(MaterialApp(home:ReleaseCenterPage(studyStore:store)));
    final button=find.text('Azzera progressi Smart Study');
    await tester.scrollUntilVisible(button, 400);
    await tester.tap(button);
    await tester.pumpAndSettle();
    gate=Completer<bool>();
    await tester.tap(find.text('Azzera'));
    await tester.pumpAndSettle();
    expect(writes,2);
    expect(tester.widget<OutlinedButton>(find.ancestor(of:find.text('Azzeramento in corso…'),matching:find.byWidgetPredicate((widget)=>widget is OutlinedButton)).first).onPressed,isNull);
    expect(store.xp,10);
    gate!.complete(false);
    await tester.pumpAndSettle();
    expect(tester.takeException(),isNull);
    expect(find.text('Azzeramento non confermato. I progressi visualizzati non sono cambiati.'),findsOneWidget);
    expect(store.xp,10);
    expect(button,findsOneWidget);
    await tester.pump(const Duration(seconds:5));
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    gate=Completer<bool>();
    await tester.tap(find.text('Azzera'));
    await tester.pumpAndSettle();
    expect(writes,3);
    gate!.complete(true);
    await tester.pumpAndSettle();
    expect(store.xp,0);
    expect(find.text('Progressi Smart Study azzerati.'),findsOneWidget);
    final statRow=find.ancestor(of:find.text('XP'),matching:find.byType(Row)).first;
    expect(find.descendant(of:statRow,matching:find.text('10')),findsNothing);
    expect(find.descendant(of:statRow,matching:find.text('0')),findsNWidgets(2));
    expect(tester.takeException(),isNull);
  });
  test('real progress store does not silently accept false write outcomes', () async {
    var writes=0;
    final store=StudyProgressStore(writeString:(key,value) async {writes++;return false;});
    await expectLater(store.recordAnswer(_question,true),throwsStateError);
    expect(writes,1);
    await expectLater(store.recordExam(100),throwsStateError);
    expect(writes,2);
  });
  test('failed progress is never included in a later successful write', () async {
    var fail=true;
    String? durable;
    final store=StudyProgressStore(writeString:(key,value) async {
      if(fail)return false;
      durable=value;return true;
    });
    addTearDown(store.dispose);
    await expectLater(store.recordAnswer(_question,true),throwsStateError);
    expect(store.todayCount,0);
    expect(store.attempts,isEmpty);
    expect(store.xp,0);
    await expectLater(store.recordExam(100),throwsStateError);
    expect(store.examScores,isEmpty);
    fail=false;
    await store.recordAnswer(_second,false);
    final data=jsonDecode(durable!) as Map<String,dynamic>;
    expect(data['attempts'],{'synthetic2':1});
    expect(data['examScores'],isEmpty);
    expect(store.todayCount,1);
    expect(store.xp,3);
  });
  test('queued writes expose only committed state and survive a failed predecessor', () async {
    final first=Completer<bool>();
    var writes=0;
    final store=StudyProgressStore(writeString:(key,value) async {
      writes++;return writes==1?first.future:true;
    });
    addTearDown(store.dispose);
    final a=store.recordAnswer(_question,true);
    final checked=expectLater(a,throwsStateError);
    final b=store.recordAnswer(_second,true);
    await Future<void>.delayed(Duration.zero);
    expect(writes,1);
    expect(store.xp,0);
    first.complete(false);
    await checked;
    await b;
    expect(writes,2);
    expect(store.attempts,{'synthetic2':1});
    expect(store.xp,10);
  });
  test('Atlas failed writes, clear and reset leave confirmed progress unchanged', () async {
    var allow=true;
    final store=StudyProgressStore(writeString:(key,value) async=>allow);
    addTearDown(store.dispose);
    await store.recordAtlasAnswer('region','structure',false);
    allow=false;
    await expectLater(store.recordAtlasAnswer('region','second',true),throwsStateError);
    await expectLater(store.clearAtlasError('structure'),throwsStateError);
    await expectLater(store.reset(),throwsStateError);
    expect(store.atlasStructureErrors,{'structure':1});
    expect(store.atlasRegionAttempts,{'region':1});
    expect(store.todayCount,1);
    expect(store.xp,2);
  });
  test('Atlas favorites cannot write before durable initialization and preserve legacy ids', () async {
    final firstRead=Completer<List<String>?>();
    List<String> stored=['legacy-name','Cranio'];
    var reads=0,writes=0;
    final store=AtlasFavoritesStore(read:() async {
      if(++reads==1)return firstRead.future;
      return List.of(stored);
    },write:(value) async {writes++;stored=List.of(value);return true;});
    addTearDown(store.dispose);
    final loading=store.reload();
    expect(store.busy,isTrue);
    expect(await store.setFavorite('Cuore',true),isFalse);
    expect(writes,0);
    firstRead.complete(List.of(stored));
    expect(await loading,isTrue);
    expect(store.favorites,{'legacy-name','Cranio'});
    expect(await store.setFavorite('Cuore',true),isTrue);
    expect(store.favorites,{'legacy-name','Cranio','Cuore'});
    expect(stored,['Cranio','Cuore','legacy-name']);
    expect(writes,1);
    expect(await store.setFavorite('Cuore',true),isTrue);
    expect(writes,1);
    final unreadable=AtlasFavoritesStore(read:() async=>throw StateError('invalid preference'),
      write:(_) async {writes++;return true;});
    addTearDown(unreadable.dispose);
    expect(await unreadable.reload(),isFalse);
    expect(unreadable.ready,isFalse);
    expect(await unreadable.setFavorite('Cuore',true),isFalse);
    expect(writes,1);
  });

  test('Atlas favorites false or thrown outcomes require exact readback and explicit reload', () async {
    List<String> stored=['Cranio'];
    var writes=0,mode=0;
    final store=AtlasFavoritesStore(read:() async=>List.of(stored),write:(value) async {
      writes++;
      if(mode==0)return false;
      if(mode==1){stored=List.of(value);throw StateError('committed but threw');}
      if(mode==2){stored=List.of(value);return false;}
      stored=['unexpected-legacy'];return true;
    });
    addTearDown(store.dispose);
    expect(await store.reload(),isTrue);
    expect(await store.setFavorite('Cuore',true),isFalse);
    expect(store.failed,isTrue);
    expect(store.favorites,{'Cranio'});
    expect(await store.setFavorite('Fegato',true),isFalse);
    expect(writes,1);
    expect(await store.reload(),isTrue);
    mode=1;
    expect(await store.setFavorite('Cuore',true),isTrue);
    expect(store.favorites,{'Cranio','Cuore'});
    mode=2;
    expect(await store.setFavorite('Fegato',true),isTrue);
    expect(store.favorites,{'Cranio','Cuore','Fegato'});
    mode=3;
    expect(await store.setFavorite('Cranio',false),isFalse);
    expect(store.favorites,{'Cranio','Cuore','Fegato'});
    expect(store.failed,isTrue);
    expect(await store.setFavorite('Cuore',false),isFalse);
    expect(writes,4);
    expect(await store.reload(),isTrue);
    expect(store.favorites,{'unexpected-legacy'});
  });

  test('Atlas favorites serializes concurrent pages and reopen without losing other names', () async {
    final queue=LearningPathWriteQueue();
    final entered=Completer<void>(), release=Completer<void>();
    List<String> stored=['legacy-name'];
    var writes=0;
    Future<List<String>?> read() async=>List.of(stored);
    Future<bool> write(List<String> value) async {
      writes++;
      if(writes==1){entered.complete();await release.future;}
      stored=List.of(value);return true;
    }
    final first=AtlasFavoritesStore(read:read,write:write,writeQueue:queue);
    final second=AtlasFavoritesStore(read:read,write:write,writeQueue:queue);
    final reopened=AtlasFavoritesStore(read:read,write:write,writeQueue:queue);
    addTearDown(second.dispose);addTearDown(reopened.dispose);
    await first.reload();await second.reload();
    final a=first.setFavorite('Cranio',true);
    await entered.future;
    final b=second.setFavorite('Cuore',true);
    first.dispose();
    final c=reopened.reload();
    release.complete();
    expect(await a,isTrue);expect(await b,isTrue);expect(await c,isTrue);
    expect(stored,['Cranio','Cuore','legacy-name']);
    expect(reopened.favorites,{'legacy-name','Cranio','Cuore'});
    expect(await second.setFavorite('Cuore',true),isTrue);
    expect(writes,2);
  });

  testWidgets('Atlas favorite sheet reflects only confirmed state and requires reload after failure', (tester) async {
    List<String> stored=[];
    final entered=Completer<void>(), release=Completer<void>();
    var writes=0;
    final store=AtlasFavoritesStore(read:() async=>List.of(stored),write:(value) async {
      writes++;
      if(writes==1){entered.complete();await release.future;stored=List.of(value);return true;}
      return false;
    });
    addTearDown(store.dispose);
    await store.reload();
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:Builder(builder:(context)=>
      TextButton(onPressed:()=>showModalBottomSheet<void>(context:context,builder:(_)=>
        SafeArea(child:AtlasFavoriteButton(store:store,name:'Cuore'))),child:const Text('Apri'))))));
    await tester.tap(find.text('Apri'));await tester.pumpAndSettle();
    final action=find.byKey(const ValueKey('atlas-favorite-action'));
    expect(find.text('Aggiungi ai preferiti'),findsOneWidget);
    await tester.tap(action);await tester.pump();
    await entered.future;
    expect(find.text('Salvataggio…'),findsOneWidget);
    expect(tester.widget<OutlinedButton>(action).onPressed,isNull);
    expect(store.favorites,isEmpty);
    release.complete();await tester.pumpAndSettle();
    expect(find.text('Preferito'),findsOneWidget);
    expect(stored,['Cuore']);
    await tester.tap(action);await tester.pumpAndSettle();
    expect(find.text('Preferiti non verificati'),findsOneWidget);
    expect(tester.widget<OutlinedButton>(action).onPressed,isNull);
    expect(store.favorites,{'Cuore'});
    await tester.tap(find.byKey(const ValueKey('atlas-favorite-reload')));await tester.pumpAndSettle();
    expect(find.text('Preferito'),findsOneWidget);
    expect(writes,2);
    expect(stored,['Cuore']);
    expect(tester.takeException(),isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('uncertain write readback confirms exact state or blocks ambiguous writes', () async {
    String? durable;
    var writes=0;
    var ambiguous=false;
    final store=StudyProgressStore(
      writeString:(key,value) async {
        writes++;durable=ambiguous?'not the proposed state':value;
        throw StateError('synthetic uncertainty');
      },
      readString:(key) async=>durable,
    );
    addTearDown(store.dispose);
    await store.recordAnswer(_question,true);
    expect(store.attempts,{'synthetic':1});
    ambiguous=true;
    await expectLater(store.recordAnswer(_second,true),throwsStateError);
    await expectLater(store.recordExam(100),throwsStateError);
    expect(writes,2);
    expect(store.attempts,{'synthetic':1});
    expect(store.examScores,isEmpty);
  });
}

const _question = StudyQuestionV2(id:'synthetic',category:'Test',prompt:'Domanda sintetica',explanation:'Spiegazione',answers:['Corretta','Errata'],correct:0);
const _second = StudyQuestionV2(id:'synthetic2',category:'Test',prompt:'Seconda domanda',explanation:'Spiegazione',answers:['Corretta','Errata'],correct:0);
class _DeferredProgress extends StudyProgressStore {
  final answerGate = Completer<void>();
  final resultGate = Completer<void>();
  final recorded = <String>[];
  final examResults = <int>[];
  @override Future<void> recordAnswer(StudyQuestionV2 q,bool ok) async {recorded.add(q.id);await answerGate.future;}
  @override Future<void> recordExam(int percent) async {examResults.add(percent);await resultGate.future;}
}
