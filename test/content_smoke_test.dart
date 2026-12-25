import 'dart:async';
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

void main() {
  test('offline anatomy credits include five original records and CC BY-SA notice', () {
    expect(anatomyImageCredits, hasLength(5));
    expect(anatomyImageCredits.toSet(), hasLength(5));
    expect(anatomyImageCredits.every((credit) =>
        credit.contains('https://commons.wikimedia.org/wiki/File:')), isTrue);
    final sa = anatomyImageCredits.where((credit) => credit.contains('CC BY-SA 4.0'));
    expect(sa, hasLength(2));
    expect(sa.any((credit) => credit.contains('Tomáš Kebert')), isTrue);
    expect(sa.any((credit) => credit.contains('Medium69 e Jmarchn')), isTrue);
    expect(anatomyCreativeCommonsLicense, 'https://creativecommons.org/licenses/by-sa/4.0/');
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
  test('real progress store does not silently accept false write outcomes', () async {
    var writes=0;
    final store=StudyProgressStore(writeString:(key,value) async {writes++;return false;});
    await expectLater(store.recordAnswer(_question,true),throwsStateError);
    expect(writes,1);
    await expectLater(store.recordExam(100),throwsStateError);
    expect(writes,2);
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
