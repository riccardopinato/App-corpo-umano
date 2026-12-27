# Corpo Umano — matrice Data Safety (solo sorgente)

**SOURCE_ONLY_DATA_FLOW_INVENTORY / NOT APPROVED.** Esaminato `riccardopinato/App-corpo-umano@890b3345eef503bef360043c7442d537dd3c917e`. Non si tratta di dichiarazione Play o privacy policy approvata; nessun PASS.

| N. | Flusso o superficie da riconciliare |
|---|---|
| 1 | shared_preferences locale: verificare quali progressi o preferenze salvano i moduli e come possono essere cancellati/esportati. |
| 2 | Asset SVG e immagini anatomiche in assets/anatomy: provenienza/diritti e verifica di contenuto educativo; i file non provano assenza di SDK terzi. |
| 3 | Flutter Android scaffold viene generato da workflow: merged manifest e permessi non deducibili soltanto dal pubspec. |
| 4 | Contenuti anatomici potrebbero essere interpretati come informazioni sulla salute: verificare se dichiarazione Health apps è necessaria, senza fare claim terapeutici. |

Provenienza: `README.md`, `pubspec.yaml`, `lib/main.dart`, `lib/histology.dart`, `lib/games_v2.dart`, `release-kit/PLAY_PREPARATION.md`.

- [ ] Censire SDK transitivi, eventuali account/cloud, dati di utenti e minori se presenti, retention/export, backup e Google Play Data Safety sul bundle finale.
- [ ] Confermare posizione dei dati, flussi di rete reali, manifest unificato, autorizzazioni revocabili e cancellazione.
- [ ] Pubblicazione policy specifica HTTPS e accessibile in-app, questionari approvati dal titolare.

## Riconciliazione sorgente — progressi didattici ed Exam & Study Pro

Sorgente `305ad07c713824a3f2d45226dc7237dd6d00f512` (#20); nessuna prova del bundle finale.

- `lib/smart_study.dart` (blob `db9e13f88d97f710f07b5542b396878a86870b7b`) persiste tramite SharedPreferences un JSON con tentativi e risposte corrette per identificativo di domanda, intervalli/ripassi e date, conteggi giornalieri, errori per regione/struttura dell'atlante, XP, streak, ultimo giorno di studio e punteggi degli esami (al massimo 20 inserimenti mantenuti dal percorso di registrazione). Il reset sorgente azzera questi progressi; non prova cancellazione di ogni archivio o copia di backup.
- `lib/atlas_favorites.dart` (blob `c4c56a9cd73ed481e794c27e98bb8616f6a8faa4`) salva separatamente una lista di preferiti anatomici. `lib/exam_pro.dart` (blob `4fa552d5717206222d2a52a037430cd04a7376c6`) usa il pool di domande e lo storico per analisi ed Error Notebook; il nome del modulo non dimostra IAP o account. Questi sono dati d'uso/studio, non una raccolta dimostrata di dati clinici dell'utente. Verificare pubblico/minori, documentare controllo e conservazione reali, senza inferire una risposta Health apps definitiva.
- `.github/workflows/build-apk.yml` (blob `4b46582d24b58fb343fb9e15e90461f5928378c4`) genera Android e scarica SVG Wikimedia nel bundle in fase di build; ciò non prova traffico runtime dell'app, né certifica provenienza/licenze. `pubspec.yaml` (blob `f3e131bd603022d7f569ccda7e4b7a37076faa6a`) dichiara Flutter, flutter_svg e shared_preferences; il merged manifest, SDK transitivi, comportamento backup/D2D, traffico e cifratura a riposo del bundle finale restano non verificati.
- Rimangono invariati il HOLD dei contenuti/diritti (#9), l'obbligo di accuratezza anatomica e i gate legali/Play. Nessuna attestazione di licenza, contenuto medico, pubblicabilità, firma, circolazione di dati o nuovo deployment.
