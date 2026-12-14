<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>SeedLab Notebook – README</title>
<style>
:root{
  --green:#2E6B3F; --green-soft:#E6F0E8; --bg:#F6F4F0; --card:#FFFFFF;
  --text:#1F2A24; --muted:#5E6A63; --line:#E0DDD5; --code-bg:#F0EDE6;
  --amber:#F9A825; --amber-soft:#FFF4D6; --red:#C62828; --blue:#1565C0;
}
@media (prefers-color-scheme:dark){
  :root{
    --green:#6DB483; --green-soft:#1F3326; --bg:#151A17; --card:#1C2320;
    --text:#E7ECE8; --muted:#9AA6A0; --line:#2C3631; --code-bg:#222B27;
    --amber-soft:#3A3115; --red:#EF7C7C; --blue:#7DB2F0;
  }
}
*{box-sizing:border-box}
html{scroll-behavior:smooth;scroll-padding-top:20px}
body{margin:0;background:var(--bg);color:var(--text);
  font:16px/1.65 "Segoe UI",Roboto,"Helvetica Neue",Arial,sans-serif}
a{color:var(--green)}
.layout{display:grid;grid-template-columns:250px minmax(0,1fr);max-width:1180px;margin:0 auto}
nav.toc{position:sticky;top:0;align-self:start;height:100vh;overflow:auto;padding:32px 20px 32px 24px;border-right:1px solid var(--line)}
nav.toc .brand{display:flex;align-items:center;gap:10px;font-weight:700;margin-bottom:20px}
nav.toc .logo{width:34px;height:34px;border-radius:9px;background:var(--green);display:grid;place-items:center}
nav.toc .logo svg{width:20px;height:20px;fill:#fff}
nav.toc ul{list-style:none;margin:0;padding:0}
nav.toc li a{display:block;padding:5px 10px;border-radius:8px;text-decoration:none;color:var(--muted);font-size:14.5px}
nav.toc li a:hover,nav.toc li a:focus-visible{background:var(--green-soft);color:var(--green);outline:none}
main{padding:48px 40px 96px;min-width:0}
header.hero{margin-bottom:44px}
header.hero h1{font-size:clamp(30px,5vw,46px);line-height:1.1;margin:0 0 12px;letter-spacing:-.5px}
header.hero p.lead{font-size:19px;color:var(--muted);max-width:60ch;margin:0 0 20px}
.badges{display:flex;flex-wrap:wrap;gap:8px}
.badge{padding:4px 12px;border-radius:999px;background:var(--green-soft);color:var(--green);font-size:13.5px;font-weight:600}
section{margin-top:56px}
h2{font-size:27px;margin:0 0 14px;letter-spacing:-.2px;padding-bottom:8px;border-bottom:2px solid var(--green-soft)}
h3{font-size:19px;margin:28px 0 8px}
p{margin:0 0 14px;max-width:75ch}
ul,ol{padding-left:22px;margin:0 0 16px;max-width:75ch}
li{margin:4px 0}
code{background:var(--code-bg);padding:2px 6px;border-radius:5px;font:13.5px Consolas,"SFMono-Regular",Menlo,monospace}
pre{background:var(--code-bg);padding:16px 18px;border-radius:12px;overflow-x:auto;margin:0 0 18px;border:1px solid var(--line)}
pre code{background:none;padding:0;font-size:13.5px;line-height:1.55}
.table-wrap{overflow-x:auto;margin:0 0 18px;border:1px solid var(--line);border-radius:12px;background:var(--card)}
table{border-collapse:collapse;width:100%;font-size:15px}
th,td{padding:10px 14px;text-align:left;border-bottom:1px solid var(--line);vertical-align:top}
th{background:var(--green-soft);color:var(--green);font-weight:700;white-space:nowrap}
tr:last-child td{border-bottom:none}
.note{border-left:4px solid var(--amber);background:var(--amber-soft);padding:12px 16px;border-radius:0 10px 10px 0;margin:0 0 18px;max-width:75ch}
.note.info{border-color:var(--green);background:var(--green-soft)}
.note p:last-child{margin:0}
.swatches{display:flex;flex-wrap:wrap;gap:10px;margin:0 0 18px}
.sw{display:flex;align-items:center;gap:8px;padding:6px 12px 6px 6px;border:1px solid var(--line);border-radius:999px;background:var(--card);font-size:13.5px}
.sw i{width:22px;height:22px;border-radius:50%;display:block;border:1px solid rgba(0,0,0,.1)}
.grid2{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:16px;margin:0 0 18px}
.box{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:16px 18px}
.box h4{margin:0 0 8px;font-size:16px}
.box ul{margin:0;padding-left:18px}
footer{margin-top:64px;padding-top:20px;border-top:1px solid var(--line);color:var(--muted);font-size:14.5px}
@media (max-width:860px){
  .layout{grid-template-columns:1fr}
  nav.toc{position:static;height:auto;border-right:none;border-bottom:1px solid var(--line);padding:20px}
  nav.toc ul{display:flex;flex-wrap:wrap;gap:4px}
  main{padding:32px 20px 72px}
}
@media print{nav.toc{display:none}.layout{display:block}}
</style>
</head>
<body>
<div class="layout">

<nav class="toc" aria-label="Contents">
  <div class="brand">
    <span class="logo"><svg viewBox="0 0 24 24"><path d="M6.05,8.05c-2.73,2.73 -2.73,7.15 -0.02,9.88 1.47,-3.4 4.09,-6.24 7.36,-7.93 -2.77,2.34 -4.71,5.61 -5.39,9.32 2.6,1.23 5.8,0.78 7.95,-1.37C19.1,14.9 20,3 20,3S8.78,2.7 6.05,8.05z"/></svg></span>
    SeedLab Notebook
  </div>
  <ul>
    <li><a href="#overview">Overview</a></li>
    <li><a href="#features">Features</a></li>
    <li><a href="#screens">Screens</a></li>
    <li><a href="#stack">Tech stack</a></li>
    <li><a href="#architecture">Architecture</a></li>
    <li><a href="#data">Data model</a></li>
    <li><a href="#rules">Business rules</a></li>
    <li><a href="#calc">Calculations</a></li>
    <li><a href="#offline">Offline and sync</a></li>
    <li><a href="#build">Build an APK</a></li>
    <li><a href="#troubleshooting">Troubleshooting</a></li>
    <li><a href="#author">Author</a></li>
  </ul>
</nav>

<main>

<header class="hero">
  <h1>SeedLab Notebook</h1>
  <p class="lead">A phone notebook for testing seeds. Save a batch, run a germination experiment, record counts on each counting day, and compare batches of the same plant fairly.</p>
  <div class="badges">
    <span class="badge">Flutter</span>
    <span class="badge">Android</span>
    <span class="badge">BLoC</span>
    <span class="badge">Firebase</span>
    <span class="badge">Works offline</span>
    <span class="badge">Version 1.0.0</span>
  </div>
</header>

<section id="overview">
  <h2>Overview</h2>
  <p>People who save or buy seeds often test them loosely, for example ten seeds on a wet paper towel. The result stays in their head or on a scrap of paper. Where the seeds came from, how they were kept, how many were tested and on what medium are rarely written down, so one batch cannot be compared with another.</p>
  <p>SeedLab Notebook gives every batch and every experiment the same fixed record. The app works out the germination percentage and the average days to germinate by itself, shows batches of the same plant side by side, keeps photos on a timeline, and exports a PDF report.</p>

  <h3>Who it is for</h3>
  <div class="table-wrap"><table>
    <tr><th>User</th><th>Why they use it</th></tr>
    <tr><td>Seed library volunteers</td><td>Keep a list of donated batches and know the germination rate before lending them out.</td></tr>
    <tr><td>Small growers</td><td>Compare seed sellers or storage methods using real numbers.</td></tr>
    <tr><td>Home gardeners who save seeds</td><td>Find out whether saved seeds are worth planting next season.</td></tr>
  </table></div>

  <div class="note info"><p><strong>Results notice.</strong> Germination results depend on seed age, sample size and test conditions. The app always shows them as recorded test results, not as a promise about field results. The notice appears on the Experiment Dashboard, the Batch Comparison screen and the exported report.</p></div>
</section>

<section id="features">
  <h2>Features</h2>
  <div class="grid2">
    <div class="box"><h4>Account</h4><ul>
      <li>Sign up, log in, log out with email and password</li>
      <li>Password reset by email</li>
      <li>Session saved on the phone</li>
      <li>Delete account (password check)</li>
    </ul></div>
    <div class="box"><h4>Seed batches</h4><ul>
      <li>Plant, type, source, bought or collected, date, storage, notes, stock</li>
      <li>Edit, hide (archive) and delete</li>
      <li>Search and filters (All, Fridge, Shelf, Archived)</li>
    </ul></div>
    <div class="box"><h4>Plant name search</h4><ul>
      <li>Scientific names from the GBIF Species API</li>
      <li>Results cached on the phone for 30 days</li>
      <li>Type the name by hand when offline (saved as “Not checked”)</li>
    </ul></div>
    <div class="box"><h4>Experiments</h4><ul>
      <li>Fixed setup: sample size, medium, temperature, start date</li>
      <li>Status: Running, Completed, Cancelled, and Reopen</li>
      <li>Starting an experiment lowers the batch stock</li>
    </ul></div>
    <div class="box"><h4>Observations</h4><ul>
      <li>New germinated and failed counts with live day number and seeds left</li>
      <li>One observation per date</li>
      <li>Optional note and photo</li>
    </ul></div>
    <div class="box"><h4>Results</h4><ul>
      <li>Germination percentage, average days, seeds left, days passed</li>
      <li>Running-total line chart</li>
      <li>Batch Comparison for 2 to 4 batches with a bar chart and warnings</li>
    </ul></div>
    <div class="box"><h4>Photos</h4><ul>
      <li>Camera or gallery, saved in the app’s private folder</li>
      <li>Photo timeline grouped by counting day</li>
      <li>Optional backup to Cloudinary with status badges and retry</li>
    </ul></div>
    <div class="box"><h4>Report</h4><ul>
      <li>PDF with batch details, setup, observations, results, chart and photos</li>
      <li>Opens the Android share menu</li>
    </ul></div>
  </div>
</section>

<section id="screens">
  <h2>Screens</h2>
  <p>Four bottom tabs (Library, Experiments, Compare, Settings) and full-screen pages for forms and details.</p>
  <div class="table-wrap"><table>
    <tr><th>Group</th><th>Screens</th></tr>
    <tr><td>Start</td><td>Native splash (flutter_native_splash), Onboarding with 3 intro cards</td></tr>
    <tr><td>Authentication</td><td>Login, Sign up, Forgot password</td></tr>
    <tr><td>Seed batches</td><td>Seed Library, Add or Edit Batch, Plant Search, Batch Detail</td></tr>
    <tr><td>Experiments</td><td>Experiments List, New Experiment, Experiment Dashboard, Observation Entry</td></tr>
    <tr><td>Results</td><td>Batch Comparison, Photo Timeline, Photo Viewer, Export Report</td></tr>
    <tr><td>Settings</td><td>Profile, temperature unit, photo backup, log out, delete account</td></tr>
  </table></div>

  <h3>Visual theme</h3>
  <div class="swatches">
    <span class="sw"><i style="background:#2E6B3F"></i>Primary green #2E6B3F</span>
    <span class="sw"><i style="background:#E6F0E8"></i>Light green #E6F0E8</span>
    <span class="sw"><i style="background:#F6F4F0"></i>Background #F6F4F0</span>
    <span class="sw"><i style="background:#1F2A24"></i>Dark text #1F2A24</span>
    <span class="sw"><i style="background:#C62828"></i>Error #C62828</span>
    <span class="sw"><i style="background:#F9A825"></i>Warning #F9A825</span>
    <span class="sw"><i style="background:#2E7D32"></i>Success #2E7D32</span>
    <span class="sw"><i style="background:#1565C0"></i>Running #1565C0</span>
  </div>
  <p>Material 3, body text at least 14 sp, tap targets at least 48 dp, and status is never shown by colour alone: a text label always sits next to it.</p>
</section>

<section id="stack">
  <h2>Tech stack</h2>
  <div class="table-wrap"><table>
    <tr><th>Area</th><th>Choice</th></tr>
    <tr><td>Framework</td><td>Flutter (Android only)</td></tr>
    <tr><td>State management</td><td><code>flutter_bloc</code> with events and states, <code>bloc_concurrency</code> for <code>restartable()</code> and <code>droppable()</code></td></tr>
    <tr><td>Navigation</td><td><code>go_router</code> with a bottom-tab shell and an auth redirect</td></tr>
    <tr><td>Login</td><td>Firebase Authentication (email and password)</td></tr>
    <tr><td>Database</td><td>Cloud Firestore with offline persistence</td></tr>
    <tr><td>Plant names</td><td>GBIF Species API through <code>dio</code></td></tr>
    <tr><td>Local cache</td><td><code>sqflite</code> (plant search cache), <code>shared_preferences</code> (small settings)</td></tr>
    <tr><td>Photos</td><td><code>image_picker</code>, <code>path_provider</code>, <code>permission_handler</code>; backup to Cloudinary</td></tr>
    <tr><td>Charts</td><td><code>fl_chart</code> (running total) and plain Flutter widgets (comparison bars)</td></tr>
    <tr><td>PDF</td><td><code>pdf</code> and <code>printing</code></td></tr>
    <tr><td>Other</td><td><code>connectivity_plus</code>, <code>intl</code>, <code>crypto</code>, <code>flutter_native_splash</code></td></tr>
    <tr><td>Tests</td><td><code>flutter_test</code>, <code>bloc_test</code>, <code>mocktail</code></td></tr>
  </table></div>
  <p>The project does not use Equatable. States and models are plain Dart classes.</p>
</section>

<section id="architecture">
  <h2>Architecture</h2>
  <p>Screens only talk to blocs. Blocs only talk to repositories. Repositories are the only place that touches Firestore, GBIF, the phone’s storage or Cloudinary. Calculations are plain Dart functions so they can be tested without a phone.</p>
<pre><code>lib/
├── main.dart
├── firebase_options.dart
├── app/            app.dart, app_router.dart, shell_scaffold.dart, theme/
├── core/
│   ├── constants/  app_constants, enums, strings
│   ├── calculations/  germination_calculator, seed_age
│   ├── validators/    auth, batch, experiment, observation
│   ├── errors/        failures (sealed), error_mapper
│   └── utils/         date_utils, debouncer, temperature
├── data/
│   ├── models/        app_user, batch, experiment, observation,
│   │                  observation_photo, species, comparison_result
│   ├── sources/       firestore, auth, gbif_api, species_cache_db,
│   │                  photo_store, photo_backup_source, prefs
│   └── repositories/  auth, batch, experiment, observation,
│                      species, photo, comparison, settings
├── logic/          one folder per feature: *_bloc, *_event, *_state
├── services/       connectivity, permission, report_pdf
└── presentation/
    ├── screens/    splash, auth, library, batch, experiments,
    │               comparison, photos, report, settings
    └── widgets/    common, library, experiments, charts, photos</code></pre>

  <h3>How errors travel</h3>
  <p>Repositories catch low-level errors and throw a <code>Failure</code> (network, timeout, permission, rule and so on) through <code>ErrorMapper</code>. A bloc catches it and puts a plain message in its state. The screen shows that message under the field, in a snackbar, or as a full-screen error with Retry.</p>

  <h3>Bloc conventions</h3>
  <ul>
    <li>Plant search uses <code>restartable()</code> with a 500 ms wait, so an old request is dropped when a new key is typed.</li>
    <li>Save, Start and Delete use <code>droppable()</code>, so a double tap never creates two records.</li>
    <li>Firestore streams are read with <code>emit.forEach</code>.</li>
    <li>Snackbars use a <code>messageTick</code> counter in the state so the same message can be shown twice.</li>
  </ul>
</section>

<section id="data">
  <h2>Data model</h2>
  <p>All data of one user lives under that user’s own path. Nothing is shared between users.</p>
<pre><code>users/{uid}
users/{uid}/batches/{batchId}
users/{uid}/experiments/{experimentId}
users/{uid}/experiments/{experimentId}/observations/{yyyy-MM-dd}</code></pre>
  <div class="table-wrap"><table>
    <tr><th>Collection</th><th>Main fields</th></tr>
    <tr><td>users</td><td>displayName, email, tempUnit, photoBackupEnabled, createdAt</td></tr>
    <tr><td>batches</td><td>species, speciesKey, verified, variety, source, acquiredType, acquiredDate, storageCondition, storageNotes, quantityOnHand, experimentCount, archived, createdAt, updatedAt</td></tr>
    <tr><td>experiments</td><td>batchId, species and storage copied from the batch, sampleSize, medium, temperatureC, startDate, status, totalGerminated, totalFailed, germinationPercent, meanGerminationDays, lastObservationDate, endDate, notes</td></tr>
    <tr><td>observations</td><td>date, newGerminated, failed, note, photos (id, localPath, remoteUrl, status), createdAt, updatedAt</td></tr>
  </table></div>
  <p>The observation document id is its date, so “one observation per date” is enforced by the database itself. Temperature is always stored in Celsius, and the Fahrenheit option only changes how it is shown. Photo files stay on the phone, and Firestore keeps only the path, the backup status and the Cloudinary link.</p>
  <p>On the phone only: a <code>species_cache</code> SQLite table and two small preferences, <code>onboarding_seen</code> and <code>tempUnit</code>.</p>
</section>

<section id="rules">
  <h2>Business rules</h2>
  <ol>
    <li>A user reads and changes only their own data.</li>
    <li>A batch needs a plant name, a date and a way of keeping the seeds.</li>
    <li>An experiment belongs to exactly one batch.</li>
    <li>Starting an experiment lowers the batch stock by the sample size. If stock was entered and the sample is larger, it cannot start.</li>
    <li>Cancelling does not give the seeds back to the stock.</li>
    <li>Setup fields are locked once the first observation is saved.</li>
    <li>One observation per date per experiment.</li>
    <li>Germinated plus failed can never exceed the sample size.</li>
    <li>Results are always worked out from saved observations. A percentage cannot be typed in.</li>
    <li>Only Completed experiments are compared, and only batches of the same plant, from different batches.</li>
    <li>A batch with experiments cannot be deleted, only hidden.</li>
    <li>A Completed experiment accepts no new observations until it is reopened.</li>
  </ol>

  <h3>Input limits</h3>
  <div class="table-wrap"><table>
    <tr><th>Field</th><th>Rule</th></tr>
    <tr><td>Plant</td><td>Required, 2 to 100 characters</td></tr>
    <tr><td>Type, Source</td><td>Optional, up to 100 characters</td></tr>
    <tr><td>Date got</td><td>Required, not in the future</td></tr>
    <tr><td>Seeds in stock</td><td>Optional whole number, 0 to 100000</td></tr>
    <tr><td>Sample size</td><td>Whole number 1 to 1000, not above stock</td></tr>
    <tr><td>Temperature</td><td>0 to 45 °C</td></tr>
    <tr><td>Start date</td><td>Not in the future, not before the date the seeds were got</td></tr>
    <tr><td>Observation date</td><td>Not before start, not in the future, no repeated date</td></tr>
    <tr><td>Password</td><td>At least 8 characters</td></tr>
  </table></div>
</section>

<section id="calc">
  <h2>Calculations</h2>
  <div class="table-wrap"><table>
    <tr><th>Value</th><th>Formula</th></tr>
    <tr><td>Seeds left</td><td>sample size − total germinated − total failed (never below 0)</td></tr>
    <tr><td>Germination percentage</td><td>total germinated ÷ sample size × 100, one decimal</td></tr>
    <tr><td>Day number</td><td>count date − start date in whole days (start date is day 0)</td></tr>
    <tr><td>Average days</td><td>sum of (new germinated × day number) ÷ total germinated. Shown as “Not available” when nothing germinated.</td></tr>
    <tr><td>Seed age</td><td>start date − acquired date. A true age only for collected seeds.</td></tr>
  </table></div>
  <h3>Worked example</h3>
  <p>Sample size 50. Day 3: 10 new, day 5: 15 new, day 7: 10 new, no failures.</p>
<pre><code>Total germinated = 10 + 15 + 10 = 35      Seeds left = 50 − 35 = 15
Germination      = 35 / 50 × 100 = 70.0 %
Average days     = (10×3 + 15×5 + 10×7) / 35 = 175 / 35 = 5.0</code></pre>
  <p>Entering 20 new seeds on day 9 is refused with “Only 15 seeds remain”. The example is covered by a unit test in <code>test/core/calculations_test.dart</code>.</p>
</section>

<section id="offline">
  <h2>Offline and sync</h2>
  <ul>
    <li>Batches, experiments and observations can be added, edited and viewed without internet. They are saved on the phone first and update online later.</li>
    <li>A thin grey banner shows “You are offline. Changes will update later.”</li>
    <li>Saving an observation and updating the experiment totals happen in one Firestore write batch, so they stay in step even offline.</li>
    <li>Login and password reset need internet. After the first login the saved session lets the app open offline.</li>
    <li>If the same field is changed on two phones, the last change wins.</li>
  </ul>
</section>

<section id="build">
  <h2>Build an APK</h2>
<pre><code>flutter clean
flutter pub get
flutter build apk --release</code></pre>
  <p>The file is created at <code>build\app\outputs\flutter-apk\app-release.apk</code>. For a smaller file per phone type use <code>flutter build apk --split-per-abi</code> and install <code>app-arm64-v8a-release.apk</code> on most modern phones. This is signed with the debug key, which is fine for sharing. A Play Store upload needs a release keystore.</p>
</section>

<section id="troubleshooting">
  <h2>Troubleshooting</h2>
  <div class="table-wrap"><table>
    <tr><th>Problem</th><th>Fix</th></tr>
    <tr><td>“You do not have access to this item” on Seed Library</td><td>Firestore rules are not published, or the database does not exist. Publish the Firestore rules.</td></tr>
    <tr><td>Build fails: plugin requires Android SDK 37</td><td>Use <code>permission_handler: ^11.3.1</code>, then <code>flutter clean</code> and run again.</td></tr>
    <tr><td>“Page not found”, <code>no routes for location: /</code></td><td>The router needs a route for <code>/</code>. Use the router in <code>app_router.dart</code> and restart the app. Hot reload does not rebuild the router.</td></tr>
    <tr><td><code>restartable</code> or <code>droppable</code> shows a red line</td><td>Run <code>flutter pub add bloc_concurrency</code> and import <code>package:bloc_concurrency/bloc_concurrency.dart</code>.</td></tr>
    <tr><td>Compare tab is empty</td><td>Two different batches of the same plant, both Completed, are needed. Pull down to refresh.</td></tr>
    <tr><td>Photo stays “On phone”</td><td>Turn on Photo backup in Settings and tap Back up now.</td></tr>
    <tr><td>Cloudinary 401 Invalid Signature</td><td>Check the API Key and Secret, and set the phone clock to automatic.</td></tr>
    <tr><td>White screen at start on a real phone</td><td>Debug builds start slowly. Try <code>flutter run --release</code> and make sure <code>preserve()</code> and <code>remove()</code> are in <code>main.dart</code>.</td></tr>
    <tr><td><code>flutterfire</code> is not recognised</td><td>Add <code>%LOCALAPPDATA%\Pub\Cache\bin</code> to PATH and open a new terminal.</td></tr>
  </table></div>
</section>

<section id="author">
  <h2>Author</h2>
  <p><strong>Zakirullah</strong><br>Advanced Flutter Internship, Cyphernex<br>Project: SeedLab Notebook, Seed Testing and Germination Notebook App</p>
</section>

<footer>SeedLab Notebook 1.0.0. Test results shown in the app are recorded test results, not a promise about field results.</footer>

</main>
</div>
</body>
</html>
