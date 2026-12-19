<div dir="rtl">

# كبسولة التيم — MindBloom (`course-lite`)

**ملخص سريع للمناقشة (تقرأه في 5 دقائق وتجاوب بثقة)**  
*الإصدار الحالي:* Flutter + Dart `^3.13.3` | State Management: `Cubit` (`flutter_bloc`) | Local DB: `Hive` | API: `Dio`

---

## 1. فكرة المشروع في سطرين + الخريطة السريعة

**MindBloom** هو تطبيق موبايل للأمهات بيساعدهم يتابعوا نمو وتطور أطفالهم من سن **0 لـ 8 سنين** في مكان واحد: ملفات الأطفال، مراحل النمو (`Milestones`)، يوميات الملاحظات (`Observations Diary`)، تقويم للتذكيرات (`Calendar`)، ومساعد ذكي **Bloom AI** مع حماية فورية للطوارئ (`123` إسعاف / `122` شرطة) — وكل ده شغال **Online** مع الـ API و**Offline** بالـ `Hive`.

**خريطة الشاشات السريعة:**
- **الـ 4 Bottom Tabs جوه `MainShell`:** `Home` (`HomeScreen`) | `Milestones` (`MilestonesScreen`) | `Calendar` (`CalendarScreen`) | `Bloom AI` (`AiAssistantScreen`).
- **الشاشات الأساسية التانية:** `SplashScreen` ← `WelcomeScreen` ← `LoginScreen` / `RegisterScreen` / `ForgotPasswordScreen` | `AddChildScreen` / `ChildProfileScreen` / `ChildSwitcherSheet` | `ObservationsDiaryScreen` | `ProfileScreen` | `EmergencyScreen`.

**مسار أي طلب جوه الأبلكيشن (احفظ السطر ده):**  
`UI Screen → Cubit → Repository → DataSource (Dio API / Hive) → State → UI`

---

## 2. استخدمنا إيه وليه؟ (Tech Stack & "Why")

| التقنية / الباكدج (الإصدار من `pubspec.yaml`) | استخدمناها في إيه؟ | اشمعنى دي؟ |
| :--- | :--- | :--- |
| **Simplified Feature-First Clean Architecture** | كل feature متقسمة `data/` و`domain/` و`presentation/` + فولدر `lib/core/` موحّد. | بتفصل الـ UI عن الـ logic والـ data بوضوح، وشلنا الطبقات الزيادة (الـ `Cubit` بيكلم الـ `Repository` مباشرة بـ `try/catch`) عشان الكود يبقى خفيف وسهل أي حد في التيم يشرحه. |
| **`flutter_bloc` `^9.1.1` (`Cubit`)** | إدارة الحالة في الـ 8 `Cubit`s بـ plain `abstract class` وحالات `Initial / Loading / Success / Error`. | أبسط وأخف من `BLoC` الكامل (مفيش event classes، بننادي method مباشرة)، وأنظف من `setState` اللي بتعيد بناء الشاشة كلها، وأوضح من `Provider` في تتبع حالات التحميل والخطأ. ومش محتاجين `Equatable` لأن كل `emit` لحالة جديدة بيعمل rebuild فوراً وبكود أقل. |
| **`hive` `^2.2.3` + `hive_flutter` `^1.1.0`** | قاعدة بيانات محلية عبر `LocalStorageService` فيها 6 `Box<String>` بتخزّن JSON جاهز (بدون `build_runner` أو `TypeAdapter`). | أسرع وأسهل بكتير من `sqflite` (مفيش SQL tables ولا migrations)، وبتشتغل محلياً 100% Offline جنب الباك-إند الخاص بينا عكس Firebase اللي بيحتاج سيرفرهم. |
| **`dio` `^5.11.1`** | `DioClient` + `AuthInterceptor` للـ Mother REST API (`15s/20s` timeout)، و`AiDioClient` لخدمة Bloom AI FastAPI `/chat` (`75s` timeout، بدون auth header بتاع السيرفر الرئيسي). | أقوى من `http` العادي عشان بتدعم `Interceptor` (بنحط الـ JWT تلقائي ونمسكه عند `401`)، و`baseUrl` موحّد، و`timeout` جاهز، ومعالجة أخطاء في مكان واحد (`DioClient.errorMessage`). |
| **`go_router` `^18.1.4`** | التنقل بين الشاشات و`StatefulShellRoute.indexedStack` للـ 4 Tabs جوه `MainShell`. | `indexedStack` بيحافظ على حالة كل تاب ومكان الـ scroll لما الأم تتنقل بين التابات من غير ما يعيد بناء الشاشة كل مرة. |
| **`get_it` `^9.3.0`** | Dependency Injection (Service Locator) في `lib/core/di/injection.dart`. | بنسجّل كل الـ repositories والـ storage والـ `Cubit`s في مكان واحد ونطلبها بـ `sl<...>()` بدل ما نعمل `new` جوه كل شاشة. |
| **`table_calendar` `^3.3.0`** | عرض التقويم الشهري والأسبوعي في `CalendarScreen`. | جاهز ومرن، بيدعم نقط الأحداث (`markerBuilder`) وتغيير بين Month/Week بسهولة. |
| **`shared_preferences` `^2.5.6`** | تخزين الـ JWT token (`AuthLocalDataSource`) و`ai_conv_id_<childId>` للشات. | مثالي للقيم الصغيرة البسيطة (String keys)، والبيانات الأكبر بتتحفظ في `Hive`. |
| **`url_launcher` `^6.3.2` + `image_picker` `^1.2.4`** | فتح أرقام الطوارئ `123` / `122` واختيار صورة اختيارية للطفل. | باكدجات رسمية خفيفة بتنفذ وظائف الموبايل الأساسية مباشرة. |

**الـ 6 Hive Boxes جوه `LocalStorageService` (`lib/core/storage/local_storage_service.dart`):**
1. `auth_box`: بيانات الأم (`AppUser` JSON) لـ session restore وقت الـ offline.
2. `children_box`: ليستة الأطفال متخزنة بمفتاح `parentId`.
3. `milestones_box`: مراحل النمو متخزنة بمفتاح `childId`.
4. `observations_box`: يوميات الملاحظات متخزنة بمفتاح `childId`.
5. `calendar_box`: كل التذكيرات ومهام الـ AI المتزامنة محلياً (`events`).
6. `ai_chat_box`: تاريخ شات Bloom AI متخزن بمفتاح `childId`.

---

## 3. ملخص الـ 8 Cubits (Cheat-Sheet)

| # | الـ Cubit (الملف) | مسؤول عن إيه؟ | الـ State Subclasses | المصدر |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `AuthCubit` (`auth_cubit.dart`) | جلسة المستخدم (`restoreSession`, `setAuthenticated`, `logout`). | `AuthInitial`, `AuthLoading`, `AuthSuccess`, `AuthUnauthenticated`, `AuthError` | `Dio` + `Hive` (`auth_box`) + `SharedPreferences` |
| 2 | `AuthFormCubit` (`auth_form_cubit.dart`) | فورم `login` / `register` / `sendPasswordReset`. | `AuthFormInitial`, `AuthFormLoading`, `AuthFormSuccess`, `AuthFormError` | `Dio` + `Hive` + `SharedPreferences` |
| 3 | `ChildrenCubit` (`children_cubit.dart`) | ليستة الأطفال والطفل النشط (`load`, `addChildToList`, `update`, `delete`, `selectChild`, `clear`). | `ChildrenInitial`, `ChildrenLoading`, `ChildrenSuccess`, `ChildrenError` | `Dio` + `Hive` (`children_box`) |
| 4 | `AddChildCubit` (`add_child_cubit.dart`) | فورم إضافة طفل (تاريخ الميلاد، النوع، الصورة محفوظين جوه الـ Cubit). | `AddChildInitial`, `AddChildLoading`, `AddChildSuccess`, `AddChildError` | `Dio` + `Hive` (`children_box`) |
| 5 | `MilestonesCubit` (`milestones_cubit.dart`) | تحميل وتحديث حالة الـ milestones (مع `_togglingIds` لمنع الضغط المكرر). | `MilestonesInitial`, `MilestonesLoading`, `MilestonesSuccess`, `MilestonesError` | `Dio` + `Hive` (`milestones_box`) |
| 6 | `ObservationsCubit` (`observations_cubit.dart`) | ملاحظات اليوميات، الفلترة بالـ category، والإضافة/التعديل/الحذف. | `ObservationsInitial`, `ObservationsLoading`, `ObservationsSuccess`, `ObservationsError` | `Dio` + `Hive` (`observations_box`) |
| 7 | `CalendarCubit` (`calendar_cubit.dart`) | التذكيرات، مهام الـ AI، الفلترة بالطفل، اليوم المختار، Snooze. | `CalendarInitial`, `CalendarLoading`, `CalendarSuccess`, `CalendarError` | `Hive` فقط (`calendar_box`) |
| 8 | `AiAssistantCubit` (`ai_assistant_cubit.dart`) | الشات مع Bloom AI، كشف الطوارئ المحلي، مسح الشات. | `AiAssistantInitial`, `AiAssistantLoading`, `AiAssistantSuccess`, `AiAssistantError` | `AiDioClient` (`/chat`) + `Hive` (`ai_chat_box`) + `SharedPreferences` |

---

## 4. إزاي الـ Offline Mode والطوارئ شغالين؟ (ملخص دقيقتين)

- **القاعدة الذهبية: Online-First + Offline Fallback**
  - **القراءة (`getChildren`, `getMilestonesForChild`, `getObservationsForChild`):** بيحاول يكلم `Dio` الأول ← لو نجح بيحفظ النسخة الجديدة في `Hive` ويرجعها ← لو فشل (مفيش نت) بيرجع الكاش من `Hive` (وبيطلع خطأ بس لو الكاش كمان فاضي).
  - **الكتابة (إضافة/تعديل/حذف طفل أو ملاحظة أو علامة milestone):** بيحاول يبعت لـ `Dio` ← لو `isNetworkError(e)` (في `app_types.dart` بتشيك على كلمات الاتصال والـ timeout) بيكمّل ويحدّث `Hive` محلياً عشان الشاشة تفضل شغالة من غير crash.
  - **الجلسة (`AuthRepositoryImpl`):** الـ JWT token في `SharedPreferences` واليوزر في `auth_box`. وقت فتح التطبيق لو مفيش نت ولسه في token، بيرجع اليوزر من `auth_box`. ولو السيرفر رجع `401` فالـ `AuthInterceptor` بيمسح الـ token فـ `auth_box` بيتمسح ويخرج لشاشة الترحيب. وفي `logout()` بينادي `storage.clearUserData()` ويمسح الـ 6 boxes كلها.
- **الـ Calendar (محلي 100%):** `CalendarLocalDataSourceImpl` بيعمل CRUD كامل مباشرة جوه `calendar_box`، وكمان بيستقبل المهام اللي `AiAssistantRepositoryImpl` بيزامنها أوتوماتيك من ردود Bloom AI.
- **Bloom AI + Emergency Intercept (`123` / `122`):**
  1. قبل أي اتصال بالنت، `AiAssistantCubit` بيشغّل `EmergencyKeywordDetector.check(trimmed)` محلياً (Regex لكلمات الاختناق، التشنجات، ضيق التنفس، الحالات الحرجة). لو لقى خطر بيطلق `emergencyTriggered: true` فوراً وتفتح `EmergencyScreen` بأزرار اتصال `123` و`122` حتى لو مفيش نت.
  2. لو الرسالة عادية وفيه نت، بيبعتها لـ FastAPI `/chat` مع سياق الطفل (السن، النوع، الـ milestones والملاحظات)، ويحفظ `conversationId` في `SharedPreferences` والرسايل في `ai_chat_box`، ولو الرد فيه monitoring tasks بيزامنها مع `calendar_box`.
  3. لو مفيش نت، بيحفظ رسالة الأم في `ai_chat_box` ويرد برسالة Offline واضحة فيها تذكير بـ `123` / `122`.

---

## 5. أسئلة المناقشة المتوقعة وإجاباتها المختصرة (14 سؤال)

**1. إيه فكرة المشروع وأول ما الأبلكيشن يفتح إيه اللي بيحصل؟**  
تطبيق لمتابعة نمو الأطفال (0–8 سنين) مع تذكيرات ومساعد ذكي. أول ما يفتح: `main.dart` يشغّل `Hive.initFlutter()` و`configureDependencies()` (`get_it`) وبعدين `MindBloomApp` يفتح `SplashScreen` ← `AuthCubit.restoreSession()` ← لو مسجّل دخول يحمّل الأطفال بـ `ChildrenCubit` ويدخل `Home` (أو `AddChild` لو مفيش أطفال)، غير كده يروح `Welcome`.

**2. يعني إيه State Management؟ وليه `Cubit` وإيه الفرق بينه وبين `BLoC` و`setState`؟**  
هي تنظيم حالة الشاشة وتحديث الـ UI لما البيانات تتغير. `setState` مناسب لحاجة صغيرة جوه widget واحد، لكن `Cubit` بيفصل الـ logic في class مستقل ويعيد بناء الجزء المطلوب بس. الفرق إن `Cubit` بننادي فيه methods مباشرة (`cubit.login(...)`) فالكود أبسط بكتير من `BLoC` اللي بيحتاج تعريف event class لكل أكشن.

**3. إيه الفرق بين `BlocBuilder` و`BlocListener` و`BlocConsumer`؟ (بأمثلة من مشروعنا)**  
- `BlocBuilder`: لإعادة بناء الـ UI بس (زي `HomeScreen` وهي بتعرض كارت الـ milestones والـ agenda).
- `BlocListener`: لتنفيذ action مرة واحدة زي navigation أو SnackBar بدون rebuild.
- `BlocConsumer`: الاتنين مع بعض! زي `LoginScreen` (الـ listener بينقّل لـ `Home` عند `AuthFormSuccess` والـ builder بيعرض زر التحميل أو رسالة الخطأ)، و`AiAssistantScreen` (الـ listener بيفتح `EmergencyScreen` أو يعرض SnackBar).

**4. ليه مش مستخدمين `Equatable`؟ وإيه فايدة `if (state is ...Loading) return;`؟**  
شلنا `Equatable` عشان نبسط الكود وما نكتبش `props` في كل entity وstate، وكده كل `emit` لـ state جديد بيحدّث الـ UI فوراً (حتى في `AddChildCubit` لما الأم تغيّر التاريخ أو الصورة). أما `if (state is ...Loading) return;` فده **duplicate-submit guard** بيمنع المستخدم إنه يبعت نفس الطلب مرتين لو داس على الزرار بسرعة.

**5. إزاي بتحافظوا على البيانات المعروضة من غير ما الشاشة تفضى وقت action أو error؟**  
الشاشات اللي فيها قوائم (زي `ChildrenCubit` و`MilestonesCubit` و`ObservationsCubit` و`CalendarCubit` و`AiAssistantCubit`) بتفضل جوه حالة `Success` وتخزن جواها البيانات الحالية مع flag خفيف زي `isSubmitting` أو `isTyping` أو `errorMessage` اختياري، فمفيش flash فاضي والطفل المختار مش بيضيع.

**6. يعني إيه Clean Architecture وليه فصلتوا `data` و`domain` و`presentation` من غير تعقيد زيادة؟**  
بنفصل الكود عشان التعديل في الـ API أو الـ DB مايكسرش الـ UI: `domain` فيها الـ entities والـ abstract interfaces، و`data` فيها الـ `Dio`/`Hive` والتنفيذ، و`presentation` فيها الـ `Cubit` والشاشات. وبسّطناها بأن الـ `Cubit` بيكلم الـ `Repository` مباشرة بـ `try/catch` بدل طبقات زيادة تقيلة على الشرح.

**7. اتبعوا أكشن كامل من أول ما المستخدم يدوس لحد ما الشاشة تتحدث (مثال: `Toggle Milestone`).**  
الأم بتدوس checkbox في `MilestonesScreen` ← بتنادي `MilestonesCubit.toggleMilestone(...)` ← الـ Cubit بيعمل optimistic update فوراً في `MilestonesSuccess` (مع منع التكرار بـ `_togglingIds`) ← بينادي `MilestonesRepositoryImpl` ← بيبعت للـ API بـ `Dio` ويحدّث `milestones_box` في `Hive` (أو يحدّث `Hive` محلياً لو Offline) ← الـ `BlocConsumer` يحدّث علامة الصح ونسبة الإنجاز.

**8. إيه هو `get_it` (Dependency Injection) وليه مش بنعمل `new Cubit()` جوه كل شاشة؟**  
`get_it` هو Service Locator متسجل في `lib/core/di/injection.dart` بيدي كل كلاس الـ dependencies اللي محتاجها جاهزة (`sl<...>()`). كده بنضمن نفس الـ singleton للـ `AuthCubit` و`ChildrenCubit` و`LocalStorageService` بدل نسخ متكررة، وسهل نبدّل أي implementation من مكان واحد.

**9. إيه هو `go_router` وليه استخدمتوا `StatefulShellRoute.indexedStack` في الـ Bottom Bar؟**  
`go_router` بينظم الـ routes والـ path parameters (زي `/children/:id/milestones`). و`StatefulShellRoute.indexedStack` بيخلي الـ 4 تابات (`Home`, `Milestones`, `Calendar`, `Bloom AI`) عايشين في الذاكرة ويحافظوا على مكان الـ scroll وحالتهم لما نتنقل بينهم.

**10. استخدمتوا أنهي Local Database؟ الداتا بتتخزن إزاي وليه مش `sqflite` أو Firebase؟**  
استخدمنا **Hive** عبر `LocalStorageService` بـ 6 `Box<String>` بنخزن جواها JSON strings (`jsonEncode`/`jsonDecode`) من غير code generation. اخترناها لأنها سريعة وخفيفة ومفيش SQL schema أو migrations زي `sqflite`، وبتشتغل محلياً 100% جنب السيرفر بتاعنا عكس Firebase.

**11. الأبلكيشن بيكلم أنهي APIs؟ ليه `Dio` مش `http`؟ و`AuthInterceptor` بيعمل إيه؟**  
بيكلم اتنين: **Mother REST API** (`DioClient`: تسجيل دخول، أطفال، milestones، ملاحظات) و**Bloom AI FastAPI `/chat`** (`AiDioClient`: شات بـ timeout 75 ثانية). اختارنا `Dio` عشان فيها `Interceptors` و`timeout` وتوحيد أخطاء. الـ `AuthInterceptor` بيحط `Authorization: Bearer <token>` تلقائياً في كل طلب محمي، ولو رجع `401` بيمسح الـ token المحلي.

**12. لو النت فصل وقت المناقشة إيه اللي هيشتغل؟**  
لو فيه session محفوظة: **Login/Restore** بيفتح من `auth_box`، و**Home / Milestones / Observations** بتعرض وتعدّل من `Hive`، و**Calendar** شغال 100% محلياً في `calendar_box`، و**Bloom AI** بيعرض الشات القديم من `ai_chat_box`، ويرد برسالة Offline آمنة، والـ **Emergency Intercept (`123`/`122`)** شغال 100% بدون نت.

**13. لو الأم ضافت Child أو Observation وهي Offline وبعدين النت رجع، إيه اللي بيحصل؟**  
بصراحة: التعديل بيتحفظ محلياً في `Hive` فوراً عشان الأبلكيشن مايقفش، لكن حالياً **مفيش background sync queue** تبعته للسيرفر أوتوماتيك أول ما النت يرجع — فلو عملت refresh من السيرفر بعدين لازم تكون عارفة إن ده **Future Improvement** جاهز كخطوة تانية.

**14. إزاي الـ Emergency Intercept (`123`/`122`) شغال في Bloom AI؟**  
أول ما الأم تبعت رسالة، `AiAssistantCubit.sendMessage` بيشغّل `EmergencyKeywordDetector.check(text)` محلياً **قبل** ما يكلم السيرفر (Regex لأعراض خطيرة زي الاختناق والتشنجات وضيق التنفس). لو اكتشف طوارئ، بيطلق حالة `emergencyTriggered: true` والـ `BlocConsumer` في `AiAssistantScreen` بينقّل فوراً لـ `EmergencyScreen` اللي فيها بروتوكول إسعاف مبدئي وأزرار اتصال `123` و`122`.

</div>
