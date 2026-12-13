# Идиоматичные Nim-обёртки поверх сырых привязок

**Справочник на примере `libGTK4.nim` (GTK 4) · с рабочим кодом**

> **Что это.** Практическое руководство по построению «идиоматичного» слоя над FFI-привязками в стиле `libGTK4.nim`: типобезопасные дескрипторы, владение и подсчёт ссылок, замыкания вместо `cdecl`-колбэков, исключения вместо `GError`, итераторы вместо `first_child/next_sibling`, async вместо `GAsyncReadyCallback`.
>
> **Как проверялось.** Весь код из этого документа вынут из реальных файлов, которые были скомпилированы и запущены в песочнице: **Nim 1.6.14**, **GTK 4.14.5**, Linux, виртуальный дисплей (`xvfb`), `--mm:orc`. Отдельно отмечено, что проверялось на `--mm:refc`. **Не проверялось:** Nim 2.x, Windows, macOS, Wayland, реальное взаимодействие с мышью/клавиатурой (события эмулировались через `g_signal_emit_by_name`). Где поведение зависит от этого — сказано явно.
>
> **Версия привязок:** `libGTK4.nim` v1.4 (8 572 строки, около 4 850 объявлений `proc`, база API — GTK 4.25.x).

---

## Содержание

1. [Исходная точка: что представляет собой сырой слой](#1-исходная-точка-что-представляет-собой-сырой-слой)
2. [Принципы идиоматичной обёртки](#2-принципы-идиоматичной-обёртки)
3. [Структура пакета и сборка](#3-структура-пакета-и-сборка)
4. [Типобезопасные дескрипторы](#4-типобезопасные-дескрипторы)
5. [Владение и подсчёт ссылок](#5-владение-и-подсчёт-ссылок)
6. [Строки](#6-строки)
7. [Булевы значения, перечисления, флаги](#7-булевы-значения-перечисления-флаги)
8. [Ошибки: `GError` → исключения](#8-ошибки-gerror--исключения)
9. [Сигналы и замыкания](#9-сигналы-и-замыкания)
10. [Свойства](#10-свойства)
11. [Конструкторы и композиция](#11-конструкторы-и-композиция)
12. [Итераторы и коллекции](#12-итераторы-и-коллекции)
13. [Главный цикл: таймеры, idle, потоки](#13-главный-цикл-таймеры-idle-потоки)
14. [Асинхронные API](#14-асинхронные-api)
15. [Рисование](#15-рисование)
16. [Приложение и жизненный цикл](#16-приложение-и-жизненный-цикл)
17. [Версии GTK и платформы](#17-версии-gtk-и-платформы)
18. [Тестирование и отладка](#18-тестирование-и-отладка)
19. [Рецепт: как добавить обёртку для нового типа](#19-рецепт-как-добавить-обёртку-для-нового-типа)
20. [Полный пример: «Заметки»](#20-полный-пример-заметки)
21. [Справочник API слоя `gtkx`](#21-справочник-api-слоя-gtkx)
22. [Антипаттерны и таблица «симптом → причина»](#22-антипаттерны-и-таблица-симптом--причина)
23. [Чек-лист](#23-чек-лист)

---

## 1. Исходная точка: что представляет собой сырой слой

Прежде чем строить обёртку, нужно точно знать, что именно она оборачивает. В `libGTK4.nim` это следующее.

### 1.1. Карта файла

| Часть файла | Что там |
|---|---|
| Начало | Флаги `pkg-config` на этапе компиляции (`{.passC.}`/`{.passL.}`), константы `GTK_MAJOR_VERSION` и т. д., шаблон `GTK_CHECK_VERSION` |
| «БАЗОВЫЕ ТИПЫ» | Псевдонимы GLib (`gint`, `gulong`, …) и **все** типы GTK |
| «ПЕРЕЧИСЛЕНИЯ», «КОНСТАНТЫ» | `enum`-ы с `{.size: sizeof(cint).}` и числовые константы (`TRUE`, `G_CONNECT_AFTER`, …) |
| Основная часть | Сотни `proc gtk_*` / `g_*` / `cairo_*` с `{.importc, cdecl.}` (часть — внутри блока `{.push importc, cdecl.}` … `{.pop.}`) |
| Конец файла (~строки 7 870–8 570) | Уже готовый «тонкий слой» удобств: `createButton`, `connect`, `packStart`, `loadCssFromString`, `safeUnref`, … |

### 1.2. Пять свойств сырого слоя, которые определяют дизайн обёртки

**① Все типы GTK — это один и тот же `pointer`.**

```nim
GtkWidget* = pointer
GtkButton* = pointer
GtkLabel*  = pointer
```

Для компилятора `GtkButton` и `GtkLabel` — один тип. Это проверено:

```nim
import libGTK4
echo GtkButton is GtkWidget   # true
echo GtkLabel is GtkButton    # true

proc describe(w: GtkButton) = echo "button"
proc describe(w: GtkLabel)  = echo "label"
# Error: redefinition of 'describe'
```

Следствия: нельзя перегружать процедуры по виду виджета, компилятор не поймает `gtk_label_set_text(button, …)`, а ошибка проявится лишь как `GTK-CRITICAL` (или падение) во время работы.

**② Возвращаемые значения не несут информации о владении.** В C это записано в аннотациях (`transfer none`/`transfer full`), в привязках — нет. Например, `g_file_get_path` возвращает строку, которую нужно освободить через `g_free`, а `gtk_label_get_text` — строку, которую освобождать **нельзя**; в Nim обе выглядят как `cstring`.

**③ `gboolean` — это `int32`, то есть тот же тип, что и `gint`.**

```nim
gboolean* = int32
gint*     = int32
```

Плюс в конце файла объявлены глобальные конвертеры:

```nim
converter boolToGboolean*(b: bool): gboolean = toGboolean(b)
converter gbooleanToBool*(gb: gboolean): bool = fromGboolean(gb)
```

Из-за этих двух объявлений **любой** `int32` неявно превращается в `bool` (проверено):

```nim
let n: int32 = 5
let flag: bool = n        # компилируется без предупреждений; flag == true
```

Удобно в `if gtk_widget_get_visible(w):`, но скрывает ошибки, когда вместо флага случайно передан счётчик.

**④ Колбэки — это `pointer`.**

```nim
GCallback*       = pointer
GDestroyNotify*  = pointer
GClosureNotify*  = pointer
```

Сигнатуру обработчика компилятор не проверяет вообще; `g_signal_connect` — шаблон, который делает `cast[GCallback](callback)`. Неверная сигнатура = неопределённое поведение.

**⑤ `GError` — это `pointer` без полей.** Прочитать сообщение об ошибке штатно нельзя (`g_error_get_message` в GLib не существует: у `GError` публичные поля `domain`, `code`, `message`). В файле есть только `g_error_free`.

### 1.3. Что уже есть в конце файла и в чём его пределы

Хелперы вроде `createButton`, `setMargins`, `connect`, `connectSimple`, `makeCallback`, `packStart` — это уровень «1» из следующего раздела: они **сокращают код, но не меняют модель**. Типы остаются `pointer`, колбэки — `cdecl`, владение — ручное.

Проверенные ограничения:

| Хелпер | Ограничение |
|---|---|
| `connect(widget, signal, callback: GCallback, data)` | Колбэк — `cdecl`-процедура; замыкания не принимает |
| `connectSimple(widget, signal, code)` | Обработчик объявляется как `proc(w: GtkWidget, userData: pointer) {.cdecl.}`; тело **не может захватывать** локальные переменные (ошибка компиляции `illegal capture`, см. §9) |
| `makeCallback(name, body)` | Создаёт `proc name() {.cdecl.}` без параметров; сигнатура не соответствует сигналам с аргументами |
| `toGtkString("")` | Возвращает **`nil`**, а не пустую строку: передача в функции, не принимающие `NULL`, даёт `GTK-CRITICAL` |
| `safeUnref` / `safeRef` | Обычные процедуры, не RAII: освобождение нужно вызывать вручную |

> Значит, идиоматичный слой — это не «ещё один набор хелперов», а **другая модель типов и владения**, построенная поверх тех же `importc`-функций.

---

## 2. Принципы идиоматичной обёртки

### 2.1. Три уровня

| Уровень | Что это | Где |
|---|---|---|
| **0 — сырой** | `importc`-прототипы 1:1 с C | `libGTK4.nim`, основная часть |
| **1 — удобства** | Короткие хелперы над теми же `pointer` | `libGTK4.nim`, конец файла |
| **2 — идиоматичный** | Свои типы, владение, замыкания, исключения, итераторы | пакет `gtkx` (этот документ) |

Уровень 2 **не заменяет** уровень 0: он лежит поверх него и всегда оставляет «аварийный выход» `raw(x)` (см. §4).

### 2.2. Правила

1. **Тип должен нести смысл.** Если C знает, что это `GtkButton`, Nim тоже должен знать (§4).
2. **Владение выражается типом**, а не комментарием (§5).
3. **Ошибки — исключения**, а не «проверьте указатель» (§8).
4. **Колбэки — замыкания.** Пользователь не должен писать `{.cdecl.}` и `pointer` (§9).
5. **Нулевая цена там, где возможно:** дескрипторы — `distinct pointer`, процедуры — тонкие, без аллокаций (замыкания — единственное осознанное исключение).
6. **Не прятать сырой слой.** Любая функция GTK должна остаться достижимой: `import libGTK4` + `raw(handle)`.
7. **Не вводить глобальных неявных конвертеров** между «почти одинаковыми» типами (урок `gboolean`↔`bool`, §7).
8. **Недостающее — объявлять рядом**, а не править чужой файл (§19).
9. **Исключения не пересекают границу C** — перехватываются в трамплине (§9).

### 2.3. Что показывает один и тот же код на трёх уровнях

Уровень 0 (то, что приходится писать с сырыми привязками, чтобы получить «кнопку со счётчиком»):

```nim
import libGTK4

var clicks = 0                       # глобальная: замыкания в cdecl нет
var label: GtkLabel

proc onClicked(btn: GtkButton, data: pointer) {.cdecl.} =
  inc clicks
  gtk_label_set_text(label, cstring("Нажато: " & $clicks))

proc activate(app: GApplication, data: pointer) {.cdecl.} =
  let win = gtk_application_window_new(app)
  let btn = gtk_button_new_with_label("Нажми")
  label = gtk_label_new("0")
  discard g_signal_connect(btn, "clicked", onClicked, nil)
  # … упаковка в Box, set_child, present …
```

Уровень 2:

```nim
import gtkx

let app = newApplication("org.example.counter", proc(app: Application) =
  let win = newWindow(app, "Счётчик")
  let label = newLabel("0")
  let btn = newButton("Нажми")
  var clicks = 0
  discard btn.connect("clicked", proc() =
    inc clicks
    label.text = "Нажато: " & $clicks)
  win.child = newBox(vertical, 6, label, btn)
  gtk_window_present(raw(win)))
quit runApp(app)
```

Ни глобальных переменных, ни `cdecl`, ни `cstring`, ни `pointer` в пользовательском коде. Именно этот вариант (с небольшими дополнениями) компилируется и запускается в разделе 20.

---

## 3. Структура пакета и сборка

### 3.1. Файлы

```
project/
├── libGTK4.nim            # сырой слой (как есть)
├── gtkx.nim               # точка входа: export всего ниже
├── gtkx/
│   ├── core.nim           # дескрипторы, raw, Owned, строки, GError
│   ├── signals.nim        # connect с замыканиями, SigId, blocked
│   ├── widgets.nim        # конструкторы, свойства, итераторы, приложение
│   ├── loop.nim           # таймеры, idle, очередь для потоков
│   ├── dialogs.nim        # openFile, confirm (async → замыкания)
│   ├── models.nim         # GListModel, StringList, ListView
│   ├── draw.nim           # DrawingArea
│   └── flags.nim          # set[enum] ↔ битовые маски
└── nim.cfg
```

Точка входа:

```nim
## gtkx — единая точка входа идиоматичного слоя
import gtkx/[core, signals, widgets, loop, dialogs, models, draw]
export core, signals, widgets, loop, dialogs, models, draw
```

### 3.2. Флаги компиляции

```ini
# nim.cfg
--mm:orc          # владение через =destroy/=copy (§5) требует ARC/ORC
--threads:on      # только если используете MainQueue / потоки (§13)
```

Сборка: `nim c app.nim`. Флаги линковки GTK берёт сам `libGTK4.nim` из `pkg-config` (при его отсутствии выдаётся предупреждение — тогда `--passC`/`--passL` вручную).

> **`--mm:refc`.** Дескрипторы, сигналы, таймер `after` и `Owned` проверены и на `refc` (программа с окном, полем ввода, кнопкой и таймером; пример со счётчиком из §2.3 компилируется; счётчик ссылок из §5 даёт те же значения). Диалоги, списки и рисование на `refc` не запускались. **Не работает на `refc`:** передача GC-значений (`string`, `seq`) между потоками через `MainQueue` — проверено, приводит к `SIGSEGV` (§13.3).

### 3.3. Конфликты имён с сырым слоем

Если в одном модуле вы делаете и `import libGTK4`, и `import gtkx`, возможны пересечения имён. В `libGTK4.nim` есть процедуры `connect`, `disconnect`, `setMargins`, `addCssClass`, `createButton` и др. Правило, на котором построен `gtkx`:

* имена обёрток отличаются **типами параметров** (`Obj` против `pointer`), поэтому `connect` из `gtkx` и `connect` из `libGTK4` сосуществуют через перегрузку; implicit-конвертации между `pointer` и `Obj` **нет**, неоднозначности не возникает;
* конструкторы называются `newXxx` (в сыром слое — `createXxx`), так что пересечений нет.

Если нужна строгая изоляция, подключайте сырой слой квалифицированно:

```nim
import gtkx
from libGTK4 import nil          # только libGTK4.gtk_window_present(...)
libGTK4.gtk_window_present(raw(win))
```

---

## 4. Типобезопасные дескрипторы

### 4.1. Идея

Каждый вид объекта получает собственный `distinct pointer`. Размер и представление те же, что у `pointer` (нулевая цена), но типы различаются, перегрузка работает, а передать `Label` туда, где нужна `Button`, компилятор не даст.

Иерархия «наследования» выражается `converter`-ами вверх: `Button → Widget → Obj`.

> **Важная деталь Nim:** неявные конвертеры **не цепляются** (`Button → Widget → Obj` за два шага неявно не выполняется). Поэтому для каждого типа создаются конвертеры **ко всем предкам сразу**: `defineKind(Button, …, Widget, Obj)`.

### 4.2. Реализация

```nim
type
  Obj* = distinct pointer     ## любой GObject (без владения)

macro defineKind*(name: untyped, getType: typed, parents: varargs[untyped]): untyped =
  ## type <name>* = distinct pointer  +  converter'ы к каждому предку
  ## + typeId(<name>) для проверки типа во время выполнения
  result = newStmtList()
  result.add quote do:
    type `name`* = distinct pointer
    proc typeId*(_: typedesc[`name`]): GType = `getType`()
  for p in parents:
    result.add quote do:
      converter upcast*(x: `name`): `p` = cast[`p`](x)
```

Объявление конкретных видов:

```nim
defineKind(Widget, gtk_widget_get_type, Obj)
defineKind(Window, gtk_window_get_type, Widget, Obj)
defineKind(Button, gtk_button_get_type, Widget, Obj)
defineKind(Label, gtk_label_get_type, Widget, Obj)
defineKind(Entry, gtk_entry_get_type, Widget, Obj)
defineKind(Box, gtk_box_get_type, Widget, Obj)
defineKind(Grid, gtk_grid_get_type, Widget, Obj)
defineKind(CheckButton, gtk_check_button_get_type, Widget, Obj)
defineKind(Switch, gtk_switch_get_type, Widget, Obj)
defineKind(ProgressBar, gtk_progress_bar_get_type, Widget, Obj)
defineKind(TextView, gtk_text_view_get_type, Widget, Obj)
defineKind(ScrolledWindow, gtk_scrolled_window_get_type, Widget, Obj)
defineKind(DrawingArea, gtk_drawing_area_get_type, Widget, Obj)
defineKind(Application, gtk_application_get_type, Obj)
```

`typeId(Button)` возвращает `GType` — он нужен для проверки типа во время выполнения.

### 4.3. Выход на сырой слой и обратно

```nim
template raw*(x: typed): pointer =
  ## Выход на «сырой» слой: любой дескриптор -> pointer (тип GtkXxx из libGTK4)
  static: doAssert sizeof(x) == sizeof(pointer)
  cast[pointer](x)

proc isNil*(x: Obj): bool =
  ## Работает и для Button, Window и т.д.: срабатывает converter к Obj
  cast[pointer](x) == nil
```

```nim
let btn = newButton("OK")
gtk_widget_set_tooltip_text(raw(btn), "подсказка")   # любая функция сырого слоя
let w: Widget = btn                                  # upcast — неявно
let b2 = cast[Button](gtk_button_new())              # «вход» из сырого слоя — явный cast
```

Правило: **`cast[...]` допустим только на границе** (получили `pointer` из сырой функции → оформили дескриптором). Дальше — только типизированные значения.

### 4.4. Проверка типа во время выполнения (downcast)

```nim
proc isA*[T](o: Obj, _: typedesc[T]): bool =
  ## Проверка типа во время выполнения (g_type_check_instance_is_a)
  raw(o) != nil and g_type_check_instance_is_a(raw(o), typeId(T)) != 0

proc tryCast*[T](o: Obj, _: typedesc[T]): T =
  ## Безопасный downcast: вернёт nil-дескриптор, если тип не подходит
  if o.isA(T): cast[T](o) else: cast[T](nil)
```

```nim
proc onFocus(o: Obj) =
  let b = o.tryCast(Button)
  if not b.isNil: b.label = "в фокусе"
```

Проверено: для `Button`, приведённой к `Widget`, `isA(…, Button)` даёт `true`, `isA(…, Label)` — `false`.

### 4.5. Что даёт перегрузка

```nim
proc describe(w: Button) = echo "button"
proc describe(w: Label)  = echo "label"      # теперь это два разных символа
```

И, что важнее, одно и то же имя свойства работает для разных видов виджетов:

```nim
lbl.text = "привет"       # gtk_label_set_text
ent.text = "привет"       # gtk_editable_set_text
```

### 4.6. Ограничения подхода

* Иерархия задаётся вручную; забытый предок означает «нет неявного приведения» — ошибка компиляции, не молчаливый сбой.
* `typeId` строится из `gtk_*_get_type`. Не для всех типов эти функции есть в `libGTK4.nim` (например, нет `gtk_drop_down_get_type`) — объявите недостающую рядом (§19).
* Дескрипторы **не владеют** объектом (для виджетов это правильно: владеет родитель). Для объектов, которыми владеете вы, есть `Owned[T]` (§5).

---

## 5. Владение и подсчёт ссылок

### 5.1. Модель GObject в трёх строках

* У каждого объекта есть счётчик ссылок; `g_object_ref` +1, `g_object_unref` −1, на нуле объект уничтожается.
* **Floating-ссылка** (виджеты, `GInitiallyUnowned`): объект создаётся «ничьим»; первый владелец (родительский контейнер, `gtk_window_set_child`, …) «усыновляет» её через `g_object_ref_sink`.
* Остальные объекты (`GtkStringList`, `GtkCssProvider`, `GFile`, диалоги `GtkFileDialog`/`GtkAlertDialog`, …) возвращаются с **обычной** ссылкой, которую вызывающий обязан снять.

### 5.2. Таблица: кто чем владеет

| Ситуация | Ссылка | В `gtkx` |
|---|---|---|
| Виджет создан и добавлен в контейнер/окно | Владеет родитель | дескриптор, ничего освобождать не надо |
| Виджет создан и **не** добавлен | Floating — «висит» | либо добавить, либо `sinkFloating(w)` и дальше `Owned` |
| `*_new` не-виджета (`g_object_new`, `gtk_string_list_new`, `gtk_file_dialog_new`) | Вы владеете (transfer full) | `adopt(h)` → `Owned` |
| Геттер `*_get_*` | Чужой (transfer none) | дескриптор; нужна своя ссылка — `retain(h)` |
| `g_list_model_get_item`, `g_file_get_path`, `*_finish` | Новая ссылка/строка (transfer full) | снять `g_object_unref`/`g_free` (итераторы и `takeStr` делают это сами) |
| Функция «забирает» ссылку (`gtk_single_selection_new(model)`) | Вызывающий передаёт ссылку | передайте `g_object_ref(raw(model))`, если сами продолжаете владеть |

### 5.3. `Owned[T]`: RAII-владение

```nim
type
  Owned*[T] = object
    ## Владеющая ссылка (RAII): держит один счётчик ссылок GObject.
    ## Требует --mm:arc или --mm:orc.
    h: T

proc `=destroy`*[T](o: var Owned[T]) =
  if cast[pointer](o.h) != nil:
    g_object_unref(cast[pointer](o.h))

proc `=copy`*[T](dst: var Owned[T], src: Owned[T]) =
  if cast[pointer](dst.h) == cast[pointer](src.h): return
  `=destroy`(dst)
  dst.h = src.h
  if cast[pointer](dst.h) != nil:
    discard g_object_ref(cast[pointer](dst.h))

proc adopt*[T](h: T): Owned[T] =
  ## Взять владение ссылкой «transfer full» (g_object_new, *_new у не-виджетов)
  Owned[T](h: h)

proc retain*[T](h: T): Owned[T] =
  ## Взять собственную ссылку на чужой объект («transfer none»)
  if cast[pointer](h) != nil: discard g_object_ref(cast[pointer](h))
  Owned[T](h: h)

proc sinkFloating*[T](h: T): Owned[T] =
  ## Floating-ссылка (виджеты, GInitiallyUnowned) -> обычная владеющая
  if cast[pointer](h) != nil: discard g_object_ref_sink(cast[pointer](h))
  Owned[T](h: h)

converter get*[T](o: Owned[T]): T = o.h
```

Проверенное поведение (счётчик ссылок читался напрямую из `GObject.ref_count`):

```
new: 1
copy: 2          # let b = a   → =copy → g_object_ref
after scope: 1   # b вышел из области → =destroy → g_object_unref
retain: 2        # retain(a.get) → отдельная владеющая ссылка
```

Использование:

```nim
var list = newStringList(["x"])        # Owned[StringList], счётчик = 1
list.get.add "y"                       # .get — converter к дескриптору
# при выходе list из области видимости — g_object_unref
```

### 5.4. Ловушки владения

* **Move вместо copy.** Если после `let b = a` переменная `a` больше не используется, компилятор перенесёт значение (`=sink`) без вызова `=copy`. Счётчик остаётся 1 — это правильно, но тест «счётчик должен стать 2» без последующего использования `a` даст «неожиданный» результат. (Именно так был ошибочно написан первый вариант проверки; после выхода `b` из блока объект освобождался, и повторное чтение счётчика читало уже освобождённую память.)
* **Нельзя держать `.get` дольше самого `Owned`.** Дескриптор из `a.get` — «голый» указатель; если `a` уничтожен, он повис.
* **Не `adopt` для геттеров.** `adopt` снимает ссылку при уничтожении; для геттера (transfer none) нужен `retain`, иначе произойдёт лишний `unref`.
* **Для виджетов, у которых есть родитель, `Owned` обычно не нужен.**
* **`=destroy`/`=copy` — только под ARC/ORC.** На `refc` проверено лишь простейшее использование (счётчики совпали), но надёжным механизмом это считать нельзя.

---

## 6. Строки

### 6.1. Направления

| Откуда → куда | Что делать |
|---|---|
| Nim `string` → `const char*` | `cstring(s)` — GTK в подавляющем большинстве функций копирует строку; временный `cstring` живёт, пока жива `s` |
| `const char*` (transfer none) → `string` | `str(c)` — `nil` превращается в `""` |
| `char*` (transfer full) → `string` | `takeStr(c)` — копирует и вызывает `g_free` |

```nim
proc str*(s: cstring): string =
  ## cstring (transfer none) -> string; nil даёт ""
  if s == nil: "" else: $s

proc takeStr*(s: cstring): string =
  ## cstring (transfer full): копируем и освобождаем через g_free
  if s == nil: return ""
  result = $s
  g_free(cast[gpointer](s))
```

### 6.2. Проверенные нюансы

* `$c` для `nil`-`cstring` в Nim 1.6.14 возвращает пустую строку (проверено: `len($c) == 0`), но полагаться на это в коде для разных версий Nim не стоит — `str(c)` делает проверку явно.
* Хелпер `toGtkString("")` из `libGTK4.nim` возвращает **`nil`** для пустой строки. Многие функции GTK не принимают `NULL` (`gtk_label_set_text`, `gtk_editable_set_text`) и выдадут `GTK-CRITICAL`. В `gtkx` для передачи используется просто `cstring(s)`, который для пустой строки даёт корректную `""`.
* Если C-функция **действительно** принимает `NULL` как «нет значения» (`gtk_frame_new(NULL)`, заголовок рамки), передавайте `nil` явно, а не через пустую строку.

### 6.3. Массивы строк (`char**`)

Для `GStrv`/`NULL`-терминированных массивов используйте `allocCStringArray` (результат уже заканчивается `nil`) и **освобождайте** `deallocCStringArray`:

```nim
let arr = allocCStringArray(["Нет", "Да"])
defer: deallocCStringArray(arr)
gtk_alert_dialog_set_buttons(dlg, cast[ptr cstring](arr))
```

Если функция не копирует массив, а хранит указатель, `dealloc` нужно отложить до уничтожения объекта-владельца. `gtk_drop_down_new_from_strings` копирует строки в `GtkStringList` (в §19 массив освобождается сразу — программа отработала без ошибок, но содержимое списка визуально не проверялось); для `GtkAlertDialog` в §14 массив освобождается после завершения диалога — осторожный вариант.

---

## 7. Булевы значения, перечисления, флаги

### 7.1. `gboolean`

В `gtkx` преобразование **явное и локальное**:

```nim
proc `visible=`*(w: Widget, v: bool) = gtk_widget_set_visible(raw(w), gboolean(ord(v)))
proc visible*(w: Widget): bool = gtk_widget_get_visible(raw(w)) != 0
```

Никаких `converter bool ↔ int32`: компилятор будет ловить случайные `int` на месте флага.

Если в проекте всё же подключён `libGTK4.nim`, его глобальные конвертеры продолжают действовать в вашем модуле. Практический вывод: **не полагайтесь на них** в слое-обёртке, а в прикладном коде помните об их побочном эффекте.

### 7.2. Перечисления

В `libGTK4.nim` перечисления — настоящие Nim-`enum` с `{.size: sizeof(cint).}`, поэтому передаются в C напрямую:

```nim
gtk_box_new(GTK_ORIENTATION_VERTICAL, 6)
```

В обёртке имеет смысл дать **короткие идиоматичные** синонимы и скрыть префикс:

```nim
type Orientation* = enum horizontal, vertical

let ori = if o == horizontal: GTK_ORIENTATION_HORIZONTAL else: GTK_ORIENTATION_VERTICAL
```

Когда значений много, используйте `array`/`case` в одном месте (таблица соответствия), а не россыпь `if`.

### 7.3. Флаги (битовые маски)

Nim-идиома для флагов — `set[enum]`. Для флагов GLib/GTK, значения которых — `1 shl n`, достаточно пары функций:

```nim
func toMask*[E: enum](s: set[E]): cint =
  ## set[E] -> bitmask, бит i = ord(e). Подходит для флагов вида 1 shl n
  for e in s: result = result or (cint(1) shl ord(e))

func toSet*[E: enum](mask: cint): set[E] =
  for e in E:
    if (mask and (cint(1) shl ord(e))) != 0: result.incl e
```

```nim
type F = enum fA, fB, fC
echo toMask({fA, fC})        # 5
echo toSet[F](cint(6))       # {fB, fC}
```

Проверено именно на таком наборе. Если значения флага **не** `1 shl ordinal` (например, составные маски), нужна явная таблица соответствия — `toMask` для них неприменим.

---

## 8. Ошибки: `GError` → исключения

### 8.1. Проблема

Функции GLib сообщают об ошибке через выходной параметр `GError**`. В `libGTK4.nim` `GError = pointer`, а читать сообщение нечем.

### 8.2. Решение

Раскладка структуры `GError` в GLib стабильна: `domain` (`GQuark`), `code` (`gint`), `message` (`gchar*`). Описываем её своим типом и читаем поля через `cast`:

```nim
type
  GErrorRec {.bycopy.} = object      # реальная раскладка GError из GLib
    domain: GQuark
    code: cint
    message: cstring

  GtkError* = object of CatchableError
    domain*: uint32
    code*: int

proc raiseIfError*(err: var GError) =
  ## Превращает заполненный GError в исключение и освобождает его
  if err != nil:
    let rec = cast[ptr GErrorRec](err)
    let msg = str(rec.message)
    let ex = (ref GtkError)(msg: msg, domain: rec.domain, code: int(rec.code))
    g_error_free(err)
    err = nil
    raise ex

template withGError*(errName, call: untyped): untyped =
  ## Выделяет `var errName: GError`, выполняет call и бросает GtkError,
  ## если GTK заполнил ошибку. Значение call возвращается как результат.
  block:
    var errName {.inject.}: GError = nil
    let res = call
    raiseIfError(errName)
    res
```

### 8.3. Использование

```nim
let builder = gtk_builder_new()
try:
  let ok = withGError(err,
    gtk_builder_add_from_string(builder,
      "<interface><object class=\"NoSuchType\" id=\"x\"/></interface>", -1, addr err))
except GtkError as e:
  echo "GtkError: ", e.msg, " code=", e.code
```

Фактический вывод при проверке:

```
GtkError: .:1:46 Invalid object type 'NoSuchType' code=6
```

Замечания:

* `withGError(имя, вызов)` создаёт `var имя: GError = nil`, **вы** обязаны передать `addr имя` внутри вызова — имя внедряется (`{.inject.}`) в вашу область.
* `raiseIfError` сам вызывает `g_error_free` — утечки нет.
* **Не всякая «плохая» разметка — ошибка.** Проверено: обрезанная строка `"<interface><oops"` `gtk_builder_add_from_string` приняла как успешную (результат `1`, `err == nil`). Для проверки обработки ошибок используйте заведомо неверный тип объекта, как выше.
* Отмена пользователем в async-диалогах тоже приходит как `GError` (§14): там это штатный путь, а не исключение.

---

## 9. Сигналы и замыкания

### 9.1. Почему замыкание нельзя передать напрямую

C-колбэк — это адрес функции без окружения. Nim-замыкание — это пара «код + окружение». Попытка объявить `{.cdecl.}`-обработчик, захватывающий локальную переменную, не компилируется:

```
Error: illegal capture 'btn' because ':anonymous' has the calling convention: <cdecl>
```

То же самое для `connectSimple` из `libGTK4.nim` (проверено):

```
Error: illegal capture 'count' because 'callback' has the calling convention: <cdecl>
```

### 9.2. Схема решения

1. Замыкание упаковывается в `ref object` («коробку»).
2. Коробка фиксируется в памяти: `GC_ref(box)` — теперь GC (ORC) её не освободит.
3. В `user_data` передаётся указатель на коробку.
4. Трамплин (`cdecl`-процедура **без** захвата) достаёт коробку из `user_data` и вызывает замыкание.
5. В качестве `GClosureNotify` передаётся процедура, делающая `GC_unref(box)`. GLib вызовет её при отключении обработчика или уничтожении объекта — коробка освободится ровно один раз.
6. Исключения перехватываются в трамплине: через границу C они проходить не должны.

```nim
type
  SigId* = distinct culong          ## id обработчика (результат g_signal_connect_data)

proc destroyBox(data: pointer, closure: pointer) {.cdecl.} =
  ## GClosureNotify: вызывается GLib при отключении/уничтожении объекта
  GC_unref(cast[RootRef](data))

proc guarded(body: proc() {.closure.}) =
  ## Исключения не должны пересекать границу C
  try: body()
  except CatchableError:
    stderr.writeLine "gtkx: необработанное исключение в обработчике: ", getCurrentExceptionMsg()

proc connectBox(obj: pointer, signal: cstring, tramp: pointer,
                box: RootRef, flags: gint): SigId =
  GC_ref(box)
  let id = g_signal_connect_data(obj, signal, cast[GCallback](tramp),
        cast[pointer](box), cast[GClosureNotify](destroyBox), flags)
  if id == 0:
    GC_unref(box)        # соединение не создано (опечатка в имени сигнала): destroy-notify не придёт
  SigId(id)
```

### 9.3. Сигнал без аргументов

```nim
type Box0 = ref object of RootObj
  fn: proc() {.closure.}

proc tramp0(sender: pointer, data: pointer) {.cdecl.} =
  let b = cast[Box0](data)
  guarded(b.fn)

proc connect*(o: Obj, signal: string, fn: proc() {.closure.}): SigId =
  ## Сигнал без аргументов: clicked, activate, destroy, value-changed ...
  connectBox(raw(o), cstring(signal), cast[pointer](tramp0), Box0(fn: fn), 0)
```

```nim
let id = btn.connect("clicked", proc() = inc n)
```

### 9.4. Сигналы с аргументами и результатом

Трамплин должен иметь **точно** такую же C-сигнатуру, как у сигнала: первым идёт отправитель, последним — `user_data`. Чтобы не писать трамплин для каждого сигнала, используются обобщённые перегрузки по арности: Nim выводит типы `A`, `B`, `C` из типов параметров вашего замыкания, и внутри генерируется подходящий `cdecl`-трамплин.

```nim
type
  Box1[A] = ref object of RootObj
    fn: proc(a: A) {.closure.}
  Box2[A, B] = ref object of RootObj
    fn: proc(a: A, b: B) {.closure.}
  BoxR0 = ref object of RootObj
    fn: proc(): bool {.closure.}
  BoxR1[A] = ref object of RootObj
    fn: proc(a: A): bool {.closure.}
  BoxR3[A, B, C] = ref object of RootObj
    fn: proc(a: A, b: B, c: C): bool {.closure.}

proc connect*[A](o: Obj, signal: string, fn: proc(a: A) {.closure.}): SigId =
  proc tramp(sender: pointer, a: A, data: pointer) {.cdecl.} =
    let b = cast[Box1[A]](data)
    guarded(proc() = b.fn(a))
  connectBox(raw(o), cstring(signal), cast[pointer](tramp), Box1[A](fn: fn), 0)

proc connect*[A, B](o: Obj, signal: string, fn: proc(a: A, b: B) {.closure.}): SigId =
  proc tramp(sender: pointer, a: A, b: B, data: pointer) {.cdecl.} =
    let bx = cast[Box2[A, B]](data)
    guarded(proc() = bx.fn(a, b))
  connectBox(raw(o), cstring(signal), cast[pointer](tramp), Box2[A, B](fn: fn), 0)

proc connect*(o: Obj, signal: string, fn: proc(): bool {.closure.}): SigId =
  ## Без аргументов, но с результатом gboolean: close-request, ...
  proc tramp(sender: pointer, data: pointer): gboolean {.cdecl.} =
    let b = cast[BoxR0](data)
    var r = false
    guarded(proc() = r = b.fn())
    if r: 1 else: 0
  connectBox(raw(o), cstring(signal), cast[pointer](tramp), BoxR0(fn: fn), 0)

proc connect*[A](o: Obj, signal: string, fn: proc(a: A): bool {.closure.}): SigId =
  ## Обработчики, возвращающие gboolean (TRUE = «событие обработано»)
  proc tramp(sender: pointer, a: A, data: pointer): gboolean {.cdecl.} =
    let b = cast[BoxR1[A]](data)
    var r = false
    guarded(proc() = r = b.fn(a))
    if r: 1 else: 0
  connectBox(raw(o), cstring(signal), cast[pointer](tramp), BoxR1[A](fn: fn), 0)

proc connect*[A, B, C](o: Obj, signal: string,
                       fn: proc(a: A, b: B, c: C): bool {.closure.}): SigId =
  proc tramp(sender: pointer, a: A, b: B, c: C, data: pointer): gboolean {.cdecl.} =
    let bx = cast[BoxR3[A, B, C]](data)
    var r = false
    guarded(proc() = r = bx.fn(a, b, c))
    if r: 1 else: 0
  connectBox(raw(o), cstring(signal), cast[pointer](tramp), BoxR3[A, B, C](fn: fn), 0)
```

Перегрузка `connect(o, signal, fn: proc(): bool)` (в начале блока выше) нужна для сигналов без аргументов, но с результатом `gboolean`, например `close-request`.

**Типы параметров замыкания должны совпадать с C-типами сигнала по размеру и классу** (целое/вещественное/указатель). Таблица соответствий:

| C-тип в сигнатуре сигнала | Тип параметра в Nim |
|---|---|
| `guint` | `cuint` |
| `gint` | `cint` |
| `gdouble` | `cdouble` |
| `gboolean` | `gboolean` (или `cint`) |
| `GObject*`, `GtkWidget*`, `GParamSpec*` и любой указатель | `pointer` |
| `GdkModifierType`, другие флаги | `cuint` |

Проверено на двух сигналах (вызов эмулирован через `g_signal_emit_by_name`):

```nim
# key-pressed(guint keyval, guint keycode, GdkModifierType state) -> gboolean
discard cast[Obj](keys).connect("key-pressed",
  proc(keyval, keycode: cuint, state: cuint): bool =
    echo "key ", keyval; keyval == 0xff1b)

# notify::text(GParamSpec* pspec)
discard e.connect("notify::text", proc(pspec: pointer) = inc notified)
```

Результат: `key 65307`, `handled=1`, `notified=1`.

### 9.5. Справочник часто используемых сигналов

| Объект | Сигнал | Замыкание |
|---|---|---|
| `GtkButton` | `clicked` | `proc()` |
| `GtkEntry` | `activate` | `proc()` |
| `GtkEditable` (Entry, …) | `changed` | `proc()` |
| `GtkCheckButton` | `toggled` | `proc()` |
| `GtkRange`/`GtkScale` | `value-changed` | `proc()` |
| `GObject` | `notify::<свойство>` | `proc(pspec: pointer)` |
| `GtkEventControllerKey` | `key-pressed` | `proc(keyval, keycode, state: cuint): bool` |
| `GtkGestureClick` | `pressed` | `proc(nPress: cint, x, y: cdouble)` |
| `GtkListView` | `activate` | `proc(position: cuint)` |
| `GtkSignalListItemFactory` | `setup`, `bind` | `proc(item: pointer)` |
| `GtkWindow` | `close-request` | `proc(): bool` (true — запретить закрытие) |
| `GApplication` | `activate` | см. `newApplication` (§16) |

Сигнатуры взяты из документации GTK 4. В работе (с эмуляцией через `g_signal_emit_by_name` или реальным показом окна) проверены: `clicked`, `GApplication::activate`, `notify::text`, `notify::selected`, `key-pressed`, `setup`/`bind` и `activate` у `GtkListView`. Остальные строки таблицы только компилируются и следуют документации.

### 9.6. Отключение и временная блокировка

```nim
proc disconnect*(o: Obj, id: SigId) =
  g_signal_handler_disconnect(raw(o), culong(id))

template blocked*(o: Obj, id: SigId, body: untyped) =
  ## Временная блокировка обработчика (RAII через try/finally)
  g_signal_handler_block(raw(o), culong(id))
  try: body
  finally: g_signal_handler_unblock(raw(o), culong(id))
```

```nim
let id = btn.connect("clicked", proc() = inc n)
btn.blocked(id):                 # на время тела обработчик не вызывается
  g_signal_emit_by_name(raw(btn), "clicked")
btn.disconnect(id)
```

Проверенный сценарий: два обработчика на одну кнопку; после `blocked` один из них пропускает вызов, после `disconnect` остаётся только второй (счётчики 2 → 3 → 4).

Типичный сценарий для `blocked` — программное обновление поля, чтобы не сработал собственный обработчик `changed`.

### 9.7. Ловушки

* **Цикл ссылок.** Замыкание живёт, пока подключён сигнал, и держит всё, что захватило (в ORC — Nim-`ref`-объекты). Если захваченный объект сам хранит дескриптор виджета и сам же подключён к его сигналу, освобождение произойдёт только при уничтожении виджета (сработает `GClosureNotify`). Для долгоживущих подписок на короткоживущие объекты вызывайте `disconnect`.
* **Дескрипторы в замыкании безопасны**, пока виджет жив: это `distinct pointer`, а не `ref`. После `gtk_window_destroy` дескриптор повисает — не обращайтесь к нему из отложенных замыканий (таймеры!).
* **Исключения.** Ошибка внутри обработчика печатается в `stderr` и подавляется. Если нужна иная политика (завершить приложение, показать диалог) — меняйте единственную функцию `guarded`.
* **Возврат `true` обработчиком `key-pressed`** означает «событие обработано, дальше не пропускать».
* **Опечатка в имени сигнала.** GLib печатает `GLib-GObject-CRITICAL … signal 'clickd' is invalid …` и возвращает идентификатор `0`. В `connectBox` в этом случае сразу снимается `GC_ref`, так как `GClosureNotify` не придёт и коробка иначе осталась бы навсегда (запуск с намеренной опечаткой проходит без падения).
* **Неверные типы параметров замыкания** не диагностируются ни компилятором, ни GLib — именно поэтому типы аргументов в §9.4 нужно сверять с документацией.

---

## 10. Свойства

### 10.1. Именованные свойства Nim вместо пар `get_/set_`

Пара `gtk_label_set_text`/`gtk_label_get_text` превращается в «свойство» Nim — сеттер `text=` и геттер `text`. Благодаря отдельным типам одно и то же имя безопасно используется для разных виджетов.

```nim
proc `text=`*(l: Label, s: string) = gtk_label_set_text(raw(l), cstring(s))
proc text*(l: Label): string = str(gtk_label_get_text(raw(l)))

proc `text=`*(e: Entry, s: string) = gtk_editable_set_text(raw(e), cstring(s))
proc text*(e: Entry): string = str(gtk_editable_get_text(raw(e)))

proc `label=`*(b: Button, s: string) = gtk_button_set_label(raw(b), cstring(s))

proc `active=`*(c: CheckButton, v: bool) = gtk_check_button_set_active(raw(c), gboolean(ord(v)))
proc active*(c: CheckButton): bool = gtk_check_button_get_active(raw(c)) != 0

proc `visible=`*(w: Widget, v: bool) = gtk_widget_set_visible(raw(w), gboolean(ord(v)))
proc visible*(w: Widget): bool = gtk_widget_get_visible(raw(w)) != 0

proc `sensitive=`*(w: Widget, v: bool) = gtk_widget_set_sensitive(raw(w), gboolean(ord(v)))

proc `hexpand=`*(w: Widget, v: bool) = gtk_widget_set_hexpand(raw(w), gboolean(ord(v)))
proc `vexpand=`*(w: Widget, v: bool) = gtk_widget_set_vexpand(raw(w), gboolean(ord(v)))

proc `title=`*(w: Window, s: string) = gtk_window_set_title(raw(w), cstring(s))
proc `child=`*(w: Window, c: Widget) = gtk_window_set_child(raw(w), raw(c))

proc `fraction=`*(p: ProgressBar, v: float) = gtk_progress_bar_set_fraction(raw(p), v)
```

```nim
lbl.text = "Привет"
echo ent.text            # string
chk.active = true
if chk.active: …
```

Правило именования: Nim-свойство называется как GObject-свойство (с `-` → `camelCase`/без дефиса), а не как суффикс функции; это облегчает связь с документацией.

### 10.2. Универсальные `g_object_set`/`g_object_get` с точными C-типами

`g_object_set` — C-функция с переменным числом аргументов (`varargs`). Nim не знает ожидаемых типов, а C берёт значение из регистров/стека по **заявленному свойством** типу. Поэтому типы нужно приводить вручную:

| Тип свойства GObject | Что передавать |
|---|---|
| `gboolean` | `cint(ord(v))` |
| `gint`, `guint` | `cint(v)`, `cuint(v)` |
| `gdouble` | `cdouble(v)` |
| `gchar*` | `cstring(s)` |
| объект | `raw(obj)` |
| конец списка | `nil` |

Типизированные обёртки (проверены на `GtkProgressBar`):

```nim
proc setProp*(o: Obj, name: cstring, v: bool)   = g_object_set(cast[GObject](raw(o)), name, cint(ord(v)), nil)
proc setProp*(o: Obj, name: cstring, v: float)  = g_object_set(cast[GObject](raw(o)), name, cdouble(v), nil)
proc setProp*(o: Obj, name: cstring, v: string) = g_object_set(cast[GObject](raw(o)), name, cstring(v), nil)

let pb = cast[ProgressBar](gtk_progress_bar_new())
pb.setProp("fraction", 0.25)
pb.setProp("show-text", true)
pb.setProp("text", "25%")

var got: cdouble
g_object_get(cast[GObject](raw(pb)), "fraction", addr got, nil)   # got == 0.25
```

> Литерал `5` в Nim — `int` (64 бита), а свойство ждёт `gint` (32 бита). На распространённых 64-битных ABI это обычно «работает», но формально это неопределённое поведение. Приводите тип явно.

### 10.3. Отслеживание изменений

Любое свойство GObject можно слушать сигналом `notify::<имя>`; вместе с типизированным геттером получается аккуратный `onXxxChanged`:

```nim
proc onSelect*(d: DropDown, fn: proc(index: int) {.closure.}): SigId =
  d.connect("notify::selected", proc(pspec: pointer) = fn(d.selected))
```

(Полный код — в §19; в проверке сигнал сработал при программном `dd.selected = 2`.)

---

## 11. Конструкторы и композиция

### 11.1. Принципы

* **Именованные параметры со значениями по умолчанию** вместо цепочки `set_*` после `new`.
* **`varargs` для дочерних элементов**, чтобы дерево интерфейса читалось как вложенность.
* Конструктор возвращает **дескриптор конкретного типа**, а не `GtkWidget`.

### 11.2. Реализация

```nim
type Orientation* = enum horizontal, vertical

proc newLabel*(text = "", wrap = false, xalign = 0.5): Label =
  result = cast[Label](gtk_label_new(cstring(text)))
  if wrap: gtk_label_set_wrap(raw(result), 1)
  gtk_label_set_xalign(raw(result), xalign)

proc newButton*(label: string): Button =
  cast[Button](gtk_button_new_with_label(cstring(label)))

proc newEntry*(placeholder = "", text = ""): Entry =
  result = cast[Entry](gtk_entry_new())
  if placeholder.len > 0: gtk_entry_set_placeholder_text(raw(result), cstring(placeholder))
  if text.len > 0: result.text = text

proc newBox*(o: Orientation, spacing = 0, children: varargs[Widget]): Box =
  let ori = if o == horizontal: GTK_ORIENTATION_HORIZONTAL else: GTK_ORIENTATION_VERTICAL
  result = cast[Box](gtk_box_new(ori, gint(spacing)))
  for c in children: gtk_box_append(raw(result), raw(c))

proc newWindow*(app: Application, title: string, width = 400, height = 300): Window =
  result = cast[Window](gtk_application_window_new(raw(app)))
  gtk_window_set_title(raw(result), cstring(title))
  gtk_window_set_default_size(raw(result), gint(width), gint(height))
```

```nim
proc add*(b: Box, children: varargs[Widget]) =
  for c in children: gtk_box_append(raw(b), raw(c))
```

```nim
proc margins*(w: Widget, top, right, bottom, left: int) =
  gtk_widget_set_margin_top(raw(w), gint(top))
  gtk_widget_set_margin_end(raw(w), gint(right))
  gtk_widget_set_margin_bottom(raw(w), gint(bottom))
  gtk_widget_set_margin_start(raw(w), gint(left))

proc margins*(w: Widget, all: int) = margins(w, all, all, all, all)

proc css*(w: Widget, classes: varargs[string]) =
  for c in classes: gtk_widget_add_css_class(raw(w), cstring(c))
```

```nim
let entry = newEntry(placeholder = "Новая заметка…")
let row   = newBox(horizontal, 6, entry, newButton("Добавить"))
let root  = newBox(vertical, 8, row, newLabel("Готово", xalign = 0.0))
root.margins(12)
```

### 11.3. Чего стоит избегать

* **«Пустых» конструкторов с десятками параметров.** Вместо `newButton(label, icon, tooltip, css, sensitive, …)` — минимальный конструктор плюс свойства.
* **Скрытых побочных эффектов.** Конструктор не должен показывать окно или подключать глобальные обработчики.
* **Магических значений по умолчанию, отличных от GTK.** Если GTK по умолчанию `xalign = 0.5`, конструктор должен давать то же (в `newLabel` значение по умолчанию `0.5` сознательно совпадает с GTK).

### 11.4. Уже имеющиеся хелперы `libGTK4.nim`

В `libGTK4.nim` есть похожие функции (`createVBox`, `createLabel`, `addChildren`, `packStart`). Они остаются доступными; `gtkx` не отменяет их, но возвращает `pointer`. Правило перехода: новый код пишите на `gtkx`; обращения к старым хелперам оборачивайте в `cast[…]` на границе.

---

## 12. Итераторы и коллекции

### 12.1. Дети виджета

В GTK 4 нет `get_children()`: обход делается через `first_child` / `next_sibling`. Итератор Nim скрывает это; следующий элемент читается **до** `yield`, поэтому тело цикла может удалять текущий виджет.

```nim
iterator children*(w: Widget): Widget =
  ## Обход прямых потомков через first_child / next_sibling
  var c = gtk_widget_get_first_child(raw(w))
  while c != nil:
    let nxt = gtk_widget_get_next_sibling(c)   # читаем заранее: тело может удалить c
    yield cast[Widget](c)
    c = nxt

iterator descendants*(w: Widget): Widget =
  var stack = @[w]
  while stack.len > 0:
    let cur = stack.pop()
    yield cur
    var kids: seq[Widget]
    for k in children(cur): kids.add k
    for i in countdown(kids.high, 0): stack.add kids[i]
```

```nim
for child in children(Widget(box)):
  echo "потомок"

var n = 0
for w in descendants(Widget(box)): inc n      # в проверочной программе (Box с Label, Entry, Button) получилось 7: считаются и внутренние виджеты Entry/Button
```

### 12.2. `GList` / `GSList`

В `libGTK4.nim` у `GList` есть поля (`data`, `next`, `prev`), поэтому итератор пишется напрямую:

```nim
iterator items*(l: ptr GList): pointer =
  ## Обход GList (элементы — gpointer). Список не освобождается.
  var n = l
  while n != nil:
    yield n.data
    n = n.next
```

```nim
for p in items(someGList):
  let w = cast[Widget](p)
```

Правило владения — по документации конкретной функции: часть функций возвращает список, который нужно освободить (`g_list_free`), часть — внутренний (не освобождать).

### 12.3. `GListModel`

В `libGTK4.nim` функций `g_list_model_*` нет, их объявляют локально (§19). Важная деталь: `g_list_model_get_item` возвращает **новую** ссылку, поэтому итератор сам снимает её после тела цикла.

```nim
# В libGTK4.nim нет g_list_model_* — объявляем нужное локально
proc g_list_model_get_n_items(model: pointer): cuint {.importc, cdecl.}
proc g_list_model_get_item(model: pointer, position: cuint): pointer {.importc, cdecl.}

type ListModel* = distinct Obj

proc len*(m: ListModel): int = int(g_list_model_get_n_items(raw(m)))

iterator items*(m: ListModel): Obj =
  ## g_list_model_get_item возвращает НОВУЮ ссылку (transfer full) —
  ## итератор сам её снимает после тела цикла
  for i in 0 ..< g_list_model_get_n_items(raw(m)):
    let it = g_list_model_get_item(raw(m), i)
    try: yield cast[Obj](it)
    finally: g_object_unref(it)
```

### 12.4. `GtkStringList` и `GtkListView`

```nim
type StringList* = distinct ListModel

converter toListModel*(s: StringList): ListModel = cast[ListModel](s)

proc newStringList*(items: openArray[string] = []): Owned[StringList] =
  ## GtkStringList — не виджет: ссылка «transfer full», берём владение
  let h = gtk_string_list_new(nil)
  for s in items: gtk_string_list_append(h, cstring(s))
  adopt(cast[StringList](h))

proc add*(m: StringList, s: string) = gtk_string_list_append(raw(m), cstring(s))

proc `[]`*(m: StringList, i: int): string =
  str(gtk_string_list_get_string(raw(m), guint(i)))
```

```nim
let list = newStringList(["один", "два", "три"])   # Owned[StringList]
list.get.add "четыре"
echo list.get.len, " ", list.get[1]               # 4 два
```

Для отображения нужна фабрика элементов (`GtkSignalListItemFactory`) с двумя сигналами: `setup` (создать виджет строки) и `bind` (заполнить данными). Через замыкания это выглядит так:

```nim
proc newTextListView*(model: StringList, onActivate: proc(index: int) {.closure.} = nil): Widget =
  ## Простой список строк на GtkListView + SignalListItemFactory.
  ## Фабрика создаётся в обёртке и отдаётся виджету (он берёт свою ссылку).
  let factory = gtk_signal_list_item_factory_new()
  let fobj = cast[Obj](factory)
  discard fobj.connect("setup", proc(item: pointer) =
    gtk_list_item_set_child(item, gtk_label_new(nil)))
  discard fobj.connect("bind", proc(item: pointer) =
    let strObj = gtk_list_item_get_item(item)          # GtkStringObject
    let lbl = gtk_list_item_get_child(item)
    gtk_label_set_text(lbl, gtk_string_object_get_string(strObj)))
  let sel = gtk_single_selection_new(g_object_ref(raw(model)))   # selection забирает ссылку
  let lv = gtk_list_view_new(sel, factory)                       # list view забирает ссылки на sel и factory
  if onActivate != nil:
    discard cast[Obj](lv).connect("activate", proc(pos: cuint) = onActivate(int(pos)))
  cast[Widget](lv)
```

Что важно:

* `gtk_single_selection_new` **забирает** ссылку на модель, поэтому передаётся `g_object_ref(raw(model))`: `Owned` остаётся владельцем своей ссылки.
* `gtk_list_view_new` забирает ссылки на модель выбора и фабрику; обёртка отдаёт их виджету и не держит своих.
* В обработчике `setup`/`bind` объекты — `pointer`; дескрипторы типов `GtkListItem`/`GtkStringObject` в `gtkx` не заведены, используются прямые вызовы сырых функций (`gtk_list_item_set_child`, `gtk_string_object_get_string`). Это нормальная практика: не всё нужно оборачивать.

Проверено в работе: список из четырёх строк, `len`/индексация; для трёх строк `setup` и `bind` сработали по три раза, а эмулированный `activate` с позицией 2 дошёл до замыкания как `pos=2`.

---

## 13. Главный цикл: таймеры, idle, потоки

### 13.1. Дополнение сырого слоя

В `libGTK4.nim` есть `g_timeout_add` и `g_idle_add`, но нет вариантов `_full` с `GDestroyNotify`. Без destroy-notify замыкание, переданное в таймер, невозможно корректно освободить, если источник снят через `g_source_remove` раньше срабатывания. Объявляем недостающее рядом:

```nim
# В libGTK4.nim нет g_timeout_add_full / g_idle_add_full — дополняем сырой слой локально.
# Правило: недостающую функцию объявляем рядом, не правя чужой файл.
proc g_timeout_add_full(priority: cint, interval: cuint, fn: pointer,
                        data: pointer, notify: pointer): cuint {.importc, cdecl.}
proc g_idle_add_full(priority: cint, fn: pointer,
                     data: pointer, notify: pointer): cuint {.importc, cdecl.}
```

### 13.2. Таймеры и idle

```nim
type
  TickBox = ref object of RootObj
    fn: proc(): bool {.closure.}

proc tickDestroy(data: pointer) {.cdecl.} =
  GC_unref(cast[RootRef](data))

proc tickTramp(data: pointer): gboolean {.cdecl.} =
  let b = cast[TickBox](data)
  var again = false
  try: again = b.fn()
  except CatchableError:
    stderr.writeLine "gtkx: ошибка в таймере: ", getCurrentExceptionMsg()
  if again: 1 else: 0          # false => GLib снимет источник и вызовет tickDestroy

proc every*(ms: int, fn: proc(): bool {.closure.}): uint32 =
  ## Периодический вызов; вернуть false — остановить. Замыкание освобождается
  ## автоматически (destroy-notify), даже при g_source_remove.
  let b = TickBox(fn: fn)
  GC_ref(b)
  g_timeout_add_full(0, cuint(ms), cast[pointer](tickTramp),
                     cast[pointer](b), cast[pointer](tickDestroy))

proc after*(ms: int, fn: proc() {.closure.}): uint32 {.discardable.} =
  ## Однократный вызов через ms миллисекунд
  every(ms, proc(): bool = fn(); false)

proc idle*(fn: proc() {.closure.}): uint32 {.discardable.} =
  ## Выполнить в главном цикле при первой возможности
  let b = TickBox(fn: proc(): bool = fn(); false)
  GC_ref(b)
  g_idle_add_full(200, cast[pointer](tickTramp), cast[pointer](b),
                  cast[pointer](tickDestroy))

proc cancel*(sourceId: uint32) =
  discard g_source_remove(guint(sourceId))
```

```nim
let id = every(1000, proc(): bool =
  clock.text = $now()
  true)                       # true — продолжать

after(3000, proc() = status.text = "")
cancel(id)                    # g_source_remove; destroy-notify освободит замыкание
```

Проверено: `after(...)`, вложенные `after`, остановка приложения из таймера. Типичная ошибка из практики: попытка передать замыкание, захватывающее переменные, в `g_timeout_add` напрямую даёт `illegal capture ... cdecl` (было воспроизведено при проверке); `after`/`every` этой проблемы лишены.

> Замыкание в таймере не должно обращаться к виджету, который уже уничтожен (§9.7). Если виджет может исчезнуть раньше таймера — `cancel(id)` в обработчике закрытия окна.

### 13.3. Потоки

**Правило GTK: к виджетам обращаются только из главного потока.** Рабочий поток выполняет вычисления и отдаёт результат главному потоку.

Простейший надёжный вариант — очередь сообщений и опрос из таймера:

```nim
when compileOption("threads"):
  import std/locks

  type MainQueue*[T] = object
    ## Очередь «рабочий поток -> главный поток GTK». Данные передаются
    ## по значению (T должен быть безопасен для копирования между потоками).
    lock: Lock
    items: seq[T]

  proc init*[T](q: var MainQueue[T]) =
    initLock(q.lock)

  proc push*[T](q: var MainQueue[T], v: T) =
    withLock q.lock: q.items.add v

  proc drain*[T](q: var MainQueue[T]): seq[T] =
    withLock q.lock:
      result = q.items
      q.items.setLen(0)
```

Пример полностью (проверено, `--mm:orc --threads:on`):

```nim
var queue: MainQueue[string]        # глобальная переменная: общая для потоков

proc main() =
  let app = newApplication("org.example.t12", proc(app: Application) =
    let win = newWindow(app, "t12")
    let lbl = newLabel("ожидание…")
    let dd = newDropDown(["a", "b", "c"], 1)
    discard dd.onSelect(proc(i: int) = echo "selected=", i)
    discard win.connect("close-request", proc(): bool = echo "closing"; false)
    win.child = newBox(vertical, 4, lbl, dd)
    gtk_window_present(raw(win))
    dd.selected = 2
    queue.init()
    var th: Thread[ptr MainQueue[string]]
    proc worker(qp: ptr MainQueue[string]) {.thread.} =
      for i in 1 .. 3:
        sleep(30)
        qp[].push("шаг " & $i & "/3")
    createThread(th, worker, addr queue)
    var polls = 0
    discard every(20, proc(): bool =
      inc polls
      for m in queue.drain(): lbl.text = m
      if lbl.text == "шаг 3/3":
        echo "итог: ", lbl.text
        joinThread(th)
        g_application_quit(raw(app))
        return false
      true))
  quit runApp(app)
```

Фактический вывод: `итог: шаг 3/3`.

**Что нужно знать:**

* Глобальная `queue` общая для потоков (в отличие от `threadvar`). Доступ к ней защищён `Lock`.
* **`--mm:refc`: `MainQueue[string]` не работает** — проверено, падает `SIGSEGV` в `drain` (строки аллоцируются в куче рабочего потока). На `refc` используйте `Channel[T]` из стандартной библиотеки: при `--threads:on` он копирует данные глубоко. Проверено на Nim 1.6.14 на обеих моделях памяти: `ch.send(...)` из потока, `ch.tryRecv()` в главном цикле.
* В Nim 2.x тип `Channel` из `system` объявлен устаревшим и заменён модулем `std/channels`; API другой. **На Nim 2.x не проверялось.**
* Альтернатива опросу — `g_idle_add` из рабочего потока: GLib разрешает добавлять источники из любого потока. Передавать нужно только указатели на данные, владение которыми определено явно.

---

## 14. Асинхронные API

### 14.1. Проблема

Современные API GTK (`GtkFileDialog`, `GtkAlertDialog`, чтение буфера обмена) асинхронны: `*_async(…, GAsyncReadyCallback, user_data)` + `*_finish(result, GError**)`. С сырым слоем это — `cdecl`-колбэк, `user_data: pointer`, ручное освобождение.

### 14.2. Универсальная основа

Все `GAsyncReadyCallback` имеют одинаковую сигнатуру, поэтому достаточно **одного** трамплина:

```nim
type
  AsyncBox = ref object of RootObj
    done: proc(res: pointer) {.closure.}

proc asyncTramp(source: pointer, res: pointer, data: pointer) {.cdecl.} =
  ## Единственная точка входа для всех GAsyncReadyCallback
  let b = cast[AsyncBox](data)
  GC_unref(b)                          # одноразовый вызов: ссылку снимаем сразу
  try: b.done(res)
  except CatchableError:
    stderr.writeLine "gtkx: ошибка в async-callback: ", getCurrentExceptionMsg()

proc asyncData(done: proc(res: pointer) {.closure.}): pointer =
  let b = AsyncBox(done: done)
  GC_ref(b)
  cast[pointer](b)
```

Ссылка на коробку снимается в начале трамплина (вызов одноразовый): так утечки нет, даже если тело замыкания выбросит исключение.

### 14.3. Выбор файла

```nim
proc openFile*(parent: Window, title: string,
               onDone: proc(path: Option[string]) {.closure.}) =
  ## Выбор файла: path = none, если пользователь отменил диалог
  let dlg = gtk_file_dialog_new()
  gtk_file_dialog_set_title(dlg, cstring(title))
  gtk_file_dialog_open(dlg, raw(parent), nil, cast[pointer](asyncTramp),
    asyncData(proc(res: pointer) =
      var err: GError = nil
      let f = gtk_file_dialog_open_finish(dlg, res, addr err)
      defer: g_object_unref(dlg)       # диалог принадлежит нам: «new» вернул ссылку
      if err != nil:
        g_error_free(err)              # отмена — это тоже GError (DISMISSED)
        onDone(none(string))
        return
      let p = g_file_get_path(f)
      onDone(some(takeStr(p)))
      g_object_unref(f)))
```

```nim
openFile(win, "Открыть заметки", proc(path: Option[string]) =
  if path.isSome: loadNotes(path.get)
  else: status.text = "Отменено")
```

Особенности:

* Отмена диалога приходит как `GError` (`GTK_DIALOG_ERROR_DISMISSED`). В обёртке она превращается в `none`, а не в исключение — это ожидаемый исход.
* `gtk_file_dialog_new` возвращает ссылку, которую мы обязаны снять (`g_object_unref(dlg)`), `g_file_get_path` — строку для `g_free` (`takeStr`), `*_finish` — `GFile` для `unref`.
* `GtkFileDialog` доступен с GTK 4.10 — для более ранних версий нужна ветка на `GtkFileChooserNative` (§17).
* **`openFile` проверен только компиляцией**: открыть диалог и выбрать файл в безголовой среде не удалось.

### 14.4. Подтверждение

```nim
proc confirm*(parent: Window, message: string, detail = "",
              buttons: openArray[string] = ["Отмена", "OK"],
              onChoice: proc(index: int) {.closure.}) =
  ## Модальное подтверждение; index = номер кнопки или -1 при закрытии
  let dlg = gtk_alert_dialog_new("%s", cstring(message))
  if detail.len > 0: gtk_alert_dialog_set_detail(dlg, cstring(detail))
  var arr = allocCStringArray(buttons)
  gtk_alert_dialog_set_buttons(dlg, cast[ptr cstring](arr))
  gtk_alert_dialog_set_cancel_button(dlg, 0)
  gtk_alert_dialog_set_default_button(dlg, gint(buttons.len - 1))
  gtk_alert_dialog_choose(dlg, raw(parent), nil, cast[pointer](asyncTramp),
    asyncData(proc(res: pointer) =
      var err: GError = nil
      let idx = gtk_alert_dialog_choose_finish(dlg, res, addr err)
      deallocCStringArray(arr)
      g_object_unref(dlg)
      if err != nil:
        g_error_free(err)
        onChoice(-1)
      else:
        onChoice(int(idx))))
```

```nim
confirm(win, "Удалить заметку?", "Действие нельзя отменить", ["Нет", "Да"],
        proc(i: int) = if i == 1: deleteSelected())
```

* Кнопки — `char**`, поэтому используются `allocCStringArray`/`deallocCStringArray`. Массив освобождается **после** завершения диалога — осторожный вариант на случай, если GTK хранит указатель.
* В первом аргументе `gtk_alert_dialog_new` стоит формат `"%s"`, а текст идёт отдельным аргументом: так символ `%` в сообщении не воспринимается как спецификатор формата (на этом же построен безопасный вариант в `showMessageDialog` из `libGTK4.nim`).
* Закрытие окна без выбора даёт `-1`.

Проверено: `confirm` строится и показывается; выбор пользователя под `xvfb` не эмулировался (приложение завершалось раньше), поэтому ветка `onChoice` проверена только компиляцией.

### 14.5. Как превратить это в `async/await`

Рекомендуемый шаблон: оставить колбэки базовым слоем, а `Future`-обёртки (`std/asyncdispatch`) добавлять поверх, **если** вы согласны запускать цикл `asyncdispatch` внутри цикла GLib (например, через `every(10, proc(): bool = poll(0); true)`). Это отдельная конструкция со своими компромиссами; в этом документе она не проверялась.

---

## 15. Рисование

`GtkDrawingArea` вызывает `draw_func(area, cairo_t*, width, height, user_data)` на каждый кадр. Та же схема «коробка + destroy-notify»:

```nim
type
  DrawBox = ref object of RootObj
    fn: proc(cr: cairo_t, w, h: int) {.closure.}

proc drawTramp(area: pointer, cr: pointer, w, h: cint, data: pointer) {.cdecl.} =
  let b = cast[DrawBox](data)
  try: b.fn(cr, int(w), int(h))
  except CatchableError:
    stderr.writeLine "gtkx: ошибка рисования: ", getCurrentExceptionMsg()

proc drawDestroy(data: pointer) {.cdecl.} = GC_unref(cast[RootRef](data))

proc setDraw*(a: DrawingArea, fn: proc(cr: cairo_t, w, h: int) {.closure.}) =
  let b = DrawBox(fn: fn)
  GC_ref(b)
  gtk_drawing_area_set_draw_func(raw(a), cast[pointer](drawTramp),
                                 cast[pointer](b), cast[pointer](drawDestroy))

proc redraw*(a: DrawingArea) = gtk_widget_queue_draw(raw(a))
```

```nim
let da = cast[DrawingArea](gtk_drawing_area_new())
gtk_widget_set_size_request(raw(da), 200, 100)
da.setDraw(proc(cr: cairo_t, w, h: int) =
  cairo_set_source_rgb(cr, 0.2, 0.4, 0.8)
  cairo_paint(cr))
# когда данные изменились:
da.redraw()
```

Проверено: функция рисования вызывается (счётчик кадров > 0). Содержимое кадра визуально не проверялось.

Рекомендации:

* Внутри `draw_func` не выделяйте большие объекты на каждый кадр и не меняйте модель — только читайте её.
* `cairo_t` — «голый» указатель, действителен только внутри вызова: не сохраняйте его в замыкании.
* Исключение в рисовании перехватывается трамплином, но кадр останется незавершённым — следите за `stderr`.

---

## 16. Приложение и жизненный цикл

### 16.1. `argc/argv`

`g_application_run` в `libGTK4.nim` принимает `argc: gint, argv: pointer`. Передавать `nil, 0` можно, но тогда приложение не увидит аргументов командной строки. Правильный вариант — собрать настоящий массив:

```nim
proc runApp*(app: Application): int =
  ## g_application_run с настоящими argc/argv процесса
  let args = @[getAppFilename()] & commandLineParams()
  let argv = allocCStringArray(args)
  defer: deallocCStringArray(argv)
  int(g_application_run(raw(app), gint(args.len), cast[pointer](argv)))

proc newApplication*(id: string, onActivate: proc(app: Application) {.closure.}): Application =
  ## Создаёт GtkApplication и подключает activate
  result = cast[Application](gtk_application_new(cstring(id), G_APPLICATION_DEFAULT_FLAGS))
  type Holder = ref object of RootObj
    fn: proc(app: Application) {.closure.}
  proc tramp(app: pointer, data: pointer) {.cdecl.} =
    let h = cast[Holder](data)
    try: h.fn(cast[Application](app))
    except CatchableError: stderr.writeLine "gtkx: ", getCurrentExceptionMsg()
  let h = Holder(fn: onActivate)
  GC_ref(h)                                   # живёт, пока живёт приложение
  discard g_signal_connect_data(raw(result), "activate", cast[GCallback](tramp),
                                cast[pointer](h), nil, 0)
```

### 16.2. Шаблон точки входа

```nim
import gtkx

proc build(app: Application) =
  let win = newWindow(app, "Приложение", 800, 600)
  # … построение интерфейса …
  gtk_window_present(raw(win))

quit runApp(newApplication("org.example.myapp", build))
```

### 16.3. Что важно

* `newApplication` удерживает коробку замыкания всю жизнь приложения (`GC_ref`) — это сознательно: `activate` может прийти в любой момент.
* **Идентификатор приложения** (`org.example.myapp`) должен быть корректным reverse-DNS-именем (требование GApplication); при некорректном GLib выдаст предупреждение/ошибку регистрации. Некорректный идентификатор в проверке не пробовался.
* Завершение из кода — `g_application_quit(raw(app))` (в `libGTK4.nim` шаблон `gtk_main_quit` помечен устаревшим и делает то же через `g_application_get_default`).
* Окно уничтожается `gtk_window_destroy`; не вызывайте `g_object_unref` на окне из приложения — владеет `GtkApplication`.
* `runApp` возвращает код завершения; `quit runApp(...)` передаёт его ОС.

---

## 17. Версии GTK и платформы

### 17.1. Условная компиляция по версии

`libGTK4.nim` определяет `GTK_CHECK_VERSION` на этапе компиляции (по `pkg-config --modversion gtk4`). Идиоматичный слой использует его, чтобы **одно и то же публичное имя** работало на разных версиях:

```nim
proc loadCss*(css: string): GtkCssProvider =
  result = gtk_css_provider_new()
  when GTK_CHECK_VERSION(4, 12, 0):
    gtk_css_provider_load_from_string(result, cstring(css))
  else:
    gtk_css_provider_load_from_data(result, cstring(css), gssize(len(css)))
```

(Тот же приём — в `loadCssFromString` самого `libGTK4.nim`.) В песочнице `GTK_MINOR_VERSION` был 14, так что ветка `>= 4.12` проверена; ветка `else` на GTK < 4.12 не собиралась.

Правила:

* Новый API (`GtkFileDialog`, `GtkAlertDialog` — 4.10) — за `when GTK_CHECK_VERSION(4, 10, 0)`, с запасным путём или понятным `{.error.}`.
* Устаревший API (`GtkMessageDialog`, `GtkStyleContext` и др.) — под `when not defined(GTK_DISABLE_DEPRECATED)`, как в `libGTK4.nim`.
* Версия GTK, найденная при компиляции, **не** гарантирует версию во время работы: для критичных функций сверяйтесь с `gtk_check_version(...)`.

### 17.2. Платформы

* `glong`/`gulong` в `libGTK4.nim` объявлены как `clong`/`culong`: размер зависит от платформы (64 бита на Linux/macOS, 32 бита на Windows). Идентификатор обработчика сигнала — `gulong`, поэтому `SigId` в `gtkx` построен на `culong`, а не на `uint64`.
* На Windows/MSYS2 вывод `pkg-config` может содержать `\r\n` — `libGTK4.nim` это учитывает.
* Пути и кодировки: `g_file_get_path` возвращает строку в кодировке файловой системы GLib; Nim-`string` — просто байты. На Windows при нестандартных путях проверяйте `g_filename_to_utf8`.
* **Проверено только на Linux.** Windows и macOS в этом документе не проверялись.

---

## 18. Тестирование и отладка

### 18.1. Запуск без экрана

```bash
sudo apt install xvfb libgtk-4-dev nim     # Debian/Ubuntu
GSK_RENDERER=cairo xvfb-run -a ./app
```

* `GSK_RENDERER=cairo` обходит отсутствие GL в виртуальном дисплее (иначе сыплются предупреждения `libEGL`).
* Предупреждение про `dbus-launch`/session bus в песочнице безвредно.

### 18.2. Само-тест внутри приложения

Шаблон, на котором проверялось всё в этом документе: запустить интерфейс, через `after(...)` выполнить действия, напечатать результат и завершить приложение.

```nim
after(200, proc() =
  entry.text = "Купить хлеб"
  g_signal_emit_by_name(raw(addBtn), "clicked")       # эмуляция клика
  echo status.text
  after(100, proc() = g_application_quit(raw(app))))
```

Эмуляция сигналов проверяет вашу логику, но **не** то, что GTK действительно пошлёт этот сигнал в реальном сценарии.

### 18.3. Диагностика ошибок GLib/GTK

* `G_DEBUG=fatal-criticals ./app` — превращает `GLib-CRITICAL`/`GTK-CRITICAL` в аварийное завершение с трассировкой: лучший способ найти передачу `nil`/не того типа в сырую функцию.
* `G_DEBUG=fatal-warnings` — то же для предупреждений.
* `GTK_DEBUG=interactive` — инспектор GTK для живого окна.
* В Nim: `-d:debug --debugger:native` + `gdb`/`valgrind` для поиска повисших указателей (в этом документе эти инструменты не запускались).

### 18.4. Проверка владения

Счётчик ссылок можно прочитать из памяти (`GObject.ref_count`, смещение 8 байт на 64-битных платформах) — приём годится **только для тестов**, не для рабочего кода:

```nim
proc refcount(o: pointer): uint32 = cast[ptr uint32](cast[int](o) + 8)[]
```

Результат для `Owned`: `new: 1` → `copy: 2` → `after scope: 1` → `retain: 2`.

---

## 19. Рецепт: как добавить обёртку для нового типа

Шесть шагов, каждый показан на `GtkDropDown` (в `libGTK4.nim` для него нет `gtk_drop_down_get_type` — именно этот случай и разбирается):

1. Проверить, чего не хватает в сыром слое (`grep -n "gtk_drop_down" libGTK4.nim`).
2. Объявить недостающие `importc`-функции рядом.
3. `defineKind(...)` — новый дескриптор.
4. Конструктор с именованными параметрами.
5. Свойства (`x`/`x=`).
6. Сигнал с осмысленным именем.

```nim
# 1) gtk_drop_down_get_type нет в libGTK4.nim — объявляем рядом
proc gtk_drop_down_get_type(): GType {.importc, cdecl.}

# 2) новый вид дескриптора
defineKind(DropDown, gtk_drop_down_get_type, Widget, Obj)

# 3) конструктор: allocCStringArray даёт nil-терминированный массив, как требует GTK
proc newDropDown*(items: openArray[string], selected = 0): DropDown =
  let arr = allocCStringArray(items)
  defer: deallocCStringArray(arr)               # GTK копирует строки в GtkStringList
  result = cast[DropDown](gtk_drop_down_new_from_strings(cast[ptr cstring](arr)))
  gtk_drop_down_set_selected(raw(result), guint(selected))

# 4) свойства
proc selected*(d: DropDown): int = int(gtk_drop_down_get_selected(raw(d)))
proc `selected=`*(d: DropDown, i: int) = gtk_drop_down_set_selected(raw(d), guint(i))

# 5) сигнал-обёртка с осмысленным именем
proc onSelect*(d: DropDown, fn: proc(index: int) {.closure.}): SigId =
  d.connect("notify::selected", proc(pspec: pointer) = fn(d.selected))
```

Использование:

```nim
let dd = newDropDown(["a", "b", "c"], selected = 1)
discard dd.onSelect(proc(i: int) = echo "selected=", i)
dd.selected = 2                     # сработает onSelect: selected=2
```

Проверено именно так (вывод `selected=2`). Для типов, у которых нет функции `*_get_type` в привязках, альтернатива — `g_type_from_name("GtkDropDown")`, если эта функция есть в вашей версии привязок; в `libGTK4.nim` она не проверялась.

**Когда НЕ нужно писать обёртку:** для разовых вызовов (`gtk_list_item_set_child` в фабрике), для функций, которые вы используете один раз за проект, и для типов, живущих только внутри колбэка. Обёртки окупаются там, где тип много раз передаётся между вашими функциями.

---

## 20. Полный пример: «Заметки»

Приложение: поле ввода, кнопка «Добавить» (и Enter), прокручиваемый список, строка состояния; Escape очищает поле. Сборка: `nim c --mm:orc notes.nim`. В конце — самопроверка: добавляются две заметки и одна пустая (последняя отвергается).

Фактический вывод при запуске под `xvfb`: `Заметок: 2 | added=2`.

```nim
## Заметки: полный пример на идиоматичном слое
import std/[options, strutils]
import gtkx
import libGTK4                       # сырой слой — только там, где обёртки нет

type
  NotesApp = ref object
    win: Window
    entry: Entry
    status: Label
    list: Owned[StringList]
    added: int

proc addNote(a: NotesApp) =
  let t = a.entry.text.strip()
  if t.len == 0:
    a.status.text = "Пустая заметка не добавлена"
    return
  a.list.get.add t
  inc a.added
  a.entry.text = ""
  a.status.text = "Заметок: " & $a.list.get.len

proc build(app: Application) =
  let a = NotesApp(list: newStringList())
  a.win = newWindow(app, "Заметки", 360, 420)
  a.entry = newEntry(placeholder = "Новая заметка…")
  a.entry.hexpand = true
  let addBtn = newButton("Добавить")
  a.status = newLabel("Заметок: 0", xalign = 0.0)
  let listView = newTextListView(a.list.get, proc(i: int) =
    a.status.text = "Выбрано: " & a.list.get[i])
  let scroller = cast[ScrolledWindow](gtk_scrolled_window_new())
  gtk_scrolled_window_set_child(raw(scroller), raw(listView))
  scroller.vexpand = true

  discard addBtn.connect("clicked", proc() = a.addNote())
  discard a.entry.connect("activate", proc() = a.addNote())            # Enter в поле
  # Escape очищает поле: key-pressed(keyval, keycode, state) -> bool
  let keys = gtk_event_controller_key_new()
  discard cast[Obj](keys).connect("key-pressed",
    proc(keyval, keycode: cuint, state: cuint): bool =
      if keyval == 0xff1b: a.entry.text = ""; true else: false)
  gtk_widget_add_controller(raw(a.entry), keys)

  let row = newBox(horizontal, 6, a.entry, addBtn)
  let root = newBox(vertical, 8, row, scroller, a.status)
  root.margins(12)
  a.win.child = root
  gtk_window_present(raw(a.win))

  # самопроверка (в обычном приложении этого нет)
  after(200, proc() =
    a.entry.text = "Купить хлеб"; a.addNote()
    a.entry.text = "  "; a.addNote()
    a.entry.text = "Написать справочник"; a.addNote()
    echo a.status.text, " | added=", a.added
    after(100, proc() = g_application_quit(raw(app))))

quit runApp(newApplication("org.example.notes", build))
```

Что демонстрирует пример: `Owned[StringList]` в поле объекта, замыкания на `NotesApp`, сигнал `activate` у `Entry`, трёхаргументный `key-pressed` с результатом `bool`, `ListView` на `StringList`, таймер `after` для самопроверки, обращение к сырому слою (`gtk_scrolled_window_new`, `gtk_event_controller_key_new`, `gtk_widget_add_controller`) там, где обёртки нет.

---

## 21. Справочник API слоя `gtkx`

### 21.1. `gtkx/core`

| Символ | Описание |
|---|---|
| `Obj` | `distinct pointer` — любой GObject (без владения) |
| `defineKind(Имя, getTypeProc, Предки…)` | Макрос: создаёт дескриптор, `typeId`, converter'ы ко всем предкам |
| `Widget, Window, Button, Label, Entry, Box, Grid, CheckButton, Switch, ProgressBar, TextView, ScrolledWindow, DrawingArea, Application` | Готовые дескрипторы |
| `typeId(T)` | `GType` дескриптора |
| `raw(x)` | Дескриптор → `pointer` для сырых функций |
| `isNil(x: Obj)` | Проверка на `nil` (работает и для всех потомков) |
| `isA(o, T)` | Проверка типа во время выполнения |
| `tryCast(o, T)` | downcast или `nil`-дескриптор |
| `str(c: cstring)` | `cstring` (transfer none) → `string` |
| `takeStr(c: cstring)` | `cstring` (transfer full) → `string` + `g_free` |
| `Owned[T]` | Владеющая ссылка (RAII), `=destroy`/`=copy`; `.get` — дескриптор |
| `adopt(h)` | Принять владение (transfer full) |
| `retain(h)` | Взять свою ссылку (transfer none) |
| `sinkFloating(h)` | Floating → владеющая |
| `GtkError` | Исключение: `msg`, `domain`, `code` |
| `raiseIfError(err)` | Бросить `GtkError`, если `err != nil` (освобождает `GError`) |
| `withGError(имя, вызов)` | Выделить `GError`, выполнить вызов, бросить при ошибке |

### 21.2. `gtkx/signals`

| Символ | Описание |
|---|---|
| `SigId` | `distinct culong` — id обработчика |
| `connect(o, signal, proc())` | Сигнал без аргументов |
| `connect(o, signal, proc(): bool)` | Без аргументов, результат `gboolean` |
| `connect[A](o, signal, proc(a: A))` | Один аргумент |
| `connect[A](o, signal, proc(a: A): bool)` | Один аргумент, результат `gboolean` |
| `connect[A,B](o, signal, proc(a: A, b: B))` | Два аргумента |
| `connect[A,B,C](o, signal, proc(a,b,c): bool)` | Три аргумента, результат `gboolean` |
| `disconnect(o, id)` | Отключить |
| `blocked(o, id): body` | Заблокировать обработчик на время тела |

### 21.3. `gtkx/widgets`

| Символ | Описание |
|---|---|
| `text`/`text=` для `Label`, `Entry` | Текст |
| `label=` (`Button`), `active`/`active=` (`CheckButton`) | Свойства |
| `visible`/`visible=`, `sensitive=`, `hexpand=`, `vexpand=` | Для любого `Widget` |
| `title=`, `child=` (`Window`), `fraction=` (`ProgressBar`) | Свойства |
| `margins(w, all)` / `margins(w, top, right, bottom, left)` | Отступы |
| `css(w, классы…)` | Добавить CSS-классы |
| `Orientation` (`horizontal`, `vertical`) | Ориентация |
| `newLabel`, `newButton`, `newEntry`, `newBox`, `newWindow` | Конструкторы |
| `add(box, дети…)` | Добавить потомков в `Box` |
| `children(w)`, `descendants(w)` | Итераторы по потомкам |
| `items(ptr GList)` | Итератор по `GList` |
| `newApplication(id, onActivate)`, `runApp(app)` | Приложение |

### 21.4. `gtkx/loop`, `dialogs`, `models`, `draw`, `flags`

| Модуль | Символы |
|---|---|
| `loop` | `every(ms, proc(): bool)`, `after(ms, proc())`, `idle(proc())`, `cancel(id)`, `MainQueue[T]` (`init`, `push`, `drain`; требует `--threads:on`) |
| `dialogs` | `openFile(parent, title, proc(Option[string]))`, `confirm(parent, message, detail, buttons, proc(int))` |
| `models` | `ListModel`, `len`, `items`; `StringList`, `newStringList`, `add`, `[]`; `newTextListView` |
| `draw` | `setDraw(area, proc(cr, w, h))`, `redraw(area)` |
| `flags` | `toMask`, `toSet` |

---

## 22. Антипаттерны и таблица «симптом → причина»

### 22.1. Антипаттерны

| Антипаттерн | Почему плохо | Как правильно |
|---|---|---|
| `cast[GCallback](proc ... {.cdecl.})` с захватом локальных | Не компилируется (`illegal capture`) либо вынуждает глобальные переменные | `connect` с замыканием |
| Глобальные `converter` между `bool` и `int32` | Любое целое превращается в `bool` | Явное `gboolean(ord(v))` |
| `adopt` на значении геттера | Лишний `unref` → преждевременное уничтожение | `retain` |
| `cstring(s)` из временной строки, который хранит GTK | Висящий указатель | Копировать в долгоживущий буфер либо убедиться, что GTK копирует |
| Обращение к виджетам из рабочего потока | Падения, зависания | `MainQueue`/`Channel` + опрос в таймере |
| Исключение, вылетающее из C-колбэка | Неопределённое поведение | Перехват в трамплине (`guarded`) |
| Передача `5` вместо `cint(5)` в `g_object_set` | Неверная ширина vararg | Приводить типы явно |
| `toGtkString("")` в функции, не принимающие `NULL` | `GTK-CRITICAL` | `cstring(s)` |
| Освобождение окна через `g_object_unref` | Нарушение счётчика ссылок | `gtk_window_destroy` |

### 22.2. Симптом → причина

| Симптом | Вероятная причина |
|---|---|
| `Error: illegal capture '…' because … cdecl` | Замыкание передано туда, где нужен `{.cdecl.}`; используйте `connect`/`every`/`after` |
| `Error: redefinition of '…'` для перегрузок по `GtkXxx` | Все `GtkXxx` — один тип `pointer`; нужны `distinct`-дескрипторы |
| `Gtk-CRITICAL: gtk_label_set_text: assertion 'GTK_IS_LABEL (self)' failed` | В сырую функцию передан объект другого типа (проверено: кнопка вместо метки); `G_DEBUG=fatal-criticals` превращает это в аварийный останов (`Trace/breakpoint trap`) с возможностью получить трассировку |
| `…-CRITICAL: … assertion '…' failed` с `NULL` | Передан `nil`-дескриптор; проверяйте `isNil` до вызова |
| `SIGSEGV` в `drain` на `refc` | GC-значения пересекли границу потоков; `Channel` или `--mm:orc` |
| Число ссылок уходит в мусор после выхода из блока | Дескриптор пережил `Owned`; не храните `.get` дольше владельца |
| Обработчик не вызывается | Опечатка в имени сигнала: компилятор её не видит, GLib пишет `GLib-GObject-CRITICAL … signal 'clickd' is invalid for instance … of type 'GtkButton'` (проверено), `connect` вернёт `SigId(0)` |
| Обработчик вызывается с мусором в аргументах | Тип параметра не совпал с C-сигнатурой (см. таблицу §9.4) |
| Утечка памяти при частом создании/уничтожении виджетов | Замыкание держит захваченные объекты, пока подключён сигнал; `disconnect` или короткоживущая область |

---

## 23. Чек-лист

**Перед тем как считать обёртку готовой:**

- [ ] Каждый вид объекта имеет свой `distinct`-тип и converter'ы ко всем предкам.
- [ ] Есть `raw(x)` и обратный `cast` только на границе.
- [ ] Для каждой функции с «transfer full» определено, кто освобождает (`Owned`, `takeStr`, итератор).
- [ ] Нет глобальных `converter` между числовыми типами и `bool`.
- [ ] Все колбэки — замыкания, трамплины без захвата, исключения перехватываются.
- [ ] Типы параметров замыканий сверены с C-сигнатурами сигналов.
- [ ] `GError` превращается в исключение и освобождается.
- [ ] `varargs`-функции (`g_object_set`, `g_object_get`) вызываются с явными C-типами и завершающим `nil`.
- [ ] Версионно-зависимый API защищён `when GTK_CHECK_VERSION`.
- [ ] Потоки обращаются к GTK только через очередь/idle главного потока.
- [ ] Прогон с `G_DEBUG=fatal-criticals` проходит без аварий.
- [ ] Для недостающих функций сырого слоя есть локальные `importc`, а `libGTK4.nim` не изменён.

---

## Приложение A. Что именно проверялось

| Область | Как проверено |
|---|---|
| Компиляция `libGTK4.nim` | `nim c --mm:orc`, Nim 1.6.14, GTK 4.14.5 |
| Дескрипторы, `isA`, перегрузки | Компиляция и запуск |
| `Owned`, счётчик ссылок | Запуск; читался `ref_count` |
| `GError` → исключение | Запуск; сообщение `Invalid object type 'NoSuchType'` |
| Сигналы (0/1/2/3 аргумента, `bool`) | Запуск с эмуляцией через `g_signal_emit_by_name` |
| `blocked`, `disconnect` | Запуск; счётчики 2→3→4 |
| Окно, поля, кнопка, таймеры | Запуск под `xvfb` |
| `GtkListView`, `StringList` | Запуск; `setup`/`bind`/`activate` |
| `DrawingArea` | Запуск; draw-функция вызвана |
| Потоки (`MainQueue`) | Запуск `--mm:orc --threads:on`; на `refc` падение `SIGSEGV` |
| `Channel` | Запуск на `refc` и `orc` |
| `confirm`, `openFile` | Только компиляция (+ `confirm` — построение диалога) |
| `refc` | Часть примеров, см. §3.2 |
| **Не проверялось** | Nim 2.x, Windows, macOS, Wayland, GTK < 4.14, реальный ввод, `valgrind`, `async/await`-обёртки |
