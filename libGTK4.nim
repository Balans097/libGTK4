
################################################################
##             ПОЛНАЯ ОБЁРТКА GTK4 для Nim
##      Full-featured wrapper for the GTK4 library
## 
##          Прямые привязки к C API через FFI
## 
## 
## Версия:   1.4
## Дата:     2026-12-12
## База API: GTK 4.25.x (срез репозитория main), совместима с GTK >= 4.0
## Автор:    Balans097 — vasil.minsk@yahoo.com
## Платформы: Linux, Windows
################################################################


import std/strutils







# ----------------------------------------------------------------------------
# Флаги компиляции и линковки берутся у pkg-config на этапе компиляции.
# Вывод очищается от переводов строк (на Windows/MSYS2 pkg-config может вернуть
# "\r\n", что ломает командную строку линкера). Если pkg-config не нашёл gtk4,
# вместо передачи мусора компилятору выдаётся понятное предупреждение —
# флаги тогда можно задать вручную через --passC / --passL.
# ----------------------------------------------------------------------------
proc gtkPkgConfig(args: string): tuple[output: string, exitCode: int] {.compileTime.} =
  let r = gorgeEx("pkg-config " & args)
  result = (replace(replace(strip(r.output), "\r", ""), "\n", " "), r.exitCode)

const
  gtkPkgCflags = gtkPkgConfig("--cflags gtk4")
  gtkPkgLibs = gtkPkgConfig("--libs gtk4")
  gtkPkgVersion = gtkPkgConfig("--modversion gtk4")

when gtkPkgCflags.exitCode == 0 and gtkPkgLibs.exitCode == 0:
  {.passC: gtkPkgCflags.output.}
  {.passL: gtkPkgLibs.output.}
else:
  {.warning: "libGTK4: pkg-config не нашёл gtk4 — укажите флаги вручную (--passC/--passL)".}


# ----------------------------------------------------------------------------
# Версия GTK, найденная при компиляции (аналог макросов GTK_MAJOR_VERSION и
# GTK_CHECK_VERSION из C). Позволяет включать новый API только там, где он есть.
# Если версию определить не удалось, считается, что это 4.0.0.
# ----------------------------------------------------------------------------
proc gtkParseVersion(v: string): array[3, int] {.compileTime.} =
  let parts = split(v, '.')
  for i in 0 ..< min(3, len(parts)):
    var num = 0
    for ch in parts[i]:
      if ch in {'0'..'9'}: num = num * 10 + (ord(ch) - ord('0'))
      else: break
    result[i] = num
  if result[0] == 0: result = [4, 0, 0]

const
  gtkBuildVersion = gtkParseVersion(if gtkPkgVersion.exitCode == 0: gtkPkgVersion.output else: "4.0.0")
  GTK_MAJOR_VERSION* = gtkBuildVersion[0]
  GTK_MINOR_VERSION* = gtkBuildVersion[1]
  GTK_MICRO_VERSION* = gtkBuildVersion[2]

template GTK_CHECK_VERSION*(major, minor, micro: int): bool =
  ## Истина, если версия GTK при компиляции >= major.minor.micro.
  ## Используйте в `when`: when GTK_CHECK_VERSION(4, 12, 0): ...
  (GTK_MAJOR_VERSION > major) or
  (GTK_MAJOR_VERSION == major and GTK_MINOR_VERSION > minor) or
  (GTK_MAJOR_VERSION == major and GTK_MINOR_VERSION == minor and GTK_MICRO_VERSION >= micro)




# ============================================================================
# БАЗОВЫЕ ТИПЫ
# ============================================================================
type
  # GLib типы
  gboolean* = int32
  gint* = int32
  guint* = uint32
  gchar* = char
  guchar* = uint8
  gshort* = int16
  gushort* = uint16
  glong* = clong      # long платформозависим: 64 бита на LP64 (Linux/macOS), 32 бита на LLP64 (Windows)
  gulong* = culong    # unsigned long — по той же причине не равен uint на Windows
  gint8* = int8
  guint8* = uint8
  gint16* = int16
  guint16* = uint16
  gint32* = int32
  guint32* = uint32
  gint64* = int64
  guint64* = uint64
  gfloat* = float32
  gdouble* = float64
  gsize* = uint
  gssize* = int
  goffset* = int64
  gpointer* = pointer
  gconstpointer* = pointer
  gunichar* = uint32

  # GTK основные типы
  GtkWidget* = pointer
  GtkWindow* = pointer
  GtkApplicationWindow* = pointer
  GtkDialog* = pointer
  GtkAboutDialog* = pointer
  GtkMessageDialog* = pointer
  GtkFileChooserDialog* = pointer
  GtkColorChooserDialog* = pointer
  GtkFontChooserDialog* = pointer
  GtkStackPage* = pointer

  # Контейнеры
  GtkBox* = pointer
  GtkGrid* = pointer
  GtkFixed* = pointer
  GtkPaned* = pointer
  GtkStack* = pointer
  GtkStackSwitcher* = pointer
  GtkNotebook* = pointer
  GtkExpander* = pointer
  GtkFrame* = pointer
  GtkAspectFrame* = pointer
  GtkOverlay* = pointer
  GtkScrolledWindow* = pointer
  GtkViewport* = pointer

  # Кнопки
  GtkButton* = pointer
  GtkToggleButton* = pointer
  GtkCheckButton* = pointer
  GtkLinkButton* = pointer
  GtkMenuButton* = pointer
  GtkLockButton* = pointer
  GtkSwitch* = pointer
  GtkScaleButton* = pointer
  GtkVolumeButton* = pointer

  # Текстовые виджеты
  GtkLabel* = pointer
  GtkEntry* = pointer
  GtkPasswordEntry* = pointer
  GtkSearchEntry* = pointer
  GtkTextView* = pointer
  GtkTextBuffer* = pointer
  GtkTextMark* = pointer
  GtkTextTag* = pointer
  GtkTextTagTable* = pointer
  GtkTextChildAnchor* = pointer
  GtkTextIter* = object
    dummy1: pointer
    dummy2: pointer
    dummy3: gint
    dummy4: gint
    dummy5: gint
    dummy6: gint
    dummy7: gint
    dummy8: gint
    dummy9: pointer
    dummy10: pointer
    dummy11: gint
    dummy12: gint
    dummy13: gint
    dummy14: pointer

  # Выбор и списки
  GtkComboBox* = pointer
  GtkComboBoxText* = pointer
  GtkListBox* = pointer
  GtkListBoxRow* = pointer
  GtkFlowBox* = pointer
  GtkFlowBoxChild* = pointer
  GtkTreeView* = pointer
  GtkTreeModel* = pointer
  GtkTreeSelection* = pointer
  GtkTreeIter* = object
    stamp: gint
    userData: gpointer
    userData2: gpointer
    userData3: gpointer
  GtkTreePath* = pointer
  GtkListStore* = pointer
  GtkTreeStore* = pointer
  GtkCellRenderer* = pointer
  GtkCellRendererText* = pointer
  GtkCellRendererToggle* = pointer
  GtkCellRendererPixbuf* = pointer
  GtkTreeViewColumn* = pointer

  # Отображение
  GtkImage* = pointer
  GtkPicture* = pointer
  GtkSpinner* = pointer
  GtkProgressBar* = pointer
  GtkLevelBar* = pointer
  GtkStatusbar* = pointer
  GtkInfoBar* = pointer
  GtkSeparator* = pointer

  # Ввод чисел и диапазонов
  GtkSpinButton* = pointer
  GtkScale* = pointer
  GtkRange* = pointer
  GtkAdjustment* = pointer

  # Календарь и время
  GtkCalendar* = pointer

  # Меню и панели
  GtkMenuBar* = pointer
  GtkToolbar* = pointer
  GtkHeaderBar* = pointer
  GtkActionBar* = pointer
  GtkSearchBar* = pointer
  GtkPopover* = pointer
  GtkPopoverMenu* = pointer

  # Рисование
  GtkDrawingArea* = pointer
  GtkGLArea* = pointer

  # Разное
  GtkFileChooser* = pointer
  GtkColorChooser* = pointer
  GtkFontChooser* = pointer
  GtkRecentChooser* = pointer
  GtkAppChooser* = pointer

  # GIO типы
  GApplication* = pointer
  GtkApplication* = pointer
  GMenu* = pointer
  GMenuItem* = pointer
  GMenuModel* = pointer
  GSimpleAction* = pointer
  GAction* = pointer
  GActionMap* = pointer
  GFile* = pointer
  GBytes* = pointer

  # Cairo
  cairo_t* = pointer
  cairo_surface_t* = pointer

  # Pixbuf
  GdkDisplay* = pointer
  GdkPixbuf* = pointer
  GdkTexture* = pointer
  GdkPaintable* = pointer

  GdkRectangle* {.bycopy.} = object
    x*: gint
    y*: gint
    width*: gint
    height*: gint

  # Clipboard
  GdkClipboard* = pointer

  # Events
  GdkEvent* = pointer
  GdkEventType* = pointer

  # Стили и CSS
  GtkStyleContext* = pointer
  GtkCssProvider* = pointer
  GtkStyleProvider* = pointer

  # Прочие GObject типы
  GObject* = pointer
  GType* = uint
  GValue* = pointer
  GVariant* = pointer
  GVariantType* = pointer
  GError* = pointer
  GActionGroup* = pointer
  GSimpleActionGroup* = pointer
  GPropertyAction* = pointer

  # Callback типы
  GCallback* = pointer
  GDestroyNotify* = pointer
  GClosureNotify* = pointer
  GSourceFunc* = proc(userData: gpointer): gboolean {.cdecl.}
  GAsyncReadyCallback* = proc(sourceObject: pointer, res: pointer, userData: gpointer) {.cdecl.}

# ============================================================================
# ПЕРЕЧИСЛЕНИЯ (ENUMS)
# ============================================================================

type
  GtkOrientation* {.size: sizeof(cint).} = enum
    GTK_ORIENTATION_HORIZONTAL = 0
    GTK_ORIENTATION_VERTICAL = 1
  
  GtkAlign* {.size: sizeof(cint).} = enum
    GTK_ALIGN_FILL = 0
    GTK_ALIGN_START = 1
    GTK_ALIGN_END = 2
    GTK_ALIGN_CENTER = 3
    GTK_ALIGN_BASELINE = 4          # устар. с 4.12; синоним GTK_ALIGN_BASELINE_FILL
    GTK_ALIGN_BASELINE_CENTER = 5   # 4.12+
  
  GtkJustification* {.size: sizeof(cint).} = enum
    GTK_JUSTIFY_LEFT = 0
    GTK_JUSTIFY_RIGHT = 1
    GTK_JUSTIFY_CENTER = 2
    GTK_JUSTIFY_FILL = 3
  
  GtkWrapMode* {.size: sizeof(cint).} = enum
    GTK_WRAP_NONE = 0
    GTK_WRAP_CHAR = 1
    GTK_WRAP_WORD = 2
    GTK_WRAP_WORD_CHAR = 3
  
  GtkPositionType* {.size: sizeof(cint).} = enum
    GTK_POS_LEFT = 0
    GTK_POS_RIGHT = 1
    GTK_POS_TOP = 2
    GTK_POS_BOTTOM = 3
  
  GtkBaselinePosition* {.size: sizeof(cint).} = enum
    GTK_BASELINE_POSITION_TOP = 0
    GTK_BASELINE_POSITION_CENTER = 1
    GTK_BASELINE_POSITION_BOTTOM = 2
  
  GtkMessageType* {.size: sizeof(cint).} = enum
    GTK_MESSAGE_INFO = 0
    GTK_MESSAGE_WARNING = 1
    GTK_MESSAGE_QUESTION = 2
    GTK_MESSAGE_ERROR = 3
    GTK_MESSAGE_OTHER = 4
  
  GtkButtonsType* {.size: sizeof(cint).} = enum
    GTK_BUTTONS_NONE = 0
    GTK_BUTTONS_OK = 1
    GTK_BUTTONS_CLOSE = 2
    GTK_BUTTONS_CANCEL = 3
    GTK_BUTTONS_YES_NO = 4
    GTK_BUTTONS_OK_CANCEL = 5
  
  GtkResponseType* {.size: sizeof(cint).} = enum
    GTK_RESPONSE_HELP = -11
    GTK_RESPONSE_APPLY = -10
    GTK_RESPONSE_NO = -9
    GTK_RESPONSE_YES = -8
    GTK_RESPONSE_CLOSE = -7
    GTK_RESPONSE_CANCEL = -6
    GTK_RESPONSE_OK = -5
    GTK_RESPONSE_DELETE_EVENT = -4
    GTK_RESPONSE_ACCEPT = -3
    GTK_RESPONSE_REJECT = -2
    GTK_RESPONSE_NONE = -1
  
  GtkSelectionMode* {.size: sizeof(cint).} = enum
    GTK_SELECTION_NONE = 0
    GTK_SELECTION_SINGLE = 1
    GTK_SELECTION_BROWSE = 2
    GTK_SELECTION_MULTIPLE = 3

  GtkFileChooserAction* {.size: sizeof(cint).} = enum
    GTK_FILE_CHOOSER_ACTION_OPEN = 0
    GTK_FILE_CHOOSER_ACTION_SAVE = 1
    GTK_FILE_CHOOSER_ACTION_SELECT_FOLDER = 2

  GtkInputPurpose* {.size: sizeof(cint).} = enum
    GTK_INPUT_PURPOSE_FREE_FORM = 0
    GTK_INPUT_PURPOSE_ALPHA = 1
    GTK_INPUT_PURPOSE_DIGITS = 2
    GTK_INPUT_PURPOSE_NUMBER = 3
    GTK_INPUT_PURPOSE_PHONE = 4
    GTK_INPUT_PURPOSE_URL = 5
    GTK_INPUT_PURPOSE_EMAIL = 6
    GTK_INPUT_PURPOSE_NAME = 7
    GTK_INPUT_PURPOSE_PASSWORD = 8
    GTK_INPUT_PURPOSE_PIN = 9
    GTK_INPUT_PURPOSE_TERMINAL = 10

  GtkPolicyType* {.size: sizeof(cint).} = enum
    GTK_POLICY_ALWAYS = 0
    GTK_POLICY_AUTOMATIC = 1
    GTK_POLICY_NEVER = 2
    GTK_POLICY_EXTERNAL = 3

  GtkArrowType* {.size: sizeof(cint).} = enum
    GTK_ARROW_UP
    GTK_ARROW_DOWN
    GTK_ARROW_LEFT
    GTK_ARROW_RIGHT
    GTK_ARROW_NONE

  # Дополнительные типы
  GQuark* = uint32
  GBindingFlags* {.size: sizeof(cint).} = enum
    G_BINDING_DEFAULT = 0
    G_BINDING_BIDIRECTIONAL = 1
    G_BINDING_SYNC_CREATE = 2
    G_BINDING_INVERT_BOOLEAN = 4
 
  # Типы для направления текста
  GtkTextDirection* {.size: sizeof(cint).} = enum
    GTK_TEXT_DIR_NONE
    GTK_TEXT_DIR_LTR  # left to right
    GTK_TEXT_DIR_RTL  # right to left

  GtkApplicationInhibitFlags* {.size: sizeof(cint).} = enum
    # Предотвратить выход из системы
    GTK_APPLICATION_INHIBIT_LOGOUT = 1 shl 0
    # Предотвратить переключение пользователя
    GTK_APPLICATION_INHIBIT_SWITCH = 1 shl 1
    # Предотвратить переход в спящий режим
    GTK_APPLICATION_INHIBIT_SUSPEND = 1 shl 2
    # Предотвратить автоматическую блокировку
    GTK_APPLICATION_INHIBIT_IDLE = 1 shl 3
  
  GtkTextWindowType* {.size: sizeof(cint).} = enum
    GTK_TEXT_WINDOW_WIDGET = 1
    GTK_TEXT_WINDOW_TEXT = 2
    GTK_TEXT_WINDOW_LEFT = 3
    GTK_TEXT_WINDOW_RIGHT = 4
    GTK_TEXT_WINDOW_TOP = 5
    GTK_TEXT_WINDOW_BOTTOM = 6

  # Типы GApplication
  GApplicationFlags* {.size: sizeof(cint).} = enum
    G_APPLICATION_FLAGS_NONE = 0
    G_APPLICATION_IS_SERVICE = 1 shl 0
    G_APPLICATION_IS_LAUNCHER = 1 shl 1
    G_APPLICATION_HANDLES_OPEN = 1 shl 2
    G_APPLICATION_HANDLES_COMMAND_LINE = 1 shl 3
    G_APPLICATION_SEND_ENVIRONMENT = 1 shl 4
    G_APPLICATION_NON_UNIQUE = 1 shl 5
    G_APPLICATION_CAN_OVERRIDE_APP_ID = 1 shl 6
    G_APPLICATION_ALLOW_REPLACEMENT = 1 shl 7
    G_APPLICATION_REPLACE = 1 shl 8

  GOptionFlags* {.size: sizeof(cint).} = enum
    G_OPTION_FLAG_NONE = 0
    G_OPTION_FLAG_HIDDEN = 1 shl 0
    G_OPTION_FLAG_IN_MAIN = 1 shl 1
    G_OPTION_FLAG_REVERSE = 1 shl 2
    G_OPTION_FLAG_NO_ARG = 1 shl 3
    G_OPTION_FLAG_FILENAME = 1 shl 4
    G_OPTION_FLAG_OPTIONAL_ARG = 1 shl 5
    G_OPTION_FLAG_NOALIAS = 1 shl 6

  GOptionArg* {.size: sizeof(cint).} = enum
    G_OPTION_ARG_NONE
    G_OPTION_ARG_STRING
    G_OPTION_ARG_INT
    G_OPTION_ARG_CALLBACK
    G_OPTION_ARG_FILENAME
    G_OPTION_ARG_STRING_ARRAY
    G_OPTION_ARG_FILENAME_ARRAY
    G_OPTION_ARG_DOUBLE
    G_OPTION_ARG_INT64

  GSignalMatchType* {.size: sizeof(cint).} = enum
    G_SIGNAL_MATCH_ID = 1 shl 0
    G_SIGNAL_MATCH_DETAIL = 1 shl 1
    G_SIGNAL_MATCH_CLOSURE = 1 shl 2
    G_SIGNAL_MATCH_FUNC = 1 shl 3
    G_SIGNAL_MATCH_DATA = 1 shl 4
    G_SIGNAL_MATCH_UNBLOCKED = 1 shl 5

  GSignalFlags* {.size: sizeof(cint).} = enum
    G_SIGNAL_RUN_FIRST = 1 shl 0
    G_SIGNAL_RUN_LAST = 1 shl 1
    G_SIGNAL_RUN_CLEANUP = 1 shl 2
    G_SIGNAL_NO_RECURSE = 1 shl 3
    G_SIGNAL_DETAILED = 1 shl 4
    G_SIGNAL_ACTION = 1 shl 5
    G_SIGNAL_NO_HOOKS = 1 shl 6
    G_SIGNAL_MUST_COLLECT = 1 shl 7
    G_SIGNAL_DEPRECATED = 1 shl 8
    G_SIGNAL_ACCUMULATOR_FIRST_RUN = 1 shl 17

  GSignalQuery* = object
    signalId*: cuint
    signalName*: cstring
    itype*: GType
    signalFlags*: GSignalFlags
    returnType*: GType
    nParams*: cuint
    paramTypes*: ptr GType

  GActionEntry* = object
      name*: cstring
      activate*: proc(action: GSimpleAction, parameter: GVariant, user_data: gpointer) {.cdecl.}
      parameter_type*: cstring
      state*: cstring
      change_state*: proc(action: GSimpleAction, value: GVariant, user_data: gpointer) {.cdecl.}
      padding: array[3, gsize]   # зарезервировано GLib (gsize padding[3]); должно быть нулями

  # Pango типы для Label
  PangoWrapMode* {.size: sizeof(cint).} = enum
    PANGO_WRAP_WORD = 0
    PANGO_WRAP_CHAR = 1
    PANGO_WRAP_WORD_CHAR = 2

  PangoEllipsizeMode* {.size: sizeof(cint).} = enum
    PANGO_ELLIPSIZE_NONE = 0
    PANGO_ELLIPSIZE_START = 1
    PANGO_ELLIPSIZE_MIDDLE = 2
    PANGO_ELLIPSIZE_END = 3

  GtkNaturalWrapMode* {.size: sizeof(cint).} = enum
    GTK_NATURAL_WRAP_INHERIT = 0
    GTK_NATURAL_WRAP_NONE = 1
    GTK_NATURAL_WRAP_WORD = 2

  # Непрозрачные типы Pango (opaque pointers)
  PangoAttrList* = distinct pointer
  PangoLayout* = distinct pointer
  PangoTabArray* = distinct pointer
  PangoContext* = distinct pointer


  # Для виджета Entry
  GtkEntryBuffer* = distinct pointer
  GtkEntryCompletion* = distinct pointer
  GIcon* = distinct pointer
  
  GtkEntryIconPosition* {.size: sizeof(cint).} = enum
    GTK_ENTRY_ICON_PRIMARY = 0
    GTK_ENTRY_ICON_SECONDARY = 1
  
  GtkImageType* {.size: sizeof(cint).} = enum
    GTK_IMAGE_EMPTY = 0
    GTK_IMAGE_ICON_NAME = 1
    GTK_IMAGE_GICON = 2
    GTK_IMAGE_PAINTABLE = 3

  GtkInputHints* {.size: sizeof(cint).} = enum
    GTK_INPUT_HINT_NONE = 0
    GTK_INPUT_HINT_SPELLCHECK = 1
    GTK_INPUT_HINT_NO_SPELLCHECK = 2
    GTK_INPUT_HINT_WORD_COMPLETION = 4
    GTK_INPUT_HINT_LOWERCASE = 8
    GTK_INPUT_HINT_UPPERCASE_CHARS = 16
    GTK_INPUT_HINT_UPPERCASE_WORDS = 32
    GTK_INPUT_HINT_UPPERCASE_SENTENCES = 64
    GTK_INPUT_HINT_INHIBIT_OSK = 128
    GTK_INPUT_HINT_VERTICAL_WRITING = 256
    GTK_INPUT_HINT_EMOJI = 512
    GTK_INPUT_HINT_NO_EMOJI = 1024
    GTK_INPUT_HINT_PRIVATE = 2048

  GtkStackTransitionType* {.size: sizeof(cint).} = enum
    GTK_STACK_TRANSITION_TYPE_NONE = 0
    GTK_STACK_TRANSITION_TYPE_CROSSFADE = 1
    GTK_STACK_TRANSITION_TYPE_SLIDE_RIGHT = 2
    GTK_STACK_TRANSITION_TYPE_SLIDE_LEFT = 3
    GTK_STACK_TRANSITION_TYPE_SLIDE_UP = 4
    GTK_STACK_TRANSITION_TYPE_SLIDE_DOWN = 5
    GTK_STACK_TRANSITION_TYPE_SLIDE_LEFT_RIGHT = 6
    GTK_STACK_TRANSITION_TYPE_SLIDE_UP_DOWN = 7
    GTK_STACK_TRANSITION_TYPE_OVER_UP = 8
    GTK_STACK_TRANSITION_TYPE_OVER_DOWN = 9
    GTK_STACK_TRANSITION_TYPE_OVER_LEFT = 10
    GTK_STACK_TRANSITION_TYPE_OVER_RIGHT = 11
    GTK_STACK_TRANSITION_TYPE_UNDER_UP = 12
    GTK_STACK_TRANSITION_TYPE_UNDER_DOWN = 13
    GTK_STACK_TRANSITION_TYPE_UNDER_LEFT = 14
    GTK_STACK_TRANSITION_TYPE_UNDER_RIGHT = 15
    GTK_STACK_TRANSITION_TYPE_OVER_UP_DOWN = 16
    GTK_STACK_TRANSITION_TYPE_OVER_DOWN_UP = 17
    GTK_STACK_TRANSITION_TYPE_OVER_LEFT_RIGHT = 18
    GTK_STACK_TRANSITION_TYPE_OVER_RIGHT_LEFT = 19
    GTK_STACK_TRANSITION_TYPE_ROTATE_LEFT = 20
    GTK_STACK_TRANSITION_TYPE_ROTATE_RIGHT = 21
    GTK_STACK_TRANSITION_TYPE_ROTATE_LEFT_RIGHT = 22






# ============================================================================
# КОНСТАНТЫ
# ============================================================================

const
  G_TYPE_INVALID* = 0 shl 2
  G_TYPE_NONE* = 1 shl 2
  G_TYPE_INTERFACE* = 2 shl 2
  G_TYPE_CHAR* = 3 shl 2
  G_TYPE_UCHAR* = 4 shl 2
  G_TYPE_BOOLEAN* = 5 shl 2
  G_TYPE_INT* = 6 shl 2
  G_TYPE_UINT* = 7 shl 2
  G_TYPE_LONG* = 8 shl 2
  G_TYPE_ULONG* = 9 shl 2
  G_TYPE_INT64* = 10 shl 2
  G_TYPE_UINT64* = 11 shl 2
  G_TYPE_ENUM* = 12 shl 2
  G_TYPE_FLAGS* = 13 shl 2
  G_TYPE_FLOAT* = 14 shl 2
  G_TYPE_DOUBLE* = 15 shl 2
  G_TYPE_STRING* = 16 shl 2
  G_TYPE_POINTER* = 17 shl 2
  G_TYPE_BOXED* = 18 shl 2
  G_TYPE_PARAM* = 19 shl 2
  G_TYPE_OBJECT* = 20 shl 2
  G_TYPE_VARIANT* = 21 shl 2

  G_APPLICATION_DEFAULT_FLAGS* = 0

  # GConnectFlags (флаги g_signal_connect_data)
  G_CONNECT_DEFAULT* = 0
  G_CONNECT_AFTER* = 1
  G_CONNECT_SWAPPED* = 2

  GTK_WINDOW_TOPLEVEL* = 0
  GTK_WINDOW_POPUP* = 1

  FALSE* = 0
  TRUE* = 1

  GTK_STYLE_PROVIDER_PRIORITY_FALLBACK* = 1
  GTK_STYLE_PROVIDER_PRIORITY_THEME* = 200
  GTK_STYLE_PROVIDER_PRIORITY_SETTINGS* = 400
  GTK_STYLE_PROVIDER_PRIORITY_APPLICATION* = 600
  GTK_STYLE_PROVIDER_PRIORITY_USER* = 800

# Флаги отладки
  GTK_DEBUG_TEXT* = 1 shl 0
  GTK_DEBUG_TREE* = 1 shl 1
  GTK_DEBUG_KEYBINDINGS* = 1 shl 2
  GTK_DEBUG_MODULES* = 1 shl 3
  GTK_DEBUG_GEOMETRY* = 1 shl 4
  GTK_DEBUG_ICONTHEME* = 1 shl 5
  GTK_DEBUG_PRINTING* = 1 shl 6
  GTK_DEBUG_BUILDER* = 1 shl 7
  GTK_DEBUG_SIZE_REQUEST* = 1 shl 8
  GTK_DEBUG_NO_CSS_CACHE* = 1 shl 9
  GTK_DEBUG_INTERACTIVE* = 1 shl 10
  GTK_DEBUG_TOUCHSCREEN* = 1 shl 11
  GTK_DEBUG_ACTIONS* = 1 shl 12
  GTK_DEBUG_LAYOUT* = 1 shl 13
  GTK_DEBUG_SNAPSHOT* = 1 shl 14
  GTK_DEBUG_CONSTRAINTS* = 1 shl 15
  GTK_DEBUG_BUILDER_OBJECTS* = 1 shl 16
  GTK_DEBUG_A11Y* = 1 shl 17
  GTK_DEBUG_ICONFALLBACK* = 1 shl 18






# ============================================================================
# GTK INITIALIZATION
# ============================================================================
proc gtk_init*() {.importc, cdecl.}
proc gtk_init_check*(): gboolean {.importc, cdecl.}

# Проверка версии GTK
proc gtk_get_major_version*(): cuint {.importc, cdecl.}
proc gtk_get_minor_version*(): cuint {.importc, cdecl.}
proc gtk_get_micro_version*(): cuint {.importc, cdecl.}
proc gtk_get_binary_age*(): cuint {.importc, cdecl.}
proc gtk_get_interface_age*(): cuint {.importc, cdecl.}
proc gtk_check_version*(requiredMajor: cuint, requiredMinor: cuint, requiredMicro: cuint): cstring {.importc, cdecl.}

# Информация о сборке
proc gtk_get_locale_direction*(): GtkTextDirection {.importc, cdecl.}
proc gtk_get_default_language*(): pointer {.importc, cdecl.}  # PangoLanguage

# Проверка возможностей дисплея
proc gtk_is_initialized*(): gboolean {.importc, cdecl.}

# Отладка и диагностика
proc gtk_disable_setlocale*() {.importc, cdecl.}
proc gtk_set_debug_flags*(flags: cuint) {.importc, cdecl.}
proc gtk_get_debug_flags*(): cuint {.importc, cdecl.}



# ============================================================================
# GTK APPLICATION
# ============================================================================
proc gtk_application_new*(applicationId: cstring, flags: gint): GtkApplication {.importc, cdecl.}
proc gtk_application_window_new*(application: GtkApplication): GtkWindow {.importc, cdecl.}
proc gtk_application_add_window*(application: GtkApplication, window: GtkWindow) {.importc, cdecl.}
proc gtk_application_remove_window*(application: GtkApplication, window: GtkWindow) {.importc, cdecl.}
proc gtk_application_get_windows*(application: GtkApplication): pointer {.importc, cdecl.}
proc gtk_application_get_active_window*(application: GtkApplication): GtkWindow {.importc, cdecl.}

# Управление меню приложения
proc gtk_application_set_menubar*(application: GtkApplication, menubar: GMenuModel) {.importc, cdecl.}
proc gtk_application_get_menubar*(application: GtkApplication): GMenuModel {.importc, cdecl.}

# Управление акселераторами (горячие клавиши)
proc gtk_application_set_accels_for_action*(application: GtkApplication, detailedActionName: cstring, accels: ptr cstring) {.importc, cdecl.}
proc gtk_application_get_accels_for_action*(application: GtkApplication, detailedActionName: cstring): ptr cstring {.importc, cdecl.}
proc gtk_application_list_action_descriptions*(application: GtkApplication): ptr cstring {.importc, cdecl.}

# Получение окна по ID
proc gtk_application_get_window_by_id*(application: GtkApplication, id: cuint): GtkWindow {.importc, cdecl.}

# Управление меню действий
proc gtk_application_get_menu_by_id*(application: GtkApplication, id: cstring): GMenu {.importc, cdecl.}

# Ингибирование (предотвращение завершения/сна)
proc gtk_application_inhibit*(application: GtkApplication, window: GtkWindow, flags: GtkApplicationInhibitFlags, reason: cstring): cuint {.importc, cdecl.}
proc gtk_application_uninhibit*(application: GtkApplication, cookie: cuint) {.importc, cdecl.}






# ============================================================================
# G APPLICATION
# ============================================================================
proc g_application_run*(application: GApplication, argc: gint, argv: pointer): gint {.importc, cdecl.}
proc g_application_get_default*(): GApplication {.importc, cdecl.}
proc g_application_quit*(application: GApplication) {.importc, cdecl.}
proc g_application_hold*(application: GApplication) {.importc, cdecl.}
proc g_application_release*(application: GApplication) {.importc, cdecl.}

# Управление жизненным циклом
proc g_application_activate*(application: GApplication) {.importc, cdecl.}
proc g_application_open*(application: GApplication, files: pointer, nFiles: gint, hint: cstring) {.importc, cdecl.}
proc g_application_register*(application: GApplication, cancellable: pointer, error: pointer): gboolean {.importc, cdecl.}

# Получение информации
proc g_application_get_application_id*(application: GApplication): cstring {.importc, cdecl.}
proc g_application_set_application_id*(application: GApplication, applicationId: cstring) {.importc, cdecl.}
proc g_application_get_flags*(application: GApplication): GApplicationFlags {.importc, cdecl.}
proc g_application_set_flags*(application: GApplication, flags: GApplicationFlags) {.importc, cdecl.}
proc g_application_get_inactivity_timeout*(application: GApplication): cuint {.importc, cdecl.}
proc g_application_set_inactivity_timeout*(application: GApplication, inactivityTimeout: cuint) {.importc, cdecl.}
proc g_application_get_is_registered*(application: GApplication): gboolean {.importc, cdecl.}
proc g_application_get_is_remote*(application: GApplication): gboolean {.importc, cdecl.}

# Управление действиями приложения (GApplication реализует интерфейс GActionMap):
# используйте g_action_map_add_action / g_action_map_remove_action /
# g_action_map_lookup_action (раздел ACTIONS ниже), передавая GApplication
# напрямую как GActionMap.

# Управление опциями командной строки
proc g_application_add_main_option_entries*(application: GApplication, entries: pointer) {.importc, cdecl.}  # GOptionEntry[]
proc g_application_add_main_option*(application: GApplication, longName: cstring, shortName: char, flags: GOptionFlags, arg: GOptionArg, description: cstring, argDescription: cstring) {.importc, cdecl.}
proc g_application_add_option_group*(application: GApplication, group: pointer) {.importc, cdecl.}  # GOptionGroup
proc g_application_set_option_context_parameter_string*(application: GApplication, parameterString: cstring) {.importc, cdecl.}
proc g_application_set_option_context_summary*(application: GApplication, summary: cstring) {.importc, cdecl.}
proc g_application_set_option_context_description*(application: GApplication, description: cstring) {.importc, cdecl.}

# Управление ресурсами
proc g_application_set_resource_base_path*(application: GApplication, resourcePath: cstring) {.importc, cdecl.}
proc g_application_get_resource_base_path*(application: GApplication): cstring {.importc, cdecl.}

# D-Bus (для Linux)
proc g_application_get_dbus_connection*(application: GApplication): pointer {.importc, cdecl.}  # GDBusConnection
proc g_application_get_dbus_object_path*(application: GApplication): cstring {.importc, cdecl.}

# Отправка уведомлений
proc g_application_send_notification*(application: GApplication, id: cstring, notification: pointer) {.importc, cdecl.}  # GNotification
proc g_application_withdraw_notification*(application: GApplication, id: cstring) {.importc, cdecl.}

# Привязка к busy state
proc g_application_mark_busy*(application: GApplication) {.importc, cdecl.}
proc g_application_unmark_busy*(application: GApplication) {.importc, cdecl.}
proc g_application_get_is_busy*(application: GApplication): gboolean {.importc, cdecl.}




# ============================================================================
# SIGNALS
# ============================================================================
proc g_signal_connect_data*(instance: gpointer, detailedSignal: cstring, 
                            cHandler: GCallback, data: gpointer,
                            destroyData: GClosureNotify, connectFlags: gint): gulong {.importc, cdecl.}

template g_signal_connect*(instance, signal, callback, data: untyped): untyped =
  g_signal_connect_data(instance, signal, cast[GCallback](callback), data, nil, G_CONNECT_DEFAULT)

proc g_signal_handler_disconnect*(instance: gpointer, handlerId: gulong) {.importc, cdecl.}
proc g_type_check_instance_is_a*(instance: gpointer, ifaceType: GType): gboolean {.importc, cdecl.}
proc g_signal_handler_block*(instance: gpointer, handlerId: gulong) {.importc, cdecl.}
proc g_signal_handler_unblock*(instance: gpointer, handlerId: gulong) {.importc, cdecl.}
proc g_signal_emit_by_name*(instance: gpointer, detailedSignal: cstring) {.importc, cdecl, varargs.}

# Проверка и поиск обработчиков
proc g_signal_handler_find*(instance: gpointer, mask: GSignalMatchType, signalId: cuint, 
                            detail: GQuark, closure: pointer, `func`: gpointer, 
                            data: gpointer): gulong {.importc, cdecl.}
proc g_signal_handler_is_connected*(instance: gpointer, handlerId: gulong): gboolean {.importc, cdecl.}
proc g_signal_handlers_block_matched*(instance: gpointer, mask: GSignalMatchType, 
                                      signalId: cuint, detail: GQuark, closure: pointer,
                                      `func`: gpointer, data: gpointer): cuint {.importc, cdecl.}
proc g_signal_handlers_unblock_matched*(instance: gpointer, mask: GSignalMatchType,
                                        signalId: cuint, detail: GQuark, closure: pointer,
                                        `func`: gpointer, data: gpointer): cuint {.importc, cdecl.}
proc g_signal_handlers_disconnect_matched*(instance: gpointer, mask: GSignalMatchType,
                                           signalId: cuint, detail: GQuark, closure: pointer,
                                           `func`: gpointer, data: gpointer): cuint {.importc, cdecl.}

# g_signal_handlers_block_by_func / unblock_by_func / disconnect_by_func /
# disconnect_by_data в GLib реализованы как макросы поверх
# g_signal_handlers_*_matched — здесь они реализованы явными обёртками
# поверх этих же процедур, как это делает сам GLib.

proc g_signal_handlers_block_by_func*(instance: gpointer, `func`: gpointer, data: gpointer): cuint {.inline.} =
  g_signal_handlers_block_matched(instance, cast[GSignalMatchType](ord(G_SIGNAL_MATCH_FUNC) or ord(G_SIGNAL_MATCH_DATA)),
                                   0, 0, nil, `func`, data)

proc g_signal_handlers_unblock_by_func*(instance: gpointer, `func`: gpointer, data: gpointer): cuint {.inline.} =
  g_signal_handlers_unblock_matched(instance, cast[GSignalMatchType](ord(G_SIGNAL_MATCH_FUNC) or ord(G_SIGNAL_MATCH_DATA)),
                                     0, 0, nil, `func`, data)

proc g_signal_handlers_disconnect_by_func*(instance: gpointer, `func`: gpointer, data: gpointer): cuint {.inline.} =
  g_signal_handlers_disconnect_matched(instance, cast[GSignalMatchType](ord(G_SIGNAL_MATCH_FUNC) or ord(G_SIGNAL_MATCH_DATA)),
                                        0, 0, nil, `func`, data)

proc g_signal_handlers_disconnect_by_data*(instance: gpointer, data: gpointer): cuint {.inline.} =
  g_signal_handlers_disconnect_matched(instance, cast[GSignalMatchType](ord(G_SIGNAL_MATCH_DATA)),
                                        0, 0, nil, nil, data)

# Информация о сигналах
proc g_signal_lookup*(name: cstring, itype: GType): cuint {.importc, cdecl.}
proc g_signal_name*(signalId: cuint): cstring {.importc, cdecl.}
proc g_signal_list_ids*(itype: GType, nIds: ptr cuint): ptr cuint {.importc, cdecl.}
proc g_signal_query*(signalId: cuint, query: ptr GSignalQuery) {.importc, cdecl.}

# Эмиссия сигналов
proc g_signal_emit*(instance: gpointer, signalId: cuint, detail: GQuark) {.importc, cdecl, varargs.}
proc g_signal_emitv*(instanceAndParams: pointer, signalId: cuint, detail: GQuark, 
                     returnValue: pointer) {.importc, cdecl.}

# Управление эмиссией
proc g_signal_stop_emission*(instance: gpointer, signalId: cuint, detail: GQuark) {.importc, cdecl.}
proc g_signal_stop_emission_by_name*(instance: gpointer, detailedSignal: cstring) {.importc, cdecl.}

# Проверка возможности эмиссии
proc g_signal_has_handler_pending*(instance: gpointer, signalId: cuint, detail: GQuark, 
                                   mayBeBlocked: gboolean): gboolean {.importc, cdecl.}

# Аккумуляторы и преобразователи (для создания своих сигналов)
proc g_signal_new*(signalName: cstring, itype: GType, signalFlags: GSignalFlags,
                   classOffset: cuint, accumulator: pointer, accuData: gpointer,
                   cMarshaller: pointer, returnType: GType, nParams: cuint): cuint {.importc, cdecl, varargs.}
proc g_signal_newv*(signalName: cstring, itype: GType, signalFlags: GSignalFlags,
                    classClosure: pointer, accumulator: pointer, accuData: gpointer,
                    cMarshaller: pointer, returnType: GType, nParams: cuint,
                    paramTypes: ptr GType): cuint {.importc, cdecl.}

# Переопределение обработчиков класса
proc g_signal_override_class_handler*(signalName: cstring, instanceType: GType, 
                                      classHandler: GCallback) {.importc, cdecl.}
proc g_signal_chain_from_overridden*(instanceAndParams: pointer, returnValue: pointer) {.importc, cdecl.}

# Добавление emission hooks
proc g_signal_add_emission_hook*(signalId: cuint, detail: GQuark, hookFunc: pointer,
                                 hookData: gpointer, dataDestroy: pointer): gulong {.importc, cdecl.}
proc g_signal_remove_emission_hook*(signalId: cuint, hookId: gulong) {.importc, cdecl.}







# ============================================================================
# ACTIONS
# ============================================================================
proc g_simple_action_new*(name: cstring, parameterType: GVariantType): GSimpleAction {.importc, cdecl.}
proc g_simple_action_new_stateful*(name: cstring, parameterType: GVariantType, state: GVariant): GSimpleAction {.importc, cdecl.}
proc g_simple_action_set_enabled*(simple: GSimpleAction, enabled: gboolean) {.importc, cdecl.}
proc g_simple_action_set_state*(simple: GSimpleAction, value: GVariant) {.importc, cdecl.}

proc g_action_map_add_action*(actionMap: GActionMap, action: GAction) {.importc, cdecl.}
proc g_action_map_remove_action*(actionMap: GActionMap, actionName: cstring) {.importc, cdecl.}
proc g_action_map_lookup_action*(actionMap: GActionMap, actionName: cstring): GAction {.importc, cdecl.}

# Массовое добавление действий
proc g_action_map_add_action_entries*(
  action_map: GActionMap,
  entries: ptr GActionEntry,
  n_entries: gint,
  user_data: gpointer) {.importc, cdecl.}

# Получение информации о действии
proc g_action_get_name*(action: GAction): cstring {.importc, cdecl.}
proc g_action_get_parameter_type*(action: GAction): GVariantType {.importc, cdecl.}
proc g_action_get_state_type*(action: GAction): GVariantType {.importc, cdecl.}
proc g_action_get_state*(action: GAction): GVariant {.importc, cdecl.}
proc g_action_get_state_hint*(action: GAction): GVariant {.importc, cdecl.}
proc g_action_get_enabled*(action: GAction): gboolean {.importc, cdecl.}

# Активация действия
proc g_action_activate*(action: GAction, parameter: GVariant) {.importc, cdecl.}
proc g_action_change_state*(action: GAction, value: GVariant) {.importc, cdecl.}

# Проверки
proc g_action_name_is_valid*(action_name: cstring): gboolean {.importc, cdecl.}
proc g_property_action_new*(name: cstring, obj: gpointer, property_name: cstring): GPropertyAction {.importc, cdecl.}

# Установка действий для виджетов
proc gtk_widget_insert_action_group*(widget: GtkWidget, name: cstring, group: GActionGroup) {.importc, cdecl.}
proc gtk_widget_action_set_enabled*(widget: GtkWidget, action_name: cstring, enabled: gboolean) {.importc, cdecl.}

proc g_action_group_list_actions*(action_group: GActionGroup): ptr cstring {.importc, cdecl.}
proc g_action_group_query_action*(
  action_group: GActionGroup,
  action_name: cstring,
  enabled: ptr gboolean,
  parameter_type: ptr GVariantType,
  state_type: ptr GVariantType,
  state_hint: ptr GVariant,
  state: ptr GVariant
): gboolean {.importc, cdecl.}

proc g_action_group_has_action*(action_group: GActionGroup, action_name: cstring): gboolean {.importc, cdecl.}
proc g_action_group_get_action_enabled*(action_group: GActionGroup, action_name: cstring): gboolean {.importc, cdecl.}
proc g_action_group_get_action_parameter_type*(action_group: GActionGroup, action_name: cstring): GVariantType {.importc, cdecl.}
proc g_action_group_get_action_state_type*(action_group: GActionGroup, action_name: cstring): GVariantType {.importc, cdecl.}
proc g_action_group_get_action_state_hint*(action_group: GActionGroup, action_name: cstring): GVariant {.importc, cdecl.}
proc g_action_group_get_action_state*(action_group: GActionGroup, action_name: cstring): GVariant {.importc, cdecl.}

proc g_action_group_change_action_state*(action_group: GActionGroup, action_name: cstring, value: GVariant) {.importc, cdecl.}
proc g_action_group_activate_action*(action_group: GActionGroup, action_name: cstring, parameter: GVariant) {.importc, cdecl.}

# Сигналы GActionGroup:
# "action-added" (action_name: cstring)
# "action-removed" (action_name: cstring)
# "action-enabled-changed" (action_name: cstring, enabled: gboolean)
# "action-state-changed" (action_name: cstring, state: GVariant)

proc gtk_actionable_set_action_name*(actionable: pointer; action_name: cstring) {.importc, cdecl.}
proc gtk_actionable_get_action_name*(actionable: pointer): cstring {.importc, cdecl.}
proc gtk_actionable_set_action_target_value*(actionable: pointer; target_value: GVariant) {.importc, cdecl.}
proc gtk_actionable_get_action_target_value*(actionable: pointer): GVariant {.importc, cdecl.}





# ============================================================================
# MENU (GIO — GMenu, GMenuItem)
# ============================================================================

proc g_menu_new*(): GMenu {.importc, cdecl.}
proc g_menu_append*(menu: GMenu, label: cstring, detailedAction: cstring) {.importc, cdecl.}
proc g_menu_prepend*(menu: GMenu, label: cstring, detailedAction: cstring) {.importc, cdecl.}
proc g_menu_insert*(menu: GMenu, position: gint, label: cstring, detailedAction: cstring) {.importc, cdecl.}
proc g_menu_append_item*(menu: GMenu, item: GMenuItem) {.importc, cdecl.}
proc g_menu_prepend_item*(menu: GMenu, item: GMenuItem) {.importc, cdecl.}
proc g_menu_insert_item*(menu: GMenu, position: gint, item: GMenuItem) {.importc, cdecl.}
proc g_menu_append_section*(menu: GMenu, label: cstring, section: GMenuModel) {.importc, cdecl.}
proc g_menu_prepend_section*(menu: GMenu, label: cstring, section: GMenuModel) {.importc, cdecl.}
proc g_menu_insert_section*(menu: GMenu, position: gint, label: cstring, section: GMenuModel) {.importc, cdecl.}
proc g_menu_append_submenu*(menu: GMenu, label: cstring, submenu: GMenuModel) {.importc, cdecl.}
proc g_menu_prepend_submenu*(menu: GMenu, label: cstring, submenu: GMenuModel) {.importc, cdecl.}
proc g_menu_insert_submenu*(menu: GMenu, position: gint, label: cstring, submenu: GMenuModel) {.importc, cdecl.}
proc g_menu_remove*(menu: GMenu, position: gint) {.importc, cdecl.}
proc g_menu_remove_all*(menu: GMenu) {.importc, cdecl.}
proc g_menu_model_get_n_items*(model: GMenuModel): gint {.importc, cdecl.}
proc g_menu_model_is_mutable*(model: GMenuModel): gboolean {.importc, cdecl.}
proc g_menu_model_items_changed*(model: GMenuModel, position: gint, removed: gint, added: gint) {.importc, cdecl.}
proc g_menu_model_get_item_attribute_value*(model: GMenuModel, itemIndex: gint, attribute: cstring, expectedType: GVariantType): GVariant {.importc, cdecl.}
proc g_menu_model_get_item_link*(model: GMenuModel, itemIndex: gint, link: cstring): GMenuModel {.importc, cdecl.}
proc g_menu_item_new*(label: cstring, detailedAction: cstring): GMenuItem {.importc, cdecl.}
proc g_menu_item_new_section*(label: cstring, section: GMenuModel): GMenuItem {.importc, cdecl.}
proc g_menu_item_new_submenu*(label: cstring, submenu: GMenuModel): GMenuItem {.importc, cdecl.}
proc g_menu_item_new_from_model*(model: GMenuModel, itemIndex: gint): GMenuItem {.importc, cdecl.}
proc g_menu_item_set_label*(menuItem: GMenuItem, label: cstring) {.importc, cdecl.}
# У GMenuItem нет геттеров для большинства атрибутов — значение "label"
# читается через g_menu_item_get_attribute_value(menuItem, "label", G_VARIANT_TYPE_STRING).
proc g_menu_item_set_icon*(menuItem: GMenuItem, icon: pointer) {.importc, cdecl.}
proc g_menu_item_set_action_and_target_value*(menuItem: GMenuItem, action: cstring, targetValue: GVariant) {.importc, cdecl.}
proc g_menu_item_set_detailed_action*(menuItem: GMenuItem, detailedAction: cstring) {.importc, cdecl.}
proc g_menu_item_set_section*(menuItem: GMenuItem, section: GMenuModel) {.importc, cdecl.}
proc g_menu_item_set_submenu*(menuItem: GMenuItem, submenu: GMenuModel) {.importc, cdecl.}
proc g_menu_item_get_attribute_value*(menuItem: GMenuItem, attribute: cstring, expectedType: GVariantType): GVariant {.importc, cdecl.}
proc g_menu_item_get_link*(menuItem: GMenuItem, link: cstring): GMenuModel {.importc, cdecl.}
proc g_menu_item_set_attribute_value*(menuItem: GMenuItem, attribute: cstring, value: GVariant) {.importc, cdecl.}
proc g_menu_item_set_link*(menuItem: GMenuItem, link: cstring, model: GMenuModel) {.importc, cdecl.}


# ============================================================================
# WINDOW
# ============================================================================

proc gtk_window_new*(): GtkWindow {.importc, cdecl.}
proc gtk_window_set_title*(window: GtkWindow, title: cstring) {.importc, cdecl.}
proc gtk_window_get_title*(window: GtkWindow): cstring {.importc, cdecl.}
proc gtk_window_set_default_size*(window: GtkWindow, width: gint, height: gint) {.importc, cdecl.}
proc gtk_window_get_default_size*(window: GtkWindow, width: ptr gint, height: ptr gint) {.importc, cdecl.}
proc gtk_window_set_resizable*(window: GtkWindow, resizable: gboolean) {.importc, cdecl.}
proc gtk_window_get_resizable*(window: GtkWindow): gboolean {.importc, cdecl.}
proc gtk_window_set_modal*(window: GtkWindow, modal: gboolean) {.importc, cdecl.}
proc gtk_window_get_modal*(window: GtkWindow): gboolean {.importc, cdecl.}
proc gtk_window_set_decorated*(window: GtkWindow, setting: gboolean) {.importc, cdecl.}
proc gtk_window_get_decorated*(window: GtkWindow): gboolean {.importc, cdecl.}
proc gtk_window_set_deletable*(window: GtkWindow, setting: gboolean) {.importc, cdecl.}
proc gtk_window_get_deletable*(window: GtkWindow): gboolean {.importc, cdecl.}
proc gtk_window_set_transient_for*(window: GtkWindow, parent: GtkWindow) {.importc, cdecl.}
proc gtk_window_get_transient_for*(window: GtkWindow): GtkWindow {.importc, cdecl.}
proc gtk_window_set_child*(window: GtkWindow, child: GtkWidget) {.importc, cdecl.}
proc gtk_window_get_child*(window: GtkWindow): GtkWidget {.importc, cdecl.}
proc gtk_window_set_titlebar*(window: GtkWindow, titlebar: GtkWidget) {.importc, cdecl.}
proc gtk_window_get_titlebar*(window: GtkWindow): GtkWidget {.importc, cdecl.}
proc gtk_window_close*(window: GtkWindow) {.importc, cdecl.}
proc gtk_window_destroy*(window: GtkWindow) {.importc, cdecl.}
proc gtk_window_get_type*(): GType {.importc, cdecl.}
proc gtk_window_fullscreen*(window: GtkWindow) {.importc, cdecl.}
proc gtk_window_unfullscreen*(window: GtkWindow) {.importc, cdecl.}
proc gtk_window_maximize*(window: GtkWindow) {.importc, cdecl.}
proc gtk_window_unmaximize*(window: GtkWindow) {.importc, cdecl.}
proc gtk_window_minimize*(window: GtkWindow) {.importc, cdecl.}
proc gtk_window_unminimize*(window: GtkWindow) {.importc, cdecl.}
proc gtk_window_present*(window: GtkWindow) {.importc, cdecl.}
proc gtk_window_set_default_icon_name*(name: cstring) {.importc, cdecl.}
proc gtk_window_set_icon_name*(window: GtkWindow, name: cstring) {.importc, cdecl.}
# Иконка окна в GTK4 задаётся только по имени из темы (gtk_window_set_icon_name);
# на Wayland/X11 иконку обычно определяет .desktop-файл приложения.
# Полноэкранный режим
proc gtk_window_is_fullscreen*(window: GtkWindow): gboolean {.importc, cdecl.}




# ============================================================================
# WIDGET (базовые функции для всех виджетов)
# ============================================================================

when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_widget_show*(widget: GtkWidget) {.importc, cdecl.}
  proc gtk_widget_hide*(widget: GtkWidget) {.importc, cdecl.}
proc gtk_widget_set_visible*(widget: GtkWidget, visible: gboolean) {.importc, cdecl.}
proc gtk_widget_get_visible*(widget: GtkWidget): gboolean {.importc, cdecl.}
proc gtk_widget_set_sensitive*(widget: GtkWidget, sensitive: gboolean) {.importc, cdecl.}
proc gtk_widget_get_sensitive*(widget: GtkWidget): gboolean {.importc, cdecl.}
proc gtk_widget_set_can_focus*(widget: GtkWidget, canFocus: gboolean) {.importc, cdecl.}
proc gtk_widget_get_can_focus*(widget: GtkWidget): gboolean {.importc, cdecl.}
proc gtk_widget_grab_focus*(widget: GtkWidget): gboolean {.importc, cdecl.}
proc gtk_widget_set_size_request*(widget: GtkWidget, width: gint, height: gint) {.importc, cdecl.}
proc gtk_widget_get_size_request*(widget: GtkWidget, width: ptr gint, height: ptr gint) {.importc, cdecl.}
proc gtk_widget_set_hexpand*(widget: GtkWidget, expand: gboolean) {.importc, cdecl.}
proc gtk_widget_get_hexpand*(widget: GtkWidget): gboolean {.importc, cdecl.}
proc gtk_widget_set_vexpand*(widget: GtkWidget, expand: gboolean) {.importc, cdecl.}
proc gtk_widget_get_vexpand*(widget: GtkWidget): gboolean {.importc, cdecl.}
proc gtk_widget_set_halign*(widget: GtkWidget, align: GtkAlign) {.importc, cdecl.}
proc gtk_widget_get_halign*(widget: GtkWidget): GtkAlign {.importc, cdecl.}
proc gtk_widget_set_valign*(widget: GtkWidget, align: GtkAlign) {.importc, cdecl.}
proc gtk_widget_get_valign*(widget: GtkWidget): GtkAlign {.importc, cdecl.}
proc gtk_widget_set_margin_start*(widget: GtkWidget, margin: gint) {.importc, cdecl.}
proc gtk_widget_get_margin_start*(widget: GtkWidget): gint {.importc, cdecl.}
proc gtk_widget_set_margin_end*(widget: GtkWidget, margin: gint) {.importc, cdecl.}
proc gtk_widget_get_margin_end*(widget: GtkWidget): gint {.importc, cdecl.}
proc gtk_widget_set_margin_top*(widget: GtkWidget, margin: gint) {.importc, cdecl.}
proc gtk_widget_get_margin_top*(widget: GtkWidget): gint {.importc, cdecl.}
proc gtk_widget_set_margin_bottom*(widget: GtkWidget, margin: gint) {.importc, cdecl.}
proc gtk_widget_get_margin_bottom*(widget: GtkWidget): gint {.importc, cdecl.}
proc gtk_widget_set_tooltip_text*(widget: GtkWidget, text: cstring) {.importc, cdecl.}
proc gtk_widget_get_tooltip_text*(widget: GtkWidget): cstring {.importc, cdecl.}
proc gtk_widget_set_tooltip_markup*(widget: GtkWidget, markup: cstring) {.importc, cdecl.}
proc gtk_widget_get_tooltip_markup*(widget: GtkWidget): cstring {.importc, cdecl.}
proc gtk_widget_set_name*(widget: GtkWidget, name: cstring) {.importc, cdecl.}
proc gtk_widget_get_name*(widget: GtkWidget): cstring {.importc, cdecl.}
proc gtk_widget_add_css_class*(widget: GtkWidget, cssClass: cstring) {.importc, cdecl.}
proc gtk_widget_remove_css_class*(widget: GtkWidget, cssClass: cstring) {.importc, cdecl.}
proc gtk_widget_has_css_class*(widget: GtkWidget, cssClass: cstring): gboolean {.importc, cdecl.}
proc gtk_widget_get_parent*(widget: GtkWidget): GtkWidget {.importc, cdecl.}
proc gtk_widget_get_first_child*(widget: GtkWidget): GtkWidget {.importc, cdecl.}
proc gtk_widget_get_last_child*(widget: GtkWidget): GtkWidget {.importc, cdecl.}
proc gtk_widget_get_next_sibling*(widget: GtkWidget): GtkWidget {.importc, cdecl.}
proc gtk_widget_get_prev_sibling*(widget: GtkWidget): GtkWidget {.importc, cdecl.}



# ============================================================================
# BOX
# ============================================================================

proc gtk_box_new*(orientation: GtkOrientation, spacing: gint): GtkBox {.importc, cdecl.}
proc gtk_box_append*(box: GtkBox, child: GtkWidget) {.importc, cdecl.}
proc gtk_box_prepend*(box: GtkBox, child: GtkWidget) {.importc, cdecl.}
proc gtk_box_remove*(box: GtkBox, child: GtkWidget) {.importc, cdecl.}
proc gtk_box_insert_child_after*(box: GtkBox, child: GtkWidget, sibling: GtkWidget) {.importc, cdecl.}
proc gtk_box_reorder_child_after*(box: GtkBox, child: GtkWidget, sibling: GtkWidget) {.importc, cdecl.}
proc gtk_box_set_spacing*(box: GtkBox, spacing: gint) {.importc, cdecl.}
proc gtk_box_get_spacing*(box: GtkBox): gint {.importc, cdecl.}
proc gtk_box_set_homogeneous*(box: GtkBox, homogeneous: gboolean) {.importc, cdecl.}
proc gtk_box_get_homogeneous*(box: GtkBox): gboolean {.importc, cdecl.}
proc gtk_box_set_baseline_position*(box: GtkBox, position: GtkBaselinePosition) {.importc, cdecl.}
proc gtk_box_get_baseline_position*(box: GtkBox): GtkBaselinePosition {.importc, cdecl.}
# Базовая ячейка (baseline child):
# позволяют указать индекс дочернего виджета, который будет использоваться
# для выравнивания по базовой линии (-1 означает отсутствие такого виджета)
proc gtk_box_set_baseline_child*(box: GtkBox, child: gint) {.importc, cdecl.}
proc gtk_box_get_baseline_child*(box: GtkBox): gint {.importc, cdecl.}



# ============================================================================
# GRID
# ============================================================================

proc gtk_grid_new*(): GtkGrid {.importc, cdecl.}
proc gtk_grid_attach*(grid: GtkGrid, child: GtkWidget, column: gint, row: gint, width: gint, height: gint) {.importc, cdecl.}
proc gtk_grid_attach_next_to*(grid: GtkGrid, child: GtkWidget, sibling: GtkWidget, side: GtkPositionType, width: gint, height: gint) {.importc, cdecl.}
proc gtk_grid_remove*(grid: GtkGrid, child: GtkWidget) {.importc, cdecl.}
proc gtk_grid_get_child_at*(grid: GtkGrid, column: gint, row: gint): GtkWidget {.importc, cdecl.}
proc gtk_grid_set_row_spacing*(grid: GtkGrid, spacing: guint) {.importc, cdecl.}
proc gtk_grid_get_row_spacing*(grid: GtkGrid): guint {.importc, cdecl.}
proc gtk_grid_set_column_spacing*(grid: GtkGrid, spacing: guint) {.importc, cdecl.}
proc gtk_grid_get_column_spacing*(grid: GtkGrid): guint {.importc, cdecl.}
proc gtk_grid_set_row_homogeneous*(grid: GtkGrid, homogeneous: gboolean) {.importc, cdecl.}
proc gtk_grid_get_row_homogeneous*(grid: GtkGrid): gboolean {.importc, cdecl.}
proc gtk_grid_set_column_homogeneous*(grid: GtkGrid, homogeneous: gboolean) {.importc, cdecl.}
proc gtk_grid_get_column_homogeneous*(grid: GtkGrid): gboolean {.importc, cdecl.}

# Baseline
proc gtk_grid_set_row_baseline_position*(grid: GtkGrid, row: gint, pos: GtkBaselinePosition) {.importc, cdecl.}
proc gtk_grid_get_row_baseline_position*(grid: GtkGrid, row: gint): GtkBaselinePosition {.importc, cdecl.}
proc gtk_grid_set_baseline_row*(grid: GtkGrid, row: gint) {.importc, cdecl.}
proc gtk_grid_get_baseline_row*(grid: GtkGrid): gint {.importc, cdecl.}

# Динамическая вставка/удаление строк и столбцов
proc gtk_grid_insert_row*(grid: GtkGrid, position: gint) {.importc, cdecl.}
proc gtk_grid_insert_column*(grid: GtkGrid, position: gint) {.importc, cdecl.}
proc gtk_grid_remove_row*(grid: GtkGrid, position: gint) {.importc, cdecl.}
proc gtk_grid_remove_column*(grid: GtkGrid, position: gint) {.importc, cdecl.}
# Вставка строки или столбца рядом с виджетом
proc gtk_grid_insert_next_to*(grid: GtkGrid, sibling: GtkWidget, side: GtkPositionType) {.importc, cdecl.}

# Запрос позиции и размера дочернего виджета
proc gtk_grid_query_child*(grid: GtkGrid, child: GtkWidget, column: ptr gint, row: ptr gint, width: ptr gint, height: ptr gint) {.importc, cdecl.}



# ============================================================================
# BUTTON
# ============================================================================

proc gtk_button_new*(): GtkButton {.importc, cdecl.}
proc gtk_button_new_with_label*(label: cstring): GtkButton {.importc, cdecl.}
proc gtk_button_new_with_mnemonic*(label: cstring): GtkButton {.importc, cdecl.}
# создание кнопки с иконкой по имени иконки
proc gtk_button_new_from_icon_name*(icon_name: cstring): GtkButton {.importc, cdecl.}
proc gtk_button_set_label*(button: GtkButton, label: cstring) {.importc, cdecl.}
proc gtk_button_get_label*(button: GtkButton): cstring {.importc, cdecl.}
proc gtk_button_set_use_underline*(button: GtkButton, useUnderline: gboolean) {.importc, cdecl.}
proc gtk_button_get_use_underline*(button: GtkButton): gboolean {.importc, cdecl.}
proc gtk_button_set_child*(button: GtkButton, child: GtkWidget) {.importc, cdecl.}
proc gtk_button_get_child*(button: GtkButton): GtkWidget {.importc, cdecl.}
proc gtk_button_set_has_frame*(button: GtkButton, hasFrame: gboolean) {.importc, cdecl.}
proc gtk_button_get_has_frame*(button: GtkButton): gboolean {.importc, cdecl.}
proc gtk_button_set_icon_name*(button: GtkButton, iconName: cstring) {.importc, cdecl.}
proc gtk_button_get_icon_name*(button: GtkButton): cstring {.importc, cdecl.}
# Управление возможностью сжатия кнопки меньше естественного размера
proc gtk_button_set_can_shrink*(button: GtkButton, can_shrink: gboolean) {.importc, cdecl.}
proc gtk_button_get_can_shrink*(button: GtkButton): gboolean {.importc, cdecl.}
# GtkButton реализует интерфейс GtkActionable — управление именем и целью
# действия происходит через gtk_actionable_set_action_name/get_action_name/
# set_action_target_value/get_action_target_value (раздел ACTIONS выше),
# применимо к любому Actionable-виджету, включая GtkButton.
proc gtk_actionable_set_detailed_action_name*(actionable: GtkWidget, detailedActionName: cstring) {.importc, cdecl.}



# ============================================================================
# TOGGLE BUTTON
# ============================================================================

proc gtk_toggle_button_new*(): GtkToggleButton {.importc, cdecl.}
proc gtk_toggle_button_new_with_label*(label: cstring): GtkToggleButton {.importc, cdecl.}
proc gtk_toggle_button_new_with_mnemonic*(label: cstring): GtkToggleButton {.importc, cdecl.}
proc gtk_toggle_button_set_active*(toggleButton: GtkToggleButton, isActive: gboolean) {.importc, cdecl.}
proc gtk_toggle_button_get_active*(toggleButton: GtkToggleButton): gboolean {.importc, cdecl.}
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_toggle_button_toggled*(toggleButton: GtkToggleButton) {.importc, cdecl.}
# Группирование радиокнопок: позволяет создавать радиокнопки.
# Когда несколько toggle-кнопок в одной группе, только одна может быть активна одновременно.
# Передача nil удаляет кнопку из группы.
proc gtk_toggle_button_set_group*(toggle_button: GtkToggleButton, group: GtkToggleButton) {.importc, cdecl.}



# ============================================================================
# CHECK BUTTON
# ============================================================================
# В GTK4 API был переработан — теперь GtkCheckButton используется
# и для обычных чекбоксов, и для радиокнопок через группирование.
proc gtk_check_button_new*(): GtkCheckButton {.importc, cdecl.}
proc gtk_check_button_new_with_label*(label: cstring): GtkCheckButton {.importc, cdecl.}
proc gtk_check_button_new_with_mnemonic*(label: cstring): GtkCheckButton {.importc, cdecl.}
proc gtk_check_button_set_active*(checkButton: GtkCheckButton, setting: gboolean) {.importc, cdecl.}
proc gtk_check_button_get_active*(checkButton: GtkCheckButton): gboolean {.importc, cdecl.}
proc gtk_check_button_set_inconsistent*(checkButton: GtkCheckButton, inconsistent: gboolean) {.importc, cdecl.}
proc gtk_check_button_get_inconsistent*(checkButton: GtkCheckButton): gboolean {.importc, cdecl.}
# Группирование (для радиокнопок)
proc gtk_check_button_set_group*(check_button: GtkCheckButton, group: GtkCheckButton) {.importc, cdecl.}
# Управление меткой и дочерним виджетом
proc gtk_check_button_set_label*(check_button: GtkCheckButton, label: cstring) {.importc, cdecl.}
proc gtk_check_button_get_label*(check_button: GtkCheckButton): cstring {.importc, cdecl.}
proc gtk_check_button_set_use_underline*(check_button: GtkCheckButton, use_underline: gboolean) {.importc, cdecl.}
proc gtk_check_button_get_use_underline*(check_button: GtkCheckButton): gboolean {.importc, cdecl.}
proc gtk_check_button_set_child*(check_button: GtkCheckButton, child: GtkWidget) {.importc, cdecl.}
proc gtk_check_button_get_child*(check_button: GtkCheckButton): GtkWidget {.importc, cdecl.}



# ============================================================================
# SWITCH
# ============================================================================
# active — немедленно переключает визуальное состояние;
# state — позволяет отложить изменение состояния,
# например, если нужно показать диалог подтверждения
# или выполнить асинхронную операцию перед фактическим переключением
proc gtk_switch_new*(): GtkSwitch {.importc, cdecl.}
proc gtk_switch_set_active*(sw: GtkSwitch, isActive: gboolean) {.importc, cdecl.}
proc gtk_switch_get_active*(sw: GtkSwitch): gboolean {.importc, cdecl.}
proc gtk_switch_set_state*(sw: GtkSwitch, state: gboolean) {.importc, cdecl.}
proc gtk_switch_get_state*(sw: GtkSwitch): gboolean {.importc, cdecl.}




# ============================================================================
# LABEL
# ============================================================================
proc gtk_label_new*(str: cstring): GtkLabel {.importc, cdecl.}
proc gtk_label_new_with_mnemonic*(str: cstring): GtkLabel {.importc, cdecl.}
proc gtk_label_set_text*(label: GtkLabel, str: cstring) {.importc, cdecl.}
proc gtk_label_get_text*(label: GtkLabel): cstring {.importc, cdecl.}
proc gtk_label_set_markup*(label: GtkLabel, str: cstring) {.importc, cdecl.}
proc gtk_label_set_use_markup*(label: GtkLabel, setting: gboolean) {.importc, cdecl.}
proc gtk_label_get_use_markup*(label: GtkLabel): gboolean {.importc, cdecl.}
proc gtk_label_set_use_underline*(label: GtkLabel, setting: gboolean) {.importc, cdecl.}
proc gtk_label_get_use_underline*(label: GtkLabel): gboolean {.importc, cdecl.}
proc gtk_label_set_justify*(label: GtkLabel, jtype: GtkJustification) {.importc, cdecl.}
proc gtk_label_get_justify*(label: GtkLabel): GtkJustification {.importc, cdecl.}
proc gtk_label_set_wrap*(label: GtkLabel, wrap: gboolean) {.importc, cdecl.}
proc gtk_label_get_wrap*(label: GtkLabel): gboolean {.importc, cdecl.}
proc gtk_label_set_wrap_mode*(label: GtkLabel, wrapMode: PangoWrapMode) {.importc, cdecl.}
proc gtk_label_get_wrap_mode*(label: GtkLabel): PangoWrapMode {.importc, cdecl.}
proc gtk_label_set_selectable*(label: GtkLabel, setting: gboolean) {.importc, cdecl.}
proc gtk_label_get_selectable*(label: GtkLabel): gboolean {.importc, cdecl.}
proc gtk_label_set_width_chars*(label: GtkLabel, nChars: gint) {.importc, cdecl.}
proc gtk_label_get_width_chars*(label: GtkLabel): gint {.importc, cdecl.}
proc gtk_label_set_max_width_chars*(label: GtkLabel, nChars: gint) {.importc, cdecl.}
proc gtk_label_get_max_width_chars*(label: GtkLabel): gint {.importc, cdecl.}
proc gtk_label_set_ellipsize*(label: GtkLabel, mode: PangoEllipsizeMode) {.importc, cdecl.}
proc gtk_label_get_ellipsize*(label: GtkLabel): PangoEllipsizeMode {.importc, cdecl.}

# Выделение текста
proc gtk_label_select_region*(label: GtkLabel, start_offset: gint, end_offset: gint) {.importc, cdecl.}
proc gtk_label_get_selection_bounds*(label: GtkLabel, start: ptr gint, `end`: ptr gint): gboolean {.importc, cdecl.}

# Атрибуты (Pango)
proc gtk_label_set_attributes*(label: GtkLabel, attrs: PangoAttrList) {.importc, cdecl.}
proc gtk_label_get_attributes*(label: GtkLabel): PangoAttrList {.importc, cdecl.}

# Виджет-мнемоник
proc gtk_label_set_mnemonic_widget*(label: GtkLabel, widget: GtkWidget) {.importc, cdecl.}
proc gtk_label_get_mnemonic_widget*(label: GtkLabel): GtkWidget {.importc, cdecl.}

# Дополнительные свойства текста
proc gtk_label_set_single_line_mode*(label: GtkLabel, single_line_mode: gboolean) {.importc, cdecl.}
proc gtk_label_get_single_line_mode*(label: GtkLabel): gboolean {.importc, cdecl.}
proc gtk_label_set_lines*(label: GtkLabel, lines: gint) {.importc, cdecl.}
proc gtk_label_get_lines*(label: GtkLabel): gint {.importc, cdecl.}

# XAlign и YAlign
proc gtk_label_set_xalign*(label: GtkLabel, xalign: cfloat) {.importc, cdecl.}
proc gtk_label_get_xalign*(label: GtkLabel): cfloat {.importc, cdecl.}
proc gtk_label_set_yalign*(label: GtkLabel, yalign: cfloat) {.importc, cdecl.}
proc gtk_label_get_yalign*(label: GtkLabel): cfloat {.importc, cdecl.}

# Extra menu (контекстное меню)
proc gtk_label_set_extra_menu*(label: GtkLabel, model: GMenuModel) {.importc, cdecl.}
proc gtk_label_get_extra_menu*(label: GtkLabel): GMenuModel {.importc, cdecl.}

# Естественное заполнение (natural wrap mode)
proc gtk_label_set_natural_wrap_mode*(label: GtkLabel, wrap_mode: GtkNaturalWrapMode) {.importc, cdecl.}
proc gtk_label_get_natural_wrap_mode*(label: GtkLabel): GtkNaturalWrapMode {.importc, cdecl.}

# Tabs (позиции табуляции)
proc gtk_label_set_tabs*(label: GtkLabel, tabs: PangoTabArray) {.importc, cdecl.}
proc gtk_label_get_tabs*(label: GtkLabel): PangoTabArray {.importc, cdecl.}

# Получение текущей URI (если кликнут на ссылку)
proc gtk_label_get_current_uri*(label: GtkLabel): cstring {.importc, cdecl.}

# Markup с мнемоникой
proc gtk_label_set_markup_with_mnemonic*(label: GtkLabel, str: cstring) {.importc, cdecl.}

# Получение layout (Pango)
proc gtk_label_get_layout*(label: GtkLabel): PangoLayout {.importc, cdecl.}
proc gtk_label_get_layout_offsets*(label: GtkLabel, x: ptr gint, y: ptr gint) {.importc, cdecl.}





# ============================================================================
# ENTRY
# ============================================================================
proc gtk_entry_new*(): GtkEntry {.importc, cdecl.}
proc gtk_entry_new_with_buffer*(buffer: GtkEntryBuffer): GtkEntry {.importc, cdecl.}
# Deprecated in GTK 4. Use gtk_editable_get/set_text instead
# proc gtk_entry_set_text*(entry: GtkEntry, text: cstring) {.importc, cdecl.}
# proc gtk_entry_get_text*(entry: GtkEntry): cstring {.importc, cdecl.}
proc gtk_entry_set_placeholder_text*(entry: GtkEntry, text: cstring) {.importc, cdecl.}
proc gtk_entry_get_placeholder_text*(entry: GtkEntry): cstring {.importc, cdecl.}
proc gtk_entry_set_visibility*(entry: GtkEntry, visible: gboolean) {.importc, cdecl.}
proc gtk_entry_get_visibility*(entry: GtkEntry): gboolean {.importc, cdecl.}
proc gtk_entry_set_max_length*(entry: GtkEntry, max: gint) {.importc, cdecl.}
proc gtk_entry_get_max_length*(entry: GtkEntry): gint {.importc, cdecl.}
proc gtk_entry_set_has_frame*(entry: GtkEntry, setting: gboolean) {.importc, cdecl.}
proc gtk_entry_get_has_frame*(entry: GtkEntry): gboolean {.importc, cdecl.}
proc gtk_entry_set_alignment*(entry: GtkEntry, xalign: gfloat) {.importc, cdecl.}
proc gtk_entry_get_alignment*(entry: GtkEntry): gfloat {.importc, cdecl.}

# Буфер текста
proc gtk_entry_set_buffer*(entry: GtkEntry, buffer: GtkEntryBuffer) {.importc, cdecl.}
proc gtk_entry_get_buffer*(entry: GtkEntry): GtkEntryBuffer {.importc, cdecl.}

# Невидимый символ для паролей
proc gtk_entry_set_invisible_char*(entry: GtkEntry, ch: gunichar) {.importc, cdecl.}
proc gtk_entry_get_invisible_char*(entry: GtkEntry): gunichar {.importc, cdecl.}
proc gtk_entry_unset_invisible_char*(entry: GtkEntry) {.importc, cdecl.}

# Активация
proc gtk_entry_set_activates_default*(entry: GtkEntry, setting: gboolean) {.importc, cdecl.}
proc gtk_entry_get_activates_default*(entry: GtkEntry): gboolean {.importc, cdecl.}

# Ширина в символах определяется интерфейсом GtkEditable, который GtkEntry
# реализует — см. gtk_editable_get/set_width_chars и get/set_max_width_chars
# в разделе GtkEditable interface ниже.

# Атрибуты (Pango)
proc gtk_entry_set_attributes*(entry: GtkEntry, attrs: PangoAttrList) {.importc, cdecl.}
proc gtk_entry_get_attributes*(entry: GtkEntry): PangoAttrList {.importc, cdecl.}

# Tabs (позиции табуляции)
proc gtk_entry_set_tabs*(entry: GtkEntry, tabs: PangoTabArray) {.importc, cdecl.}
proc gtk_entry_get_tabs*(entry: GtkEntry): PangoTabArray {.importc, cdecl.}

# Прогресс (progress bar в entry)
proc gtk_entry_set_progress_fraction*(entry: GtkEntry, fraction: gdouble) {.importc, cdecl.}
proc gtk_entry_get_progress_fraction*(entry: GtkEntry): gdouble {.importc, cdecl.}
proc gtk_entry_set_progress_pulse_step*(entry: GtkEntry, fraction: gdouble) {.importc, cdecl.}
proc gtk_entry_get_progress_pulse_step*(entry: GtkEntry): gdouble {.importc, cdecl.}
proc gtk_entry_progress_pulse*(entry: GtkEntry) {.importc, cdecl.}

# Completion (автодополнение)
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_entry_set_completion*(entry: GtkEntry, completion: GtkEntryCompletion) {.importc, cdecl.}
  proc gtk_entry_get_completion*(entry: GtkEntry): GtkEntryCompletion {.importc, cdecl.}

# Позиция курсора
proc gtk_entry_get_text_length*(entry: GtkEntry): guint16 {.importc, cdecl.}

# Иконки
proc gtk_entry_set_icon_from_icon_name*(entry: GtkEntry, icon_pos: GtkEntryIconPosition, icon_name: cstring) {.importc, cdecl.}
proc gtk_entry_set_icon_from_gicon*(entry: GtkEntry, icon_pos: GtkEntryIconPosition, icon: GIcon) {.importc, cdecl.}
proc gtk_entry_set_icon_from_paintable*(entry: GtkEntry, icon_pos: GtkEntryIconPosition, paintable: GdkPaintable) {.importc, cdecl.}
proc gtk_entry_get_icon_storage_type*(entry: GtkEntry, icon_pos: GtkEntryIconPosition): GtkImageType {.importc, cdecl.}
proc gtk_entry_get_icon_name*(entry: GtkEntry, icon_pos: GtkEntryIconPosition): cstring {.importc, cdecl.}
proc gtk_entry_get_icon_gicon*(entry: GtkEntry, icon_pos: GtkEntryIconPosition): GIcon {.importc, cdecl.}
proc gtk_entry_get_icon_paintable*(entry: GtkEntry, icon_pos: GtkEntryIconPosition): GdkPaintable {.importc, cdecl.}
proc gtk_entry_set_icon_activatable*(entry: GtkEntry, icon_pos: GtkEntryIconPosition, activatable: gboolean) {.importc, cdecl.}
proc gtk_entry_get_icon_activatable*(entry: GtkEntry, icon_pos: GtkEntryIconPosition): gboolean {.importc, cdecl.}
proc gtk_entry_set_icon_sensitive*(entry: GtkEntry, icon_pos: GtkEntryIconPosition, sensitive: gboolean) {.importc, cdecl.}
proc gtk_entry_get_icon_sensitive*(entry: GtkEntry, icon_pos: GtkEntryIconPosition): gboolean {.importc, cdecl.}
proc gtk_entry_set_icon_tooltip_text*(entry: GtkEntry, icon_pos: GtkEntryIconPosition, tooltip: cstring) {.importc, cdecl.}
proc gtk_entry_get_icon_tooltip_text*(entry: GtkEntry, icon_pos: GtkEntryIconPosition): cstring {.importc, cdecl.}
proc gtk_entry_set_icon_tooltip_markup*(entry: GtkEntry, icon_pos: GtkEntryIconPosition, tooltip: cstring) {.importc, cdecl.}
proc gtk_entry_get_icon_tooltip_markup*(entry: GtkEntry, icon_pos: GtkEntryIconPosition): cstring {.importc, cdecl.}
proc gtk_entry_get_icon_at_pos*(entry: GtkEntry, x: gint, y: gint): gint {.importc, cdecl.}

# Input purpose и hints
proc gtk_entry_set_input_purpose*(entry: GtkEntry, purpose: GtkInputPurpose) {.importc, cdecl.}
proc gtk_entry_get_input_purpose*(entry: GtkEntry): GtkInputPurpose {.importc, cdecl.}
proc gtk_entry_set_input_hints*(entry: GtkEntry, hints: GtkInputHints) {.importc, cdecl.}
proc gtk_entry_get_input_hints*(entry: GtkEntry): GtkInputHints {.importc, cdecl.}

# Дополнительное меню
proc gtk_entry_set_extra_menu*(entry: GtkEntry, model: GMenuModel) {.importc, cdecl.}
proc gtk_entry_get_extra_menu*(entry: GtkEntry): GMenuModel {.importc, cdecl.}

# Сброс IM контекста
proc gtk_entry_reset_im_context*(entry: GtkEntry) {.importc, cdecl.}

# Получение текущего emoji chooser
proc gtk_entry_get_current_icon_drag_source*(entry: GtkEntry): gint {.importc, cdecl.}

# Grab focus без выделения
proc gtk_entry_grab_focus_without_selecting*(entry: GtkEntry): gboolean {.importc, cdecl.}




# ============================================================================
# PASSWORD ENTRY
# ============================================================================

proc gtk_password_entry_new*(): GtkPasswordEntry {.importc, cdecl.}
proc gtk_password_entry_set_show_peek_icon*(entry: GtkPasswordEntry, showPeekIcon: gboolean) {.importc, cdecl.}
proc gtk_password_entry_get_show_peek_icon*(entry: GtkPasswordEntry): gboolean {.importc, cdecl.}
# Дополнительное меню
proc gtk_password_entry_set_extra_menu*(entry: GtkPasswordEntry, model: GMenuModel) {.importc, cdecl.}
proc gtk_password_entry_get_extra_menu*(entry: GtkPasswordEntry): GMenuModel {.importc, cdecl.}




# ============================================================================
# SEARCH ENTRY
# ============================================================================

proc gtk_search_entry_new*(): GtkSearchEntry {.importc, cdecl.}

# Placeholder text
proc gtk_search_entry_set_placeholder_text*(entry: GtkSearchEntry, text: cstring) {.importc, cdecl.}
proc gtk_search_entry_get_placeholder_text*(entry: GtkSearchEntry): cstring {.importc, cdecl.}

# Задержка поиска (search delay)
proc gtk_search_entry_set_search_delay*(entry: GtkSearchEntry, delay: guint) {.importc, cdecl.}
proc gtk_search_entry_get_search_delay*(entry: GtkSearchEntry): guint {.importc, cdecl.}

# Клавиша захвата фокуса
proc gtk_search_entry_set_key_capture_widget*(entry: GtkSearchEntry, widget: GtkWidget) {.importc, cdecl.}
proc gtk_search_entry_get_key_capture_widget*(entry: GtkSearchEntry): GtkWidget {.importc, cdecl.}

# Input purpose и hints
proc gtk_search_entry_set_input_purpose*(entry: GtkSearchEntry, purpose: GtkInputPurpose) {.importc, cdecl.}
proc gtk_search_entry_get_input_purpose*(entry: GtkSearchEntry): GtkInputPurpose {.importc, cdecl.}
proc gtk_search_entry_set_input_hints*(entry: GtkSearchEntry, hints: GtkInputHints) {.importc, cdecl.}
proc gtk_search_entry_get_input_hints*(entry: GtkSearchEntry): GtkInputHints {.importc, cdecl.}




# ============================================================================
# TEXT VIEW
# ============================================================================
proc gtk_text_view_new*(): GtkTextView {.importc, cdecl.}
proc gtk_text_view_new_with_buffer*(buffer: GtkTextBuffer): GtkTextView {.importc, cdecl.}
proc gtk_text_view_get_buffer*(textView: GtkTextView): GtkTextBuffer {.importc, cdecl.}
proc gtk_text_view_set_buffer*(textView: GtkTextView, buffer: GtkTextBuffer) {.importc, cdecl.}
proc gtk_text_view_set_editable*(textView: GtkTextView, setting: gboolean) {.importc, cdecl.}
proc gtk_text_view_get_editable*(textView: GtkTextView): gboolean {.importc, cdecl.}
proc gtk_text_view_set_wrap_mode*(textView: GtkTextView, wrap_mode: PangoWrapMode) {.importc, cdecl.}
proc gtk_text_view_get_wrap_mode*(textView: GtkTextView): PangoWrapMode {.importc, cdecl.}
proc gtk_text_view_set_cursor_visible*(textView: GtkTextView, setting: gboolean) {.importc, cdecl.}
proc gtk_text_view_get_cursor_visible*(textView: GtkTextView): gboolean {.importc, cdecl.}
proc gtk_text_view_set_monospace*(textView: GtkTextView, monospace: gboolean) {.importc, cdecl.}
proc gtk_text_view_get_monospace*(textView: GtkTextView): gboolean {.importc, cdecl.}

# Отступы и выравнивание
proc gtk_text_view_set_pixels_above_lines*(text_view: GtkTextView, pixels_above_lines: gint) {.importc, cdecl.}
proc gtk_text_view_get_pixels_above_lines*(text_view: GtkTextView): gint {.importc, cdecl.}
proc gtk_text_view_set_pixels_below_lines*(text_view: GtkTextView, pixels_below_lines: gint) {.importc, cdecl.}
proc gtk_text_view_get_pixels_below_lines*(text_view: GtkTextView): gint {.importc, cdecl.}
proc gtk_text_view_set_pixels_inside_wrap*(text_view: GtkTextView, pixels_inside_wrap: gint) {.importc, cdecl.}
proc gtk_text_view_get_pixels_inside_wrap*(text_view: GtkTextView): gint {.importc, cdecl.}
proc gtk_text_view_set_justification*(text_view: GtkTextView, justification: GtkJustification) {.importc, cdecl.}
proc gtk_text_view_get_justification*(text_view: GtkTextView): GtkJustification {.importc, cdecl.}
proc gtk_text_view_set_left_margin*(text_view: GtkTextView, left_margin: gint) {.importc, cdecl.}
proc gtk_text_view_get_left_margin*(text_view: GtkTextView): gint {.importc, cdecl.}
proc gtk_text_view_set_right_margin*(text_view: GtkTextView, right_margin: gint) {.importc, cdecl.}
proc gtk_text_view_get_right_margin*(text_view: GtkTextView): gint {.importc, cdecl.}
proc gtk_text_view_set_top_margin*(text_view: GtkTextView, top_margin: gint) {.importc, cdecl.}
proc gtk_text_view_get_top_margin*(text_view: GtkTextView): gint {.importc, cdecl.}
proc gtk_text_view_set_bottom_margin*(text_view: GtkTextView, bottom_margin: gint) {.importc, cdecl.}
proc gtk_text_view_get_bottom_margin*(text_view: GtkTextView): gint {.importc, cdecl.}
proc gtk_text_view_set_indent*(text_view: GtkTextView, indent: gint) {.importc, cdecl.}
proc gtk_text_view_get_indent*(text_view: GtkTextView): gint {.importc, cdecl.}

# Tabs
proc gtk_text_view_set_tabs*(text_view: GtkTextView, tabs: PangoTabArray) {.importc, cdecl.}
proc gtk_text_view_get_tabs*(text_view: GtkTextView): PangoTabArray {.importc, cdecl.}

# Accepts tab
proc gtk_text_view_set_accepts_tab*(text_view: GtkTextView, accepts_tab: gboolean) {.importc, cdecl.}
proc gtk_text_view_get_accepts_tab*(text_view: GtkTextView): gboolean {.importc, cdecl.}

# Overwrite mode
proc gtk_text_view_set_overwrite*(text_view: GtkTextView, overwrite: gboolean) {.importc, cdecl.}
proc gtk_text_view_get_overwrite*(text_view: GtkTextView): gboolean {.importc, cdecl.}

# Input purpose и hints
proc gtk_text_view_set_input_purpose*(text_view: GtkTextView, purpose: GtkInputPurpose) {.importc, cdecl.}
proc gtk_text_view_get_input_purpose*(text_view: GtkTextView): GtkInputPurpose {.importc, cdecl.}
proc gtk_text_view_set_input_hints*(text_view: GtkTextView, hints: GtkInputHints) {.importc, cdecl.}
proc gtk_text_view_get_input_hints*(text_view: GtkTextView): GtkInputHints {.importc, cdecl.}

# Прокрутка к маркеру/итератору
proc gtk_text_view_scroll_to_mark*(text_view: GtkTextView, mark: GtkTextMark, 
                                   within_margin: gdouble, use_align: gboolean,
                                   xalign: gdouble, yalign: gdouble) {.importc, cdecl.}
proc gtk_text_view_scroll_to_iter*(text_view: GtkTextView, iter: ptr GtkTextIter,
                                   within_margin: gdouble, use_align: gboolean,
                                   xalign: gdouble, yalign: gdouble): gboolean {.importc, cdecl.}
proc gtk_text_view_scroll_mark_onscreen*(text_view: GtkTextView, mark: GtkTextMark) {.importc, cdecl.}

# Перемещение маркера на экран
proc gtk_text_view_move_mark_onscreen*(text_view: GtkTextView, mark: GtkTextMark): gboolean {.importc, cdecl.}

# Видимость области
proc gtk_text_view_get_visible_rect*(text_view: GtkTextView, visible_rect: ptr GdkRectangle) {.importc, cdecl.}

# Преобразование координат
proc gtk_text_view_get_iter_location*(text_view: GtkTextView, iter: ptr GtkTextIter, 
                                      location: ptr GdkRectangle) {.importc, cdecl.}
proc gtk_text_view_get_iter_at_location*(text_view: GtkTextView, iter: ptr GtkTextIter,
                                         x: gint, y: gint): gboolean {.importc, cdecl.}
proc gtk_text_view_get_iter_at_position*(text_view: GtkTextView, iter: ptr GtkTextIter,
                                         trailing: ptr gint, x: gint, y: gint): gboolean {.importc, cdecl.}
proc gtk_text_view_get_line_at_y*(text_view: GtkTextView, target_iter: ptr GtkTextIter,
                                  y: gint, line_top: ptr gint) {.importc, cdecl.}
proc gtk_text_view_get_line_yrange*(text_view: GtkTextView, iter: ptr GtkTextIter,
                                    y: ptr gint, height: ptr gint) {.importc, cdecl.}
proc gtk_text_view_buffer_to_window_coords*(text_view: GtkTextView, win: GtkTextWindowType,
                                            buffer_x: gint, buffer_y: gint,
                                            window_x: ptr gint, window_y: ptr gint) {.importc, cdecl.}
proc gtk_text_view_window_to_buffer_coords*(text_view: GtkTextView, win: GtkTextWindowType,
                                            window_x: gint, window_y: gint,
                                            buffer_x: ptr gint, buffer_y: ptr gint) {.importc, cdecl.}

# Gutter (боковые области)
proc gtk_text_view_set_gutter*(text_view: GtkTextView, win: GtkTextWindowType, widget: GtkWidget) {.importc, cdecl.}
proc gtk_text_view_get_gutter*(text_view: GtkTextView, win: GtkTextWindowType): GtkWidget {.importc, cdecl.}

# Дополнительное меню
proc gtk_text_view_set_extra_menu*(text_view: GtkTextView, model: GMenuModel) {.importc, cdecl.}
proc gtk_text_view_get_extra_menu*(text_view: GtkTextView): GMenuModel {.importc, cdecl.}

# Добавление дочерних виджетов
proc gtk_text_view_add_child_at_anchor*(text_view: GtkTextView, child: GtkWidget, 
                                        anchor: GtkTextChildAnchor) {.importc, cdecl.}
proc gtk_text_view_add_overlay*(text_view: GtkTextView, child: GtkWidget, xpos: gint, ypos: gint) {.importc, cdecl.}
proc gtk_text_view_move_overlay*(text_view: GtkTextView, child: GtkWidget, xpos: gint, ypos: gint) {.importc, cdecl.}
proc gtk_text_view_remove*(text_view: GtkTextView, child: GtkWidget) {.importc, cdecl.}

# IM контекст
proc gtk_text_view_reset_im_context*(text_view: GtkTextView) {.importc, cdecl.}

# RTL (right-to-left) контекст меню
proc gtk_text_view_get_rtl_context*(text_view: GtkTextView): PangoContext {.importc, cdecl.}

# LTR (left-to-right) контекст меню  
proc gtk_text_view_get_ltr_context*(text_view: GtkTextView): PangoContext {.importc, cdecl.}

# Выделение текста в GtkTextView управляется через жесты/контроллеры ввода
# (GtkGestureDrag и т.п.), а не через отдельную процедуру запуска выделения.

# Размещение курсора на экране
proc gtk_text_view_place_cursor_onscreen*(text_view: GtkTextView): gboolean {.importc, cdecl.}

# Позиции курсора (strong и weak для bidirectional text)
proc gtk_text_view_get_cursor_locations*(text_view: GtkTextView, iter: ptr GtkTextIter, 
                                         strong: ptr GdkRectangle, weak: ptr GdkRectangle) {.importc, cdecl.}

# Навигация по display lines (визуальным строкам с учетом переноса)
proc gtk_text_view_forward_display_line*(text_view: GtkTextView, iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_view_backward_display_line*(text_view: GtkTextView, iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_view_forward_display_line_end*(text_view: GtkTextView, iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_view_backward_display_line_start*(text_view: GtkTextView, iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_view_starts_display_line*(text_view: GtkTextView, iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_view_move_visually*(text_view: GtkTextView, iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}

# Input method context
proc gtk_text_view_im_context_filter_keypress*(text_view: GtkTextView, event: GdkEvent): gboolean {.importc, cdecl.}




# ============================================================================
# TEXT BUFFER
# ============================================================================
proc gtk_text_buffer_new*(table: GtkTextTagTable): GtkTextBuffer {.importc, cdecl.}
proc gtk_text_buffer_set_text*(buffer: GtkTextBuffer, text: cstring, len: gint) {.importc, cdecl.}
proc gtk_text_buffer_get_text*(buffer: GtkTextBuffer, start: ptr GtkTextIter, `end`: ptr GtkTextIter, include_hidden_chars: gboolean): cstring {.importc, cdecl.}
proc gtk_text_buffer_get_slice*(buffer: GtkTextBuffer, start: ptr GtkTextIter, `end`: ptr GtkTextIter, include_hidden_chars: gboolean): cstring {.importc, cdecl.}
proc gtk_text_buffer_insert*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, text: cstring, len: gint) {.importc, cdecl.}
proc gtk_text_buffer_insert_at_cursor*(buffer: GtkTextBuffer, text: cstring, len: gint) {.importc, cdecl.}
proc gtk_text_buffer_insert_range*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, start: ptr GtkTextIter, `end`: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_buffer_insert_range_interactive*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, start: ptr GtkTextIter, `end`: ptr GtkTextIter, default_editable: gboolean): gboolean {.importc, cdecl.}
proc gtk_text_buffer_insert_interactive*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, text: cstring, len: gint, default_editable: gboolean): gboolean {.importc, cdecl.}
proc gtk_text_buffer_insert_interactive_at_cursor*(buffer: GtkTextBuffer, text: cstring, len: gint, default_editable: gboolean): gboolean {.importc, cdecl.}
proc gtk_text_buffer_delete*(buffer: GtkTextBuffer, start: ptr GtkTextIter, `end`: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_buffer_delete_interactive*(buffer: GtkTextBuffer, start_iter: ptr GtkTextIter, end_iter: ptr GtkTextIter, default_editable: gboolean): gboolean {.importc, cdecl.}
proc gtk_text_buffer_backspace*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, interactive: gboolean, default_editable: gboolean): gboolean {.importc, cdecl.}
proc gtk_text_buffer_get_char_count*(buffer: GtkTextBuffer): gint {.importc, cdecl.}
proc gtk_text_buffer_get_line_count*(buffer: GtkTextBuffer): gint {.importc, cdecl.}

# Итераторы
proc gtk_text_buffer_get_start_iter*(buffer: GtkTextBuffer, iter: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_buffer_get_end_iter*(buffer: GtkTextBuffer, iter: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_buffer_get_iter_at_line*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, line_number: gint): gboolean {.importc, cdecl, discardable.}
proc gtk_text_buffer_get_iter_at_offset*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, char_offset: gint) {.importc, cdecl.}
proc gtk_text_buffer_get_iter_at_line_offset*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, line_number: gint, char_offset: gint): gboolean {.importc, cdecl, discardable.}
proc gtk_text_buffer_get_iter_at_line_index*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, line_number: gint, byte_index: gint): gboolean {.importc, cdecl, discardable.}
proc gtk_text_buffer_get_iter_at_mark*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, mark: GtkTextMark) {.importc, cdecl.}
proc gtk_text_buffer_get_iter_at_child_anchor*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, anchor: GtkTextChildAnchor) {.importc, cdecl.}
proc gtk_text_buffer_get_bounds*(buffer: GtkTextBuffer, start: ptr GtkTextIter, `end`: ptr GtkTextIter) {.importc, cdecl.}

# Маркеры (marks)
proc gtk_text_buffer_create_mark*(buffer: GtkTextBuffer, mark_name: cstring, where: ptr GtkTextIter, left_gravity: gboolean): GtkTextMark {.importc, cdecl.}
proc gtk_text_buffer_add_mark*(buffer: GtkTextBuffer, mark: GtkTextMark, where: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_buffer_move_mark*(buffer: GtkTextBuffer, mark: GtkTextMark, where: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_buffer_move_mark_by_name*(buffer: GtkTextBuffer, name: cstring, where: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_buffer_delete_mark*(buffer: GtkTextBuffer, mark: GtkTextMark) {.importc, cdecl.}
proc gtk_text_buffer_delete_mark_by_name*(buffer: GtkTextBuffer, name: cstring) {.importc, cdecl.}
proc gtk_text_buffer_get_mark*(buffer: GtkTextBuffer, name: cstring): GtkTextMark {.importc, cdecl.}
proc gtk_text_buffer_get_insert*(buffer: GtkTextBuffer): GtkTextMark {.importc, cdecl.}
proc gtk_text_buffer_get_selection_bound*(buffer: GtkTextBuffer): GtkTextMark {.importc, cdecl.}
proc gtk_text_buffer_place_cursor*(buffer: GtkTextBuffer, where: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_buffer_select_range*(buffer: GtkTextBuffer, ins: ptr GtkTextIter, bound: ptr GtkTextIter) {.importc, cdecl.}

# Выделение
proc gtk_text_buffer_get_selection_bounds*(buffer: GtkTextBuffer, start: ptr GtkTextIter, `end`: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_buffer_get_has_selection*(buffer: GtkTextBuffer): gboolean {.importc, cdecl.}
proc gtk_text_buffer_delete_selection*(buffer: GtkTextBuffer, interactive: gboolean, default_editable: gboolean): gboolean {.importc, cdecl.}

# Теги
proc gtk_text_buffer_apply_tag*(buffer: GtkTextBuffer, tag: GtkTextTag, start: ptr GtkTextIter, `end`: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_buffer_remove_tag*(buffer: GtkTextBuffer, tag: GtkTextTag, start: ptr GtkTextIter, `end`: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_buffer_apply_tag_by_name*(buffer: GtkTextBuffer, name: cstring, start: ptr GtkTextIter, `end`: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_buffer_remove_tag_by_name*(buffer: GtkTextBuffer, name: cstring, start: ptr GtkTextIter, `end`: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_buffer_remove_all_tags*(buffer: GtkTextBuffer, start: ptr GtkTextIter, `end`: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_buffer_get_tag_table*(buffer: GtkTextBuffer): GtkTextTagTable {.importc, cdecl.}

# Якоря для дочерних виджетов
proc gtk_text_buffer_create_child_anchor*(buffer: GtkTextBuffer, iter: ptr GtkTextIter): GtkTextChildAnchor {.importc, cdecl.}

# Вставка изображений и виджетов (через markup)
proc gtk_text_buffer_insert_markup*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, markup: cstring, len: gint) {.importc, cdecl.}
proc gtk_text_buffer_insert_paintable*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, paintable: GdkPaintable) {.importc, cdecl.}

# Clipboard
proc gtk_text_buffer_cut_clipboard*(buffer: GtkTextBuffer, clipboard: GdkClipboard, default_editable: gboolean) {.importc, cdecl.}
proc gtk_text_buffer_copy_clipboard*(buffer: GtkTextBuffer, clipboard: GdkClipboard) {.importc, cdecl.}
proc gtk_text_buffer_paste_clipboard*(buffer: GtkTextBuffer, clipboard: GdkClipboard, override_location: ptr GtkTextIter, default_editable: gboolean) {.importc, cdecl.}

# Изменения (modified flag)
proc gtk_text_buffer_set_modified*(buffer: GtkTextBuffer, setting: gboolean) {.importc, cdecl.}
proc gtk_text_buffer_get_modified*(buffer: GtkTextBuffer): gboolean {.importc, cdecl.}

# Undo/Redo
proc gtk_text_buffer_set_enable_undo*(buffer: GtkTextBuffer, enable_undo: gboolean) {.importc, cdecl.}
proc gtk_text_buffer_get_enable_undo*(buffer: GtkTextBuffer): gboolean {.importc, cdecl.}
proc gtk_text_buffer_get_can_undo*(buffer: GtkTextBuffer): gboolean {.importc, cdecl.}
proc gtk_text_buffer_get_can_redo*(buffer: GtkTextBuffer): gboolean {.importc, cdecl.}
proc gtk_text_buffer_undo*(buffer: GtkTextBuffer) {.importc, cdecl.}
proc gtk_text_buffer_redo*(buffer: GtkTextBuffer) {.importc, cdecl.}
proc gtk_text_buffer_begin_irreversible_action*(buffer: GtkTextBuffer) {.importc, cdecl.}
proc gtk_text_buffer_end_irreversible_action*(buffer: GtkTextBuffer) {.importc, cdecl.}

# User action group (для группировки операций для undo)
proc gtk_text_buffer_begin_user_action*(buffer: GtkTextBuffer) {.importc, cdecl.}
proc gtk_text_buffer_end_user_action*(buffer: GtkTextBuffer) {.importc, cdecl.}

# Max undo levels
proc gtk_text_buffer_set_max_undo_levels*(buffer: GtkTextBuffer, max_undo_levels: guint) {.importc, cdecl.}
proc gtk_text_buffer_get_max_undo_levels*(buffer: GtkTextBuffer): guint {.importc, cdecl.}




# ============================================================================
# SCROLLED WINDOW
# ============================================================================

proc gtk_scrolled_window_new*(): GtkScrolledWindow {.importc, cdecl.}
proc gtk_scrolled_window_set_child*(scrolledWindow: GtkScrolledWindow, child: GtkWidget) {.importc, cdecl.}
proc gtk_scrolled_window_get_child*(scrolledWindow: GtkScrolledWindow): GtkWidget {.importc, cdecl.}
proc gtk_scrolled_window_set_policy*(scrolledWindow: GtkScrolledWindow, hscrollbarPolicy: GtkPolicyType, vscrollbarPolicy: GtkPolicyType) {.importc, cdecl.}
proc gtk_scrolled_window_get_policy*(scrolledWindow: GtkScrolledWindow, hscrollbarPolicy: ptr GtkPolicyType, vscrollbarPolicy: ptr GtkPolicyType) {.importc, cdecl.}
proc gtk_scrolled_window_set_has_frame*(scrolledWindow: GtkScrolledWindow, hasFrame: gboolean) {.importc, cdecl.}
proc gtk_scrolled_window_get_has_frame*(scrolledWindow: GtkScrolledWindow): gboolean {.importc, cdecl.}


# ============================================================================
# FRAME
# ============================================================================

proc gtk_frame_new*(label: cstring): GtkFrame {.importc, cdecl.}
proc gtk_frame_set_label*(frame: GtkFrame, label: cstring) {.importc, cdecl.}
proc gtk_frame_get_label*(frame: GtkFrame): cstring {.importc, cdecl.}
proc gtk_frame_set_child*(frame: GtkFrame, child: GtkWidget) {.importc, cdecl.}
proc gtk_frame_get_child*(frame: GtkFrame): GtkWidget {.importc, cdecl.}
# Label widget и alignment
# произвольный виджет вместо текстовой метки
proc gtk_frame_set_label_widget*(frame: GtkFrame, label_widget: GtkWidget) {.importc, cdecl.}
proc gtk_frame_get_label_widget*(frame: GtkFrame): GtkWidget {.importc, cdecl.}
# Выравнивание метки (0.0 = слева, 0.5 = по центру, 1.0 = справа)
proc gtk_frame_set_label_align*(frame: GtkFrame, xalign: cfloat) {.importc, cdecl.}
proc gtk_frame_get_label_align*(frame: GtkFrame): cfloat {.importc, cdecl.}



# ============================================================================
# SEPARATOR
# ============================================================================

proc gtk_separator_new*(orientation: GtkOrientation): GtkSeparator {.importc, cdecl.}




# ============================================================================
# IMAGE
# ============================================================================

proc gtk_image_new*(): GtkImage {.importc, cdecl.}
proc gtk_image_new_from_file*(filename: cstring): GtkImage {.importc, cdecl.}
proc gtk_image_new_from_icon_name*(iconName: cstring): GtkImage {.importc, cdecl.}
proc gtk_image_set_from_file*(image: GtkImage, filename: cstring) {.importc, cdecl.}
proc gtk_image_set_from_icon_name*(image: GtkImage, iconName: cstring) {.importc, cdecl.}
proc gtk_image_set_from_paintable*(image: GtkImage; paintable: GdkPaintable) {.importc, cdecl.}
proc gtk_image_get_paintable*(image: GtkImage): GdkPaintable {.importc, cdecl.}
proc gtk_image_set_pixel_size*(image: GtkImage, pixelSize: gint) {.importc, cdecl.}
proc gtk_image_get_pixel_size*(image: GtkImage): gint {.importc, cdecl.}

# Создание GtkImage из GdkPaintable (GdkTexture является подтипом GdkPaintable)
proc gtk_image_new_from_paintable*(paintable: GdkPaintable): GtkImage {.importc, cdecl.}



# ============================================================================
# SPINNER
# ============================================================================

proc gtk_spinner_new*(): GtkSpinner {.importc, cdecl.}
proc gtk_spinner_start*(spinner: GtkSpinner) {.importc, cdecl.}
proc gtk_spinner_stop*(spinner: GtkSpinner) {.importc, cdecl.}



# ============================================================================
# PROGRESS BAR
# ============================================================================

proc gtk_progress_bar_new*(): GtkProgressBar {.importc, cdecl.}
proc gtk_progress_bar_set_fraction*(pbar: GtkProgressBar, fraction: gdouble) {.importc, cdecl.}
proc gtk_progress_bar_get_fraction*(pbar: GtkProgressBar): gdouble {.importc, cdecl.}
proc gtk_progress_bar_set_text*(pbar: GtkProgressBar, text: cstring) {.importc, cdecl.}
proc gtk_progress_bar_get_text*(pbar: GtkProgressBar): cstring {.importc, cdecl.}
proc gtk_progress_bar_set_show_text*(pbar: GtkProgressBar, showText: gboolean) {.importc, cdecl.}
proc gtk_progress_bar_get_show_text*(pbar: GtkProgressBar): gboolean {.importc, cdecl.}
proc gtk_progress_bar_pulse*(pbar: GtkProgressBar) {.importc, cdecl.}

# ============================================================================
# SPIN BUTTON
# ============================================================================

proc gtk_spin_button_new*(adjustment: GtkAdjustment, climbRate: gdouble, digits: guint): GtkSpinButton {.importc, cdecl.}
proc gtk_spin_button_new_with_range*(min: gdouble, max: gdouble, step: gdouble): GtkSpinButton {.importc, cdecl.}
proc gtk_spin_button_set_adjustment*(spinButton: GtkSpinButton, adjustment: GtkAdjustment) {.importc, cdecl.}
proc gtk_spin_button_get_adjustment*(spinButton: GtkSpinButton): GtkAdjustment {.importc, cdecl.}
proc gtk_spin_button_set_digits*(spinButton: GtkSpinButton, digits: guint) {.importc, cdecl.}
proc gtk_spin_button_get_digits*(spinButton: GtkSpinButton): guint {.importc, cdecl.}
proc gtk_spin_button_set_value*(spinButton: GtkSpinButton, value: gdouble) {.importc, cdecl.}
proc gtk_spin_button_get_value*(spinButton: GtkSpinButton): gdouble {.importc, cdecl.}
# Сеттера для целочисленного значения нет — только gtk_spin_button_set_value(gdouble) выше.
proc gtk_spin_button_get_value_as_int*(spinButton: GtkSpinButton): gint {.importc, cdecl.}
proc gtk_spin_button_set_range*(spinButton: GtkSpinButton, min: gdouble, max: gdouble) {.importc, cdecl.}
proc gtk_spin_button_get_range*(spinButton: GtkSpinButton, min: ptr gdouble, max: ptr gdouble) {.importc, cdecl.}

# ============================================================================
# ADJUSTMENT
# ============================================================================

proc gtk_adjustment_new*(value: gdouble, lower: gdouble, upper: gdouble, stepIncrement: gdouble, pageIncrement: gdouble, pageSize: gdouble): GtkAdjustment {.importc, cdecl.}
proc gtk_adjustment_set_value*(adjustment: GtkAdjustment, value: gdouble) {.importc, cdecl.}
proc gtk_adjustment_get_value*(adjustment: GtkAdjustment): gdouble {.importc, cdecl.}
proc gtk_adjustment_set_lower*(adjustment: GtkAdjustment, lower: gdouble) {.importc, cdecl.}
proc gtk_adjustment_get_lower*(adjustment: GtkAdjustment): gdouble {.importc, cdecl.}
proc gtk_adjustment_set_upper*(adjustment: GtkAdjustment, upper: gdouble) {.importc, cdecl.}
proc gtk_adjustment_get_upper*(adjustment: GtkAdjustment): gdouble {.importc, cdecl.}


# ============================================================================
# SCALE
# ============================================================================
proc gtk_scale_new*(orientation: GtkOrientation, adjustment: GtkAdjustment): GtkScale {.importc, cdecl.}
proc gtk_scale_new_with_range*(orientation: GtkOrientation, min: gdouble, max: gdouble, step: gdouble): GtkScale {.importc, cdecl.}
proc gtk_scale_set_digits*(scale: GtkScale, digits: gint) {.importc, cdecl.}
proc gtk_scale_get_digits*(scale: GtkScale): gint {.importc, cdecl.}
proc gtk_scale_set_draw_value*(scale: GtkScale, drawValue: gboolean) {.importc, cdecl.}
proc gtk_scale_get_draw_value*(scale: GtkScale): gboolean {.importc, cdecl.}
proc gtk_scale_set_value_pos*(scale: GtkScale, pos: GtkPositionType) {.importc, cdecl.}
proc gtk_scale_get_value_pos*(scale: GtkScale): GtkPositionType {.importc, cdecl.}

proc gtk_range_set_value*(range: GtkRange; value: cdouble) {.importc, cdecl.}


# ============================================================================
# COMBO BOX TEXT
# ============================================================================
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_combo_box_text_new*(): GtkComboBoxText {.importc, cdecl.}
  proc gtk_combo_box_text_new_with_entry*(): GtkComboBoxText {.importc, cdecl.}
  proc gtk_combo_box_text_append*(comboBox: GtkComboBoxText, id: cstring, text: cstring) {.importc, cdecl.}
  proc gtk_combo_box_text_prepend*(comboBox: GtkComboBoxText, id: cstring, text: cstring) {.importc, cdecl.}
  proc gtk_combo_box_text_insert*(comboBox: GtkComboBoxText, position: gint, id: cstring, text: cstring) {.importc, cdecl.}
  proc gtk_combo_box_text_append_text*(comboBox: GtkComboBoxText, text: cstring) {.importc, cdecl.}
  proc gtk_combo_box_text_prepend_text*(comboBox: GtkComboBoxText, text: cstring) {.importc, cdecl.}
  proc gtk_combo_box_text_insert_text*(comboBox: GtkComboBoxText, position: gint, text: cstring) {.importc, cdecl.}
  proc gtk_combo_box_text_remove*(comboBox: GtkComboBoxText, position: gint) {.importc, cdecl.}
  proc gtk_combo_box_text_remove_all*(comboBox: GtkComboBoxText) {.importc, cdecl.}
  proc gtk_combo_box_text_get_active_text*(comboBox: GtkComboBoxText): cstring {.importc, cdecl.}

  proc gtk_combo_box_set_active*(comboBox: GtkComboBox, index: gint) {.importc, cdecl.}
  proc gtk_combo_box_get_active*(comboBox: GtkComboBox): gint {.importc, cdecl.}
  proc gtk_combo_box_get_active_id*(comboBox: GtkComboBox): cstring {.importc, cdecl.}
  proc gtk_combo_box_set_active_id*(comboBox: GtkComboBox, activeId: cstring): gboolean {.importc, cdecl.}

# ============================================================================
# LIST BOX
# ============================================================================

proc gtk_list_box_new*(): GtkListBox {.importc, cdecl.}
proc gtk_list_box_prepend*(box: GtkListBox, child: GtkWidget) {.importc, cdecl.}
proc gtk_list_box_append*(box: GtkListBox, child: GtkWidget) {.importc, cdecl.}
proc gtk_list_box_insert*(box: GtkListBox, child: GtkWidget, position: gint) {.importc, cdecl.}
proc gtk_list_box_remove*(box: GtkListBox, child: GtkWidget) {.importc, cdecl.}
proc gtk_list_box_select_row*(box: GtkListBox, row: GtkListBoxRow) {.importc, cdecl.}
proc gtk_list_box_unselect_row*(box: GtkListBox, row: GtkListBoxRow) {.importc, cdecl.}
proc gtk_list_box_get_selected_row*(box: GtkListBox): GtkListBoxRow {.importc, cdecl.}
proc gtk_list_box_set_selection_mode*(box: GtkListBox, mode: GtkSelectionMode) {.importc, cdecl.}
proc gtk_list_box_get_selection_mode*(box: GtkListBox): GtkSelectionMode {.importc, cdecl.}

proc gtk_list_box_row_new*(): GtkListBoxRow {.importc, cdecl.}
proc gtk_list_box_row_set_child*(row: GtkListBoxRow, child: GtkWidget) {.importc, cdecl.}
proc gtk_list_box_row_get_child*(row: GtkListBoxRow): GtkWidget {.importc, cdecl.}
proc gtk_list_box_row_get_index*(row: GtkListBoxRow): gint {.importc, cdecl.}



# ============================================================================
# NOTEBOOK
# ============================================================================

proc gtk_notebook_new*(): GtkNotebook {.importc, cdecl.}
proc gtk_notebook_append_page*(notebook: GtkNotebook, child: GtkWidget, tabLabel: GtkWidget): gint {.importc, cdecl.}
proc gtk_notebook_prepend_page*(notebook: GtkNotebook, child: GtkWidget, tabLabel: GtkWidget): gint {.importc, cdecl.}
proc gtk_notebook_insert_page*(notebook: GtkNotebook, child: GtkWidget, tabLabel: GtkWidget, position: gint): gint {.importc, cdecl.}
proc gtk_notebook_remove_page*(notebook: GtkNotebook, pageNum: gint) {.importc, cdecl.}
proc gtk_notebook_get_current_page*(notebook: GtkNotebook): gint {.importc, cdecl.}
proc gtk_notebook_set_current_page*(notebook: GtkNotebook, pageNum: gint) {.importc, cdecl.}
proc gtk_notebook_get_nth_page*(notebook: GtkNotebook, pageNum: gint): GtkWidget {.importc, cdecl.}
proc gtk_notebook_get_n_pages*(notebook: GtkNotebook): gint {.importc, cdecl.}
proc gtk_notebook_set_tab_pos*(notebook: GtkNotebook, pos: GtkPositionType) {.importc, cdecl.}
proc gtk_notebook_get_tab_pos*(notebook: GtkNotebook): GtkPositionType {.importc, cdecl.}
proc gtk_notebook_set_show_tabs*(notebook: GtkNotebook, showTabs: gboolean) {.importc, cdecl.}
proc gtk_notebook_get_show_tabs*(notebook: GtkNotebook): gboolean {.importc, cdecl.}
proc gtk_notebook_set_scrollable*(notebook: GtkNotebook, scrollable: gboolean) {.importc, cdecl.}


# ============================================================================
# PANED
# ============================================================================

proc gtk_paned_new*(orientation: GtkOrientation): GtkPaned {.importc, cdecl.}
proc gtk_paned_set_start_child*(paned: GtkPaned, child: GtkWidget) {.importc, cdecl.}
proc gtk_paned_get_start_child*(paned: GtkPaned): GtkWidget {.importc, cdecl.}
proc gtk_paned_set_end_child*(paned: GtkPaned, child: GtkWidget) {.importc, cdecl.}
proc gtk_paned_get_end_child*(paned: GtkPaned): GtkWidget {.importc, cdecl.}
proc gtk_paned_set_position*(paned: GtkPaned, position: gint) {.importc, cdecl.}
proc gtk_paned_get_position*(paned: GtkPaned): gint {.importc, cdecl.}

# ============================================================================
# STACK
# ============================================================================

proc gtk_stack_new*(): GtkStack {.importc, cdecl.}
proc gtk_stack_add_child*(stack: GtkStack, child: GtkWidget): GtkWidget {.importc, cdecl.}
proc gtk_stack_add_named*(stack: GtkStack, child: GtkWidget, name: cstring): GtkWidget {.importc, cdecl.}
proc gtk_stack_add_titled*(stack: GtkStack, child: GtkWidget, name: cstring, title: cstring): GtkWidget {.importc, cdecl.}
proc gtk_stack_remove*(stack: GtkStack, child: GtkWidget) {.importc, cdecl.}
proc gtk_stack_get_child_by_name*(stack: GtkStack, name: cstring): GtkWidget {.importc, cdecl.}
proc gtk_stack_set_visible_child*(stack: GtkStack, child: GtkWidget) {.importc, cdecl.}
proc gtk_stack_get_visible_child*(stack: GtkStack): GtkWidget {.importc, cdecl.}
proc gtk_stack_set_visible_child_name*(stack: GtkStack, name: cstring) {.importc, cdecl.}
proc gtk_stack_get_visible_child_name*(stack: GtkStack): cstring {.importc, cdecl.}

proc gtk_stack_switcher_new*(): GtkStackSwitcher {.importc, cdecl.}
proc gtk_stack_switcher_set_stack*(switcher: GtkStackSwitcher, stack: GtkStack) {.importc, cdecl.}
proc gtk_stack_switcher_get_stack*(switcher: GtkStackSwitcher): GtkStack {.importc, cdecl.}

proc gtk_stack_set_transition_type*(stack: GtkStack, transition: GtkStackTransitionType) {.importc, cdecl.}
  ## Sets the type of animation that will be used for transitions between pages in stack.
  ## Available types include various kinds of fades and slides.

proc gtk_stack_set_transition_duration*(stack: GtkStack, duration: cuint) {.importc, cdecl.}
  ## Sets the duration that transitions between pages in stack will take (in milliseconds).

# proc gtk_stack_add_named*(stack: GtkStack, child: GtkWidget, name: cstring): GtkStackPage {.importc, cdecl.}
## Adds a child to stack. The child is identified by the name.
## Returns: The GtkStackPage for child.

proc gtk_stack_get_transition_type*(stack: GtkStack): GtkStackTransitionType {.importc, cdecl.}
  ## Gets the type of animation that will be used for transitions between pages in stack.

proc gtk_stack_get_transition_duration*(stack: GtkStack): cuint {.importc, cdecl.}
  ## Returns the amount of time (in milliseconds) that transitions between pages in stack will take.





# ============================================================================
# HEADER BAR
# ============================================================================

proc gtk_header_bar_new*(): GtkHeaderBar {.importc, cdecl.}
proc gtk_header_bar_pack_start*(bar: GtkHeaderBar, child: GtkWidget) {.importc, cdecl.}
proc gtk_header_bar_pack_end*(bar: GtkHeaderBar, child: GtkWidget) {.importc, cdecl.}
proc gtk_header_bar_remove*(bar: GtkHeaderBar, child: GtkWidget) {.importc, cdecl.}
proc gtk_header_bar_set_title_widget*(bar: GtkHeaderBar, titleWidget: GtkWidget) {.importc, cdecl.}
proc gtk_header_bar_get_title_widget*(bar: GtkHeaderBar): GtkWidget {.importc, cdecl.}
proc gtk_header_bar_set_show_title_buttons*(bar: GtkHeaderBar, setting: gboolean) {.importc, cdecl.}
proc gtk_header_bar_get_show_title_buttons*(bar: GtkHeaderBar): gboolean {.importc, cdecl.}
proc gtk_header_bar_set_decoration_layout*(bar: GtkHeaderBar, layout: cstring) {.importc, cdecl.}
proc gtk_header_bar_get_decoration_layout*(bar: GtkHeaderBar): cstring {.importc, cdecl.}



# ============================================================================
# MESSAGE DIALOG
# ============================================================================

when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_message_dialog_new*(parent: GtkWindow, flags: gint, msgType: GtkMessageType, buttons: GtkButtonsType, messageFormat: cstring): GtkMessageDialog {.importc, cdecl, varargs.}
  proc gtk_message_dialog_set_markup*(messageDialog: GtkMessageDialog, str: cstring) {.importc, cdecl.}

  # ============================================================================
  # DIALOG
  # ============================================================================

  proc gtk_dialog_new*(): GtkDialog {.importc, cdecl.}
  proc gtk_dialog_add_button*(dialog: GtkDialog, buttonText: cstring, responseId: gint): GtkWidget {.importc, cdecl.}
  proc gtk_dialog_add_action_widget*(dialog: GtkDialog, child: GtkWidget, responseId: gint) {.importc, cdecl.}
  proc gtk_dialog_set_default_response*(dialog: GtkDialog, responseId: gint) {.importc, cdecl.}
  proc gtk_dialog_get_content_area*(dialog: GtkDialog): GtkWidget {.importc, cdecl.}
  proc gtk_dialog_get_header_bar*(dialog: GtkDialog): GtkWidget {.importc, cdecl.}
  proc gtk_dialog_response*(dialog: GtkDialog, responseId: gint) {.importc, cdecl.}

  # ============================================================================
  # FILE CHOOSER
  # ============================================================================

  proc gtk_file_chooser_dialog_new*(title: cstring, parent: GtkWindow, action: GtkFileChooserAction, firstButtonText: cstring): GtkFileChooserDialog {.importc, cdecl, varargs.}
  proc gtk_file_chooser_set_current_name*(chooser: GtkFileChooser, name: cstring) {.importc, cdecl.}
  proc gtk_file_chooser_get_file*(chooser: GtkFileChooser): GFile {.importc, cdecl.}
  proc gtk_file_chooser_set_file*(chooser: GtkFileChooser, file: GFile, error: ptr GError): gboolean {.importc, cdecl.}
  proc gtk_file_chooser_set_current_folder*(chooser: GtkFileChooser, file: GFile, error: ptr GError): gboolean {.importc, cdecl.}
  proc gtk_file_chooser_get_current_folder*(chooser: GtkFileChooser): GFile {.importc, cdecl.}

# ============================================================================
# DRAWING AREA
# ============================================================================

proc gtk_drawing_area_new*(): GtkDrawingArea {.importc, cdecl.}
proc gtk_drawing_area_set_content_width*(area: GtkDrawingArea, width: gint) {.importc, cdecl.}
proc gtk_drawing_area_get_content_width*(area: GtkDrawingArea): gint {.importc, cdecl.}
proc gtk_drawing_area_set_content_height*(area: GtkDrawingArea, height: gint) {.importc, cdecl.}
proc gtk_drawing_area_get_content_height*(area: GtkDrawingArea): gint {.importc, cdecl.}
proc gtk_drawing_area_set_draw_func*(area: GtkDrawingArea, drawFunc: pointer, userData: gpointer, destroy: GDestroyNotify) {.importc, cdecl.}



# ============================================================================
# CSS PROVIDER
# ============================================================================

proc gtk_css_provider_new*(): GtkCssProvider {.importc, cdecl.}
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_css_provider_load_from_data*(cssProvider: GtkCssProvider, data: cstring, length: gssize) {.importc, cdecl.}
proc gtk_css_provider_load_from_file*(cssProvider: GtkCssProvider, file: GFile) {.importc, cdecl.}
proc gtk_css_provider_load_from_path*(cssProvider: GtkCssProvider, path: cstring) {.importc, cdecl.}
proc gtk_css_provider_load_from_string*(css_provider: GtkCssProvider, string: cstring) {.importc, cdecl.}




# ============================================================================
# STYLE CONTEXT & DISPLAY
# ============================================================================

when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_widget_get_style_context*(widget: GtkWidget): GtkStyleContext {.importc, cdecl.}
  proc gtk_style_context_add_provider*(context: GtkStyleContext, provider: pointer, priority: guint) {.importc, cdecl.}
proc gtk_style_context_add_provider_for_display*(display: pointer, provider: pointer, priority: guint) {.importc, cdecl.}

proc gtk_widget_get_display*(widget: GtkWidget): GdkDisplay {.importc, cdecl.}





# ============================================================================
# DISPLAY
# ============================================================================

proc gdk_display_get_default*(): pointer {.importc, cdecl.}

# ============================================================================
# GFILE
# ============================================================================

proc g_file_new_for_path*(path: cstring): GFile {.importc, cdecl.}
proc g_file_get_path*(file: GFile): cstring {.importc, cdecl.}
proc g_file_get_basename*(file: GFile): cstring {.importc, cdecl.}

# ============================================================================
# GERROR
# ============================================================================

proc g_error_free*(error: GError) {.importc, cdecl.}

# ============================================================================
# GVARIANT
# ============================================================================

proc g_variant_new_string*(str: cstring): GVariant {.importc, cdecl.}
proc g_variant_new_boolean*(value: gboolean): GVariant {.importc, cdecl.}
proc g_variant_new_int32*(value: gint32): GVariant {.importc, cdecl.}
proc g_variant_get_string*(value: GVariant, length: ptr gsize): cstring {.importc, cdecl.}
proc g_variant_get_boolean*(value: GVariant): gboolean {.importc, cdecl.}
proc g_variant_get_int32*(value: GVariant): gint32 {.importc, cdecl.}

# ============================================================================
# GOBJECT
# ============================================================================

proc g_object_ref*(obj: gpointer): gpointer {.importc, cdecl.}
proc g_object_unref*(obj: gpointer) {.importc, cdecl.}
proc g_object_set_data*(obj: GObject, key: cstring, data: gpointer) {.importc, cdecl.}
proc g_object_get_data*(obj: GObject, key: cstring): gpointer {.importc, cdecl.}
# Управление свойствами
proc g_object_set*(obj: GObject, firstPropertyName: cstring) {.importc, cdecl, varargs.}
proc g_object_get*(obj: GObject, firstPropertyName: cstring) {.importc, cdecl, varargs.}
proc g_object_set_property*(obj: GObject, propertyName: cstring, value: pointer) {.importc, cdecl.}
proc g_object_get_property*(obj: GObject, propertyName: cstring, value: pointer) {.importc, cdecl.}
# Уведомления об изменениях свойств
proc g_object_notify*(obj: GObject, propertyName: cstring) {.importc, cdecl.}
proc g_object_notify_by_pspec*(obj: GObject, pspec: pointer) {.importc, cdecl.}
proc g_object_freeze_notify*(obj: GObject) {.importc, cdecl.}
proc g_object_thaw_notify*(obj: GObject) {.importc, cdecl.}
# Управление ссылками с данными
proc g_object_set_data_full*(obj: GObject, key: cstring, data: gpointer, destroy: pointer) {.importc, cdecl.}
proc g_object_steal_data*(obj: GObject, key: cstring): gpointer {.importc, cdecl.}
# Weak references (слабые ссылки)
proc g_object_weak_ref*(obj: GObject, notify: pointer, data: gpointer) {.importc, cdecl.}
proc g_object_weak_unref*(obj: GObject, notify: pointer, data: gpointer) {.importc, cdecl.}
proc g_object_add_weak_pointer*(obj: GObject, weakPointerLocation: ptr gpointer) {.importc, cdecl.}
proc g_object_remove_weak_pointer*(obj: GObject, weakPointerLocation: ptr gpointer) {.importc, cdecl.}
# Toggle references (для языковых биндингов)
proc g_object_add_toggle_ref*(obj: GObject, notify: pointer, data: gpointer) {.importc, cdecl.}
proc g_object_remove_toggle_ref*(obj: GObject, notify: pointer, data: gpointer) {.importc, cdecl.}
# Проверка типов
proc g_object_is_floating*(obj: GObject): gboolean {.importc, cdecl.}
proc g_object_ref_sink*(obj: gpointer): gpointer {.importc, cdecl.}
proc g_object_force_floating*(obj: GObject) {.importc, cdecl.}
# Информация о типе
proc g_object_get_type*(): GType {.importc, cdecl.}
proc g_object_class_find_property*(oclass: pointer, propertyName: cstring): pointer {.importc, cdecl.}
proc g_object_class_list_properties*(oclass: pointer, nProperties: ptr cuint): ptr pointer {.importc, cdecl.}
# Создание объектов
proc g_object_new*(objectType: GType, firstPropertyName: cstring): gpointer {.importc, cdecl, varargs.}
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc g_object_newv*(objectType: GType, nParameters: cuint, parameters: pointer): gpointer {.importc, cdecl.}
# Соединение данных с объектами
proc g_object_set_qdata*(obj: GObject, quark: GQuark, data: gpointer) {.importc, cdecl.}
proc g_object_get_qdata*(obj: GObject, quark: GQuark): gpointer {.importc, cdecl.}
proc g_object_set_qdata_full*(obj: GObject, quark: GQuark, data: gpointer, destroy: pointer) {.importc, cdecl.}
proc g_object_steal_qdata*(obj: GObject, quark: GQuark): gpointer {.importc, cdecl.}
# Связывание свойств (property binding)
proc g_object_bind_property*(source: GObject, sourceProperty: cstring, target: GObject, targetProperty: cstring, flags: GBindingFlags): pointer {.importc, cdecl.}
proc g_object_bind_property_full*(source: GObject, sourceProperty: cstring, target: GObject, targetProperty: cstring, flags: GBindingFlags, transformTo: pointer, transformFrom: pointer, userData: gpointer, notify: pointer): pointer {.importc, cdecl.}
# Функции для работы с GQuark
proc g_quark_from_string*(str: cstring): GQuark {.importc, cdecl.}
proc g_quark_to_string*(quark: GQuark): cstring {.importc, cdecl.}
proc g_quark_try_string*(str: cstring): GQuark {.importc, cdecl.}


# ============================================================================
# POPOVER
# ============================================================================

proc gtk_popover_new*(): GtkPopover {.importc, cdecl.}
proc gtk_popover_set_child*(popover: GtkPopover, child: GtkWidget) {.importc, cdecl.}
proc gtk_popover_get_child*(popover: GtkPopover): GtkWidget {.importc, cdecl.}
proc gtk_popover_popup*(popover: GtkPopover) {.importc, cdecl.}
proc gtk_popover_popdown*(popover: GtkPopover) {.importc, cdecl.}
# У GtkPopover нет отдельного сеттера родителя — используется общий
# gtk_widget_set_parent(popover, parent).
proc gtk_widget_get_ancestor*(widget: GtkWidget, widget_type: GType): GtkWidget  {.importc, cdecl.}
proc gtk_popover_get_type*(): GType {.importc, cdecl.}




# ============================================================================
# MENU BUTTON
# ============================================================================

proc gtk_menu_button_new*(): GtkMenuButton {.importc, cdecl.}
proc gtk_menu_button_set_label*(button: GtkMenuButton, label: cstring) {.importc, cdecl.}
proc gtk_menu_button_set_popover*(menuButton: GtkMenuButton, popover: GtkWidget) {.importc, cdecl.}
proc gtk_menu_button_get_popover*(menuButton: GtkMenuButton): GtkPopover {.importc, cdecl.}
proc gtk_menu_button_set_menu_model*(menuButton: GtkMenuButton, menuModel: GMenuModel) {.importc, cdecl.}
proc gtk_menu_button_get_menu_model*(menuButton: GtkMenuButton): GMenuModel {.importc, cdecl.}
proc gtk_menu_button_set_icon_name*(menuButton: GtkMenuButton, iconName: cstring) {.importc, cdecl.}
proc gtk_menu_button_get_icon_name*(menuButton: GtkMenuButton): cstring {.importc, cdecl.}
proc gtk_menu_button_get_active*(menuButton: GtkMenuButton): gboolean {.importc, cdecl.}
proc gtk_menu_button_set_active*(menuButton: GtkMenuButton, active: gboolean) {.importc, cdecl.}
proc gtk_menu_button_popup*(menuButton: GtkMenuButton) {.importc, cdecl.}
proc gtk_menu_button_popdown*(menuButton: GtkMenuButton) {.importc, cdecl.}
# Направление открытия меню
proc gtk_menu_button_set_direction*(menuButton: GtkMenuButton, direction: GtkArrowType) {.importc, cdecl.}
proc gtk_menu_button_get_direction*(menuButton: GtkMenuButton): GtkArrowType {.importc, cdecl.}
# Использование underline для мнемоник
proc gtk_menu_button_set_use_underline*(menuButton: GtkMenuButton, useUnderline: gboolean) {.importc, cdecl.}
proc gtk_menu_button_get_use_underline*(menuButton: GtkMenuButton): gboolean {.importc, cdecl.}
# Установка дочернего виджета (вместо label/icon)
proc gtk_menu_button_set_child*(menuButton: GtkMenuButton, child: GtkWidget) {.importc, cdecl.}
proc gtk_menu_button_get_child*(menuButton: GtkMenuButton): GtkWidget {.importc, cdecl.}
# Установка виджета для отображения с иконкой
proc gtk_menu_button_set_has_frame*(menuButton: GtkMenuButton, hasFrame: gboolean) {.importc, cdecl.}
proc gtk_menu_button_get_has_frame*(menuButton: GtkMenuButton): gboolean {.importc, cdecl.}
# Основной виджет (для позиционирования popover относительно него)
proc gtk_menu_button_set_primary*(menuButton: GtkMenuButton, primary: gboolean) {.importc, cdecl.}
proc gtk_menu_button_get_primary*(menuButton: GtkMenuButton): gboolean {.importc, cdecl.}
# Создание popover из модели меню (альтернатива set_menu_model)
proc gtk_menu_button_set_create_popup_func*(menuButton: GtkMenuButton, callback: pointer, userData: pointer, destroyNotify: pointer) {.importc, cdecl.}
# Управление отображением стрелки
proc gtk_menu_button_set_always_show_arrow*(menuButton: GtkMenuButton, alwaysShowArrow: gboolean) {.importc, cdecl.}
proc gtk_menu_button_get_always_show_arrow*(menuButton: GtkMenuButton): gboolean {.importc, cdecl.}


# ============================================================================
# EXPANDER
# ============================================================================

proc gtk_expander_new*(label: cstring): GtkExpander {.importc, cdecl.}
proc gtk_expander_new_with_mnemonic*(label: cstring): GtkExpander {.importc, cdecl.}
proc gtk_expander_set_expanded*(expander: GtkExpander, expanded: gboolean) {.importc, cdecl.}
proc gtk_expander_get_expanded*(expander: GtkExpander): gboolean {.importc, cdecl.}
proc gtk_expander_set_label*(expander: GtkExpander, label: cstring) {.importc, cdecl.}
proc gtk_expander_get_label*(expander: GtkExpander): cstring {.importc, cdecl.}
proc gtk_expander_set_child*(expander: GtkExpander, child: GtkWidget) {.importc, cdecl.}
proc gtk_expander_get_child*(expander: GtkExpander): GtkWidget {.importc, cdecl.}

# ============================================================================
# CALENDAR
# ============================================================================

proc gtk_calendar_new*(): GtkCalendar {.importc, cdecl.}
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_calendar_select_day*(calendar: GtkCalendar, date: pointer) {.importc, cdecl.}  # GDateTime* (в GTK4 не номер дня!)
proc gtk_calendar_mark_day*(calendar: GtkCalendar, day: gint) {.importc, cdecl.}
proc gtk_calendar_unmark_day*(calendar: GtkCalendar, day: gint) {.importc, cdecl.}
proc gtk_calendar_clear_marks*(calendar: GtkCalendar) {.importc, cdecl.}

# ============================================================================
# OVERLAY
# ============================================================================

proc gtk_overlay_new*(): GtkOverlay {.importc, cdecl.}
proc gtk_overlay_set_child*(overlay: GtkOverlay, child: GtkWidget) {.importc, cdecl.}
proc gtk_overlay_get_child*(overlay: GtkOverlay): GtkWidget {.importc, cdecl.}
proc gtk_overlay_add_overlay*(overlay: GtkOverlay, widget: GtkWidget) {.importc, cdecl.}
proc gtk_overlay_remove_overlay*(overlay: GtkOverlay, widget: GtkWidget) {.importc, cdecl.}

# ============================================================================
# FIXED
# ============================================================================

proc gtk_fixed_new*(): GtkFixed {.importc, cdecl.}
proc gtk_fixed_put*(fixed: GtkFixed, widget: GtkWidget, x: gdouble, y: gdouble) {.importc, cdecl.}
proc gtk_fixed_move*(fixed: GtkFixed, widget: GtkWidget, x: gdouble, y: gdouble) {.importc, cdecl.}
proc gtk_fixed_remove*(fixed: GtkFixed, widget: GtkWidget) {.importc, cdecl.}

# ============================================================================
# ASPECT FRAME
# ============================================================================

proc gtk_aspect_frame_new*(xalign: gfloat, yalign: gfloat, ratio: gfloat, obeyChild: gboolean): GtkAspectFrame {.importc, cdecl.}
proc gtk_aspect_frame_set_xalign*(aspectFrame: GtkAspectFrame, xalign: gfloat) {.importc, cdecl.}
proc gtk_aspect_frame_get_xalign*(aspectFrame: GtkAspectFrame): gfloat {.importc, cdecl.}
proc gtk_aspect_frame_set_yalign*(aspectFrame: GtkAspectFrame, yalign: gfloat) {.importc, cdecl.}
proc gtk_aspect_frame_get_yalign*(aspectFrame: GtkAspectFrame): gfloat {.importc, cdecl.}
proc gtk_aspect_frame_set_ratio*(aspectFrame: GtkAspectFrame, ratio: gfloat) {.importc, cdecl.}
proc gtk_aspect_frame_get_ratio*(aspectFrame: GtkAspectFrame): gfloat {.importc, cdecl.}
proc gtk_aspect_frame_set_obey_child*(aspectFrame: GtkAspectFrame, obeyChild: gboolean) {.importc, cdecl.}
proc gtk_aspect_frame_get_obey_child*(aspectFrame: GtkAspectFrame): gboolean {.importc, cdecl.}
proc gtk_aspect_frame_set_child*(aspectFrame: GtkAspectFrame, child: GtkWidget) {.importc, cdecl.}
proc gtk_aspect_frame_get_child*(aspectFrame: GtkAspectFrame): GtkWidget {.importc, cdecl.}

# ============================================================================
# INFO BAR
# WARNING: InfoBar is deprecated in GTK4.
# ============================================================================

when not defined(GTK_DISABLE_DEPRECATED):
  proc gtk_info_bar_new*(): GtkInfoBar {.importc, cdecl.}
  proc gtk_info_bar_add_button*(infoBar: GtkInfoBar, buttonText: cstring, responseId: gint) {.importc, cdecl.}
  proc gtk_info_bar_add_child*(infoBar: GtkInfoBar, widget: GtkWidget) {.importc, cdecl.}
  proc gtk_info_bar_remove_child*(infoBar: GtkInfoBar, widget: GtkWidget) {.importc, cdecl.}
  proc gtk_info_bar_set_message_type*(infoBar: GtkInfoBar, messageType: GtkMessageType) {.importc, cdecl.}
  proc gtk_info_bar_get_message_type*(infoBar: GtkInfoBar): GtkMessageType {.importc, cdecl.}
  proc gtk_info_bar_set_show_close_button*(infoBar: GtkInfoBar, setting: gboolean) {.importc, cdecl.}
  proc gtk_info_bar_get_show_close_button*(infoBar: GtkInfoBar): gboolean {.importc, cdecl.}
  proc gtk_info_bar_set_revealed*(infoBar: GtkInfoBar, revealed: gboolean) {.importc, cdecl.}
  proc gtk_info_bar_get_revealed*(infoBar: GtkInfoBar): gboolean {.importc, cdecl.}

# ============================================================================
# STATUSBAR
# WARNING: Statusbar is deprecated in GTK4.
# ============================================================================

when not defined(GTK_DISABLE_DEPRECATED):
  proc gtk_statusbar_new*(): GtkStatusbar {.importc, cdecl.}
  proc gtk_statusbar_get_context_id*(statusbar: GtkStatusbar, contextDescription: cstring): guint {.importc, cdecl.}
  proc gtk_statusbar_push*(statusbar: GtkStatusbar, contextId: guint, text: cstring): guint {.importc, cdecl.}
  proc gtk_statusbar_pop*(statusbar: GtkStatusbar, contextId: guint) {.importc, cdecl.}
  proc gtk_statusbar_remove*(statusbar: GtkStatusbar, contextId: guint, messageId: guint) {.importc, cdecl.}
  proc gtk_statusbar_remove_all*(statusbar: GtkStatusbar, contextId: guint) {.importc, cdecl.}

# ============================================================================
# LEVEL BAR
# ============================================================================

proc gtk_level_bar_new*(): GtkLevelBar {.importc, cdecl.}
proc gtk_level_bar_new_for_interval*(minValue: gdouble, maxValue: gdouble): GtkLevelBar {.importc, cdecl.}
proc gtk_level_bar_set_value*(levelBar: GtkLevelBar, value: gdouble) {.importc, cdecl.}
proc gtk_level_bar_get_value*(levelBar: GtkLevelBar): gdouble {.importc, cdecl.}
proc gtk_level_bar_set_min_value*(levelBar: GtkLevelBar, value: gdouble) {.importc, cdecl.}
proc gtk_level_bar_get_min_value*(levelBar: GtkLevelBar): gdouble {.importc, cdecl.}
proc gtk_level_bar_set_max_value*(levelBar: GtkLevelBar, value: gdouble) {.importc, cdecl.}
proc gtk_level_bar_get_max_value*(levelBar: GtkLevelBar): gdouble {.importc, cdecl.}

# ============================================================================
# LINK BUTTON
# ============================================================================

proc gtk_link_button_new*(uri: cstring): GtkLinkButton {.importc, cdecl.}
proc gtk_link_button_new_with_label*(uri: cstring, label: cstring): GtkLinkButton {.importc, cdecl.}
proc gtk_link_button_set_uri*(linkButton: GtkLinkButton, uri: cstring) {.importc, cdecl.}
proc gtk_link_button_get_uri*(linkButton: GtkLinkButton): cstring {.importc, cdecl.}
proc gtk_link_button_set_visited*(linkButton: GtkLinkButton, visited: gboolean) {.importc, cdecl.}
proc gtk_link_button_get_visited*(linkButton: GtkLinkButton): gboolean {.importc, cdecl.}

# ============================================================================
# ACTION BAR
# ============================================================================

proc gtk_action_bar_new*(): GtkActionBar {.importc, cdecl.}
proc gtk_action_bar_pack_start*(actionBar: GtkActionBar, child: GtkWidget) {.importc, cdecl.}
proc gtk_action_bar_pack_end*(actionBar: GtkActionBar, child: GtkWidget) {.importc, cdecl.}
proc gtk_action_bar_remove*(actionBar: GtkActionBar, child: GtkWidget) {.importc, cdecl.}
proc gtk_action_bar_set_center_widget*(actionBar: GtkActionBar, centerWidget: GtkWidget) {.importc, cdecl.}
proc gtk_action_bar_get_center_widget*(actionBar: GtkActionBar): GtkWidget {.importc, cdecl.}

# ============================================================================
# SEARCH BAR
# ============================================================================

proc gtk_search_bar_new*(): GtkSearchBar {.importc, cdecl.}
proc gtk_search_bar_set_child*(searchBar: GtkSearchBar, child: GtkWidget) {.importc, cdecl.}
proc gtk_search_bar_get_child*(searchBar: GtkSearchBar): GtkWidget {.importc, cdecl.}
proc gtk_search_bar_set_search_mode*(searchBar: GtkSearchBar, searchMode: gboolean) {.importc, cdecl.}
proc gtk_search_bar_get_search_mode*(searchBar: GtkSearchBar): gboolean {.importc, cdecl.}
proc gtk_search_bar_set_show_close_button*(searchBar: GtkSearchBar, visible: gboolean) {.importc, cdecl.}
proc gtk_search_bar_get_show_close_button*(searchBar: GtkSearchBar): gboolean {.importc, cdecl.}

# ============================================================================
# PICTURE
# ============================================================================

proc gtk_picture_new*(): GtkPicture {.importc, cdecl.}
proc gtk_picture_new_for_file*(file: GFile): GtkPicture {.importc, cdecl.}
proc gtk_picture_new_for_filename*(filename: cstring): GtkPicture {.importc, cdecl.}
proc gtk_picture_set_file*(picture: GtkPicture, file: GFile) {.importc, cdecl.}
proc gtk_picture_get_file*(picture: GtkPicture): GFile {.importc, cdecl.}
proc gtk_picture_set_filename*(picture: GtkPicture, filename: cstring) {.importc, cdecl.}
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_picture_set_pixbuf*(picture: GtkPicture, pixbuf: GdkPixbuf) {.importc, cdecl.}
proc gtk_picture_set_paintable*(picture: GtkPicture, paintable: pointer) {.importc, cdecl.}
proc gtk_picture_set_can_shrink*(picture: GtkPicture, canShrink: gboolean) {.importc, cdecl.}
proc gtk_picture_get_can_shrink*(picture: GtkPicture): gboolean {.importc, cdecl.}

# ============================================================================
# FLOW BOX
# ============================================================================

proc gtk_flow_box_new*(): GtkFlowBox {.importc, cdecl.}
proc gtk_flow_box_insert*(box: GtkFlowBox, widget: GtkWidget, position: gint) {.importc, cdecl.}
proc gtk_flow_box_append*(box: GtkFlowBox, widget: GtkWidget) {.importc, cdecl.}
proc gtk_flow_box_prepend*(box: GtkFlowBox, widget: GtkWidget) {.importc, cdecl.}
proc gtk_flow_box_remove*(box: GtkFlowBox, widget: GtkWidget) {.importc, cdecl.}
proc gtk_flow_box_set_homogeneous*(box: GtkFlowBox, homogeneous: gboolean) {.importc, cdecl.}
proc gtk_flow_box_get_homogeneous*(box: GtkFlowBox): gboolean {.importc, cdecl.}
proc gtk_flow_box_set_row_spacing*(box: GtkFlowBox, spacing: guint) {.importc, cdecl.}
proc gtk_flow_box_get_row_spacing*(box: GtkFlowBox): guint {.importc, cdecl.}
proc gtk_flow_box_set_column_spacing*(box: GtkFlowBox, spacing: guint) {.importc, cdecl.}
proc gtk_flow_box_get_column_spacing*(box: GtkFlowBox): guint {.importc, cdecl.}
proc gtk_flow_box_set_min_children_per_line*(box: GtkFlowBox, nChildren: guint) {.importc, cdecl.}
proc gtk_flow_box_get_min_children_per_line*(box: GtkFlowBox): guint {.importc, cdecl.}
proc gtk_flow_box_set_max_children_per_line*(box: GtkFlowBox, nChildren: guint) {.importc, cdecl.}
proc gtk_flow_box_get_max_children_per_line*(box: GtkFlowBox): guint {.importc, cdecl.}
proc gtk_flow_box_set_selection_mode*(box: GtkFlowBox, mode: GtkSelectionMode) {.importc, cdecl.}
proc gtk_flow_box_get_selection_mode*(box: GtkFlowBox): GtkSelectionMode {.importc, cdecl.}

proc gtk_flow_box_child_new*(): GtkFlowBoxChild {.importc, cdecl.}
proc gtk_flow_box_child_set_child*(child: GtkFlowBoxChild, widget: GtkWidget) {.importc, cdecl.}
proc gtk_flow_box_child_get_child*(child: GtkFlowBoxChild): GtkWidget {.importc, cdecl.}
proc gtk_flow_box_child_get_index*(child: GtkFlowBoxChild): gint {.importc, cdecl.}

# ============================================================================
# VIEWPORT
# ============================================================================

proc gtk_viewport_new*(hadjustment: GtkAdjustment, vadjustment: GtkAdjustment): GtkViewport {.importc, cdecl.}
proc gtk_viewport_set_child*(viewport: GtkViewport, child: GtkWidget) {.importc, cdecl.}
proc gtk_viewport_get_child*(viewport: GtkViewport): GtkWidget {.importc, cdecl.}
proc gtk_viewport_set_scroll_to_focus*(viewport: GtkViewport, scrollToFocus: gboolean) {.importc, cdecl.}
proc gtk_viewport_get_scroll_to_focus*(viewport: GtkViewport): gboolean {.importc, cdecl.}

# ============================================================================
# ABOUT DIALOG
# ============================================================================

proc gtk_about_dialog_new*(): GtkAboutDialog {.importc, cdecl.}
proc gtk_about_dialog_set_program_name*(about: GtkAboutDialog, name: cstring) {.importc, cdecl.}
proc gtk_about_dialog_get_program_name*(about: GtkAboutDialog): cstring {.importc, cdecl.}
proc gtk_about_dialog_set_version*(about: GtkAboutDialog, version: cstring) {.importc, cdecl.}
proc gtk_about_dialog_get_version*(about: GtkAboutDialog): cstring {.importc, cdecl.}
proc gtk_about_dialog_set_copyright*(about: GtkAboutDialog, copyright: cstring) {.importc, cdecl.}
proc gtk_about_dialog_get_copyright*(about: GtkAboutDialog): cstring {.importc, cdecl.}
proc gtk_about_dialog_set_comments*(about: GtkAboutDialog, comments: cstring) {.importc, cdecl.}
proc gtk_about_dialog_get_comments*(about: GtkAboutDialog): cstring {.importc, cdecl.}
proc gtk_about_dialog_set_license*(about: GtkAboutDialog, license: cstring) {.importc, cdecl.}
proc gtk_about_dialog_get_license*(about: GtkAboutDialog): cstring {.importc, cdecl.}
proc gtk_about_dialog_set_website*(about: GtkAboutDialog, website: cstring) {.importc, cdecl.}
proc gtk_about_dialog_get_website*(about: GtkAboutDialog): cstring {.importc, cdecl.}
proc gtk_about_dialog_set_website_label*(about: GtkAboutDialog, websiteLabel: cstring) {.importc, cdecl.}
proc gtk_about_dialog_get_website_label*(about: GtkAboutDialog): cstring {.importc, cdecl.}
proc gtk_about_dialog_set_authors*(about: GtkAboutDialog, authors: ptr cstring) {.importc, cdecl.}
proc gtk_about_dialog_get_authors*(about: GtkAboutDialog): ptr cstring {.importc, cdecl.}
proc gtk_about_dialog_set_logo*(about: GtkAboutDialog, logo: pointer) {.importc, cdecl.}
proc gtk_about_dialog_get_logo*(about: GtkAboutDialog): pointer {.importc, cdecl.}
proc gtk_about_dialog_set_logo_icon_name*(about: GtkAboutDialog, iconName: cstring) {.importc, cdecl.}
proc gtk_about_dialog_get_logo_icon_name*(about: GtkAboutDialog): cstring {.importc, cdecl.}

# ============================================================================
# COLOR CHOOSER DIALOG
# ============================================================================

when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_color_chooser_dialog_new*(title: cstring, parent: GtkWindow): GtkColorChooserDialog {.importc, cdecl.}
  proc gtk_color_chooser_get_rgba*(chooser: GtkColorChooser, color: pointer) {.importc, cdecl.}
  proc gtk_color_chooser_set_rgba*(chooser: GtkColorChooser, color: pointer) {.importc, cdecl.}
  proc gtk_color_chooser_set_use_alpha*(chooser: GtkColorChooser, useAlpha: gboolean) {.importc, cdecl.}
  proc gtk_color_chooser_get_use_alpha*(chooser: GtkColorChooser): gboolean {.importc, cdecl.}

  # ============================================================================
  # FONT CHOOSER DIALOG
  # ============================================================================

  proc gtk_font_chooser_dialog_new*(title: cstring, parent: GtkWindow): GtkFontChooserDialog {.importc, cdecl.}
  proc gtk_font_chooser_get_font*(fontchooser: GtkFontChooser): cstring {.importc, cdecl.}
  proc gtk_font_chooser_set_font*(fontchooser: GtkFontChooser, fontname: cstring) {.importc, cdecl.}
  proc gtk_font_chooser_get_font_desc*(fontchooser: GtkFontChooser): pointer {.importc, cdecl.}
  proc gtk_font_chooser_set_font_desc*(fontchooser: GtkFontChooser, fontDesc: pointer) {.importc, cdecl.}
  proc gtk_font_chooser_get_preview_text*(fontchooser: GtkFontChooser): cstring {.importc, cdecl.}
  proc gtk_font_chooser_set_preview_text*(fontchooser: GtkFontChooser, text: cstring) {.importc, cdecl.}

# ============================================================================
# GL AREA
# ============================================================================

proc gtk_gl_area_new*(): GtkGLArea {.importc, cdecl.}
proc gtk_gl_area_make_current*(area: GtkGLArea) {.importc, cdecl.}
proc gtk_gl_area_queue_render*(area: GtkGLArea) {.importc, cdecl.}
proc gtk_gl_area_attach_buffers*(area: GtkGLArea) {.importc, cdecl.}
proc gtk_gl_area_set_required_version*(area: GtkGLArea, major: gint, minor: gint) {.importc, cdecl.}
proc gtk_gl_area_get_required_version*(area: GtkGLArea, major: ptr gint, minor: ptr gint) {.importc, cdecl.}
proc gtk_gl_area_set_has_depth_buffer*(area: GtkGLArea, hasDepthBuffer: gboolean) {.importc, cdecl.}
proc gtk_gl_area_get_has_depth_buffer*(area: GtkGLArea): gboolean {.importc, cdecl.}
proc gtk_gl_area_set_has_stencil_buffer*(area: GtkGLArea, hasStencilBuffer: gboolean) {.importc, cdecl.}
proc gtk_gl_area_get_has_stencil_buffer*(area: GtkGLArea): gboolean {.importc, cdecl.}

# ============================================================================
# CLIPBOARD
# ============================================================================

proc gdk_display_get_clipboard*(display: pointer): GdkClipboard {.importc, cdecl.}
proc gdk_clipboard_set_text*(clipboard: GdkClipboard, text: cstring) {.importc, cdecl.}
proc gdk_clipboard_read_text_async*(clipboard: GdkClipboard, cancellable: pointer, callback: GAsyncReadyCallback, userData: gpointer) {.importc, cdecl.}
proc gdk_clipboard_read_text_finish*(clipboard: GdkClipboard, res: pointer, error: ptr GError): cstring {.importc, cdecl.}



# ============================================================================
# PIXBUF
# ============================================================================

proc gdk_pixbuf_new*(colorspace: gint, hasAlpha: gboolean, bitsPerSample: gint, width: gint, height: gint): GdkPixbuf {.importc, cdecl.}
proc gdk_pixbuf_new_from_file*(filename: cstring, error: ptr GError): GdkPixbuf {.importc, cdecl.}
proc gdk_pixbuf_get_width*(pixbuf: GdkPixbuf): gint {.importc, cdecl.}
proc gdk_pixbuf_get_height*(pixbuf: GdkPixbuf): gint {.importc, cdecl.}
proc gdk_pixbuf_scale_simple*(src: GdkPixbuf, destWidth: gint, destHeight: gint, interpType: gint): GdkPixbuf {.importc, cdecl.}
proc gdk_pixbuf_savev*(pixbuf: GdkPixbuf, filename: cstring, `type`: cstring, optionKeys: ptr cstring, optionValues: ptr cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc g_memory_input_stream_new_from_bytes*(bytes: GBytes): pointer {.importc, cdecl.}
proc gdk_pixbuf_new_from_stream*(stream: pointer, cancellable: pointer, error: ptr GError): GdkPixbuf {.importc, cdecl.}
# Для установки иконки окна по умолчанию используйте gtk_window_set_default_icon_name.

# Для загрузки изображений из памяти
proc gdk_pixbuf_loader_new*(): pointer {.importc, cdecl.}
proc gdk_pixbuf_loader_write*(loader: pointer, buf: ptr uint8, count: csize_t, 
                               error: ptr GError): gboolean {.importc, cdecl.}
proc gdk_pixbuf_loader_close*(loader: pointer, error: ptr GError): gboolean {.importc, cdecl.}
proc gdk_pixbuf_loader_get_pixbuf*(loader: pointer): GdkPixbuf {.importc, cdecl.}





# ============================================================================
# TEXTURE
# ============================================================================

when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gdk_texture_new_for_pixbuf*(pixbuf: GdkPixbuf): GdkTexture {.importc, cdecl.}
proc gdk_texture_new_from_file*(file: GFile, error: ptr GError): GdkTexture {.importc, cdecl.}
proc gdk_texture_get_width*(texture: GdkTexture): gint {.importc, cdecl.}
proc gdk_texture_get_height*(texture: GdkTexture): gint {.importc, cdecl.}
proc gdk_texture_new_from_bytes*(bytes: GBytes, error: ptr GError): GdkTexture {.importc, cdecl.}
proc g_bytes_new_static*(data: pointer, size: csize_t): GBytes {.importc, cdecl.}
proc g_bytes_unref*(bytes: GBytes) {.importc, cdecl.}
proc gdk_texture_new_from_filename*(filename: cstring; error: pointer): GdkTexture {.importc, cdecl.}



# ============================================================================
# GLIB UTILITIES
# ============================================================================

proc g_free*(mem: gpointer) {.importc, cdecl.}
proc g_malloc*(nBytes: gsize): gpointer {.importc, cdecl.}
proc g_malloc0*(nBytes: gsize): gpointer {.importc, cdecl.}
proc g_strdup*(str: cstring): cstring {.importc, cdecl.}
proc g_strdup_printf*(format: cstring): cstring {.importc, cdecl, varargs.}
proc g_strcmp0*(str1: cstring, str2: cstring): gint {.importc, cdecl.}

# ============================================================================
# IDLE AND TIMEOUT FUNCTIONS
# ============================================================================

proc g_timeout_add*(interval: guint, function: GSourceFunc, data: gpointer): guint {.importc, cdecl.}
proc g_timeout_add_seconds*(interval: guint, function: GSourceFunc, data: gpointer): guint {.importc, cdecl.}
proc g_idle_add*(function: GSourceFunc, data: gpointer): guint {.importc, cdecl.}
proc g_source_remove*(tag: guint): gboolean {.importc, cdecl.}

# ============================================================================
# MAIN LOOP
# ============================================================================

proc g_main_loop_new*(context: pointer, isRunning: gboolean): pointer {.importc, cdecl.}
proc g_main_loop_run*(loop: pointer) {.importc, cdecl.}
proc g_main_loop_quit*(loop: pointer) {.importc, cdecl.}

# ============================================================================
# TREE MODEL & STORE
# WARNING: These APIs are deprecated in GTK4 and removed when GTK_DISABLE_DEPRECATED is defined.
# Consider using GtkListView, GtkColumnView, or GtkTreeExpander instead.
# ============================================================================

when not defined(GTK_DISABLE_DEPRECATED):
  proc gtk_list_store_new*(nColumns: gint): GtkListStore {.importc, cdecl, varargs.}
  proc gtk_list_store_newv*(nColumns: gint, types: ptr GType): GtkListStore {.importc, cdecl.}
  proc gtk_list_store_append*(listStore: GtkListStore, iter: ptr GtkTreeIter) {.importc, cdecl.}
  proc gtk_list_store_prepend*(listStore: GtkListStore, iter: ptr GtkTreeIter) {.importc, cdecl.}
  proc gtk_list_store_insert*(listStore: GtkListStore, iter: ptr GtkTreeIter, position: gint) {.importc, cdecl.}
  proc gtk_list_store_remove*(listStore: GtkListStore, iter: ptr GtkTreeIter): gboolean {.importc, cdecl.}
  proc gtk_list_store_clear*(listStore: GtkListStore) {.importc, cdecl.}
  proc gtk_list_store_set*(listStore: GtkListStore, iter: ptr GtkTreeIter) {.importc, cdecl, varargs.}
  proc gtk_tree_store_new*(nColumns: gint): GtkTreeStore {.importc, cdecl, varargs.}
  proc gtk_tree_store_append*(treeStore: GtkTreeStore, iter: ptr GtkTreeIter, parent: ptr GtkTreeIter) {.importc, cdecl.}
  proc gtk_tree_store_prepend*(treeStore: GtkTreeStore, iter: ptr GtkTreeIter, parent: ptr GtkTreeIter) {.importc, cdecl.}
  proc gtk_tree_store_insert*(treeStore: GtkTreeStore, iter: ptr GtkTreeIter, parent: ptr GtkTreeIter, position: gint) {.importc, cdecl.}
  proc gtk_tree_store_remove*(treeStore: GtkTreeStore, iter: ptr GtkTreeIter): gboolean {.importc, cdecl.}
  proc gtk_tree_store_clear*(treeStore: GtkTreeStore) {.importc, cdecl.}
  proc gtk_tree_store_set*(treeStore: GtkTreeStore, iter: ptr GtkTreeIter) {.importc, cdecl, varargs.}

# ============================================================================
# TREE VIEW
# WARNING: TreeView is deprecated in GTK4. Use GtkColumnView instead.
# ============================================================================

when not defined(GTK_DISABLE_DEPRECATED):
  proc gtk_tree_view_new*(): GtkTreeView {.importc, cdecl.}
  proc gtk_tree_view_new_with_model*(model: GtkTreeModel): GtkTreeView {.importc, cdecl.}
  proc gtk_tree_view_get_model*(treeView: GtkTreeView): GtkTreeModel {.importc, cdecl.}
  proc gtk_tree_view_set_model*(treeView: GtkTreeView, model: GtkTreeModel) {.importc, cdecl.}
  proc gtk_tree_view_append_column*(treeView: GtkTreeView, column: GtkTreeViewColumn): gint {.importc, cdecl.}
  proc gtk_tree_view_remove_column*(treeView: GtkTreeView, column: GtkTreeViewColumn): gint {.importc, cdecl.}
  proc gtk_tree_view_insert_column*(treeView: GtkTreeView, column: GtkTreeViewColumn, position: gint): gint {.importc, cdecl.}
  proc gtk_tree_view_get_selection*(treeView: GtkTreeView): GtkTreeSelection {.importc, cdecl.}
  proc gtk_tree_view_set_headers_visible*(treeView: GtkTreeView, headersVisible: gboolean) {.importc, cdecl.}
  proc gtk_tree_view_get_headers_visible*(treeView: GtkTreeView): gboolean {.importc, cdecl.}
  proc gtk_tree_view_collapse_all*(treeView: GtkTreeView) {.importc, cdecl.}
  proc gtk_tree_view_expand_all*(treeView: GtkTreeView) {.importc, cdecl.}

# ============================================================================
# TREE VIEW COLUMN
# WARNING: TreeViewColumn is deprecated in GTK4.
# ============================================================================

when not defined(GTK_DISABLE_DEPRECATED):
  proc gtk_tree_view_column_new*(): GtkTreeViewColumn {.importc, cdecl.}
  proc gtk_tree_view_column_new_with_attributes*(title: cstring, cell: GtkCellRenderer): GtkTreeViewColumn {.importc, cdecl, varargs.}
  proc gtk_tree_view_column_pack_start*(treeColumn: GtkTreeViewColumn, cell: GtkCellRenderer, expand: gboolean) {.importc, cdecl.}
  proc gtk_tree_view_column_pack_end*(treeColumn: GtkTreeViewColumn, cell: GtkCellRenderer, expand: gboolean) {.importc, cdecl.}
  proc gtk_tree_view_column_clear*(treeColumn: GtkTreeViewColumn) {.importc, cdecl.}
  proc gtk_tree_view_column_add_attribute*(treeColumn: GtkTreeViewColumn, cellRenderer: GtkCellRenderer, attribute: cstring, column: gint) {.importc, cdecl.}
  proc gtk_tree_view_column_set_title*(treeColumn: GtkTreeViewColumn, title: cstring) {.importc, cdecl.}
  proc gtk_tree_view_column_get_title*(treeColumn: GtkTreeViewColumn): cstring {.importc, cdecl.}
  proc gtk_tree_view_column_set_resizable*(treeColumn: GtkTreeViewColumn, resizable: gboolean) {.importc, cdecl.}
  proc gtk_tree_view_column_get_resizable*(treeColumn: GtkTreeViewColumn): gboolean {.importc, cdecl.}
  proc gtk_tree_view_column_set_visible*(treeColumn: GtkTreeViewColumn, visible: gboolean) {.importc, cdecl.}
  proc gtk_tree_view_column_get_visible*(treeColumn: GtkTreeViewColumn): gboolean {.importc, cdecl.}

# ============================================================================
# CELL RENDERER
# WARNING: CellRenderer is deprecated in GTK4.
# ============================================================================

when not defined(GTK_DISABLE_DEPRECATED):
  proc gtk_cell_renderer_text_new*(): GtkCellRendererText {.importc, cdecl.}
  proc gtk_cell_renderer_toggle_new*(): GtkCellRendererToggle {.importc, cdecl.}
  proc gtk_cell_renderer_pixbuf_new*(): GtkCellRendererPixbuf {.importc, cdecl.}

when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_cell_renderer_toggle_set_active*(toggle: GtkCellRendererToggle, setting: gboolean) {.importc, cdecl.}
  proc gtk_cell_renderer_toggle_get_active*(toggle: GtkCellRendererToggle): gboolean {.importc, cdecl.}
  proc gtk_cell_renderer_toggle_set_radio*(toggle: GtkCellRendererToggle, radio: gboolean) {.importc, cdecl.}
  proc gtk_cell_renderer_toggle_get_radio*(toggle: GtkCellRendererToggle): gboolean {.importc, cdecl.}

  # ============================================================================
  # TREE SELECTION
  # ============================================================================

  proc gtk_tree_selection_set_mode*(selection: GtkTreeSelection, `type`: GtkSelectionMode) {.importc, cdecl.}
  proc gtk_tree_selection_get_mode*(selection: GtkTreeSelection): GtkSelectionMode {.importc, cdecl.}
  proc gtk_tree_selection_get_selected*(selection: GtkTreeSelection, model: ptr GtkTreeModel, iter: ptr GtkTreeIter): gboolean {.importc, cdecl.}
  proc gtk_tree_selection_select_iter*(selection: GtkTreeSelection, iter: ptr GtkTreeIter) {.importc, cdecl.}
  proc gtk_tree_selection_unselect_iter*(selection: GtkTreeSelection, iter: ptr GtkTreeIter) {.importc, cdecl.}
  proc gtk_tree_selection_select_all*(selection: GtkTreeSelection) {.importc, cdecl.}
  proc gtk_tree_selection_unselect_all*(selection: GtkTreeSelection) {.importc, cdecl.}

  # ============================================================================
  # TREE PATH
  # ============================================================================

  proc gtk_tree_path_new*(): GtkTreePath {.importc, cdecl.}
  proc gtk_tree_path_new_from_string*(path: cstring): GtkTreePath {.importc, cdecl.}
  proc gtk_tree_path_free*(path: GtkTreePath) {.importc, cdecl.}
  proc gtk_tree_path_to_string*(path: GtkTreePath): cstring {.importc, cdecl.}

  # ============================================================================
  # TREE MODEL
  # ============================================================================

  proc gtk_tree_model_get_iter*(treeModel: GtkTreeModel, iter: ptr GtkTreeIter, path: GtkTreePath): gboolean {.importc, cdecl.}
  proc gtk_tree_model_get_path*(treeModel: GtkTreeModel, iter: ptr GtkTreeIter): GtkTreePath {.importc, cdecl.}
  proc gtk_tree_model_get_value*(treeModel: GtkTreeModel, iter: ptr GtkTreeIter, column: gint, value: GValue) {.importc, cdecl.}
  proc gtk_tree_model_iter_next*(treeModel: GtkTreeModel, iter: ptr GtkTreeIter): gboolean {.importc, cdecl.}
  proc gtk_tree_model_iter_previous*(treeModel: GtkTreeModel, iter: ptr GtkTreeIter): gboolean {.importc, cdecl.}
  proc gtk_tree_model_iter_children*(treeModel: GtkTreeModel, iter: ptr GtkTreeIter, parent: ptr GtkTreeIter): gboolean {.importc, cdecl.}
  proc gtk_tree_model_iter_has_child*(treeModel: GtkTreeModel, iter: ptr GtkTreeIter): gboolean {.importc, cdecl.}
  proc gtk_tree_model_iter_n_children*(treeModel: GtkTreeModel, iter: ptr GtkTreeIter): gint {.importc, cdecl.}
  proc gtk_tree_model_iter_nth_child*(treeModel: GtkTreeModel, iter: ptr GtkTreeIter, parent: ptr GtkTreeIter, n: gint): gboolean {.importc, cdecl.}
  proc gtk_tree_model_iter_parent*(treeModel: GtkTreeModel, iter: ptr GtkTreeIter, child: ptr GtkTreeIter): gboolean {.importc, cdecl.}
  proc gtk_tree_model_get_iter_first*(treeModel: GtkTreeModel, iter: ptr GtkTreeIter): gboolean {.importc, cdecl.}
  proc gtk_tree_model_get_string_from_iter*(treeModel: GtkTreeModel, iter: ptr GtkTreeIter): cstring {.importc, cdecl.}


# ============================================================================
# SCALE BUTTON & VOLUME BUTTON
# ============================================================================

proc gtk_scale_button_new*(min: gdouble, max: gdouble, step: gdouble, icons: ptr cstring): GtkScaleButton {.importc, cdecl.}
proc gtk_scale_button_set_adjustment*(button: GtkScaleButton, adjustment: GtkAdjustment) {.importc, cdecl.}
proc gtk_scale_button_get_adjustment*(button: GtkScaleButton): GtkAdjustment {.importc, cdecl.}
proc gtk_scale_button_set_value*(button: GtkScaleButton, value: gdouble) {.importc, cdecl.}
proc gtk_scale_button_get_value*(button: GtkScaleButton): gdouble {.importc, cdecl.}

when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_volume_button_new*(): GtkVolumeButton {.importc, cdecl.}

  # ============================================================================
  # LOCK BUTTON
  # ============================================================================

  proc gtk_lock_button_new*(permission: pointer): GtkLockButton {.importc, cdecl.}
  proc gtk_lock_button_get_permission*(button: GtkLockButton): pointer {.importc, cdecl.}
  proc gtk_lock_button_set_permission*(button: GtkLockButton, permission: pointer) {.importc, cdecl.}

# ============================================================================
# TEXT TAG
# ============================================================================

proc gtk_text_tag_new*(name: cstring): GtkTextTag {.importc, cdecl.}
proc gtk_text_tag_set_priority*(tag: GtkTextTag, priority: gint) {.importc, cdecl.}
proc gtk_text_tag_get_priority*(tag: GtkTextTag): gint {.importc, cdecl.}

proc gtk_text_tag_table_new*(): GtkTextTagTable {.importc, cdecl.}
proc gtk_text_tag_table_add*(table: GtkTextTagTable, tag: GtkTextTag): gboolean {.importc, cdecl.}
proc gtk_text_tag_table_remove*(table: GtkTextTagTable, tag: GtkTextTag) {.importc, cdecl.}
proc gtk_text_tag_table_lookup*(table: GtkTextTagTable, name: cstring): GtkTextTag {.importc, cdecl.}
proc gtk_text_tag_table_get_size*(table: GtkTextTagTable): gint {.importc, cdecl.}

# ============================================================================
# TEXT MARK
# ============================================================================

proc gtk_text_mark_new*(name: cstring, leftGravity: gboolean): GtkTextMark {.importc, cdecl.}
proc gtk_text_mark_set_visible*(mark: GtkTextMark, setting: gboolean) {.importc, cdecl.}
proc gtk_text_mark_get_visible*(mark: GtkTextMark): gboolean {.importc, cdecl.}
proc gtk_text_mark_get_deleted*(mark: GtkTextMark): gboolean {.importc, cdecl.}
proc gtk_text_mark_get_name*(mark: GtkTextMark): cstring {.importc, cdecl.}
proc gtk_text_mark_get_buffer*(mark: GtkTextMark): GtkTextBuffer {.importc, cdecl.}
proc gtk_text_mark_get_left_gravity*(mark: GtkTextMark): gboolean {.importc, cdecl.}



# ============================================================================
# TEXT ITER
# ============================================================================

proc gtk_text_iter_get_offset*(iter: ptr GtkTextIter): gint {.importc, cdecl.}
proc gtk_text_iter_get_line*(iter: ptr GtkTextIter): gint {.importc, cdecl.}
proc gtk_text_iter_get_line_offset*(iter: ptr GtkTextIter): gint {.importc, cdecl.}
proc gtk_text_iter_get_line_index*(iter: ptr GtkTextIter): gint {.importc, cdecl.}
proc gtk_text_iter_get_visible_line_index*(iter: ptr GtkTextIter): gint {.importc, cdecl.}
proc gtk_text_iter_get_visible_line_offset*(iter: ptr GtkTextIter): gint {.importc, cdecl.}
proc gtk_text_iter_get_char*(iter: ptr GtkTextIter): gunichar {.importc, cdecl.}
proc gtk_text_iter_get_slice*(start: ptr GtkTextIter, `end`: ptr GtkTextIter): cstring {.importc, cdecl.}
proc gtk_text_iter_get_text*(start: ptr GtkTextIter, `end`: ptr GtkTextIter): cstring {.importc, cdecl.}
proc gtk_text_iter_get_visible_slice*(start: ptr GtkTextIter, `end`: ptr GtkTextIter): cstring {.importc, cdecl.}
proc gtk_text_iter_get_visible_text*(start: ptr GtkTextIter, `end`: ptr GtkTextIter): cstring {.importc, cdecl.}
proc gtk_text_iter_forward_char*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_char*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_chars*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_chars*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_line*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_line*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_lines*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_lines*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_word_end*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_word_start*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_word_ends*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_word_starts*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_visible_word_end*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_visible_word_start*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_visible_word_ends*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_visible_word_starts*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_sentence_end*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_sentence_start*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_sentence_ends*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_sentence_starts*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_cursor_position*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_cursor_position*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_cursor_positions*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_cursor_positions*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_visible_cursor_position*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_visible_cursor_position*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_visible_cursor_positions*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_visible_cursor_positions*(iter: ptr GtkTextIter, count: gint): gboolean {.importc, cdecl.}
proc gtk_text_iter_set_offset*(iter: ptr GtkTextIter, charOffset: gint) {.importc, cdecl.}
proc gtk_text_iter_set_line*(iter: ptr GtkTextIter, lineNumber: gint) {.importc, cdecl.}
proc gtk_text_iter_set_line_offset*(iter: ptr GtkTextIter, charOnLine: gint) {.importc, cdecl.}
proc gtk_text_iter_set_line_index*(iter: ptr GtkTextIter, byteOnLine: gint) {.importc, cdecl.}
proc gtk_text_iter_set_visible_line_index*(iter: ptr GtkTextIter, byteOnLine: gint) {.importc, cdecl.}
proc gtk_text_iter_set_visible_line_offset*(iter: ptr GtkTextIter, charOnLine: gint) {.importc, cdecl.}
proc gtk_text_iter_forward_to_end*(iter: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_iter_forward_to_line_end*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_to_tag_toggle*(iter: ptr GtkTextIter, tag: GtkTextTag): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_to_tag_toggle*(iter: ptr GtkTextIter, tag: GtkTextTag): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_search*(iter: ptr GtkTextIter, str: cstring, flags: gint, matchStart: ptr GtkTextIter, matchEnd: ptr GtkTextIter, limit: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_search*(iter: ptr GtkTextIter, str: cstring, flags: gint, matchStart: ptr GtkTextIter, matchEnd: ptr GtkTextIter, limit: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_equal*(lhs: ptr GtkTextIter, rhs: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_compare*(lhs: ptr GtkTextIter, rhs: ptr GtkTextIter): gint {.importc, cdecl.}
proc gtk_text_iter_in_range*(iter: ptr GtkTextIter, start: ptr GtkTextIter, `end`: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_starts_word*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_ends_word*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_inside_word*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_starts_line*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_ends_line*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_starts_sentence*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_ends_sentence*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_inside_sentence*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_is_cursor_position*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_get_chars_in_line*(iter: ptr GtkTextIter): gint {.importc, cdecl.}
proc gtk_text_iter_get_bytes_in_line*(iter: ptr GtkTextIter): gint {.importc, cdecl.}
proc gtk_text_iter_is_end*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_is_start*(iter: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_can_insert*(iter: ptr GtkTextIter, defaultEditability: gboolean): gboolean {.importc, cdecl.}
proc gtk_text_iter_editable*(iter: ptr GtkTextIter, defaultSetting: gboolean): gboolean {.importc, cdecl.}

# ============================================================================
# TEXT BUFFER (дополнительные функции)
# ============================================================================

proc gtk_text_buffer_add_selection_clipboard*(buffer: GtkTextBuffer, clipboard: GdkClipboard) {.importc, cdecl.}
proc gtk_text_buffer_remove_selection_clipboard*(buffer: GtkTextBuffer, clipboard: GdkClipboard) {.importc, cdecl.}
proc gtk_text_buffer_insert_with_tags*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, text: cstring, len: gint, firstTag: GtkTextTag) {.importc, cdecl, varargs.}
proc gtk_text_buffer_insert_with_tags_by_name*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, text: cstring, len: gint, firstTagName: cstring) {.importc, cdecl, varargs.}
proc gtk_text_buffer_create_tag*(buffer: GtkTextBuffer, tagName: cstring, firstPropertyName: cstring): GtkTextTag {.importc, cdecl, varargs.}




# ============================================================================
# EDITABLE
# ============================================================================
proc gtk_editable_get_text*(editable: pointer): cstring {.importc, cdecl.}
proc gtk_editable_set_text*(editable: pointer, text: cstring) {.importc, cdecl.}
proc gtk_editable_get_chars*(editable: pointer, startPos: gint, endPos: gint): cstring {.importc, cdecl.}
proc gtk_editable_insert_text*(editable: pointer, text: cstring, length: gint, position: ptr gint) {.importc, cdecl.}
proc gtk_editable_delete_text*(editable: pointer, startPos: gint, endPos: gint) {.importc, cdecl.}
proc gtk_editable_get_selection_bounds*(editable: pointer, startPos: ptr gint, endPos: ptr gint): gboolean {.importc, cdecl.}
proc gtk_editable_delete_selection*(editable: pointer) {.importc, cdecl.}
proc gtk_editable_set_position*(editable: pointer, position: gint) {.importc, cdecl.}
proc gtk_editable_get_position*(editable: pointer): gint {.importc, cdecl.}
proc gtk_editable_get_editable*(editable: pointer): gboolean {.importc, cdecl.}
proc gtk_editable_set_editable*(editable: pointer, isEditable: gboolean) {.importc, cdecl.}
proc gtk_editable_select_region*(editable: pointer, startPos: gint, endPos: gint) {.importc, cdecl.}
proc gtk_editable_get_alignment*(editable: pointer): gfloat {.importc, cdecl.}
proc gtk_editable_set_alignment*(editable: pointer, xalign: gfloat) {.importc, cdecl.}
proc gtk_editable_get_width_chars*(editable: pointer): gint {.importc, cdecl.}
proc gtk_editable_set_width_chars*(editable: pointer, nChars: gint) {.importc, cdecl.}
proc gtk_editable_get_max_width_chars*(editable: pointer): gint {.importc, cdecl.}
proc gtk_editable_set_max_width_chars*(editable: pointer, nChars: gint) {.importc, cdecl.}
proc gtk_editable_get_enable_undo*(editable: pointer): gboolean {.importc, cdecl.}
proc gtk_editable_set_enable_undo*(editable: pointer, enableUndo: gboolean) {.importc, cdecl.}


# ============================================================================
# MENU MODEL & POPOVER MENU
# ============================================================================
proc gtk_popover_menu_new_from_model*(model: GMenuModel): GtkPopoverMenu {.importc, cdecl.}
proc gtk_popover_menu_new_from_model_full*(model: GMenuModel, flags: gint): GtkPopoverMenu {.importc, cdecl.}
proc gtk_popover_menu_set_menu_model*(popover: GtkPopoverMenu, model: GMenuModel) {.importc, cdecl.}
proc gtk_popover_menu_get_menu_model*(popover: GtkPopoverMenu): GMenuModel {.importc, cdecl.}
proc gtk_popover_menu_add_child*(popover: GtkPopoverMenu, child: GtkWidget, id: cstring): gboolean {.importc, cdecl.}
proc gtk_popover_menu_remove_child*(popover: GtkPopoverMenu, child: GtkWidget): gboolean {.importc, cdecl.}


# ============================================================================
# REVEALER
# ============================================================================
type
  GtkRevealer* = pointer
  GtkRevealerTransitionType* {.size: sizeof(cint).} = enum
    GTK_REVEALER_TRANSITION_TYPE_NONE = 0
    GTK_REVEALER_TRANSITION_TYPE_CROSSFADE = 1
    GTK_REVEALER_TRANSITION_TYPE_SLIDE_RIGHT = 2
    GTK_REVEALER_TRANSITION_TYPE_SLIDE_LEFT = 3
    GTK_REVEALER_TRANSITION_TYPE_SLIDE_UP = 4
    GTK_REVEALER_TRANSITION_TYPE_SLIDE_DOWN = 5
    GTK_REVEALER_TRANSITION_TYPE_SWING_RIGHT = 6
    GTK_REVEALER_TRANSITION_TYPE_SWING_LEFT = 7
    GTK_REVEALER_TRANSITION_TYPE_SWING_UP = 8
    GTK_REVEALER_TRANSITION_TYPE_SWING_DOWN = 9
    GTK_REVEALER_TRANSITION_TYPE_FADE_SLIDE_RIGHT = 10
    GTK_REVEALER_TRANSITION_TYPE_FADE_SLIDE_LEFT = 11
    GTK_REVEALER_TRANSITION_TYPE_FADE_SLIDE_UP = 12
    GTK_REVEALER_TRANSITION_TYPE_FADE_SLIDE_DOWN = 13
proc gtk_revealer_new*(): GtkRevealer {.importc, cdecl.}
proc gtk_revealer_set_reveal_child*(revealer: GtkRevealer, revealChild: gboolean) {.importc, cdecl.}
proc gtk_revealer_get_reveal_child*(revealer: GtkRevealer): gboolean {.importc, cdecl.}
proc gtk_revealer_get_child_revealed*(revealer: GtkRevealer): gboolean {.importc, cdecl.}
proc gtk_revealer_set_transition_duration*(revealer: GtkRevealer, duration: guint) {.importc, cdecl.}
proc gtk_revealer_get_transition_duration*(revealer: GtkRevealer): guint {.importc, cdecl.}
proc gtk_revealer_set_transition_type*(revealer: GtkRevealer, transition: GtkRevealerTransitionType) {.importc, cdecl.}
proc gtk_revealer_get_transition_type*(revealer: GtkRevealer): GtkRevealerTransitionType {.importc, cdecl.}
proc gtk_revealer_set_child*(revealer: GtkRevealer, child: GtkWidget) {.importc, cdecl.}
proc gtk_revealer_get_child*(revealer: GtkRevealer): GtkWidget {.importc, cdecl.}


# ============================================================================
# GESTURE & EVENT CONTROLLERS
# ============================================================================
type
  GtkEventController* = pointer
  GtkGesture* = pointer
  GtkGestureSingle* = pointer
  GtkGestureClick* = pointer
  GtkGestureDrag* = pointer
  GtkGestureLongPress* = pointer
  GtkGestureSwipe* = pointer
  GtkGestureRotate* = pointer
  GtkGestureZoom* = pointer
  GtkEventControllerKey* = pointer
  GtkEventControllerFocus* = pointer
  GtkEventControllerMotion* = pointer
  GtkEventControllerScroll* = pointer
  GtkDropTarget* = pointer
  GtkDragSource* = pointer
proc gtk_gesture_click_new*(): GtkGestureClick {.importc, cdecl.}
# Управление кнопкой мыши принадлежит родительскому классу GtkGestureSingle,
# от которого наследуется GtkGestureClick — см. gtk_gesture_single_set_button/
# get_button ниже.
proc gtk_gesture_drag_new*(): GtkGestureDrag {.importc, cdecl.}
proc gtk_gesture_drag_get_start_point*(gesture: GtkGestureDrag, x: ptr gdouble, y: ptr gdouble): gboolean {.importc, cdecl.}
proc gtk_gesture_drag_get_offset*(gesture: GtkGestureDrag, x: ptr gdouble, y: ptr gdouble): gboolean {.importc, cdecl.}
proc gtk_gesture_long_press_new*(): GtkGestureLongPress {.importc, cdecl.}
proc gtk_gesture_long_press_set_delay_factor*(gesture: GtkGestureLongPress, delayFactor: gdouble) {.importc, cdecl.}
proc gtk_gesture_long_press_get_delay_factor*(gesture: GtkGestureLongPress): gdouble {.importc, cdecl.}
proc gtk_gesture_swipe_new*(): GtkGestureSwipe {.importc, cdecl.}
proc gtk_gesture_swipe_get_velocity*(gesture: GtkGestureSwipe, velocityX: ptr gdouble, velocityY: ptr gdouble): gboolean {.importc, cdecl.}
proc gtk_gesture_rotate_new*(): GtkGestureRotate {.importc, cdecl.}
proc gtk_gesture_rotate_get_angle_delta*(gesture: GtkGestureRotate): gdouble {.importc, cdecl.}
proc gtk_gesture_zoom_new*(): GtkGestureZoom {.importc, cdecl.}
proc gtk_gesture_zoom_get_scale_delta*(gesture: GtkGestureZoom): gdouble {.importc, cdecl.}
proc gtk_event_controller_key_new*(): GtkEventControllerKey {.importc, cdecl.}
proc gtk_event_controller_key_set_im_context*(controller: GtkEventControllerKey, imContext: pointer) {.importc, cdecl.}
proc gtk_event_controller_key_get_im_context*(controller: GtkEventControllerKey): pointer {.importc, cdecl.}
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_event_controller_key_forward*(controller: GtkEventControllerKey, widget: GtkWidget): gboolean {.importc, cdecl.}
proc gtk_event_controller_key_get_group*(controller: GtkEventControllerKey): guint {.importc, cdecl.}
proc gtk_event_controller_focus_new*(): GtkEventControllerFocus {.importc, cdecl.}
proc gtk_event_controller_focus_contains_focus*(controller: GtkEventControllerFocus): gboolean {.importc, cdecl.}
proc gtk_event_controller_focus_is_focus*(controller: GtkEventControllerFocus): gboolean {.importc, cdecl.}
proc gtk_event_controller_motion_new*(): GtkEventControllerMotion {.importc, cdecl.}
proc gtk_event_controller_motion_contains_pointer*(controller: GtkEventControllerMotion): gboolean {.importc, cdecl.}
proc gtk_event_controller_motion_is_pointer*(controller: GtkEventControllerMotion): gboolean {.importc, cdecl.}
proc gtk_event_controller_scroll_new*(flags: gint): GtkEventControllerScroll {.importc, cdecl.}
proc gtk_event_controller_scroll_set_flags*(controller: GtkEventControllerScroll, flags: gint) {.importc, cdecl.}
proc gtk_event_controller_scroll_get_flags*(controller: GtkEventControllerScroll): gint {.importc, cdecl.}
proc gtk_event_controller_scroll_get_unit*(controller: GtkEventControllerScroll): gint {.importc, cdecl.}
proc gtk_widget_add_controller*(widget: GtkWidget, controller: GtkEventController) {.importc, cdecl.}
proc gtk_widget_remove_controller*(widget: GtkWidget, controller: GtkEventController) {.importc, cdecl.}
proc gtk_event_controller_get_widget*(controller: GtkEventController): GtkWidget {.importc, cdecl.}
proc gtk_event_controller_reset*(controller: GtkEventController) {.importc, cdecl.}
proc gtk_event_controller_get_propagation_phase*(controller: GtkEventController): gint {.importc, cdecl.}
proc gtk_event_controller_set_propagation_phase*(controller: GtkEventController, phase: gint) {.importc, cdecl.}
proc gtk_event_controller_get_propagation_limit*(controller: GtkEventController): gint {.importc, cdecl.}
proc gtk_event_controller_set_propagation_limit*(controller: GtkEventController, limit: gint) {.importc, cdecl.}
proc gtk_event_controller_get_name*(controller: GtkEventController): cstring {.importc, cdecl.}
proc gtk_event_controller_set_name*(controller: GtkEventController, name: cstring) {.importc, cdecl.}
proc gtk_gesture_get_device*(gesture: GtkGesture): pointer {.importc, cdecl.}
proc gtk_gesture_is_active*(gesture: GtkGesture): gboolean {.importc, cdecl.}
proc gtk_gesture_is_recognized*(gesture: GtkGesture): gboolean {.importc, cdecl.}
proc gtk_gesture_get_sequence_state*(gesture: GtkGesture, sequence: pointer): gint {.importc, cdecl.}
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_gesture_set_sequence_state*(gesture: GtkGesture, sequence: pointer, state: gint): gboolean {.importc, cdecl.}
proc gtk_gesture_set_state*(gesture: GtkGesture, state: gint): gboolean {.importc, cdecl.}
proc gtk_gesture_get_sequences*(gesture: GtkGesture): pointer {.importc, cdecl.}
proc gtk_gesture_get_last_updated_sequence*(gesture: GtkGesture): pointer {.importc, cdecl.}
proc gtk_gesture_get_last_event*(gesture: GtkGesture, sequence: pointer): GdkEvent {.importc, cdecl.}
proc gtk_gesture_get_point*(gesture: GtkGesture, sequence: pointer, x: ptr gdouble, y: ptr gdouble): gboolean {.importc, cdecl.}
proc gtk_gesture_get_bounding_box*(gesture: GtkGesture, rect: pointer): gboolean {.importc, cdecl.}
proc gtk_gesture_get_bounding_box_center*(gesture: GtkGesture, x: ptr gdouble, y: ptr gdouble): gboolean {.importc, cdecl.}
proc gtk_gesture_group*(groupGesture: GtkGesture, gesture: GtkGesture) {.importc, cdecl.}
proc gtk_gesture_ungroup*(gesture: GtkGesture) {.importc, cdecl.}
proc gtk_gesture_get_group*(gesture: GtkGesture): pointer {.importc, cdecl.}
proc gtk_gesture_is_grouped_with*(gesture: GtkGesture, other: GtkGesture): gboolean {.importc, cdecl.}
proc gtk_gesture_single_get_touch_only*(gesture: GtkGestureSingle): gboolean {.importc, cdecl.}
proc gtk_gesture_single_set_touch_only*(gesture: GtkGestureSingle, touchOnly: gboolean) {.importc, cdecl.}
proc gtk_gesture_single_get_exclusive*(gesture: GtkGestureSingle): gboolean {.importc, cdecl.}
proc gtk_gesture_single_set_exclusive*(gesture: GtkGestureSingle, exclusive: gboolean) {.importc, cdecl.}
proc gtk_gesture_single_get_button*(gesture: GtkGestureSingle): guint {.importc, cdecl.}
proc gtk_gesture_single_set_button*(gesture: GtkGestureSingle, button: guint) {.importc, cdecl.}
proc gtk_gesture_single_get_current_button*(gesture: GtkGestureSingle): guint {.importc, cdecl.}
proc gtk_gesture_single_get_current_sequence*(gesture: GtkGestureSingle): pointer {.importc, cdecl.}


# ============================================================================
# DRAG AND DROP
# ============================================================================
proc gtk_drag_source_new*(): GtkDragSource {.importc, cdecl.}
proc gtk_drag_source_set_actions*(source: GtkDragSource, actions: gint) {.importc, cdecl.}
proc gtk_drag_source_get_actions*(source: GtkDragSource): gint {.importc, cdecl.}
proc gtk_drag_source_set_content*(source: GtkDragSource, content: pointer) {.importc, cdecl.}
proc gtk_drag_source_get_content*(source: GtkDragSource): pointer {.importc, cdecl.}
proc gtk_drag_source_set_icon*(source: GtkDragSource, paintable: pointer, hotX: gint, hotY: gint) {.importc, cdecl.}
proc gtk_drag_source_drag_cancel*(source: GtkDragSource) {.importc, cdecl.}
proc gtk_drag_source_get_drag*(source: GtkDragSource): pointer {.importc, cdecl.}
proc gtk_drop_target_new*(contentType: GType, actions: gint): GtkDropTarget {.importc, cdecl.}
proc gtk_drop_target_set_gtypes*(target: GtkDropTarget, types: ptr GType, nTypes: gsize) {.importc, cdecl.}
proc gtk_drop_target_get_gtypes*(target: GtkDropTarget, nTypes: ptr gsize): ptr GType {.importc, cdecl.}
proc gtk_drop_target_set_actions*(target: GtkDropTarget, actions: gint) {.importc, cdecl.}
proc gtk_drop_target_get_actions*(target: GtkDropTarget): gint {.importc, cdecl.}
proc gtk_drop_target_set_preload*(target: GtkDropTarget, preload: gboolean) {.importc, cdecl.}
proc gtk_drop_target_get_preload*(target: GtkDropTarget): gboolean {.importc, cdecl.}
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_drop_target_get_drop*(target: GtkDropTarget): pointer {.importc, cdecl.}
proc gtk_drop_target_get_value*(target: GtkDropTarget): GValue {.importc, cdecl.}
proc gtk_drop_target_get_formats*(target: GtkDropTarget): pointer {.importc, cdecl.}
proc gtk_drop_target_get_current_drop*(target: GtkDropTarget): pointer {.importc, cdecl.}
proc gtk_drop_target_reject*(target: GtkDropTarget) {.importc, cdecl.}


# ============================================================================
# SHORTCUTS
# ============================================================================
type
  GtkShortcut* = pointer
  GtkShortcutController* = pointer
  GtkShortcutTrigger* = pointer
  GtkShortcutAction* = pointer
proc gtk_shortcut_controller_new*(): GtkShortcutController {.importc, cdecl.}
proc gtk_shortcut_controller_new_for_model*(model: pointer): GtkShortcutController {.importc, cdecl.}
proc gtk_shortcut_controller_set_mnemonics_modifiers*(controller: GtkShortcutController, modifiers: gint) {.importc, cdecl.}
proc gtk_shortcut_controller_get_mnemonics_modifiers*(controller: GtkShortcutController): gint {.importc, cdecl.}
proc gtk_shortcut_controller_set_scope*(controller: GtkShortcutController, scope: gint) {.importc, cdecl.}
proc gtk_shortcut_controller_get_scope*(controller: GtkShortcutController): gint {.importc, cdecl.}
proc gtk_shortcut_controller_add_shortcut*(controller: GtkShortcutController, shortcut: GtkShortcut) {.importc, cdecl.}
proc gtk_shortcut_controller_remove_shortcut*(controller: GtkShortcutController, shortcut: GtkShortcut) {.importc, cdecl.}
proc gtk_shortcut_new*(trigger: GtkShortcutTrigger, action: GtkShortcutAction): GtkShortcut {.importc, cdecl.}
proc gtk_shortcut_get_trigger*(shortcut: GtkShortcut): GtkShortcutTrigger {.importc, cdecl.}
proc gtk_shortcut_set_trigger*(shortcut: GtkShortcut, trigger: GtkShortcutTrigger) {.importc, cdecl.}
proc gtk_shortcut_get_action*(shortcut: GtkShortcut): GtkShortcutAction {.importc, cdecl.}
proc gtk_shortcut_set_action*(shortcut: GtkShortcut, action: GtkShortcutAction) {.importc, cdecl.}
proc gtk_shortcut_get_arguments*(shortcut: GtkShortcut): GVariant {.importc, cdecl.}
proc gtk_shortcut_set_arguments*(shortcut: GtkShortcut, args: GVariant) {.importc, cdecl.}
proc gtk_shortcut_trigger_parse_string*(string: cstring): GtkShortcutTrigger {.importc, cdecl.}
proc gtk_shortcut_action_parse_string*(string: cstring): GtkShortcutAction {.importc, cdecl.}


# ============================================================================
# CONSTRAINT LAYOUT
# ============================================================================
type
  GtkConstraintLayout* = pointer
  GtkConstraint* = pointer
  GtkConstraintGuide* = pointer
proc gtk_constraint_layout_new*(): GtkConstraintLayout {.importc, cdecl.}
proc gtk_constraint_layout_add_constraint*(layout: GtkConstraintLayout, constraint: GtkConstraint) {.importc, cdecl.}
proc gtk_constraint_layout_remove_constraint*(layout: GtkConstraintLayout, constraint: GtkConstraint) {.importc, cdecl.}
proc gtk_constraint_layout_add_guide*(layout: GtkConstraintLayout, guide: GtkConstraintGuide) {.importc, cdecl.}
proc gtk_constraint_layout_remove_guide*(layout: GtkConstraintLayout, guide: GtkConstraintGuide) {.importc, cdecl.}
proc gtk_constraint_layout_remove_all_constraints*(layout: GtkConstraintLayout) {.importc, cdecl.}
proc gtk_constraint_new*(target: pointer, targetAttribute: gint, relation: gint, source: pointer, sourceAttribute: gint, multiplier: gdouble, constant: gdouble, strength: gint): GtkConstraint {.importc, cdecl.}
proc gtk_constraint_new_constant*(target: pointer, targetAttribute: gint, relation: gint, constant: gdouble, strength: gint): GtkConstraint {.importc, cdecl.}
proc gtk_constraint_get_target*(constraint: GtkConstraint): pointer {.importc, cdecl.}
proc gtk_constraint_get_target_attribute*(constraint: GtkConstraint): gint {.importc, cdecl.}
proc gtk_constraint_get_source*(constraint: GtkConstraint): pointer {.importc, cdecl.}
proc gtk_constraint_get_source_attribute*(constraint: GtkConstraint): gint {.importc, cdecl.}
proc gtk_constraint_get_relation*(constraint: GtkConstraint): gint {.importc, cdecl.}
proc gtk_constraint_get_multiplier*(constraint: GtkConstraint): gdouble {.importc, cdecl.}
proc gtk_constraint_get_constant*(constraint: GtkConstraint): gdouble {.importc, cdecl.}
proc gtk_constraint_get_strength*(constraint: GtkConstraint): gint {.importc, cdecl.}
proc gtk_constraint_is_required*(constraint: GtkConstraint): gboolean {.importc, cdecl.}
proc gtk_constraint_is_attached*(constraint: GtkConstraint): gboolean {.importc, cdecl.}
proc gtk_constraint_guide_new*(): GtkConstraintGuide {.importc, cdecl.}
proc gtk_constraint_guide_set_min_size*(guide: GtkConstraintGuide, width: gint, height: gint) {.importc, cdecl.}
proc gtk_constraint_guide_get_min_size*(guide: GtkConstraintGuide, width: ptr gint, height: ptr gint) {.importc, cdecl.}
proc gtk_constraint_guide_set_nat_size*(guide: GtkConstraintGuide, width: gint, height: gint) {.importc, cdecl.}
proc gtk_constraint_guide_get_nat_size*(guide: GtkConstraintGuide, width: ptr gint, height: ptr gint) {.importc, cdecl.}
proc gtk_constraint_guide_set_max_size*(guide: GtkConstraintGuide, width: gint, height: gint) {.importc, cdecl.}
proc gtk_constraint_guide_get_max_size*(guide: GtkConstraintGuide, width: ptr gint, height: ptr gint) {.importc, cdecl.}
proc gtk_constraint_guide_get_strength*(guide: GtkConstraintGuide): gint {.importc, cdecl.}
proc gtk_constraint_guide_set_strength*(guide: GtkConstraintGuide, strength: gint) {.importc, cdecl.}
proc gtk_constraint_guide_set_name*(guide: GtkConstraintGuide, name: cstring) {.importc, cdecl.}
proc gtk_constraint_guide_get_name*(guide: GtkConstraintGuide): cstring {.importc, cdecl.}


# ============================================================================
# WINDOW GROUP
# ============================================================================
type
  GtkWindowGroup* = pointer
proc gtk_window_group_new*(): GtkWindowGroup {.importc, cdecl.}
proc gtk_window_group_add_window*(windowGroup: GtkWindowGroup, window: GtkWindow) {.importc, cdecl.}
proc gtk_window_group_remove_window*(windowGroup: GtkWindowGroup, window: GtkWindow) {.importc, cdecl.}
proc gtk_window_group_list_windows*(windowGroup: GtkWindowGroup): pointer {.importc, cdecl.}


# ============================================================================
# NATIVE DIALOG
# ============================================================================
type
  GtkNativeDialog* = pointer
proc gtk_native_dialog_show*(nativeDialog: GtkNativeDialog) {.importc, cdecl.}
proc gtk_native_dialog_hide*(nativeDialog: GtkNativeDialog) {.importc, cdecl.}
proc gtk_native_dialog_destroy*(nativeDialog: GtkNativeDialog) {.importc, cdecl.}
proc gtk_native_dialog_get_visible*(nativeDialog: GtkNativeDialog): gboolean {.importc, cdecl.}
proc gtk_native_dialog_set_modal*(nativeDialog: GtkNativeDialog, modal: gboolean) {.importc, cdecl.}
proc gtk_native_dialog_get_modal*(nativeDialog: GtkNativeDialog): gboolean {.importc, cdecl.}
proc gtk_native_dialog_set_title*(nativeDialog: GtkNativeDialog, title: cstring) {.importc, cdecl.}
proc gtk_native_dialog_get_title*(nativeDialog: GtkNativeDialog): cstring {.importc, cdecl.}
proc gtk_native_dialog_set_transient_for*(nativeDialog: GtkNativeDialog, parent: GtkWindow) {.importc, cdecl.}
proc gtk_native_dialog_get_transient_for*(nativeDialog: GtkNativeDialog): GtkWindow {.importc, cdecl.}
proc gtk_native_get_surface*(window: GtkWindow): pointer {.importc, cdecl.}


# ============================================================================
# ALERT DIALOG
# ============================================================================
type
  GtkAlertDialog* = pointer
proc gtk_alert_dialog_new*(format: cstring): GtkAlertDialog {.importc, cdecl, varargs.}
proc gtk_alert_dialog_get_message*(dialog: GtkAlertDialog): cstring {.importc, cdecl.}
proc gtk_alert_dialog_set_message*(dialog: GtkAlertDialog, message: cstring) {.importc, cdecl.}
proc gtk_alert_dialog_get_detail*(dialog: GtkAlertDialog): cstring {.importc, cdecl.}
proc gtk_alert_dialog_set_detail*(dialog: GtkAlertDialog, detail: cstring) {.importc, cdecl.}
proc gtk_alert_dialog_get_buttons*(dialog: GtkAlertDialog): ptr cstring {.importc, cdecl.}
proc gtk_alert_dialog_set_buttons*(dialog: GtkAlertDialog, labels: ptr cstring) {.importc, cdecl.}
proc gtk_alert_dialog_get_cancel_button*(dialog: GtkAlertDialog): gint {.importc, cdecl.}
proc gtk_alert_dialog_set_cancel_button*(dialog: GtkAlertDialog, button: gint) {.importc, cdecl.}
proc gtk_alert_dialog_show*(dialog: GtkAlertDialog, parent: GtkWindow) {.importc, cdecl.}
proc gtk_alert_dialog_get_default_button*(dialog: GtkAlertDialog): gint {.importc, cdecl.}
proc gtk_alert_dialog_set_default_button*(dialog: GtkAlertDialog, button: gint) {.importc, cdecl.}
proc gtk_alert_dialog_get_modal*(dialog: GtkAlertDialog): gboolean {.importc, cdecl.}
proc gtk_alert_dialog_set_modal*(dialog: GtkAlertDialog, modal: gboolean) {.importc, cdecl.}
proc gtk_alert_dialog_choose*(dialog: GtkAlertDialog, parent: GtkWindow, cancellable: pointer, callback: pointer, userData: gpointer) {.importc, cdecl.}
proc gtk_alert_dialog_choose_finish*(dialog: GtkAlertDialog, result: pointer, error: ptr GError): gint {.importc, cdecl.}


# ============================================================================
# PRINT OPERATION
# ============================================================================
type
  GtkPrintOperation* = pointer
  GtkPrintSettings* = pointer
  GtkPageSetup* = pointer
  GtkPrintContext* = pointer
proc gtk_print_operation_new*(): GtkPrintOperation {.importc, cdecl.}
proc gtk_print_operation_set_print_settings*(op: GtkPrintOperation, printSettings: GtkPrintSettings) {.importc, cdecl.}
proc gtk_print_operation_get_print_settings*(op: GtkPrintOperation): GtkPrintSettings {.importc, cdecl.}
proc gtk_print_operation_set_default_page_setup*(op: GtkPrintOperation, defaultPageSetup: GtkPageSetup) {.importc, cdecl.}
proc gtk_print_operation_get_default_page_setup*(op: GtkPrintOperation): GtkPageSetup {.importc, cdecl.}
proc gtk_print_operation_set_n_pages*(op: GtkPrintOperation, nPages: gint) {.importc, cdecl.}
proc gtk_print_operation_get_n_pages_to_print*(op: GtkPrintOperation): gint {.importc, cdecl.}
proc gtk_print_operation_set_current_page*(op: GtkPrintOperation, currentPage: gint) {.importc, cdecl.}
proc gtk_print_operation_set_use_full_page*(op: GtkPrintOperation, fullPage: gboolean) {.importc, cdecl.}
proc gtk_print_operation_set_unit*(op: GtkPrintOperation, unit: gint) {.importc, cdecl.}
proc gtk_print_operation_set_export_filename*(op: GtkPrintOperation, filename: cstring) {.importc, cdecl.}
proc gtk_print_operation_set_show_progress*(op: GtkPrintOperation, showProgress: gboolean) {.importc, cdecl.}
proc gtk_print_operation_set_track_print_status*(op: GtkPrintOperation, trackStatus: gboolean) {.importc, cdecl.}
proc gtk_print_operation_set_custom_tab_label*(op: GtkPrintOperation, label: cstring) {.importc, cdecl.}
proc gtk_print_operation_run*(op: GtkPrintOperation, action: gint, parent: GtkWindow, error: ptr GError): gint {.importc, cdecl.}
proc gtk_print_operation_cancel*(op: GtkPrintOperation) {.importc, cdecl.}
proc gtk_print_operation_draw_page_finish*(op: GtkPrintOperation) {.importc, cdecl.}
proc gtk_print_operation_set_defer_drawing*(op: GtkPrintOperation) {.importc, cdecl.}
proc gtk_print_operation_get_status*(op: GtkPrintOperation): gint {.importc, cdecl.}
proc gtk_print_operation_get_status_string*(op: GtkPrintOperation): cstring {.importc, cdecl.}
proc gtk_print_operation_is_finished*(op: GtkPrintOperation): gboolean {.importc, cdecl.}
proc gtk_print_operation_set_support_selection*(op: GtkPrintOperation, supportSelection: gboolean) {.importc, cdecl.}
proc gtk_print_operation_get_support_selection*(op: GtkPrintOperation): gboolean {.importc, cdecl.}
proc gtk_print_operation_set_has_selection*(op: GtkPrintOperation, hasSelection: gboolean) {.importc, cdecl.}
proc gtk_print_operation_get_has_selection*(op: GtkPrintOperation): gboolean {.importc, cdecl.}
proc gtk_print_operation_set_embed_page_setup*(op: GtkPrintOperation, embed: gboolean) {.importc, cdecl.}
proc gtk_print_operation_get_embed_page_setup*(op: GtkPrintOperation): gboolean {.importc, cdecl.}
proc gtk_print_settings_new*(): GtkPrintSettings {.importc, cdecl.}
proc gtk_print_settings_copy*(other: GtkPrintSettings): GtkPrintSettings {.importc, cdecl.}
proc gtk_print_settings_has_key*(settings: GtkPrintSettings, key: cstring): gboolean {.importc, cdecl.}
proc gtk_print_settings_get*(settings: GtkPrintSettings, key: cstring): cstring {.importc, cdecl.}
proc gtk_print_settings_set*(settings: GtkPrintSettings, key: cstring, value: cstring) {.importc, cdecl.}
proc gtk_print_settings_unset*(settings: GtkPrintSettings, key: cstring) {.importc, cdecl.}
proc gtk_page_setup_new*(): GtkPageSetup {.importc, cdecl.}
proc gtk_page_setup_copy*(other: GtkPageSetup): GtkPageSetup {.importc, cdecl.}
proc gtk_page_setup_get_orientation*(setup: GtkPageSetup): gint {.importc, cdecl.}
proc gtk_page_setup_set_orientation*(setup: GtkPageSetup, orientation: gint) {.importc, cdecl.}
proc gtk_print_context_get_cairo_context*(context: GtkPrintContext): cairo_t {.importc, cdecl.}
proc gtk_print_context_get_page_setup*(context: GtkPrintContext): GtkPageSetup {.importc, cdecl.}
proc gtk_print_context_get_width*(context: GtkPrintContext): gdouble {.importc, cdecl.}
proc gtk_print_context_get_height*(context: GtkPrintContext): gdouble {.importc, cdecl.}
proc gtk_print_context_get_dpi_x*(context: GtkPrintContext): gdouble {.importc, cdecl.}
proc gtk_print_context_get_dpi_y*(context: GtkPrintContext): gdouble {.importc, cdecl.}


# ============================================================================
# BUILDER
# ============================================================================
type
  GtkBuilder* = pointer
proc gtk_builder_new*(): GtkBuilder {.importc, cdecl.}
proc gtk_builder_new_from_file*(filename: cstring): GtkBuilder {.importc, cdecl.}
proc gtk_builder_new_from_resource*(resourcePath: cstring): GtkBuilder {.importc, cdecl.}
proc gtk_builder_new_from_string*(string: cstring, length: gssize): GtkBuilder {.importc, cdecl.}
proc gtk_builder_add_from_file*(builder: GtkBuilder, filename: cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_builder_add_from_resource*(builder: GtkBuilder, resourcePath: cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_builder_add_from_string*(builder: GtkBuilder, buffer: cstring, length: gssize, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_builder_add_objects_from_file*(builder: GtkBuilder, filename: cstring, objectIds: ptr cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_builder_add_objects_from_resource*(builder: GtkBuilder, resourcePath: cstring, objectIds: ptr cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_builder_add_objects_from_string*(builder: GtkBuilder, buffer: cstring, length: gssize, objectIds: ptr cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_builder_extend_with_template*(builder: GtkBuilder, obj: GObject, templateType: GType, buffer: cstring, length: gssize, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_builder_get_object*(builder: GtkBuilder, name: cstring): GObject {.importc, cdecl.}
proc gtk_builder_get_objects*(builder: GtkBuilder): pointer {.importc, cdecl.}
proc gtk_builder_expose_object*(builder: GtkBuilder, name: cstring, obj: GObject) {.importc, cdecl.}
proc gtk_builder_get_current_object*(builder: GtkBuilder): GObject {.importc, cdecl.}
proc gtk_builder_set_current_object*(builder: GtkBuilder, currentObject: GObject) {.importc, cdecl.}
proc gtk_builder_get_type_from_name*(builder: GtkBuilder, typeName: cstring): GType {.importc, cdecl.}
proc gtk_builder_value_from_string*(builder: GtkBuilder, pspec: pointer, string: cstring, value: GValue, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_builder_value_from_string_type*(builder: GtkBuilder, contentType: GType, string: cstring, value: GValue, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_builder_set_scope*(builder: GtkBuilder, scope: pointer) {.importc, cdecl.}
proc gtk_builder_get_scope*(builder: GtkBuilder): pointer {.importc, cdecl.}
proc gtk_builder_set_translation_domain*(builder: GtkBuilder, domain: cstring) {.importc, cdecl.}
proc gtk_builder_get_translation_domain*(builder: GtkBuilder): cstring {.importc, cdecl.}
proc gtk_builder_create_closure*(builder: GtkBuilder, functionName: cstring, flags: gint, obj: GObject, error: ptr GError): pointer {.importc, cdecl.}


# ============================================================================
# SETTINGS
# ============================================================================
type
  GtkSettings* = pointer
proc gtk_settings_get_default*(): GtkSettings {.importc, cdecl.}
proc gtk_settings_get_for_display*(display: pointer): GtkSettings {.importc, cdecl.}
proc gtk_settings_reset_property*(settings: GtkSettings, name: cstring) {.importc, cdecl.}


# ============================================================================
# SIZE GROUP
# ============================================================================
type
  GtkSizeGroup* = pointer
  GtkSizeGroupMode* {.size: sizeof(cint).} = enum
    GTK_SIZE_GROUP_NONE = 0
    GTK_SIZE_GROUP_HORIZONTAL = 1
    GTK_SIZE_GROUP_VERTICAL = 2
    GTK_SIZE_GROUP_BOTH = 3
proc gtk_size_group_new*(mode: GtkSizeGroupMode): GtkSizeGroup {.importc, cdecl.}
proc gtk_size_group_set_mode*(sizeGroup: GtkSizeGroup, mode: GtkSizeGroupMode) {.importc, cdecl.}
proc gtk_size_group_get_mode*(sizeGroup: GtkSizeGroup): GtkSizeGroupMode {.importc, cdecl.}
proc gtk_size_group_add_widget*(sizeGroup: GtkSizeGroup, widget: GtkWidget) {.importc, cdecl.}
proc gtk_size_group_remove_widget*(sizeGroup: GtkSizeGroup, widget: GtkWidget) {.importc, cdecl.}
proc gtk_size_group_get_widgets*(sizeGroup: GtkSizeGroup): pointer {.importc, cdecl.}


# ============================================================================
# KEY VAL
# ============================================================================
proc gdk_keyval_from_name*(keyvalName: cstring): guint {.importc, cdecl.}
proc gdk_keyval_name*(keyval: guint): cstring {.importc, cdecl.}
proc gdk_keyval_to_unicode*(keyval: guint): gunichar {.importc, cdecl.}
proc gdk_unicode_to_keyval*(wc: gunichar): guint {.importc, cdecl.}
proc gdk_keyval_to_upper*(keyval: guint): guint {.importc, cdecl.}
proc gdk_keyval_to_lower*(keyval: guint): guint {.importc, cdecl.}
proc gdk_keyval_is_upper*(keyval: guint): gboolean {.importc, cdecl.}
proc gdk_keyval_is_lower*(keyval: guint): gboolean {.importc, cdecl.}


# ============================================================================
# GIO - FILE OPERATIONS
# ============================================================================
proc g_file_new_for_uri*(uri: cstring): GFile {.importc, cdecl.}
proc g_file_new_for_commandline_arg*(arg: cstring): GFile {.importc, cdecl.}
proc g_file_new_tmp*(tmpl: cstring, iostream: pointer, error: ptr GError): GFile {.importc, cdecl.}
proc g_file_parse_name*(parseName: cstring): GFile {.importc, cdecl.}
proc g_file_dup*(file: GFile): GFile {.importc, cdecl.}
proc g_file_hash*(file: GFile): guint {.importc, cdecl.}
proc g_file_equal*(file1: GFile, file2: GFile): gboolean {.importc, cdecl.}
proc g_file_get_uri*(file: GFile): cstring {.importc, cdecl.}
proc g_file_get_parse_name*(file: GFile): cstring {.importc, cdecl.}
proc g_file_get_parent*(file: GFile): GFile {.importc, cdecl.}
proc g_file_has_parent*(file: GFile, parent: GFile): gboolean {.importc, cdecl.}
proc g_file_get_child*(file: GFile, name: cstring): GFile {.importc, cdecl.}
proc g_file_get_child_for_display_name*(file: GFile, displayName: cstring, error: ptr GError): GFile {.importc, cdecl.}
proc g_file_has_prefix*(file: GFile, prefix: GFile): gboolean {.importc, cdecl.}
proc g_file_get_relative_path*(parent: GFile, descendant: GFile): cstring {.importc, cdecl.}
proc g_file_resolve_relative_path*(file: GFile, relativePath: cstring): GFile {.importc, cdecl.}
proc g_file_is_native*(file: GFile): gboolean {.importc, cdecl.}
proc g_file_has_uri_scheme*(file: GFile, uriScheme: cstring): gboolean {.importc, cdecl.}
proc g_file_get_uri_scheme*(file: GFile): cstring {.importc, cdecl.}
proc g_file_query_exists*(file: GFile, cancellable: pointer): gboolean {.importc, cdecl.}
proc g_file_query_file_type*(file: GFile, flags: gint, cancellable: pointer): gint {.importc, cdecl.}


# ============================================================================
# MISCELLANEOUS UTILITIES
# ============================================================================
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_show_uri*(parent: GtkWindow, uri: cstring, timestamp: guint32, error: ptr GError) {.importc, cdecl.}
  proc gtk_show_uri_full*(parent: GtkWindow, uri: cstring, timestamp: guint32, cancellable: pointer, callback: pointer, userData: gpointer) {.importc, cdecl.}
  proc gtk_show_uri_full_finish*(parent: GtkWindow, result: pointer, error: ptr GError): gboolean {.importc, cdecl.}



# ============================================================================
# TOOLTIP
# ============================================================================
type
  GtkTooltip* = pointer
proc gtk_tooltip_set_markup*(tooltip: GtkTooltip, markup: cstring) {.importc, cdecl.}
proc gtk_tooltip_set_text*(tooltip: GtkTooltip, text: cstring) {.importc, cdecl.}
proc gtk_tooltip_set_icon*(tooltip: GtkTooltip, paintable: pointer) {.importc, cdecl.}
proc gtk_tooltip_set_icon_from_icon_name*(tooltip: GtkTooltip, iconName: cstring) {.importc, cdecl.}
proc gtk_tooltip_set_icon_from_gicon*(tooltip: GtkTooltip, gicon: pointer) {.importc, cdecl.}
proc gtk_tooltip_set_custom*(tooltip: GtkTooltip, customWidget: GtkWidget) {.importc, cdecl.}
proc gtk_tooltip_set_tip_area*(tooltip: GtkTooltip, rect: pointer) {.importc, cdecl.}


# ============================================================================
# SELECTION MODEL
# ============================================================================
type
  GtkSelectionModel* = pointer
  GtkSingleSelection* = pointer
  GtkMultiSelection* = pointer
  GtkNoSelection* = pointer
proc gtk_selection_model_is_selected*(model: GtkSelectionModel, position: guint): gboolean {.importc, cdecl.}
proc gtk_selection_model_get_selection*(model: GtkSelectionModel): pointer {.importc, cdecl.}
proc gtk_selection_model_get_selection_in_range*(model: GtkSelectionModel, position: guint, nItems: guint): pointer {.importc, cdecl.}
proc gtk_selection_model_select_item*(model: GtkSelectionModel, position: guint, unselectRest: gboolean): gboolean {.importc, cdecl.}
proc gtk_selection_model_unselect_item*(model: GtkSelectionModel, position: guint): gboolean {.importc, cdecl.}
proc gtk_selection_model_select_range*(model: GtkSelectionModel, position: guint, nItems: guint, unselectRest: gboolean): gboolean {.importc, cdecl.}
proc gtk_selection_model_unselect_range*(model: GtkSelectionModel, position: guint, nItems: guint): gboolean {.importc, cdecl.}
proc gtk_selection_model_select_all*(model: GtkSelectionModel): gboolean {.importc, cdecl.}
proc gtk_selection_model_unselect_all*(model: GtkSelectionModel): gboolean {.importc, cdecl.}
proc gtk_selection_model_set_selection*(model: GtkSelectionModel, selected: pointer, mask: pointer): gboolean {.importc, cdecl.}
proc gtk_single_selection_new*(model: pointer): GtkSingleSelection {.importc, cdecl.}
proc gtk_single_selection_get_model*(self: GtkSingleSelection): pointer {.importc, cdecl.}
proc gtk_single_selection_set_model*(self: GtkSingleSelection, model: pointer) {.importc, cdecl.}
proc gtk_single_selection_get_selected*(self: GtkSingleSelection): guint {.importc, cdecl.}
proc gtk_single_selection_set_selected*(self: GtkSingleSelection, position: guint) {.importc, cdecl.}
proc gtk_single_selection_get_selected_item*(self: GtkSingleSelection): gpointer {.importc, cdecl.}
proc gtk_single_selection_get_autoselect*(self: GtkSingleSelection): gboolean {.importc, cdecl.}
proc gtk_single_selection_set_autoselect*(self: GtkSingleSelection, autoselect: gboolean) {.importc, cdecl.}
proc gtk_single_selection_get_can_unselect*(self: GtkSingleSelection): gboolean {.importc, cdecl.}
proc gtk_single_selection_set_can_unselect*(self: GtkSingleSelection, canUnselect: gboolean) {.importc, cdecl.}
proc gtk_multi_selection_new*(model: pointer): GtkMultiSelection {.importc, cdecl.}
proc gtk_multi_selection_get_model*(self: GtkMultiSelection): pointer {.importc, cdecl.}
proc gtk_multi_selection_set_model*(self: GtkMultiSelection, model: pointer) {.importc, cdecl.}
proc gtk_no_selection_new*(model: pointer): GtkNoSelection {.importc, cdecl.}
proc gtk_no_selection_get_model*(self: GtkNoSelection): pointer {.importc, cdecl.}
proc gtk_no_selection_set_model*(self: GtkNoSelection, model: pointer) {.importc, cdecl.}


# ============================================================================
# LIST VIEW & COLUMN VIEW (GTK4 Modern List Widgets)
# ============================================================================
type
  GtkListView* = pointer
  GtkColumnView* = pointer
  GtkColumnViewColumn* = pointer
  GtkListItem* = pointer
  GtkListItemFactory* = pointer
  GtkSignalListItemFactory* = pointer
proc gtk_list_view_new*(model: GtkSelectionModel, factory: GtkListItemFactory): GtkListView {.importc, cdecl.}
proc gtk_list_view_get_model*(self: GtkListView): GtkSelectionModel {.importc, cdecl.}
proc gtk_list_view_set_model*(self: GtkListView, model: GtkSelectionModel) {.importc, cdecl.}
proc gtk_list_view_get_factory*(self: GtkListView): GtkListItemFactory {.importc, cdecl.}
proc gtk_list_view_set_factory*(self: GtkListView, factory: GtkListItemFactory) {.importc, cdecl.}
proc gtk_list_view_get_show_separators*(self: GtkListView): gboolean {.importc, cdecl.}
proc gtk_list_view_set_show_separators*(self: GtkListView, showSeparators: gboolean) {.importc, cdecl.}
proc gtk_list_view_get_single_click_activate*(self: GtkListView): gboolean {.importc, cdecl.}
proc gtk_list_view_set_single_click_activate*(self: GtkListView, singleClickActivate: gboolean) {.importc, cdecl.}
proc gtk_list_view_get_enable_rubberband*(self: GtkListView): gboolean {.importc, cdecl.}
proc gtk_list_view_set_enable_rubberband*(self: GtkListView, enableRubberband: gboolean) {.importc, cdecl.}
proc gtk_column_view_new*(model: GtkSelectionModel): GtkColumnView {.importc, cdecl.}
proc gtk_column_view_get_columns*(self: GtkColumnView): pointer {.importc, cdecl.}
proc gtk_column_view_append_column*(self: GtkColumnView, column: GtkColumnViewColumn) {.importc, cdecl.}
proc gtk_column_view_remove_column*(self: GtkColumnView, column: GtkColumnViewColumn) {.importc, cdecl.}
proc gtk_column_view_insert_column*(self: GtkColumnView, position: guint, column: GtkColumnViewColumn) {.importc, cdecl.}
proc gtk_column_view_get_model*(self: GtkColumnView): GtkSelectionModel {.importc, cdecl.}
proc gtk_column_view_set_model*(self: GtkColumnView, model: GtkSelectionModel) {.importc, cdecl.}
proc gtk_column_view_get_show_row_separators*(self: GtkColumnView): gboolean {.importc, cdecl.}
proc gtk_column_view_set_show_row_separators*(self: GtkColumnView, showRowSeparators: gboolean) {.importc, cdecl.}
proc gtk_column_view_get_show_column_separators*(self: GtkColumnView): gboolean {.importc, cdecl.}
proc gtk_column_view_set_show_column_separators*(self: GtkColumnView, showColumnSeparators: gboolean) {.importc, cdecl.}
proc gtk_column_view_get_enable_rubberband*(self: GtkColumnView): gboolean {.importc, cdecl.}
proc gtk_column_view_set_enable_rubberband*(self: GtkColumnView, enableRubberband: gboolean) {.importc, cdecl.}
proc gtk_column_view_get_reorderable*(self: GtkColumnView): gboolean {.importc, cdecl.}
proc gtk_column_view_set_reorderable*(self: GtkColumnView, reorderable: gboolean) {.importc, cdecl.}
proc gtk_column_view_get_single_click_activate*(self: GtkColumnView): gboolean {.importc, cdecl.}
proc gtk_column_view_set_single_click_activate*(self: GtkColumnView, singleClickActivate: gboolean) {.importc, cdecl.}
proc gtk_column_view_column_new*(title: cstring, factory: GtkListItemFactory): GtkColumnViewColumn {.importc, cdecl.}
proc gtk_column_view_column_get_column_view*(self: GtkColumnViewColumn): GtkColumnView {.importc, cdecl.}
proc gtk_column_view_column_get_factory*(self: GtkColumnViewColumn): GtkListItemFactory {.importc, cdecl.}
proc gtk_column_view_column_set_factory*(self: GtkColumnViewColumn, factory: GtkListItemFactory) {.importc, cdecl.}
proc gtk_column_view_column_get_title*(self: GtkColumnViewColumn): cstring {.importc, cdecl.}
proc gtk_column_view_column_set_title*(self: GtkColumnViewColumn, title: cstring) {.importc, cdecl.}
proc gtk_column_view_column_get_visible*(self: GtkColumnViewColumn): gboolean {.importc, cdecl.}
proc gtk_column_view_column_set_visible*(self: GtkColumnViewColumn, visible: gboolean) {.importc, cdecl.}
proc gtk_column_view_column_get_resizable*(self: GtkColumnViewColumn): gboolean {.importc, cdecl.}
proc gtk_column_view_column_set_resizable*(self: GtkColumnViewColumn, resizable: gboolean) {.importc, cdecl.}
proc gtk_column_view_column_get_expand*(self: GtkColumnViewColumn): gboolean {.importc, cdecl.}
proc gtk_column_view_column_set_expand*(self: GtkColumnViewColumn, expand: gboolean) {.importc, cdecl.}
proc gtk_column_view_column_get_fixed_width*(self: GtkColumnViewColumn): gint {.importc, cdecl.}
proc gtk_column_view_column_set_fixed_width*(self: GtkColumnViewColumn, fixedWidth: gint) {.importc, cdecl.}
proc gtk_list_item_get_item*(self: GtkListItem): gpointer {.importc, cdecl.}
proc gtk_list_item_get_position*(self: GtkListItem): guint {.importc, cdecl.}
proc gtk_list_item_get_selected*(self: GtkListItem): gboolean {.importc, cdecl.}
proc gtk_list_item_get_selectable*(self: GtkListItem): gboolean {.importc, cdecl.}
proc gtk_list_item_set_selectable*(self: GtkListItem, selectable: gboolean) {.importc, cdecl.}
proc gtk_list_item_get_activatable*(self: GtkListItem): gboolean {.importc, cdecl.}
proc gtk_list_item_set_activatable*(self: GtkListItem, activatable: gboolean) {.importc, cdecl.}
proc gtk_list_item_get_child*(self: GtkListItem): GtkWidget {.importc, cdecl.}
proc gtk_list_item_set_child*(self: GtkListItem, child: GtkWidget) {.importc, cdecl.}
proc gtk_signal_list_item_factory_new*(): GtkSignalListItemFactory {.importc, cdecl.}


# ============================================================================
# GRID VIEW
# ============================================================================
type
  GtkGridView* = pointer
proc gtk_grid_view_new*(model: GtkSelectionModel, factory: GtkListItemFactory): GtkGridView {.importc, cdecl.}
proc gtk_grid_view_get_model*(self: GtkGridView): GtkSelectionModel {.importc, cdecl.}
proc gtk_grid_view_set_model*(self: GtkGridView, model: GtkSelectionModel) {.importc, cdecl.}
proc gtk_grid_view_get_factory*(self: GtkGridView): GtkListItemFactory {.importc, cdecl.}
proc gtk_grid_view_set_factory*(self: GtkGridView, factory: GtkListItemFactory) {.importc, cdecl.}
proc gtk_grid_view_get_min_columns*(self: GtkGridView): guint {.importc, cdecl.}
proc gtk_grid_view_set_min_columns*(self: GtkGridView, minColumns: guint) {.importc, cdecl.}
proc gtk_grid_view_get_max_columns*(self: GtkGridView): guint {.importc, cdecl.}
proc gtk_grid_view_set_max_columns*(self: GtkGridView, maxColumns: guint) {.importc, cdecl.}
proc gtk_grid_view_get_enable_rubberband*(self: GtkGridView): gboolean {.importc, cdecl.}
proc gtk_grid_view_set_enable_rubberband*(self: GtkGridView, enableRubberband: gboolean) {.importc, cdecl.}
proc gtk_grid_view_get_single_click_activate*(self: GtkGridView): gboolean {.importc, cdecl.}
proc gtk_grid_view_set_single_click_activate*(self: GtkGridView, singleClickActivate: gboolean) {.importc, cdecl.}


# ============================================================================
# DROP DOWN
# ============================================================================
type
  GtkDropDown* = pointer
proc gtk_drop_down_new*(model: pointer, expression: pointer): GtkDropDown {.importc, cdecl.}
proc gtk_drop_down_new_from_strings*(strings: ptr cstring): GtkDropDown {.importc, cdecl.}
proc gtk_drop_down_get_model*(self: GtkDropDown): pointer {.importc, cdecl.}
proc gtk_drop_down_set_model*(self: GtkDropDown, model: pointer) {.importc, cdecl.}
proc gtk_drop_down_get_selected*(self: GtkDropDown): guint {.importc, cdecl.}
proc gtk_drop_down_set_selected*(self: GtkDropDown, position: guint) {.importc, cdecl.}
proc gtk_drop_down_get_selected_item*(self: GtkDropDown): gpointer {.importc, cdecl.}
proc gtk_drop_down_get_factory*(self: GtkDropDown): GtkListItemFactory {.importc, cdecl.}
proc gtk_drop_down_set_factory*(self: GtkDropDown, factory: GtkListItemFactory) {.importc, cdecl.}
proc gtk_drop_down_get_list_factory*(self: GtkDropDown): GtkListItemFactory {.importc, cdecl.}
proc gtk_drop_down_set_list_factory*(self: GtkDropDown, factory: GtkListItemFactory) {.importc, cdecl.}
proc gtk_drop_down_get_enable_search*(self: GtkDropDown): gboolean {.importc, cdecl.}
proc gtk_drop_down_set_enable_search*(self: GtkDropDown, enableSearch: gboolean) {.importc, cdecl.}
proc gtk_drop_down_get_expression*(self: GtkDropDown): pointer {.importc, cdecl.}
proc gtk_drop_down_set_expression*(self: GtkDropDown, expression: pointer) {.importc, cdecl.}
proc gtk_drop_down_get_show_arrow*(self: GtkDropDown): gboolean {.importc, cdecl.}
proc gtk_drop_down_set_show_arrow*(self: GtkDropDown, showArrow: gboolean) {.importc, cdecl.}


# ============================================================================
# STRING LIST
# ============================================================================
type
  GtkStringList* = pointer
  GtkStringObject* = pointer
proc gtk_string_list_new*(strings: ptr cstring): GtkStringList {.importc, cdecl.}
proc gtk_string_list_append*(self: GtkStringList, string: cstring) {.importc, cdecl.}
proc gtk_string_list_take*(self: GtkStringList, string: cstring) {.importc, cdecl.}
proc gtk_string_list_remove*(self: GtkStringList, position: guint) {.importc, cdecl.}
proc gtk_string_list_splice*(self: GtkStringList, position: guint, nRemovals: guint, additions: ptr cstring) {.importc, cdecl.}
proc gtk_string_list_get_string*(self: GtkStringList, position: guint): cstring {.importc, cdecl.}
proc gtk_string_object_new*(string: cstring): GtkStringObject {.importc, cdecl.}
proc gtk_string_object_get_string*(self: GtkStringObject): cstring {.importc, cdecl.}


# ============================================================================
# WINDOW CONTROLS
# ============================================================================
type
  GtkWindowControls* = pointer
  GtkWindowHandle* = pointer
  GtkCenterBox* = pointer
proc gtk_window_controls_new*(side: gint): GtkWindowControls {.importc, cdecl.}
proc gtk_window_controls_get_side*(self: GtkWindowControls): gint {.importc, cdecl.}
proc gtk_window_controls_set_side*(self: GtkWindowControls, side: gint) {.importc, cdecl.}
proc gtk_window_controls_get_decoration_layout*(self: GtkWindowControls): cstring {.importc, cdecl.}
proc gtk_window_controls_set_decoration_layout*(self: GtkWindowControls, layout: cstring) {.importc, cdecl.}
proc gtk_window_controls_get_empty*(self: GtkWindowControls): gboolean {.importc, cdecl.}
proc gtk_window_handle_new*(): GtkWindowHandle {.importc, cdecl.}
proc gtk_window_handle_get_child*(self: GtkWindowHandle): GtkWidget {.importc, cdecl.}
proc gtk_window_handle_set_child*(self: GtkWindowHandle, child: GtkWidget) {.importc, cdecl.}
proc gtk_center_box_new*(): GtkCenterBox {.importc, cdecl.}
proc gtk_center_box_set_start_widget*(self: GtkCenterBox, child: GtkWidget) {.importc, cdecl.}
proc gtk_center_box_get_start_widget*(self: GtkCenterBox): GtkWidget {.importc, cdecl.}
proc gtk_center_box_set_center_widget*(self: GtkCenterBox, child: GtkWidget) {.importc, cdecl.}
proc gtk_center_box_get_center_widget*(self: GtkCenterBox): GtkWidget {.importc, cdecl.}
proc gtk_center_box_set_end_widget*(self: GtkCenterBox, child: GtkWidget) {.importc, cdecl.}
proc gtk_center_box_get_end_widget*(self: GtkCenterBox): GtkWidget {.importc, cdecl.}
proc gtk_center_box_set_baseline_position*(self: GtkCenterBox, position: GtkPositionType) {.importc, cdecl.}
proc gtk_center_box_get_baseline_position*(self: GtkCenterBox): GtkPositionType {.importc, cdecl.}


# ============================================================================
# INSCRIPTION (GTK 4.8+)
# ============================================================================
type
  GtkInscription* = pointer
proc gtk_inscription_new*(text: cstring): GtkInscription {.importc, cdecl.}
proc gtk_inscription_get_text*(self: GtkInscription): cstring {.importc, cdecl.}
proc gtk_inscription_set_text*(self: GtkInscription, text: cstring) {.importc, cdecl.}
proc gtk_inscription_set_markup*(self: GtkInscription, markup: cstring) {.importc, cdecl.}
proc gtk_inscription_get_attributes*(self: GtkInscription): PangoAttrList {.importc, cdecl.}
proc gtk_inscription_set_attributes*(self: GtkInscription, attrs: PangoAttrList) {.importc, cdecl.}
proc gtk_inscription_get_min_chars*(self: GtkInscription): guint {.importc, cdecl.}
proc gtk_inscription_set_min_chars*(self: GtkInscription, minChars: guint) {.importc, cdecl.}
proc gtk_inscription_get_nat_chars*(self: GtkInscription): guint {.importc, cdecl.}
proc gtk_inscription_set_nat_chars*(self: GtkInscription, natChars: guint) {.importc, cdecl.}
proc gtk_inscription_get_min_lines*(self: GtkInscription): guint {.importc, cdecl.}
proc gtk_inscription_set_min_lines*(self: GtkInscription, minLines: guint) {.importc, cdecl.}
proc gtk_inscription_get_nat_lines*(self: GtkInscription): guint {.importc, cdecl.}
proc gtk_inscription_set_nat_lines*(self: GtkInscription, natLines: guint) {.importc, cdecl.}
proc gtk_inscription_get_xalign*(self: GtkInscription): gfloat {.importc, cdecl.}
proc gtk_inscription_set_xalign*(self: GtkInscription, xalign: gfloat) {.importc, cdecl.}
proc gtk_inscription_get_yalign*(self: GtkInscription): gfloat {.importc, cdecl.}
proc gtk_inscription_set_yalign*(self: GtkInscription, yalign: gfloat) {.importc, cdecl.}
proc gtk_inscription_get_text_overflow*(self: GtkInscription): gint {.importc, cdecl.}
proc gtk_inscription_set_text_overflow*(self: GtkInscription, overflow: gint) {.importc, cdecl.}
proc gtk_inscription_get_wrap_mode*(self: GtkInscription): PangoWrapMode {.importc, cdecl.}
proc gtk_inscription_set_wrap_mode*(self: GtkInscription, wrapMode: PangoWrapMode) {.importc, cdecl.}


# ============================================================================
# EDITABLE LABEL (GTK 4.10+)
# ============================================================================
type
  GtkEditableLabel* = pointer
proc gtk_editable_label_new*(str: cstring): GtkEditableLabel {.importc, cdecl.}
proc gtk_editable_label_get_editing*(self: GtkEditableLabel): gboolean {.importc, cdecl.}
proc gtk_editable_label_start_editing*(self: GtkEditableLabel) {.importc, cdecl.}
proc gtk_editable_label_stop_editing*(self: GtkEditableLabel, commit: gboolean) {.importc, cdecl.}






# ============================================================================
# PASSWORD ENTRY BUFFER
# ============================================================================
proc gtk_entry_buffer_new*(initialChars: cstring, nInitialChars: gint): GtkEntryBuffer {.importc, cdecl.}
proc gtk_entry_buffer_get_text*(buffer: GtkEntryBuffer): cstring {.importc, cdecl.}
proc gtk_entry_buffer_set_text*(buffer: GtkEntryBuffer, chars: cstring, nChars: gint) {.importc, cdecl.}
proc gtk_entry_buffer_get_bytes*(buffer: GtkEntryBuffer): gsize {.importc, cdecl.}
proc gtk_entry_buffer_get_length*(buffer: GtkEntryBuffer): guint {.importc, cdecl.}
proc gtk_entry_buffer_get_max_length*(buffer: GtkEntryBuffer): gint {.importc, cdecl.}
proc gtk_entry_buffer_set_max_length*(buffer: GtkEntryBuffer, maxLength: gint) {.importc, cdecl.}
proc gtk_entry_buffer_insert_text*(buffer: GtkEntryBuffer, position: guint, chars: cstring, nChars: gint): guint {.importc, cdecl.}
proc gtk_entry_buffer_delete_text*(buffer: GtkEntryBuffer, position: guint, nChars: gint): guint {.importc, cdecl.}
proc gtk_entry_buffer_emit_deleted_text*(buffer: GtkEntryBuffer, position: guint, nChars: guint) {.importc, cdecl.}
proc gtk_entry_buffer_emit_inserted_text*(buffer: GtkEntryBuffer, position: guint, chars: cstring, nChars: guint) {.importc, cdecl.}


# ============================================================================
# FILTER & SORT MODELS
# ============================================================================
type
  GtkFilter* = pointer
  GtkFilterListModel* = pointer
  GtkSortListModel* = pointer
  GtkSorter* = pointer
  GtkCustomFilter* = pointer
  GtkCustomSorter* = pointer
  GtkStringFilter* = pointer
  GtkStringSorter* = pointer
  GtkNumericSorter* = pointer
  GtkMultiSorter* = pointer
proc gtk_filter_list_model_new*(model: pointer, filter: GtkFilter): GtkFilterListModel {.importc, cdecl.}
proc gtk_filter_list_model_set_filter*(self: GtkFilterListModel, filter: GtkFilter) {.importc, cdecl.}
proc gtk_filter_list_model_get_filter*(self: GtkFilterListModel): GtkFilter {.importc, cdecl.}
proc gtk_filter_list_model_set_model*(self: GtkFilterListModel, model: pointer) {.importc, cdecl.}
proc gtk_filter_list_model_get_model*(self: GtkFilterListModel): pointer {.importc, cdecl.}
proc gtk_filter_list_model_set_incremental*(self: GtkFilterListModel, incremental: gboolean) {.importc, cdecl.}
proc gtk_filter_list_model_get_incremental*(self: GtkFilterListModel): gboolean {.importc, cdecl.}
proc gtk_filter_list_model_get_pending*(self: GtkFilterListModel): guint {.importc, cdecl.}
proc gtk_sort_list_model_new*(model: pointer, sorter: GtkSorter): GtkSortListModel {.importc, cdecl.}
proc gtk_sort_list_model_set_sorter*(self: GtkSortListModel, sorter: GtkSorter) {.importc, cdecl.}
proc gtk_sort_list_model_get_sorter*(self: GtkSortListModel): GtkSorter {.importc, cdecl.}
proc gtk_sort_list_model_set_model*(self: GtkSortListModel, model: pointer) {.importc, cdecl.}
proc gtk_sort_list_model_get_model*(self: GtkSortListModel): pointer {.importc, cdecl.}
proc gtk_sort_list_model_set_incremental*(self: GtkSortListModel, incremental: gboolean) {.importc, cdecl.}
proc gtk_sort_list_model_get_incremental*(self: GtkSortListModel): gboolean {.importc, cdecl.}
proc gtk_sort_list_model_get_pending*(self: GtkSortListModel): guint {.importc, cdecl.}
proc gtk_custom_filter_new*(matchFunc: pointer, userData: gpointer, userDestroy: GDestroyNotify): GtkCustomFilter {.importc, cdecl.}
proc gtk_custom_filter_set_filter_func*(self: GtkCustomFilter, matchFunc: pointer, userData: gpointer, userDestroy: GDestroyNotify) {.importc, cdecl.}
proc gtk_string_filter_new*(expression: pointer): GtkStringFilter {.importc, cdecl.}
proc gtk_string_filter_get_search*(self: GtkStringFilter): cstring {.importc, cdecl.}
proc gtk_string_filter_set_search*(self: GtkStringFilter, search: cstring) {.importc, cdecl.}
proc gtk_string_filter_get_expression*(self: GtkStringFilter): pointer {.importc, cdecl.}
proc gtk_string_filter_set_expression*(self: GtkStringFilter, expression: pointer) {.importc, cdecl.}
proc gtk_string_filter_get_ignore_case*(self: GtkStringFilter): gboolean {.importc, cdecl.}
proc gtk_string_filter_set_ignore_case*(self: GtkStringFilter, ignoreCase: gboolean) {.importc, cdecl.}
proc gtk_string_filter_get_match_mode*(self: GtkStringFilter): gint {.importc, cdecl.}
proc gtk_string_filter_set_match_mode*(self: GtkStringFilter, mode: gint) {.importc, cdecl.}
proc gtk_custom_sorter_new*(sortFunc: pointer, userData: gpointer, userDestroy: GDestroyNotify): GtkCustomSorter {.importc, cdecl.}
proc gtk_custom_sorter_set_sort_func*(self: GtkCustomSorter, sortFunc: pointer, userData: gpointer, userDestroy: GDestroyNotify) {.importc, cdecl.}
proc gtk_string_sorter_new*(expression: pointer): GtkStringSorter {.importc, cdecl.}
proc gtk_string_sorter_get_expression*(self: GtkStringSorter): pointer {.importc, cdecl.}
proc gtk_string_sorter_set_expression*(self: GtkStringSorter, expression: pointer) {.importc, cdecl.}
proc gtk_string_sorter_get_ignore_case*(self: GtkStringSorter): gboolean {.importc, cdecl.}
proc gtk_string_sorter_set_ignore_case*(self: GtkStringSorter, ignoreCase: gboolean) {.importc, cdecl.}
proc gtk_numeric_sorter_new*(expression: pointer): GtkNumericSorter {.importc, cdecl.}
proc gtk_numeric_sorter_get_expression*(self: GtkNumericSorter): pointer {.importc, cdecl.}
proc gtk_numeric_sorter_set_expression*(self: GtkNumericSorter, expression: pointer) {.importc, cdecl.}
proc gtk_numeric_sorter_get_sort_order*(self: GtkNumericSorter): gint {.importc, cdecl.}
proc gtk_numeric_sorter_set_sort_order*(self: GtkNumericSorter, sortOrder: gint) {.importc, cdecl.}
proc gtk_multi_sorter_new*(): GtkMultiSorter {.importc, cdecl.}
proc gtk_multi_sorter_append*(self: GtkMultiSorter, sorter: GtkSorter) {.importc, cdecl.}
proc gtk_multi_sorter_remove*(self: GtkMultiSorter, position: guint) {.importc, cdecl.}
proc gtk_filter_changed*(self: GtkFilter, change: gint) {.importc, cdecl.}
proc gtk_sorter_changed*(self: GtkSorter, change: gint) {.importc, cdecl.}


# ============================================================================
# EXPRESSIONS (GTK 4 Property Bindings)
# ============================================================================
type
  GtkExpression* = pointer
  GtkPropertyExpression* = pointer
  GtkConstantExpression* = pointer
  GtkObjectExpression* = pointer
  GtkClosureExpression* = pointer
proc gtk_property_expression_new*(thisType: GType, expression: GtkExpression, propertyName: cstring): GtkPropertyExpression {.importc, cdecl.}
proc gtk_property_expression_get_expression*(expression: GtkPropertyExpression): GtkExpression {.importc, cdecl.}
proc gtk_property_expression_get_pspec*(expression: GtkPropertyExpression): pointer {.importc, cdecl.}
proc gtk_constant_expression_new*(valueType: GType): GtkConstantExpression {.importc, cdecl.}
proc gtk_constant_expression_new_for_value*(value: GValue): GtkConstantExpression {.importc, cdecl.}
proc gtk_constant_expression_get_value*(expression: GtkConstantExpression): GValue {.importc, cdecl.}
proc gtk_object_expression_new*(obj: GObject): GtkObjectExpression {.importc, cdecl.}
proc gtk_object_expression_get_object*(expression: GtkObjectExpression): GObject {.importc, cdecl.}
proc gtk_closure_expression_new*(valueType: GType, closure: pointer, nParams: guint, params: ptr GtkExpression): GtkClosureExpression {.importc, cdecl.}
proc gtk_expression_ref*(self: GtkExpression): GtkExpression {.importc, cdecl.}
proc gtk_expression_unref*(self: GtkExpression) {.importc, cdecl.}
proc gtk_expression_get_value_type*(self: GtkExpression): GType {.importc, cdecl.}
proc gtk_expression_is_static*(self: GtkExpression): gboolean {.importc, cdecl.}
proc gtk_expression_evaluate*(self: GtkExpression, this: gpointer, value: GValue): gboolean {.importc, cdecl.}
proc gtk_expression_watch*(self: GtkExpression, this: gpointer, notify: pointer, userData: gpointer, userDestroy: GDestroyNotify): pointer {.importc, cdecl.}
proc gtk_expression_bind*(self: GtkExpression, target: gpointer, property: cstring, this: gpointer): pointer {.importc, cdecl.}


# ============================================================================
# VIDEO (GTK 4)
# ============================================================================
type
  GtkVideo* = pointer
  GtkMediaStream* = pointer
  GtkMediaFile* = pointer
proc gtk_video_new*(): GtkVideo {.importc, cdecl.}
proc gtk_video_new_for_media_stream*(stream: GtkMediaStream): GtkVideo {.importc, cdecl.}
proc gtk_video_new_for_file*(file: GFile): GtkVideo {.importc, cdecl.}
proc gtk_video_new_for_filename*(filename: cstring): GtkVideo {.importc, cdecl.}
proc gtk_video_new_for_resource*(resourcePath: cstring): GtkVideo {.importc, cdecl.}
proc gtk_video_get_media_stream*(self: GtkVideo): GtkMediaStream {.importc, cdecl.}
proc gtk_video_set_media_stream*(self: GtkVideo, stream: GtkMediaStream) {.importc, cdecl.}
proc gtk_video_get_file*(self: GtkVideo): GFile {.importc, cdecl.}
proc gtk_video_set_file*(self: GtkVideo, file: GFile) {.importc, cdecl.}
proc gtk_video_set_filename*(self: GtkVideo, filename: cstring) {.importc, cdecl.}
proc gtk_video_set_resource*(self: GtkVideo, resourcePath: cstring) {.importc, cdecl.}
proc gtk_video_get_autoplay*(self: GtkVideo): gboolean {.importc, cdecl.}
proc gtk_video_set_autoplay*(self: GtkVideo, autoplay: gboolean) {.importc, cdecl.}
proc gtk_video_get_loop*(self: GtkVideo): gboolean {.importc, cdecl.}
proc gtk_video_set_loop*(self: GtkVideo, loop: gboolean) {.importc, cdecl.}
proc gtk_media_stream_is_prepared*(self: GtkMediaStream): gboolean {.importc, cdecl.}
proc gtk_media_stream_get_error*(self: GtkMediaStream): GError {.importc, cdecl.}
proc gtk_media_stream_has_audio*(self: GtkMediaStream): gboolean {.importc, cdecl.}
proc gtk_media_stream_has_video*(self: GtkMediaStream): gboolean {.importc, cdecl.}
proc gtk_media_stream_play*(self: GtkMediaStream) {.importc, cdecl.}
proc gtk_media_stream_pause*(self: GtkMediaStream) {.importc, cdecl.}
proc gtk_media_stream_get_playing*(self: GtkMediaStream): gboolean {.importc, cdecl.}
proc gtk_media_stream_set_playing*(self: GtkMediaStream, playing: gboolean) {.importc, cdecl.}
proc gtk_media_stream_get_ended*(self: GtkMediaStream): gboolean {.importc, cdecl.}
proc gtk_media_stream_get_timestamp*(self: GtkMediaStream): gint64 {.importc, cdecl.}
proc gtk_media_stream_get_duration*(self: GtkMediaStream): gint64 {.importc, cdecl.}
proc gtk_media_stream_is_seekable*(self: GtkMediaStream): gboolean {.importc, cdecl.}
proc gtk_media_stream_is_seeking*(self: GtkMediaStream): gboolean {.importc, cdecl.}
proc gtk_media_stream_seek*(self: GtkMediaStream, timestamp: gint64) {.importc, cdecl.}
proc gtk_media_stream_get_loop*(self: GtkMediaStream): gboolean {.importc, cdecl.}
proc gtk_media_stream_set_loop*(self: GtkMediaStream, loop: gboolean) {.importc, cdecl.}
proc gtk_media_stream_get_muted*(self: GtkMediaStream): gboolean {.importc, cdecl.}
proc gtk_media_stream_set_muted*(self: GtkMediaStream, muted: gboolean) {.importc, cdecl.}
proc gtk_media_stream_get_volume*(self: GtkMediaStream): gdouble {.importc, cdecl.}
proc gtk_media_stream_set_volume*(self: GtkMediaStream, volume: gdouble) {.importc, cdecl.}
proc gtk_media_stream_realize*(self: GtkMediaStream, surface: pointer) {.importc, cdecl.}
proc gtk_media_stream_unrealize*(self: GtkMediaStream, surface: pointer) {.importc, cdecl.}
proc gtk_media_file_new*(): GtkMediaFile {.importc, cdecl.}
proc gtk_media_file_new_for_filename*(filename: cstring): GtkMediaFile {.importc, cdecl.}
proc gtk_media_file_new_for_resource*(resourcePath: cstring): GtkMediaFile {.importc, cdecl.}
proc gtk_media_file_new_for_file*(file: GFile): GtkMediaFile {.importc, cdecl.}
proc gtk_media_file_clear*(self: GtkMediaFile) {.importc, cdecl.}
proc gtk_media_file_set_filename*(self: GtkMediaFile, filename: cstring) {.importc, cdecl.}
proc gtk_media_file_set_resource*(self: GtkMediaFile, resourcePath: cstring) {.importc, cdecl.}
proc gtk_media_file_set_file*(self: GtkMediaFile, file: GFile) {.importc, cdecl.}
proc gtk_media_file_get_file*(self: GtkMediaFile): GFile {.importc, cdecl.}
proc gtk_media_file_set_input_stream*(self: GtkMediaFile, stream: pointer) {.importc, cdecl.}
proc gtk_media_file_get_input_stream*(self: GtkMediaFile): pointer {.importc, cdecl.}


# ============================================================================
# MEDIA CONTROLS
# ============================================================================
type
  GtkMediaControls* = pointer
proc gtk_media_controls_new*(stream: GtkMediaStream): GtkMediaControls {.importc, cdecl.}
proc gtk_media_controls_get_media_stream*(self: GtkMediaControls): GtkMediaStream {.importc, cdecl.}
proc gtk_media_controls_set_media_stream*(self: GtkMediaControls, stream: GtkMediaStream) {.importc, cdecl.}


# ============================================================================
# SNAPSHOT (Drawing API)
# ============================================================================
type
  GtkSnapshot* = pointer
  GdkRGBA* {.bycopy.} = object
    red*: gdouble
    green*: gdouble
    blue*: gdouble
    alpha*: gdouble
proc gtk_snapshot_new*(): GtkSnapshot {.importc, cdecl.}
proc gtk_snapshot_free_to_node*(snapshot: GtkSnapshot): pointer {.importc, cdecl.}
proc gtk_snapshot_free_to_paintable*(snapshot: GtkSnapshot, size: pointer): pointer {.importc, cdecl.}
proc gtk_snapshot_to_node*(snapshot: GtkSnapshot): pointer {.importc, cdecl.}
proc gtk_snapshot_to_paintable*(snapshot: GtkSnapshot, size: pointer): pointer {.importc, cdecl.}
proc gtk_snapshot_append_node*(snapshot: GtkSnapshot, node: pointer) {.importc, cdecl.}
proc gtk_snapshot_append_cairo*(snapshot: GtkSnapshot, bounds: pointer): cairo_t {.importc, cdecl.}
proc gtk_snapshot_append_color*(snapshot: GtkSnapshot, color: ptr GdkRGBA, bounds: pointer) {.importc, cdecl.}
proc gtk_snapshot_append_texture*(snapshot: GtkSnapshot, texture: GdkTexture, bounds: pointer) {.importc, cdecl.}
proc gtk_snapshot_append_border*(snapshot: GtkSnapshot, outline: pointer, borderWidth: ptr gfloat, borderColor: ptr GdkRGBA) {.importc, cdecl.}
proc gtk_snapshot_push_opacity*(snapshot: GtkSnapshot, opacity: gdouble) {.importc, cdecl.}
proc gtk_snapshot_push_blur*(snapshot: GtkSnapshot, radius: gdouble) {.importc, cdecl.}
proc gtk_snapshot_push_clip*(snapshot: GtkSnapshot, bounds: pointer) {.importc, cdecl.}
proc gtk_snapshot_push_cross_fade*(snapshot: GtkSnapshot, progress: gdouble) {.importc, cdecl.}
proc gtk_snapshot_pop*(snapshot: GtkSnapshot) {.importc, cdecl.}
proc gtk_snapshot_save*(snapshot: GtkSnapshot) {.importc, cdecl.}
proc gtk_snapshot_restore*(snapshot: GtkSnapshot) {.importc, cdecl.}
proc gtk_snapshot_transform*(snapshot: GtkSnapshot, transform: pointer) {.importc, cdecl.}
proc gtk_snapshot_translate*(snapshot: GtkSnapshot, point: pointer) {.importc, cdecl.}
proc gtk_snapshot_rotate*(snapshot: GtkSnapshot, angle: gfloat) {.importc, cdecl.}
proc gtk_snapshot_scale*(snapshot: GtkSnapshot, factorX: gfloat, factorY: gfloat) {.importc, cdecl.}


# ============================================================================
# COLOR UTILITIES
# ============================================================================
proc gdk_rgba_parse*(rgba: ptr GdkRGBA, spec: cstring): gboolean {.importc, cdecl.}
proc gdk_rgba_to_string*(rgba: ptr GdkRGBA): cstring {.importc, cdecl.}
proc gdk_rgba_copy*(rgba: ptr GdkRGBA): ptr GdkRGBA {.importc, cdecl.}
proc gdk_rgba_free*(rgba: ptr GdkRGBA) {.importc, cdecl.}
proc gdk_rgba_equal*(p1: ptr GdkRGBA, p2: ptr GdkRGBA): gboolean {.importc, cdecl.}
proc gdk_rgba_hash*(p: ptr GdkRGBA): guint {.importc, cdecl.}


# ============================================================================
# ADDITIONAL GLIB LIST FUNCTIONS
# ============================================================================
type
  GList* = object
    data*: gpointer
    next*: ptr GList
    prev*: ptr GList
  GSList* = object
    data*: gpointer
    next*: ptr GSList
proc g_list_append*(list: ptr GList, data: gpointer): ptr GList {.importc, cdecl.}
proc g_list_prepend*(list: ptr GList, data: gpointer): ptr GList {.importc, cdecl.}
proc g_list_insert*(list: ptr GList, data: gpointer, position: gint): ptr GList {.importc, cdecl.}
proc g_list_remove*(list: ptr GList, data: gconstpointer): ptr GList {.importc, cdecl.}
proc g_list_remove_link*(list: ptr GList, llink: ptr GList): ptr GList {.importc, cdecl.}
proc g_list_delete_link*(list: ptr GList, linkList: ptr GList): ptr GList {.importc, cdecl.}
proc g_list_remove_all*(list: ptr GList, data: gconstpointer): ptr GList {.importc, cdecl.}
proc g_list_free*(list: ptr GList) {.importc, cdecl.}
proc g_list_free_full*(list: ptr GList, freeFunc: GDestroyNotify) {.importc, cdecl.}
proc g_list_length*(list: ptr GList): guint {.importc, cdecl.}
proc g_list_copy*(list: ptr GList): ptr GList {.importc, cdecl.}
proc g_list_nth*(list: ptr GList, n: guint): ptr GList {.importc, cdecl.}
proc g_list_nth_data*(list: ptr GList, n: guint): gpointer {.importc, cdecl.}
proc g_list_find*(list: ptr GList, data: gconstpointer): ptr GList {.importc, cdecl.}
proc g_list_position*(list: ptr GList, llink: ptr GList): gint {.importc, cdecl.}
proc g_list_index*(list: ptr GList, data: gconstpointer): gint {.importc, cdecl.}
proc g_list_last*(list: ptr GList): ptr GList {.importc, cdecl.}
proc g_list_first*(list: ptr GList): ptr GList {.importc, cdecl.}
proc g_list_reverse*(list: ptr GList): ptr GList {.importc, cdecl.}
proc g_list_sort*(list: ptr GList, compareFunc: pointer): ptr GList {.importc, cdecl.}
proc g_list_concat*(list1: ptr GList, list2: ptr GList): ptr GList {.importc, cdecl.}
proc g_list_foreach*(list: ptr GList, callback: pointer, userData: gpointer) {.importc, cdecl.}
proc g_slist_append*(list: ptr GSList, data: gpointer): ptr GSList {.importc, cdecl.}
proc g_slist_prepend*(list: ptr GSList, data: gpointer): ptr GSList {.importc, cdecl.}
proc g_slist_free*(list: ptr GSList) {.importc, cdecl.}
proc g_slist_length*(list: ptr GSList): guint {.importc, cdecl.}




# ============================================================================
# ДОПОЛНИТЕЛЬНЫЕ ФУНКЦИИ GTK4 И ВСПОМОГАТЕЛЬНЫЕ API
# ============================================================================

{.push importc, cdecl.}


# --------------------------------------------------------------------------
# ACTION API
# --------------------------------------------------------------------------


# --------------------------------------------------------------------------
# GRAPH API
# --------------------------------------------------------------------------


# --------------------------------------------------------------------------
# GSK API
# --------------------------------------------------------------------------

proc gtk_about_dialog_get_license_type*(about: pointer): cint  # реально: GtkLicense (enum) — было ошибочно pointer
proc gtk_about_dialog_get_wrap_license*(about: pointer): gboolean
proc gtk_about_dialog_get_system_information*(about: pointer): cstring
proc gtk_about_dialog_get_documenters*(about: pointer): pointer
proc gtk_about_dialog_get_artists*(about: pointer): pointer
proc gtk_about_dialog_get_translator_credits*(about: pointer): cstring
proc gtk_accessible_get_at_context*(self: pointer): pointer
proc gtk_accessible_get_accessible_parent*(self: pointer): pointer
proc gtk_accessible_get_first_accessible_child*(self: pointer): pointer
proc gtk_accessible_get_next_accessible_sibling*(self: pointer): pointer
proc gtk_accessible_get_accessible_role*(self: pointer): cint  # реально: GtkAccessibleRole (enum) — было ошибочно pointer
proc gtk_accessible_list_get_type*(): GType
proc gtk_accessible_list_get_objects*(accessible_list: pointer): pointer
proc gtk_accessible_list_new_from_list*(list: pointer): pointer
proc gtk_accessible_text_update_caret_position*(self: pointer)
proc gtk_accessible_text_update_selection_bound*(self: pointer)
proc gtk_action_bar_get_revealed*(action_bar: pointer): gboolean
proc gtk_adjustment_get_step_increment*(adjustment: pointer): gdouble
proc gtk_adjustment_get_page_increment*(adjustment: pointer): gdouble
proc gtk_adjustment_get_page_size*(adjustment: pointer): gdouble
proc gtk_adjustment_get_minimum_increment*(adjustment: pointer): gdouble
proc gtk_application_window_get_show_menubar*(window: pointer): gboolean
proc gtk_application_window_set_show_menubar*(window: pointer, showMenubar: gboolean)
proc gtk_application_window_get_id*(window: pointer): guint
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_application_window_get_help_overlay*(window: pointer): pointer
proc gtk_at_context_get_accessible*(self: pointer): pointer
proc gtk_at_context_get_accessible_role*(self: pointer): cint  # реально: GtkAccessibleRole (enum) — было ошибочно pointer
proc gtk_at_spi_socket_get_bus_name*(self: pointer): cstring
proc gtk_at_spi_socket_get_object_path*(self: pointer): cstring
proc gtk_bin_layout_new*(): pointer

# --------------------------------------------------------------------------
# G API
# --------------------------------------------------------------------------

proc g_string_free*(string: pointer, freeSegment: gboolean): cstring
proc g_string_new*(init: cstring): pointer
proc g_string_append*(str: pointer, val: cstring): pointer
proc g_string_append_len*(str: pointer, val: cstring, len: gssize): pointer
proc g_string_append_c*(str: pointer, c: char): pointer
proc g_string_prepend*(str: pointer, val: cstring): pointer
proc g_string_insert*(str: pointer, pos: gssize, val: cstring): pointer
proc g_string_truncate*(str: pointer, len: gsize): pointer
proc g_string_set_size*(str: pointer, len: gsize): pointer

# --------------------------------------------------------------------------
# BITMASK / BITSET API
# --------------------------------------------------------------------------

proc gtk_bitset_ref*(self: pointer): pointer
proc gtk_bitset_unref*(self: pointer)
proc gtk_bitset_is_empty*(self: pointer): gboolean
proc gtk_bitset_get_size*(self: pointer): guint64
proc gtk_bitset_get_minimum*(self: pointer): guint
proc gtk_bitset_get_maximum*(self: pointer): guint
proc gtk_bitset_new_empty*(): pointer
proc gtk_bitset_copy*(self: pointer): pointer
proc gtk_bitset_remove_all*(self: pointer)
proc gtk_bitset_iter_get_value*(iter: pointer): guint
proc gtk_bitset_iter_is_valid*(iter: pointer): gboolean
proc gtk_bookmark_list_get_filename*(self: pointer): cstring
proc gtk_bookmark_list_get_attributes*(self: pointer): cstring
proc gtk_bookmark_list_get_io_priority*(self: pointer): gint
proc gtk_bookmark_list_is_loading*(self: pointer): gboolean
proc gtk_bool_filter_new*(expression: pointer): pointer
proc gtk_bool_filter_get_expression*(self: pointer): pointer
proc gtk_bool_filter_get_invert*(self: pointer): gboolean
proc gtk_border_free*(border: pointer)
proc gtk_box_layout_new*(orientation: GtkOrientation): pointer
proc gtk_box_layout_get_homogeneous*(box_layout: pointer): gboolean
proc gtk_box_layout_get_spacing*(box_layout: pointer): guint
proc gtk_box_layout_get_baseline_position*(box_layout: pointer): cint  # реально: GtkBaselinePosition (enum) — было ошибочно pointer
proc gtk_box_layout_get_baseline_child*(box_layout: pointer): gint
proc gtk_buildable_get_buildable_id*(buildable: pointer): cstring
proc gtk_buildable_parse_context_pop*(context: pointer): pointer
proc gtk_buildable_parse_context_get_element*(context: pointer): cstring
proc gtk_builder_error_quark*(): GQuark

# --------------------------------------------------------------------------
# FREE API
# --------------------------------------------------------------------------

proc gtk_builder_cscope_new*(): pointer
proc gtk_calendar_get_show_week_numbers*(self: pointer): gboolean
proc gtk_calendar_get_show_heading*(self: pointer): gboolean
proc gtk_calendar_get_show_day_names*(self: pointer): gboolean
proc gtk_calendar_get_day*(self: pointer): gint
proc gtk_calendar_get_month*(self: pointer): gint
proc gtk_calendar_get_year*(self: pointer): gint
proc gtk_calendar_get_date*(self: pointer): pointer
proc gtk_center_box_get_shrink_center_last*(self: pointer): gboolean
proc gtk_center_layout_new*(): pointer
proc gtk_center_layout_get_orientation*(self: pointer): cint  # реально: GtkOrientation (enum) — было ошибочно pointer
proc gtk_center_layout_get_baseline_position*(self: pointer): cint  # реально: GtkBaselinePosition (enum) — было ошибочно pointer
proc gtk_center_layout_get_start_widget*(self: pointer): pointer
proc gtk_center_layout_get_center_widget*(self: pointer): pointer
proc gtk_center_layout_get_end_widget*(self: pointer): pointer
proc gtk_center_layout_get_shrink_center_last*(self: pointer): gboolean
proc gtk_color_dialog_button_new*(dialog: pointer): pointer
proc gtk_color_dialog_button_get_rgba*(self: pointer): pointer
proc gtk_color_dialog_get_title*(self: pointer): cstring
proc gtk_color_dialog_get_modal*(self: pointer): gboolean
proc gtk_color_dialog_get_with_alpha*(self: pointer): gboolean
proc gtk_column_view_cell_get_item*(self: pointer): pointer
proc gtk_column_view_cell_get_child*(self: pointer): pointer
proc gtk_column_view_column_get_sorter*(self: pointer): pointer
proc gtk_column_view_column_get_header_menu*(self: pointer): pointer
proc gtk_column_view_column_get_id*(self: pointer): cstring
proc gtk_column_view_get_sorter*(self: pointer): pointer
proc gtk_column_view_get_tab_behavior*(self: pointer): cint  # реально: GtkListTabBehavior (enum) — было ошибочно pointer
proc gtk_column_view_get_row_factory*(self: pointer): pointer
proc gtk_column_view_get_header_factory*(self: pointer): pointer
proc gtk_column_view_row_get_item*(self: pointer): pointer
proc gtk_column_view_row_get_accessible_description*(self: pointer): cstring
proc gtk_column_view_row_get_accessible_label*(self: pointer): cstring
proc gtk_column_view_sorter_get_primary_sort_column*(self: pointer): pointer
proc gtk_column_view_sorter_get_primary_sort_order*(self: pointer): cint  # реально: GtkSortType (enum) — было ошибочно pointer
proc gtk_column_view_sorter_get_n_sort_columns*(self: pointer): guint
proc gtk_constraint_is_constant*(constraint: pointer): gboolean
proc gtk_constraint_vfl_parser_error_quark*(): GQuark
proc gtk_constraint_layout_observe_constraints*(layout: pointer): pointer
proc gtk_constraint_layout_observe_guides*(layout: pointer): pointer
proc gtk_css_parser_error_quark*(): GQuark
proc gtk_css_parser_warning_quark*(): GQuark
proc gtk_css_provider_to_string*(provider: pointer): cstring
proc gtk_css_section_ref*(section: pointer): pointer
proc gtk_css_section_unref*(section: pointer)
proc gtk_css_section_to_string*(section: pointer): cstring
proc gtk_css_section_get_parent*(section: pointer): pointer
proc gtk_css_section_get_file*(section: pointer): pointer
proc gtk_css_section_get_start_location*(section: pointer): pointer
proc gtk_css_section_get_end_location*(section: pointer): pointer
proc gtk_dialog_error_quark*(): GQuark
proc gtk_directory_list_get_file*(self: pointer): pointer
proc gtk_directory_list_get_attributes*(self: pointer): cstring
proc gtk_directory_list_get_io_priority*(self: pointer): gint
proc gtk_directory_list_is_loading*(self: pointer): gboolean
proc gtk_directory_list_get_error*(self: pointer): pointer
proc gtk_directory_list_get_monitored*(self: pointer): gboolean
proc gtk_drag_icon_get_for_drag*(drag: pointer): pointer
proc gtk_drag_icon_get_child*(self: pointer): pointer
proc gtk_drag_icon_create_widget_for_value*(value: pointer): pointer
proc gtk_drop_controller_motion_new*(): pointer
proc gtk_drop_controller_motion_contains_pointer*(self: pointer): gboolean
proc gtk_drop_controller_motion_get_drop*(self: pointer): pointer
proc gtk_drop_controller_motion_is_pointer*(self: pointer): gboolean
proc gtk_drop_down_get_header_factory*(self: pointer): pointer
proc gtk_drop_down_get_search_match_mode*(self: pointer): cint  # реально: GtkStringFilterMatchMode (enum) — было ошибочно pointer
proc gtk_drop_target_async_get_formats*(self: pointer): pointer
proc gtk_drop_target_async_get_actions*(self: pointer): cint  # реально: GdkDragAction (enum) — было ошибочно pointer
proc gtk_editable_init_delegate*(editable: pointer)
proc gtk_editable_finish_delegate*(editable: pointer)
proc gtk_entry_get_overwrite_mode*(entry: pointer): gboolean
proc gtk_event_controller_get_current_event*(controller: pointer): pointer
proc gtk_event_controller_get_current_event_time*(controller: pointer): guint32
proc gtk_event_controller_get_current_event_device*(controller: pointer): pointer
proc gtk_event_controller_get_current_event_state*(controller: pointer): cint  # реально: GdkModifierType (enum) — было ошибочно pointer
proc gtk_expander_get_use_underline*(expander: pointer): gboolean
proc gtk_expander_get_use_markup*(expander: pointer): gboolean
proc gtk_expander_get_resize_toplevel*(expander: pointer): gboolean
proc gtk_expression_watch_ref*(watch: pointer): pointer
proc gtk_expression_watch_unref*(watch: pointer)
proc gtk_expression_watch_unwatch*(watch: pointer)
proc gtk_value_get_expression*(value: pointer): pointer
proc gtk_value_dup_expression*(value: pointer): pointer
proc gtk_file_dialog_new*(): pointer
proc gtk_file_dialog_get_title*(self: pointer): cstring
proc gtk_file_dialog_get_modal*(self: pointer): gboolean
proc gtk_file_dialog_get_filters*(self: pointer): pointer
proc gtk_file_dialog_get_default_filter*(self: pointer): pointer
proc gtk_file_dialog_get_initial_folder*(self: pointer): pointer
proc gtk_file_dialog_get_initial_name*(self: pointer): cstring
proc gtk_file_dialog_get_initial_file*(self: pointer): pointer
proc gtk_file_dialog_get_accept_label*(self: pointer): cstring
proc gtk_file_filter_new*(): pointer
proc gtk_file_filter_get_name*(filter: pointer): cstring
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_file_filter_add_pixbuf_formats*(filter: pointer)
proc gtk_file_filter_get_attributes*(filter: pointer): pointer
proc gtk_file_filter_to_gvariant*(filter: pointer): pointer
proc gtk_file_filter_new_from_gvariant*(variant: pointer): pointer
proc gtk_file_launcher_new*(file: pointer): pointer
proc gtk_file_launcher_get_file*(self: pointer): pointer
proc gtk_file_launcher_get_always_ask*(self: pointer): gboolean
proc gtk_file_launcher_get_writable*(self: pointer): gboolean
proc gtk_filter_get_strictness*(self: pointer): cint  # реально: GtkFilterMatch (enum) — было ошибочно pointer
proc gtk_fixed_layout_new*(): pointer
proc gtk_fixed_layout_child_get_transform*(child: pointer): pointer
proc gtk_flatten_list_model_new*(model: pointer): pointer
proc gtk_flatten_list_model_get_model*(self: pointer): pointer
proc gtk_flow_box_child_is_selected*(child: pointer): gboolean
proc gtk_flow_box_child_changed*(child: pointer)
proc gtk_flow_box_get_activate_on_single_click*(box: pointer): gboolean
proc gtk_flow_box_remove_all*(box: pointer)
proc gtk_flow_box_select_all*(box: pointer)
proc gtk_flow_box_unselect_all*(box: pointer)
proc gtk_flow_box_invalidate_filter*(box: pointer)
proc gtk_flow_box_invalidate_sort*(box: pointer)
proc gtk_font_dialog_button_new*(dialog: pointer): pointer
proc gtk_font_dialog_button_get_dialog*(self: pointer): pointer
proc gtk_font_dialog_button_get_level*(self: pointer): cint  # реально: GtkFontLevel (enum) — было ошибочно pointer
proc gtk_font_dialog_button_get_font_desc*(self: pointer): pointer
proc gtk_font_dialog_button_get_font_features*(self: pointer): cstring
proc gtk_font_dialog_button_get_language*(self: pointer): pointer
proc gtk_font_dialog_button_get_use_font*(self: pointer): gboolean
proc gtk_font_dialog_button_get_use_size*(self: pointer): gboolean
proc gtk_font_dialog_new*(): pointer
proc gtk_font_dialog_get_title*(self: pointer): cstring
proc gtk_font_dialog_get_modal*(self: pointer): gboolean
proc gtk_font_dialog_get_language*(self: pointer): pointer
proc gtk_font_dialog_get_font_map*(self: pointer): pointer
proc gtk_font_dialog_get_filter*(self: pointer): pointer
proc gtk_gesture_pan_new*(orientation: GtkOrientation): pointer
proc gtk_gesture_pan_get_orientation*(gesture: pointer): cint  # реально: GtkOrientation (enum) — было ошибочно pointer
proc gtk_gesture_stylus_new*(): pointer
proc gtk_gesture_stylus_get_stylus_only*(gesture: pointer): gboolean
proc gtk_gesture_stylus_get_device_tool*(gesture: pointer): pointer
proc gtk_gl_area_get_allowed_apis*(area: pointer): cint  # реально: GdkGLAPI (enum) — было ошибочно pointer
proc gtk_gl_area_get_api*(area: pointer): cint  # реально: GdkGLAPI (enum) — было ошибочно pointer
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_gl_area_get_use_es*(area: pointer): gboolean
proc gtk_gl_area_get_auto_render*(area: pointer): gboolean
proc gtk_gl_area_get_context*(area: pointer): pointer
proc gtk_gl_area_get_error*(area: pointer): pointer
proc gtk_graphics_offload_new*(child: GtkWidget): pointer
proc gtk_graphics_offload_get_child*(self: pointer): pointer
proc gtk_graphics_offload_get_enabled*(self: pointer): cint  # реально: GtkGraphicsOffloadEnabled (enum) — было ошибочно pointer
proc gtk_grid_layout_new*(): pointer
proc gtk_grid_layout_get_row_homogeneous*(grid: pointer): gboolean
proc gtk_grid_layout_get_row_spacing*(grid: pointer): guint
proc gtk_grid_layout_get_column_homogeneous*(grid: pointer): gboolean
proc gtk_grid_layout_get_column_spacing*(grid: pointer): guint
proc gtk_grid_layout_get_baseline_row*(grid: pointer): gint
proc gtk_grid_layout_child_get_row*(child: pointer): gint
proc gtk_grid_layout_child_get_column*(child: pointer): gint
proc gtk_grid_layout_child_get_column_span*(child: pointer): gint
proc gtk_grid_layout_child_get_row_span*(child: pointer): gint
proc gtk_grid_view_get_tab_behavior*(self: pointer): cint  # реально: GtkListTabBehavior (enum) — было ошибочно pointer
proc gtk_icon_paintable_get_file*(self: pointer): pointer
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_icon_paintable_get_icon_name*(self: pointer): cstring
  proc gtk_icon_paintable_is_symbolic*(self: pointer): gboolean
proc gtk_icon_theme_error_quark*(): GQuark
proc gtk_icon_theme_get_display*(self: pointer): pointer
proc gtk_icon_theme_get_search_path*(self: pointer): pointer
proc gtk_icon_theme_get_resource_path*(self: pointer): pointer
proc gtk_icon_theme_get_theme_name*(self: pointer): cstring
proc gtk_icon_theme_get_icon_names*(self: pointer): pointer

# --------------------------------------------------------------------------
# ICON API
# --------------------------------------------------------------------------

proc gtk_image_new_from_resource*(resource_path: cstring): pointer
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_image_new_from_pixbuf*(pixbuf: pointer): ptr GtkWidget
proc gtk_image_new_from_gicon*(icon: pointer): pointer
proc gtk_image_clear*(image: pointer)
proc gtk_image_get_storage_type*(image: pointer): cint  # реально: GtkImageType (enum) — было ошибочно pointer
proc gtk_image_get_gicon*(image: pointer): pointer
proc gtk_image_get_icon_size*(image: pointer): cint  # реально: GtkIconSize (enum) — было ошибочно pointer
proc gtk_im_context_focus_in*(context: pointer)
proc gtk_im_context_focus_out*(context: pointer)
proc gtk_im_context_reset*(context: pointer)
proc gtk_im_multicontext_get_context_id*(context: pointer): cstring

# --------------------------------------------------------------------------
# G API
# --------------------------------------------------------------------------

proc g_clear_pointer*(pp: ptr gpointer, destroy: GDestroyNotify)
proc g_unichar_isspace*(c: gunichar): gboolean
proc gtk_label_get_label*(self: pointer): cstring
proc gtk_label_get_mnemonic_keyval*(self: pointer): guint
proc gtk_layout_child_get_layout_manager*(layout_child: pointer): pointer
proc gtk_layout_child_get_child_widget*(layout_child: pointer): pointer
proc gtk_layout_manager_get_request_mode*(manager: pointer): cint  # реально: GtkSizeRequestMode (enum) — было ошибочно pointer
proc gtk_layout_manager_get_widget*(manager: pointer): pointer
proc gtk_layout_manager_layout_changed*(manager: pointer)
proc gtk_level_bar_get_mode*(self: pointer): cint  # реально: GtkLevelBarMode (enum) — было ошибочно pointer
proc gtk_level_bar_get_inverted*(self: pointer): gboolean
proc gtk_list_box_row_get_header*(row: pointer): pointer
proc gtk_list_box_row_changed*(row: pointer)
proc gtk_list_box_row_is_selected*(row: pointer): gboolean
proc gtk_list_box_row_get_selectable*(row: pointer): gboolean
proc gtk_list_box_row_get_activatable*(row: pointer): gboolean
proc gtk_list_box_remove_all*(box: pointer)
proc gtk_list_box_select_all*(box: pointer)
proc gtk_list_box_unselect_all*(box: pointer)
proc gtk_list_box_invalidate_filter*(box: pointer)
proc gtk_list_box_invalidate_sort*(box: pointer)
proc gtk_list_box_invalidate_headers*(box: pointer)
proc gtk_list_box_get_activate_on_single_click*(box: pointer): gboolean
proc gtk_list_box_drag_unhighlight_row*(box: pointer)
proc gtk_list_box_get_show_separators*(box: pointer): gboolean
proc gtk_list_header_get_item*(self: pointer): pointer
proc gtk_list_header_get_child*(self: pointer): pointer
proc gtk_list_item_get_accessible_description*(self: pointer): cstring
proc gtk_list_item_get_accessible_label*(self: pointer): cstring
proc gtk_list_view_get_header_factory*(self: pointer): pointer
proc gtk_list_view_get_tab_behavior*(self: pointer): cint  # реально: GtkListTabBehavior (enum) — было ошибочно pointer
proc gtk_map_list_model_get_model*(self: pointer): pointer
proc gtk_map_list_model_has_map*(self: pointer): gboolean
proc gtk_media_file_new_for_input_stream*(stream: pointer): pointer
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_media_stream_unprepared*(self: pointer)
proc gtk_media_stream_stream_unprepared*(self: pointer)
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_media_stream_ended*(self: pointer)
proc gtk_media_stream_stream_ended*(self: pointer)
proc gtk_media_stream_seek_success*(self: pointer)
proc gtk_media_stream_seek_failed*(self: pointer)
proc gtk_menu_button_get_label*(menu_button: pointer): cstring
proc gtk_menu_button_get_can_shrink*(menu_button: pointer): gboolean
proc gtk_mount_operation_get_type*(): GType
proc gtk_mount_operation_is_showing*(op: pointer): gboolean
proc gtk_mount_operation_get_parent*(op: pointer): pointer
proc gtk_mount_operation_get_display*(op: pointer): pointer
proc gtk_any_filter_new*(): pointer
proc gtk_every_filter_new*(): pointer
proc gtk_native_realize*(self: pointer)
proc gtk_native_unrealize*(self: pointer)
proc gtk_native_get_for_surface*(surface: pointer): pointer
proc gtk_notebook_next_page*(notebook: pointer)
proc gtk_notebook_prev_page*(notebook: pointer)
proc gtk_notebook_get_show_border*(notebook: pointer): gboolean
proc gtk_notebook_get_scrollable*(notebook: pointer): gboolean
proc gtk_notebook_popup_disable*(notebook: pointer)
proc gtk_orientable_get_orientation*(orientable: pointer): cint  # реально: GtkOrientation (enum) — было ошибочно pointer
proc gtk_overlay_layout_new*(): pointer
proc gtk_overlay_layout_child_get_measure*(child: pointer): gboolean
proc gtk_overlay_layout_child_get_clip_overlay*(child: pointer): gboolean
proc gtk_page_setup_get_paper_size*(setup: pointer): pointer
proc gtk_page_setup_unix_dialog_get_page_setup*(dialog: pointer): pointer
proc gtk_paned_get_resize_start_child*(paned: pointer): gboolean
proc gtk_paned_get_shrink_start_child*(paned: pointer): gboolean
proc gtk_paned_get_resize_end_child*(paned: pointer): gboolean
proc gtk_paned_get_shrink_end_child*(paned: pointer): gboolean
proc gtk_paned_get_wide_handle*(paned: pointer): gboolean
proc gtk_paper_size_free*(size: pointer)
proc gtk_paper_size_get_width*(size: pointer, unit: cint): gdouble  # unit: GtkUnit
proc gtk_paper_size_get_height*(size: pointer, unit: cint): gdouble  # unit: GtkUnit
proc gtk_paper_size_is_custom*(size: pointer): gboolean
proc gtk_paper_size_is_ipp*(size: pointer): gboolean
proc gtk_password_entry_buffer_new*(): pointer
proc gtk_picture_new_for_paintable*(paintable: pointer): pointer
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_picture_new_for_pixbuf*(pixbuf: pointer): ptr GtkWidget
proc gtk_picture_new_for_resource*(resource_path: cstring): pointer
proc gtk_picture_get_paintable*(self: pointer): pointer
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_picture_get_keep_aspect_ratio*(self: pointer): gboolean
proc gtk_picture_get_content_fit*(self: pointer): cint  # реально: GtkContentFit (enum) — было ошибочно pointer
proc gtk_picture_get_alternative_text*(self: pointer): cstring
proc gtk_popover_get_position*(popover: pointer): cint  # реально: GtkPositionType (enum) — было ошибочно pointer
proc gtk_popover_get_autohide*(popover: pointer): gboolean
proc gtk_popover_get_has_arrow*(popover: pointer): gboolean
proc gtk_popover_get_mnemonics_visible*(popover: pointer): gboolean
proc gtk_popover_get_cascade_popdown*(popover: pointer): gboolean
proc gtk_popover_present*(popover: pointer)
proc gtk_popover_menu_bar_new_from_model*(model: pointer): pointer
proc gtk_popover_menu_bar_get_menu_model*(bar: pointer): pointer
proc gtk_popover_menu_get_flags*(popover: pointer): cint  # реально: GtkPopoverMenuFlags (enum) — было ошибочно pointer

# --------------------------------------------------------------------------
# SUPPORTS API
# --------------------------------------------------------------------------

proc gtk_print_setup_unref*(setup: pointer)
proc gtk_print_setup_get_print_settings*(setup: pointer): pointer
proc gtk_print_setup_get_page_setup*(setup: pointer): pointer
proc gtk_print_dialog_get_title*(self: pointer): cstring
proc gtk_print_dialog_get_accept_label*(self: pointer): cstring
proc gtk_print_dialog_get_modal*(self: pointer): gboolean
proc gtk_print_dialog_get_page_setup*(self: pointer): pointer
proc gtk_print_dialog_get_print_settings*(self: pointer): pointer
proc gtk_printer_get_name*(printer: pointer): cstring
proc gtk_printer_get_state_message*(printer: pointer): cstring
proc gtk_printer_get_description*(printer: pointer): cstring
proc gtk_printer_get_location*(printer: pointer): cstring
proc gtk_printer_get_icon_name*(printer: pointer): cstring
proc gtk_printer_get_job_count*(printer: pointer): gint
proc gtk_printer_is_active*(printer: pointer): gboolean
proc gtk_printer_is_paused*(printer: pointer): gboolean
proc gtk_printer_is_accepting_jobs*(printer: pointer): gboolean
proc gtk_printer_is_virtual*(printer: pointer): gboolean
proc gtk_printer_is_default*(printer: pointer): gboolean
proc gtk_printer_accepts_pdf*(printer: pointer): gboolean
proc gtk_printer_accepts_ps*(printer: pointer): gboolean
proc gtk_printer_has_details*(printer: pointer): gboolean
proc gtk_printer_request_details*(printer: pointer)
proc gtk_printer_get_capabilities*(printer: pointer): cint  # реально: GtkPrintCapabilities (enum) — было ошибочно pointer
proc gtk_print_job_get_title*(job: pointer): cstring
proc gtk_print_job_get_status*(job: pointer): cint  # реально: GtkPrintStatus (enum) — было ошибочно pointer
proc gtk_print_job_get_track_print_status*(job: pointer): gboolean
proc gtk_print_job_get_pages*(job: pointer): cint  # реально: GtkPrintPages (enum) — было ошибочно pointer
proc gtk_print_job_get_page_set*(job: pointer): cint  # реально: GtkPageSet (enum) — было ошибочно pointer
proc gtk_print_job_get_num_copies*(job: pointer): gint
proc gtk_print_job_get_scale*(job: pointer): gdouble
proc gtk_print_job_get_n_up*(job: pointer): guint
proc gtk_print_job_get_n_up_layout*(job: pointer): cint  # реально: GtkNumberUpLayout (enum) — было ошибочно pointer
proc gtk_print_job_get_rotate*(job: pointer): gboolean
proc gtk_print_job_get_collate*(job: pointer): gboolean
proc gtk_print_job_get_reverse*(job: pointer): gboolean
proc gtk_print_error_quark*(): GQuark
proc gtk_print_operation_preview_end_preview*(preview: pointer)
proc gtk_print_settings_get_printer*(settings: pointer): pointer
proc gtk_print_settings_get_orientation*(settings: pointer): cint  # реально: GtkPageOrientation (enum) — было ошибочно pointer
proc gtk_print_settings_get_paper_size*(settings: pointer): pointer
proc gtk_print_settings_get_use_color*(settings: pointer): gboolean
proc gtk_print_settings_get_collate*(settings: pointer): gboolean
proc gtk_print_settings_get_reverse*(settings: pointer): gboolean
proc gtk_print_settings_get_duplex*(settings: pointer): cint  # реально: GtkPrintDuplex (enum) — было ошибочно pointer
proc gtk_print_settings_get_quality*(settings: pointer): cint  # реально: GtkPrintQuality (enum) — было ошибочно pointer
proc gtk_print_settings_get_n_copies*(settings: pointer): gint
proc gtk_print_settings_get_number_up*(settings: pointer): gint
proc gtk_print_settings_get_number_up_layout*(settings: pointer): cint  # реально: GtkNumberUpLayout (enum) — было ошибочно pointer
proc gtk_print_settings_get_resolution*(settings: pointer): gint
proc gtk_print_settings_get_resolution_x*(settings: pointer): gint
proc gtk_print_settings_get_resolution_y*(settings: pointer): gint
proc gtk_print_settings_get_printer_lpi*(settings: pointer): gdouble
proc gtk_print_settings_get_scale*(settings: pointer): gdouble
proc gtk_print_settings_get_print_pages*(settings: pointer): cint  # реально: GtkPrintPages (enum) — было ошибочно pointer
proc gtk_print_settings_get_page_set*(settings: pointer): cint  # реально: GtkPageSet (enum) — было ошибочно pointer
proc gtk_print_settings_get_default_source*(settings: pointer): cstring
proc gtk_print_settings_get_media_type*(settings: pointer): cstring
proc gtk_print_settings_get_dither*(settings: pointer): cstring
proc gtk_print_settings_get_finishings*(settings: pointer): cstring
proc gtk_print_settings_get_output_bin*(settings: pointer): cstring
proc gtk_print_unix_dialog_get_page_setup*(dialog: pointer): pointer
proc gtk_print_unix_dialog_get_current_page*(dialog: pointer): gint
proc gtk_print_unix_dialog_get_settings*(dialog: pointer): pointer
proc gtk_print_unix_dialog_get_selected_printer*(dialog: pointer): pointer
proc gtk_print_unix_dialog_get_manual_capabilities*(dialog: pointer): cint  # реально: GtkPrintCapabilities (enum) — было ошибочно pointer
proc gtk_print_unix_dialog_get_support_selection*(dialog: pointer): gboolean
proc gtk_print_unix_dialog_get_has_selection*(dialog: pointer): gboolean
proc gtk_print_unix_dialog_get_embed_page_setup*(dialog: pointer): gboolean
proc gtk_print_unix_dialog_get_page_setup_set*(dialog: pointer): gboolean

# --------------------------------------------------------------------------
# SETLOCALE API
# --------------------------------------------------------------------------

proc gtk_progress_bar_get_pulse_step*(pbar: pointer): gdouble
proc gtk_progress_bar_get_inverted*(pbar: pointer): gboolean
proc gtk_progress_bar_get_ellipsize*(pbar: pointer): cint  # реально: PangoEllipsizeMode (enum) — было ошибочно pointer
proc gtk_range_get_adjustment*(range: pointer): pointer
proc gtk_range_get_inverted*(range: pointer): gboolean
proc gtk_range_get_flippable*(range: pointer): gboolean
proc gtk_range_get_slider_size_fixed*(range: pointer): gboolean
proc gtk_range_get_value*(range: pointer): gdouble
proc gtk_range_get_show_fill_level*(range: pointer): gboolean
proc gtk_range_get_restrict_to_fill_level*(range: pointer): gboolean
proc gtk_range_get_fill_level*(range: pointer): gdouble
proc gtk_range_get_round_digits*(range: pointer): gint
proc gtk_recent_manager_error_quark*(): GQuark
proc gtk_recent_manager_get_items*(manager: pointer): pointer
proc gtk_recent_info_ref*(info: pointer): pointer
proc gtk_recent_info_unref*(info: pointer)
proc gtk_recent_info_get_uri*(info: pointer): cstring
proc gtk_recent_info_get_display_name*(info: pointer): cstring
proc gtk_recent_info_get_description*(info: pointer): cstring
proc gtk_recent_info_get_mime_type*(info: pointer): cstring
proc gtk_recent_info_get_added*(info: pointer): pointer
proc gtk_recent_info_get_modified*(info: pointer): pointer
proc gtk_recent_info_get_visited*(info: pointer): pointer
proc gtk_recent_info_get_private_hint*(info: pointer): gboolean
proc gtk_recent_info_get_gicon*(info: pointer): pointer
proc gtk_recent_info_get_age*(info: pointer): gint
proc gtk_recent_info_is_local*(info: pointer): gboolean
proc gtk_recent_info_exists*(info: pointer): gboolean
proc gtk_root_get_display*(self: pointer): pointer
proc gtk_root_get_focus*(self: pointer): pointer
proc gtk_scale_button_get_plus_button*(button: pointer): pointer
proc gtk_scale_button_get_minus_button*(button: pointer): pointer
proc gtk_scale_button_get_popup*(button: pointer): pointer
proc gtk_scale_button_get_active*(button: pointer): gboolean
proc gtk_scale_button_get_has_frame*(button: pointer): gboolean
proc gtk_scale_get_has_origin*(scale: pointer): gboolean
proc gtk_scale_get_layout*(scale: pointer): pointer
proc gtk_scale_clear_marks*(scale: pointer)
proc gtk_scrollable_get_hscroll_policy*(scrollable: pointer): cint  # реально: GtkScrollablePolicy (enum) — было ошибочно pointer
proc gtk_scrollable_get_vscroll_policy*(scrollable: pointer): cint  # реально: GtkScrollablePolicy (enum) — было ошибочно pointer
proc gtk_scrolled_window_get_hadjustment*(scrolled_window: pointer): pointer
proc gtk_scrolled_window_get_vadjustment*(scrolled_window: pointer): pointer
proc gtk_scrolled_window_get_hscrollbar*(scrolled_window: pointer): pointer
proc gtk_scrolled_window_get_vscrollbar*(scrolled_window: pointer): pointer
proc gtk_scrolled_window_unset_placement*(scrolled_window: pointer)
proc gtk_scrolled_window_get_placement*(scrolled_window: pointer): cint  # реально: GtkCornerType (enum) — было ошибочно pointer
proc gtk_scrolled_window_get_min_content_width*(scrolled_window: pointer): gint
proc gtk_scrolled_window_get_min_content_height*(scrolled_window: pointer): gint
proc gtk_scrolled_window_get_kinetic_scrolling*(scrolled_window: pointer): gboolean
proc gtk_scrolled_window_get_overlay_scrolling*(scrolled_window: pointer): gboolean
proc gtk_scrolled_window_get_max_content_width*(scrolled_window: pointer): gint
proc gtk_scrolled_window_get_max_content_height*(scrolled_window: pointer): gint
proc gtk_scrolled_window_get_propagate_natural_width*(scrolled_window: pointer): gboolean
proc gtk_scrolled_window_get_propagate_natural_height*(scrolled_window: pointer): gboolean
proc gtk_scroll_info_new*(): pointer
proc gtk_scroll_info_ref*(self: pointer): pointer
proc gtk_scroll_info_unref*(self: pointer)
proc gtk_scroll_info_get_enable_horizontal*(self: pointer): gboolean
proc gtk_scroll_info_get_enable_vertical*(self: pointer): gboolean
proc gtk_search_bar_get_key_capture_widget*(bar: pointer): pointer
proc gtk_selection_filter_model_new*(model: pointer): pointer
proc gtk_selection_filter_model_get_model*(self: pointer): pointer
proc gtk_shortcut_action_to_string*(self: pointer): cstring
proc gtk_nothing_action_get*(): pointer
proc gtk_mnemonic_action_get*(): pointer
proc gtk_activate_action_get*(): pointer
proc gtk_signal_action_new*(signal_name: cstring): pointer
proc gtk_signal_action_get_signal_name*(self: pointer): cstring
proc gtk_named_action_new*(name: cstring): pointer
proc gtk_named_action_get_action_name*(self: pointer): cstring
proc gtk_shortcut_trigger_to_string*(self: pointer): cstring
proc gtk_shortcut_trigger_hash*(trigger: gconstpointer): guint
proc gtk_never_trigger_get*(): pointer
proc gtk_keyval_trigger_get_modifiers*(self: pointer): cint  # реально: GdkModifierType (enum) — было ошибочно pointer
proc gtk_keyval_trigger_get_keyval*(self: pointer): guint
proc gtk_mnemonic_trigger_new*(keyval: guint): pointer
proc gtk_mnemonic_trigger_get_keyval*(self: pointer): guint
proc gtk_alternative_trigger_get_first*(self: pointer): pointer
proc gtk_alternative_trigger_get_second*(self: pointer): pointer
proc gtk_slice_list_model_get_model*(self: pointer): pointer
proc gtk_slice_list_model_get_offset*(self: pointer): guint
proc gtk_slice_list_model_get_size*(self: pointer): guint
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_snapshot_gl_shader_pop_texture*(snapshot: pointer)
proc gtk_sorter_get_order*(self: pointer): cint  # реально: GtkSorterOrder (enum) — было ошибочно pointer
proc gtk_sort_list_model_get_section_sorter*(self: pointer): pointer
proc gtk_spin_button_get_activates_default*(spin_button: pointer): gboolean
proc gtk_spin_button_get_update_policy*(spin_button: pointer): cint  # реально: GtkSpinButtonUpdatePolicy (enum) — было ошибочно pointer
proc gtk_spin_button_get_numeric*(spin_button: pointer): gboolean
proc gtk_spin_button_get_wrap*(spin_button: pointer): gboolean
proc gtk_spin_button_get_snap_to_ticks*(spin_button: pointer): gboolean
proc gtk_spin_button_get_climb_rate*(spin_button: pointer): gdouble
proc gtk_spin_button_update*(spin_button: pointer)
proc gtk_spinner_get_spinning*(spinner: pointer): gboolean
proc gtk_stack_page_get_child*(self: pointer): pointer
proc gtk_stack_page_get_visible*(self: pointer): gboolean
proc gtk_stack_page_get_needs_attention*(self: pointer): gboolean
proc gtk_stack_page_get_use_underline*(self: pointer): gboolean
proc gtk_stack_page_get_name*(self: pointer): cstring
proc gtk_stack_page_get_title*(self: pointer): cstring
proc gtk_stack_page_get_icon_name*(self: pointer): cstring
proc gtk_stack_get_hhomogeneous*(stack: pointer): gboolean
proc gtk_stack_get_vhomogeneous*(stack: pointer): gboolean
proc gtk_stack_get_transition_running*(stack: pointer): gboolean
proc gtk_stack_get_interpolate_size*(stack: pointer): gboolean
proc gtk_stack_get_pages*(stack: pointer): pointer
proc gtk_stack_sidebar_new*(): pointer
proc gtk_stack_sidebar_get_stack*(self: pointer): pointer
proc gtk_string_sorter_get_collation*(self: pointer): cint  # реально: GtkCollation (enum) — было ошибочно pointer

# --------------------------------------------------------------------------
# SVG API
# --------------------------------------------------------------------------

proc gtk_test_register_all_types*()
proc gtk_test_list_all_types*(n_types: ptr guint): ptr GType
proc gtk_test_widget_wait_for_draw*(widget: GtkWidget)
proc gtk_text_buffer_get_selection_content*(buffer: pointer): pointer
proc gtk_text_child_anchor_get_deleted*(anchor: pointer): gboolean
proc gtk_text_new*(): pointer
proc gtk_text_new_with_buffer*(buffer: pointer): pointer
proc gtk_text_get_visibility*(self: pointer): gboolean
proc gtk_text_get_invisible_char*(self: pointer): guint32
proc gtk_text_unset_invisible_char*(self: pointer)
proc gtk_text_get_overwrite_mode*(self: pointer): gboolean
proc gtk_text_get_max_length*(self: pointer): gint
proc gtk_text_get_text_length*(self: pointer): guint16
proc gtk_text_get_activates_default*(self: pointer): gboolean
proc gtk_text_get_placeholder_text*(self: pointer): cstring
proc gtk_text_get_input_purpose*(self: pointer): cint  # реально: GtkInputPurpose (enum) — было ошибочно pointer
proc gtk_text_get_input_hints*(self: pointer): cint  # реально: GtkInputHints (enum) — было ошибочно pointer
proc gtk_text_get_attributes*(self: pointer): pointer
proc gtk_text_get_tabs*(self: pointer): pointer
proc gtk_text_grab_focus_without_selecting*(self: pointer): gboolean
proc gtk_text_get_extra_menu*(self: pointer): pointer
proc gtk_text_get_enable_emoji_completion*(self: pointer): gboolean
proc gtk_text_get_propagate_text_width*(self: pointer): gboolean
proc gtk_text_get_truncate_multiline*(self: pointer): gboolean
proc gtk_text_iter_free*(iter: pointer)
proc gtk_text_iter_get_child_anchor*(iter: pointer): pointer
proc gtk_text_iter_get_language*(iter: pointer): pointer
proc gtk_text_iter_forward_visible_line*(iter: pointer): gboolean
proc gtk_text_iter_backward_visible_line*(iter: pointer): gboolean
proc gtk_text_view_reset_cursor_blink*(text_view: pointer)
proc gtk_tooltip_get_type*(): GType
proc gtk_tree_expander_new*(): pointer
proc gtk_tree_expander_get_child*(self: pointer): pointer
proc gtk_tree_expander_get_item*(self: pointer): pointer
proc gtk_tree_expander_get_list_row*(self: pointer): pointer
proc gtk_tree_expander_get_indent_for_depth*(self: pointer): gboolean
proc gtk_tree_expander_get_indent_for_icon*(self: pointer): gboolean
proc gtk_tree_expander_get_hide_expander*(self: pointer): gboolean
proc gtk_tree_list_model_get_model*(self: pointer): pointer
proc gtk_tree_list_model_get_passthrough*(self: pointer): gboolean
proc gtk_tree_list_model_get_autoexpand*(self: pointer): gboolean
proc gtk_tree_list_row_get_item*(self: pointer): pointer
proc gtk_tree_list_row_get_expanded*(self: pointer): gboolean
proc gtk_tree_list_row_is_expandable*(self: pointer): gboolean
proc gtk_tree_list_row_get_position*(self: pointer): guint
proc gtk_tree_list_row_get_depth*(self: pointer): guint
proc gtk_tree_list_row_get_children*(self: pointer): pointer
proc gtk_tree_list_row_get_parent*(self: pointer): pointer
proc gtk_tree_list_row_sorter_new*(sorter: pointer): pointer
proc gtk_tree_list_row_sorter_get_sorter*(self: pointer): pointer
proc gtk_uri_launcher_new*(uri: cstring): pointer
proc gtk_uri_launcher_get_uri*(self: pointer): cstring
proc gtk_video_get_graphics_offload*(self: pointer): cint  # реально: GtkGraphicsOffloadEnabled (enum) — было ошибочно pointer
proc gtk_widget_unparent*(widget: GtkWidget)
proc gtk_widget_map*(widget: GtkWidget)
proc gtk_widget_unmap*(widget: GtkWidget)
proc gtk_widget_queue_resize*(widget: GtkWidget)
proc gtk_widget_queue_allocate*(widget: GtkWidget)
proc gtk_widget_get_frame_clock*(widget: GtkWidget): pointer
proc gtk_widget_get_request_mode*(widget: GtkWidget): cint  # реально: GtkSizeRequestMode (enum) — было ошибочно pointer
proc gtk_widget_get_layout_manager*(widget: GtkWidget): pointer
proc gtk_widget_class_get_layout_manager_type*(widget_class: pointer): GType
proc gtk_widget_class_get_activate_signal*(widget_class: pointer): guint
proc gtk_widget_activate*(widget: GtkWidget): gboolean
proc gtk_widget_get_focusable*(widget: GtkWidget): gboolean
proc gtk_widget_has_focus*(widget: GtkWidget): gboolean
proc gtk_widget_is_focus*(widget: GtkWidget): gboolean
proc gtk_widget_has_visible_focus*(widget: GtkWidget): gboolean
proc gtk_widget_get_focus_on_click*(widget: GtkWidget): gboolean
proc gtk_widget_get_can_target*(widget: GtkWidget): gboolean
proc gtk_widget_has_default*(widget: GtkWidget): gboolean
proc gtk_widget_get_receives_default*(widget: GtkWidget): gboolean
proc gtk_widget_get_state_flags*(widget: GtkWidget): cuint  # GtkStateFlags (флаги)
proc gtk_widget_is_sensitive*(widget: GtkWidget): gboolean
proc gtk_widget_is_visible*(widget: GtkWidget): gboolean
proc gtk_widget_is_drawable*(widget: GtkWidget): gboolean
proc gtk_widget_get_realized*(widget: GtkWidget): gboolean
proc gtk_widget_get_mapped*(widget: GtkWidget): gboolean
proc gtk_widget_get_root*(widget: GtkWidget): pointer
proc gtk_widget_get_native*(widget: GtkWidget): pointer
proc gtk_widget_get_child_visible*(widget: GtkWidget): gboolean
when not defined(GTK_DISABLE_DEPRECATED):  # устарело в GTK 4.x (см. DEPRECATED_IN в заголовках)
  proc gtk_widget_get_allocated_width*(widget: GtkWidget): gint
  proc gtk_widget_get_allocated_height*(widget: GtkWidget): gint
  proc gtk_widget_get_allocated_baseline*(widget: GtkWidget): gint
proc gtk_widget_get_width*(widget: GtkWidget): gint
proc gtk_widget_get_height*(widget: GtkWidget): gint
proc gtk_widget_get_baseline*(widget: GtkWidget): gint
proc gtk_widget_error_bell*(widget: GtkWidget)
proc gtk_widget_get_opacity*(widget: GtkWidget): gdouble
proc gtk_widget_get_overflow*(widget: GtkWidget): cint  # реально: GtkOverflow (enum) — было ошибочно pointer
proc gtk_widget_get_scale_factor*(widget: GtkWidget): gint
proc gtk_widget_get_settings*(widget: GtkWidget): pointer
proc gtk_widget_get_hexpand_set*(widget: GtkWidget): gboolean
proc gtk_widget_get_vexpand_set*(widget: GtkWidget): gboolean
proc gtk_widget_get_direction*(widget: GtkWidget): cint  # реально: GtkTextDirection (enum) — было ошибочно pointer
proc gtk_widget_set_default_direction*(dir: GtkTextDirection)
proc gtk_widget_get_default_direction*(): cint  # реально: GtkTextDirection (enum) — было ошибочно pointer
proc gtk_widget_get_cursor*(widget: GtkWidget): pointer
proc gtk_widget_list_mnemonic_labels*(widget: GtkWidget): pointer
proc gtk_widget_trigger_tooltip_query*(widget: GtkWidget)
proc gtk_widget_get_has_tooltip*(widget: GtkWidget): gboolean
proc gtk_requisition_free*(requisition: pointer)
proc gtk_widget_in_destruction*(widget: GtkWidget): gboolean
proc gtk_widget_class_get_css_name*(widget_class: pointer): cstring
proc gtk_widget_init_template*(widget: GtkWidget)
proc gtk_widget_activate_default*(widget: GtkWidget)
proc gtk_widget_get_font_map*(widget: GtkWidget): pointer
proc gtk_widget_observe_children*(widget: GtkWidget): pointer
proc gtk_widget_observe_controllers*(widget: GtkWidget): pointer
proc gtk_widget_get_focus_child*(widget: GtkWidget): pointer
proc gtk_widget_should_layout*(widget: GtkWidget): gboolean
proc gtk_widget_get_css_classes*(widget: GtkWidget): pointer
proc gtk_widget_class_get_accessible_role*(widget_class: pointer): cint  # реально: GtkAccessibleRole (enum) — было ошибочно pointer
proc gtk_widget_paintable_new*(widget: GtkWidget): pointer
proc gtk_widget_paintable_get_widget*(self: pointer): pointer
proc gtk_window_get_destroy_with_parent*(window: pointer): gboolean
proc gtk_window_get_hide_on_close*(window: pointer): gboolean
proc gtk_window_get_mnemonics_visible*(window: pointer): gboolean
proc gtk_window_get_focus_visible*(window: pointer): gboolean
proc gtk_window_is_active*(window: pointer): gboolean
proc gtk_window_get_icon_name*(window: pointer): cstring
proc gtk_window_get_default_icon_name*(): cstring
proc gtk_window_set_auto_startup_notification*(setting: gboolean)
proc gtk_window_list_toplevels*(): pointer
proc gtk_window_has_group*(window: pointer): gboolean
proc gtk_window_is_maximized*(window: pointer): gboolean
proc gtk_window_is_suspended*(window: pointer): gboolean
proc gtk_window_set_interactive_debugging*(enable: gboolean)
proc gtk_window_get_handle_menubar_accel*(window: pointer): gboolean

{.pop.}


# Совместимые шимы для функций, ранее объявленных с ложным результатом pointer
proc gtk_widget_realizeVoid(widget: GtkWidget) {.importc: "gtk_widget_realize", cdecl.}
proc gtk_widget_unrealizeVoid(widget: GtkWidget) {.importc: "gtk_widget_unrealize", cdecl.}
proc gtk_widget_queue_drawVoid(widget: GtkWidget) {.importc: "gtk_widget_queue_draw", cdecl.}
proc gtk_notebook_popup_enableVoid(notebook: pointer) {.importc: "gtk_notebook_popup_enable", cdecl.}

proc gtk_widget_realize*(widget: GtkWidget): pointer {.discardable, inline.} =
  ## Историческая сигнатура: в C функция возвращает void, здесь она объявлена
  ## с результатом pointer (всегда nil), чтобы не ломать код `discard gtk_widget_realize(...)`.
  ## Можно вызывать и без discard.
  gtk_widget_realizeVoid(widget)
  result = nil

proc gtk_widget_unrealize*(widget: GtkWidget): pointer {.discardable, inline.} =
  ## Историческая сигнатура: в C функция возвращает void, здесь она объявлена
  ## с результатом pointer (всегда nil), чтобы не ломать код `discard gtk_widget_unrealize(...)`.
  ## Можно вызывать и без discard.
  gtk_widget_unrealizeVoid(widget)
  result = nil

proc gtk_widget_queue_draw*(widget: GtkWidget): pointer {.discardable, inline.} =
  ## Историческая сигнатура: в C функция возвращает void, здесь она объявлена
  ## с результатом pointer (всегда nil), чтобы не ломать код `discard gtk_widget_queue_draw(...)`.
  ## Можно вызывать и без discard.
  gtk_widget_queue_drawVoid(widget)
  result = nil

proc gtk_notebook_popup_enable*(notebook: pointer): pointer {.discardable, inline.} =
  ## Историческая сигнатура: в C функция возвращает void, здесь она объявлена
  ## с результатом pointer (всегда nil), чтобы не ломать код `discard gtk_notebook_popup_enable(...)`.
  ## Можно вызывать и без discard.
  gtk_notebook_popup_enableVoid(notebook)
  result = nil











# ============================================================================
# Cairo functions declarations
# ============================================================================

proc cairo_set_source_rgb*(cr: cairo_t, red: cdouble, green: cdouble, blue: cdouble) {.importc, cdecl.}
proc cairo_paint*(cr: cairo_t) {.importc, cdecl.}
proc cairo_set_line_width*(cr: cairo_t, width: cdouble) {.importc, cdecl.}
proc cairo_move_to*(cr: cairo_t, x: cdouble, y: cdouble) {.importc, cdecl.}
proc cairo_line_to*(cr: cairo_t, x: cdouble, y: cdouble) {.importc, cdecl.}
proc cairo_stroke*(cr: cairo_t) {.importc, cdecl.}











# ============================================================================
# ДОПОЛНИТЕЛЬНЫЙ API (сгенерирован по заголовкам GTK 4.25.x, ветка main)
# ============================================================================
# Публичные неустаревшие функции gtk/gdk/gsk, которых не было в обёртке.
# Правила отображения типов C -> Nim:
#   GObject-классы -> одноимённые алиасы pointer;  enum -> cint, флаги -> cuint;
#   указатели на функции -> pointer;  структуры по значению (graphene_*, GskRoundedRect...)
#   не поддерживаются — такие функции пропущены.
# Комментарий "# 4.NN" — версия GTK, в которой появилась функция (если указана
# в заголовке). Объявления «ленивые»: символ линкуется только при вызове.
# ============================================================================

type
  GListModel* = pointer
  GdkAppLaunchContext* = pointer
  GdkCicpParams* = pointer
  GdkColorState* = pointer
  GdkContentDeserializer* = pointer
  GdkContentFormats* = pointer
  GdkContentFormatsBuilder* = pointer
  GdkContentProvider* = pointer
  GdkContentSerializer* = pointer
  GdkCursor* = pointer
  GdkD3D12TextureBuilder* = pointer
  GdkDevice* = pointer
  GdkDevicePad* = pointer
  GdkDeviceTool* = pointer
  GdkDisplayManager* = pointer
  GdkDmabufFormats* = pointer
  GdkDmabufTextureBuilder* = pointer
  GdkDrag* = pointer
  GdkDragSurface* = pointer
  GdkDragSurfaceSize* = pointer
  GdkDrawContext* = pointer
  GdkDrop* = pointer
  GdkEventSequence* = pointer
  GdkFileList* = pointer
  GdkFrameClock* = pointer
  GdkFrameTimings* = pointer
  GdkGLContext* = pointer
  GdkGLTexture* = pointer
  GdkGLTextureBuilder* = pointer
  GdkKeymapKey* = pointer
  GdkMemoryTextureBuilder* = pointer
  GdkMonitor* = pointer
  GdkPopup* = pointer
  GdkPopupLayout* = pointer
  GdkSeat* = pointer
  GdkSnapshot* = pointer
  GdkSurface* = pointer
  GdkTextureDownloader* = pointer
  GdkTimeCoord* = pointer
  GdkToplevel* = pointer
  GdkToplevelLayout* = pointer
  GdkToplevelSize* = pointer
  GskColorStop* = pointer
  GskComponentTransfer* = pointer
  GskPath* = pointer
  GskPathBuilder* = pointer
  GskPathMeasure* = pointer
  GskPathPoint* = pointer
  GskRenderNode* = pointer
  GskRenderReplay* = pointer
  GskRenderer* = pointer
  GskRoundedRect* = pointer
  GskShadow* = pointer
  GskStroke* = pointer
  GskTransform* = pointer
  GtkATContext* = pointer
  GtkAccessible* = pointer
  GtkAccessibleHyperlink* = pointer
  GtkAccessibleHypertext* = pointer
  GtkAccessibleList* = pointer
  GtkAccessibleText* = pointer
  GtkAccessibleTextRange* = pointer
  GtkActionable* = pointer
  GtkAllocation* = pointer
  GtkAllocationDetails* = pointer
  GtkBitset* = pointer
  GtkBitsetIter* = pointer
  GtkBookmarkList* = pointer
  GtkBoolFilter* = pointer
  GtkBorder* = pointer
  GtkBoxLayout* = pointer
  GtkBuildableParseContext* = pointer
  GtkBuildableParser* = pointer
  GtkBuilderCScope* = pointer
  GtkBuilderListItemFactory* = pointer
  GtkBuilderScope* = pointer
  GtkCenterLayout* = pointer
  GtkColorDialog* = pointer
  GtkColorDialogButton* = pointer
  GtkColumnViewCell* = pointer
  GtkColumnViewRow* = pointer
  GtkColumnViewSorter* = pointer
  GtkCssLocation* = pointer
  GtkCssSection* = pointer
  GtkDirectoryList* = pointer
  GtkDragIcon* = pointer
  GtkDropTargetAsync* = pointer
  GtkEditable* = pointer
  GtkEnumList* = pointer
  GtkEnumListItem* = pointer
  GtkExpressionWatch* = pointer
  GtkFileDialog* = pointer
  GtkFileFilter* = pointer
  GtkFileLauncher* = pointer
  GtkFixedLayoutChild* = pointer
  GtkFlattenListModel* = pointer
  GtkFontDialog* = pointer
  GtkFontDialogButton* = pointer
  GtkGesturePan* = pointer
  GtkGestureStylus* = pointer
  GtkGraphicsOffload* = pointer
  GtkGridLayout* = pointer
  GtkGridLayoutChild* = pointer
  GtkIMContext* = pointer
  GtkIMContextSimple* = pointer
  GtkIMMulticontext* = pointer
  GtkIconPaintable* = pointer
  GtkIconTheme* = pointer
  GtkLayoutChild* = pointer
  GtkLayoutManager* = pointer
  GtkListHeader* = pointer
  GtkMapListModel* = pointer
  GtkMountOperation* = pointer
  GtkMultiFilter* = pointer
  GtkNative* = pointer
  GtkNotebookPage* = pointer
  GtkOrientable* = pointer
  GtkOverlayLayoutChild* = pointer
  GtkPadActionEntry* = pointer
  GtkPadController* = pointer
  GtkPageRange* = pointer
  GtkPageSetupUnixDialog* = pointer
  GtkPaperSize* = pointer
  GtkPopoverBin* = pointer
  GtkPopoverMenuBar* = pointer
  GtkPrintBackend* = pointer
  GtkPrintDialog* = pointer
  GtkPrintJob* = pointer
  GtkPrintOperationPreview* = pointer
  GtkPrintSetup* = pointer
  GtkPrintUnixDialog* = pointer
  GtkPrinter* = pointer
  GtkRecentData* = pointer
  GtkRecentInfo* = pointer
  GtkRecentManager* = pointer
  GtkRequestedSize* = pointer
  GtkRequisition* = pointer
  GtkRoot* = pointer
  GtkScrollInfo* = pointer
  GtkScrollable* = pointer
  GtkScrollbar* = pointer
  GtkSectionModel* = pointer
  GtkSelectionFilterModel* = pointer
  GtkShortcutLabel* = pointer
  GtkSliceListModel* = pointer
  GtkStackSidebar* = pointer
  GtkSvg* = pointer
  GtkSvgLocation* = pointer
  GtkSvgWidget* = pointer
  GtkSymbolicPaintable* = pointer
  GtkText* = pointer
  GtkTreeExpander* = pointer
  GtkTreeListModel* = pointer
  GtkTreeListRow* = pointer
  GtkTreeListRowSorter* = pointer
  GtkUriLauncher* = pointer
  GtkWidgetClass* = pointer
  GtkWidgetPaintable* = pointer
  graphene_matrix_t* = pointer
  graphene_point3d_t* = pointer
  graphene_point_t* = pointer
  graphene_rect_t* = pointer
  graphene_size_t* = pointer
  graphene_vec2_t* = pointer
  graphene_vec3_t* = pointer
  graphene_vec4_t* = pointer


# --- gdkapplaunchcontext.h ---
proc gdk_app_launch_context_get_display*(context: GdkAppLaunchContext): GdkDisplay {.importc, cdecl.}
proc gdk_app_launch_context_set_desktop*(context: GdkAppLaunchContext, desktop: cint) {.importc, cdecl.}
proc gdk_app_launch_context_set_icon*(context: GdkAppLaunchContext, icon: GIcon) {.importc, cdecl.}
proc gdk_app_launch_context_set_icon_name*(context: GdkAppLaunchContext, icon_name: cstring) {.importc, cdecl.}
proc gdk_app_launch_context_set_timestamp*(context: GdkAppLaunchContext, timestamp: uint32) {.importc, cdecl.}

# --- gdkcairo.h ---
proc gdk_cairo_rectangle*(cr: cairo_t, rectangle: ptr GdkRectangle) {.importc, cdecl.}
proc gdk_cairo_region*(cr: cairo_t, region: pointer) {.importc, cdecl.}
proc gdk_cairo_region_create_from_surface*(surface: cairo_surface_t): pointer {.importc, cdecl.}
proc gdk_cairo_set_source_rgba*(cr: cairo_t, rgba: ptr GdkRGBA) {.importc, cdecl.}

# --- gdkcicpparams.h ---
proc gdk_cicp_params_build_color_state*(self: GdkCicpParams, error: ptr GError): GdkColorState {.importc, cdecl.}  # 4.16
proc gdk_cicp_params_get_color_primaries*(self: GdkCicpParams): guint {.importc, cdecl.}  # 4.16
proc gdk_cicp_params_get_matrix_coefficients*(self: GdkCicpParams): guint {.importc, cdecl.}  # 4.16
proc gdk_cicp_params_get_range*(self: GdkCicpParams): cint {.importc, cdecl.}  # 4.16
proc gdk_cicp_params_get_transfer_function*(self: GdkCicpParams): guint {.importc, cdecl.}  # 4.16
proc gdk_cicp_params_new*(): GdkCicpParams {.importc, cdecl.}  # 4.16
proc gdk_cicp_params_set_color_primaries*(self: GdkCicpParams, color_primaries: guint) {.importc, cdecl.}  # 4.16
proc gdk_cicp_params_set_matrix_coefficients*(self: GdkCicpParams, matrix_coefficients: guint) {.importc, cdecl.}  # 4.16
proc gdk_cicp_params_set_range*(self: GdkCicpParams, range: cint) {.importc, cdecl.}  # 4.16
proc gdk_cicp_params_set_transfer_function*(self: GdkCicpParams, transfer_function: guint) {.importc, cdecl.}  # 4.16

# --- gdkclipboard.h ---
proc gdk_clipboard_get_content*(clipboard: GdkClipboard): GdkContentProvider {.importc, cdecl.}
proc gdk_clipboard_get_display*(clipboard: GdkClipboard): GdkDisplay {.importc, cdecl.}
proc gdk_clipboard_get_formats*(clipboard: GdkClipboard): GdkContentFormats {.importc, cdecl.}
proc gdk_clipboard_is_local*(clipboard: GdkClipboard): gboolean {.importc, cdecl.}
proc gdk_clipboard_read_async*(clipboard: GdkClipboard, mime_types: ptr cstring, io_priority: cint, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}
proc gdk_clipboard_read_finish*(clipboard: GdkClipboard, result: pointer, out_mime_type: ptr cstring, error: ptr GError): pointer {.importc, cdecl.}
proc gdk_clipboard_read_texture_async*(clipboard: GdkClipboard, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}
proc gdk_clipboard_read_texture_finish*(clipboard: GdkClipboard, result: pointer, error: ptr GError): GdkTexture {.importc, cdecl.}
proc gdk_clipboard_read_value_async*(clipboard: GdkClipboard, `type`: GType, io_priority: cint, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}
proc gdk_clipboard_read_value_finish*(clipboard: GdkClipboard, result: pointer, error: ptr GError): GValue {.importc, cdecl.}
proc gdk_clipboard_set*(clipboard: GdkClipboard, `type`: GType) {.importc, cdecl, varargs.}
proc gdk_clipboard_set_content*(clipboard: GdkClipboard, provider: GdkContentProvider): gboolean {.importc, cdecl.}
proc gdk_clipboard_set_texture*(clipboard: GdkClipboard, texture: GdkTexture) {.importc, cdecl.}
proc gdk_clipboard_set_value*(clipboard: GdkClipboard, value: GValue) {.importc, cdecl.}
proc gdk_clipboard_store_async*(clipboard: GdkClipboard, io_priority: cint, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}
proc gdk_clipboard_store_finish*(clipboard: GdkClipboard, result: pointer, error: ptr GError): gboolean {.importc, cdecl.}

# --- gdkcolorstate.h ---
proc gdk_color_state_create_cicp_params*(self: GdkColorState): GdkCicpParams {.importc, cdecl.}  # 4.16
proc gdk_color_state_equal*(self: GdkColorState, other: GdkColorState): gboolean {.importc, cdecl.}  # 4.16
proc gdk_color_state_equivalent*(self: GdkColorState, other: GdkColorState): gboolean {.importc, cdecl.}  # 4.20
proc gdk_color_state_get_oklab*(): GdkColorState {.importc, cdecl.}  # 4.16
proc gdk_color_state_get_oklch*(): GdkColorState {.importc, cdecl.}  # 4.16
proc gdk_color_state_get_rec2100_linear*(): GdkColorState {.importc, cdecl.}  # 4.16
proc gdk_color_state_get_rec2100_pq*(): GdkColorState {.importc, cdecl.}  # 4.16
proc gdk_color_state_get_srgb*(): GdkColorState {.importc, cdecl.}  # 4.16
proc gdk_color_state_get_srgb_linear*(): GdkColorState {.importc, cdecl.}  # 4.16
proc gdk_color_state_get_type*(): GType {.importc, cdecl.}  # 4.16
proc gdk_color_state_ref*(self: GdkColorState): GdkColorState {.importc, cdecl.}  # 4.16
proc gdk_color_state_unref*(self: GdkColorState) {.importc, cdecl.}  # 4.16

# --- gdkcontentdeserializer.h ---
proc gdk_content_deserialize_async*(stream: pointer, mime_type: cstring, `type`: GType, io_priority: cint, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}
proc gdk_content_deserialize_finish*(result: pointer, value: GValue, error: ptr GError): gboolean {.importc, cdecl.}
proc gdk_content_deserializer_get_cancellable*(deserializer: GdkContentDeserializer): pointer {.importc, cdecl.}
proc gdk_content_deserializer_get_gtype*(deserializer: GdkContentDeserializer): GType {.importc, cdecl.}
proc gdk_content_deserializer_get_input_stream*(deserializer: GdkContentDeserializer): pointer {.importc, cdecl.}
proc gdk_content_deserializer_get_mime_type*(deserializer: GdkContentDeserializer): cstring {.importc, cdecl.}
proc gdk_content_deserializer_get_priority*(deserializer: GdkContentDeserializer): cint {.importc, cdecl.}
proc gdk_content_deserializer_get_task_data*(deserializer: GdkContentDeserializer): pointer {.importc, cdecl.}
proc gdk_content_deserializer_get_user_data*(deserializer: GdkContentDeserializer): pointer {.importc, cdecl.}
proc gdk_content_deserializer_get_value*(deserializer: GdkContentDeserializer): GValue {.importc, cdecl.}
proc gdk_content_deserializer_return_error*(deserializer: GdkContentDeserializer, error: GError) {.importc, cdecl.}
proc gdk_content_deserializer_return_success*(deserializer: GdkContentDeserializer) {.importc, cdecl.}
proc gdk_content_deserializer_set_task_data*(deserializer: GdkContentDeserializer, data: pointer, notify: pointer) {.importc, cdecl.}
proc gdk_content_formats_union_deserialize_gtypes*(formats: GdkContentFormats): GdkContentFormats {.importc, cdecl.}
proc gdk_content_formats_union_deserialize_mime_types*(formats: GdkContentFormats): GdkContentFormats {.importc, cdecl.}
proc gdk_content_register_deserializer*(mime_type: cstring, `type`: GType, deserialize: pointer, data: pointer, notify: pointer) {.importc, cdecl.}

# --- gdkcontentformats.h ---
proc gdk_content_formats_builder_add_formats*(builder: GdkContentFormatsBuilder, formats: GdkContentFormats) {.importc, cdecl.}
proc gdk_content_formats_builder_add_gtype*(builder: GdkContentFormatsBuilder, `type`: GType) {.importc, cdecl.}
proc gdk_content_formats_builder_add_mime_type*(builder: GdkContentFormatsBuilder, mime_type: cstring) {.importc, cdecl.}
proc gdk_content_formats_builder_free_to_formats*(builder: GdkContentFormatsBuilder): GdkContentFormats {.importc, cdecl.}
proc gdk_content_formats_builder_get_type*(): GType {.importc, cdecl.}
proc gdk_content_formats_builder_new*(): GdkContentFormatsBuilder {.importc, cdecl.}
proc gdk_content_formats_builder_ref*(builder: GdkContentFormatsBuilder): GdkContentFormatsBuilder {.importc, cdecl.}
proc gdk_content_formats_builder_to_formats*(builder: GdkContentFormatsBuilder): GdkContentFormats {.importc, cdecl.}
proc gdk_content_formats_builder_unref*(builder: GdkContentFormatsBuilder) {.importc, cdecl.}
proc gdk_content_formats_contain_gtype*(formats: GdkContentFormats, `type`: GType): gboolean {.importc, cdecl.}
proc gdk_content_formats_contain_mime_type*(formats: GdkContentFormats, mime_type: cstring): gboolean {.importc, cdecl.}
proc gdk_content_formats_get_gtypes*(formats: GdkContentFormats, n_gtypes: ptr gsize): ptr GType {.importc, cdecl.}
proc gdk_content_formats_get_mime_types*(formats: GdkContentFormats, n_mime_types: ptr gsize): ptr cstring {.importc, cdecl.}
proc gdk_content_formats_get_type*(): GType {.importc, cdecl.}
proc gdk_content_formats_is_empty*(formats: GdkContentFormats): gboolean {.importc, cdecl.}  # 4.18
proc gdk_content_formats_match*(first: GdkContentFormats, second: GdkContentFormats): gboolean {.importc, cdecl.}
proc gdk_content_formats_match_gtype*(first: GdkContentFormats, second: GdkContentFormats): GType {.importc, cdecl.}
proc gdk_content_formats_match_mime_type*(first: GdkContentFormats, second: GdkContentFormats): cstring {.importc, cdecl.}
proc gdk_content_formats_new*(mime_types: ptr cstring, n_mime_types: guint): GdkContentFormats {.importc, cdecl.}
proc gdk_content_formats_new_for_gtype*(`type`: GType): GdkContentFormats {.importc, cdecl.}
proc gdk_content_formats_parse*(`string`: cstring): GdkContentFormats {.importc, cdecl.}  # 4.4
proc gdk_content_formats_print*(formats: GdkContentFormats, `string`: pointer) {.importc, cdecl.}
proc gdk_content_formats_ref*(formats: GdkContentFormats): GdkContentFormats {.importc, cdecl.}
proc gdk_content_formats_to_string*(formats: GdkContentFormats): cstring {.importc, cdecl.}
proc gdk_content_formats_union*(first: GdkContentFormats, second: GdkContentFormats): GdkContentFormats {.importc, cdecl.}
proc gdk_content_formats_unref*(formats: GdkContentFormats) {.importc, cdecl.}
proc gdk_file_list_get_files*(file_list: GdkFileList): ptr GSList {.importc, cdecl.}  # 4.6
proc gdk_file_list_get_type*(): GType {.importc, cdecl.}
proc gdk_file_list_new_from_array*(files: ptr GFile, n_files: gsize): GdkFileList {.importc, cdecl.}  # 4.8
proc gdk_file_list_new_from_list*(files: ptr GSList): GdkFileList {.importc, cdecl.}  # 4.8
proc gdk_intern_mime_type*(`string`: cstring): cstring {.importc, cdecl.}

# --- gdkcontentprovider.h ---
proc gdk_content_provider_content_changed*(provider: GdkContentProvider) {.importc, cdecl.}
proc gdk_content_provider_get_value*(provider: GdkContentProvider, value: GValue, error: ptr GError): gboolean {.importc, cdecl.}
proc gdk_content_provider_ref_formats*(provider: GdkContentProvider): GdkContentFormats {.importc, cdecl.}
proc gdk_content_provider_ref_storable_formats*(provider: GdkContentProvider): GdkContentFormats {.importc, cdecl.}
proc gdk_content_provider_write_mime_type_async*(provider: GdkContentProvider, mime_type: cstring, stream: pointer, io_priority: cint, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}
proc gdk_content_provider_write_mime_type_finish*(provider: GdkContentProvider, result: pointer, error: ptr GError): gboolean {.importc, cdecl.}

# --- gdkcontentproviderimpl.h ---
proc gdk_content_provider_new_for_bytes*(mime_type: cstring, bytes: GBytes): GdkContentProvider {.importc, cdecl.}
proc gdk_content_provider_new_for_value*(value: GValue): GdkContentProvider {.importc, cdecl.}
proc gdk_content_provider_new_typed*(`type`: GType): GdkContentProvider {.importc, cdecl, varargs.}
proc gdk_content_provider_new_union*(providers: ptr GdkContentProvider, n_providers: gsize): GdkContentProvider {.importc, cdecl.}

# --- gdkcontentserializer.h ---
proc gdk_content_formats_union_serialize_gtypes*(formats: GdkContentFormats): GdkContentFormats {.importc, cdecl.}
proc gdk_content_formats_union_serialize_mime_types*(formats: GdkContentFormats): GdkContentFormats {.importc, cdecl.}
proc gdk_content_register_serializer*(`type`: GType, mime_type: cstring, serialize: pointer, data: pointer, notify: pointer) {.importc, cdecl.}
proc gdk_content_serialize_async*(stream: pointer, mime_type: cstring, value: GValue, io_priority: cint, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}
proc gdk_content_serialize_finish*(result: pointer, error: ptr GError): gboolean {.importc, cdecl.}
proc gdk_content_serializer_get_cancellable*(serializer: GdkContentSerializer): pointer {.importc, cdecl.}
proc gdk_content_serializer_get_gtype*(serializer: GdkContentSerializer): GType {.importc, cdecl.}
proc gdk_content_serializer_get_mime_type*(serializer: GdkContentSerializer): cstring {.importc, cdecl.}
proc gdk_content_serializer_get_output_stream*(serializer: GdkContentSerializer): pointer {.importc, cdecl.}
proc gdk_content_serializer_get_priority*(serializer: GdkContentSerializer): cint {.importc, cdecl.}
proc gdk_content_serializer_get_task_data*(serializer: GdkContentSerializer): pointer {.importc, cdecl.}
proc gdk_content_serializer_get_user_data*(serializer: GdkContentSerializer): pointer {.importc, cdecl.}
proc gdk_content_serializer_get_value*(serializer: GdkContentSerializer): GValue {.importc, cdecl.}
proc gdk_content_serializer_return_error*(serializer: GdkContentSerializer, error: GError) {.importc, cdecl.}
proc gdk_content_serializer_return_success*(serializer: GdkContentSerializer) {.importc, cdecl.}
proc gdk_content_serializer_set_task_data*(serializer: GdkContentSerializer, data: pointer, notify: pointer) {.importc, cdecl.}

# --- gdkcursor.h ---
proc gdk_cursor_get_fallback*(cursor: GdkCursor): GdkCursor {.importc, cdecl.}
proc gdk_cursor_get_hotspot_x*(cursor: GdkCursor): cint {.importc, cdecl.}
proc gdk_cursor_get_hotspot_y*(cursor: GdkCursor): cint {.importc, cdecl.}
proc gdk_cursor_get_name*(cursor: GdkCursor): cstring {.importc, cdecl.}
proc gdk_cursor_get_texture*(cursor: GdkCursor): GdkTexture {.importc, cdecl.}
proc gdk_cursor_new_from_callback*(callback: pointer, data: pointer, destroy: pointer, fallback: GdkCursor): GdkCursor {.importc, cdecl.}  # 4.16
proc gdk_cursor_new_from_name*(name: cstring, fallback: GdkCursor): GdkCursor {.importc, cdecl.}
proc gdk_cursor_new_from_texture*(texture: GdkTexture, hotspot_x: cint, hotspot_y: cint, fallback: GdkCursor): GdkCursor {.importc, cdecl.}

# --- gdkd3d12texture.h ---
proc gdk_d3d12_error_quark*(): GQuark {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_get_type*(): GType {.importc, cdecl.}  # 4.20

# --- gdkd3d12texturebuilder.h ---
proc gdk_d3d12_texture_builder_build*(self: GdkD3D12TextureBuilder, destroy: pointer, data: pointer, error: ptr GError): GdkTexture {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_get_color_state*(self: GdkD3D12TextureBuilder): GdkColorState {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_get_fence*(self: GdkD3D12TextureBuilder): pointer {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_get_fence_wait*(self: GdkD3D12TextureBuilder): uint64 {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_get_premultiplied*(self: GdkD3D12TextureBuilder): gboolean {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_get_resource*(self: GdkD3D12TextureBuilder): pointer {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_get_update_region*(self: GdkD3D12TextureBuilder): pointer {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_get_update_texture*(self: GdkD3D12TextureBuilder): GdkTexture {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_new*(): GdkD3D12TextureBuilder {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_set_color_state*(self: GdkD3D12TextureBuilder, color_state: GdkColorState) {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_set_fence*(self: GdkD3D12TextureBuilder, fence: pointer) {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_set_fence_wait*(self: GdkD3D12TextureBuilder, fence_wait: uint64) {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_set_premultiplied*(self: GdkD3D12TextureBuilder, premultiplied: gboolean) {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_set_resource*(self: GdkD3D12TextureBuilder, resource: pointer) {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_set_update_region*(self: GdkD3D12TextureBuilder, region: pointer) {.importc, cdecl.}  # 4.20
proc gdk_d3d12_texture_builder_set_update_texture*(self: GdkD3D12TextureBuilder, texture: GdkTexture) {.importc, cdecl.}  # 4.20

# --- gdkdevice.h ---
proc gdk_device_get_active_layout_index*(device: GdkDevice): gint {.importc, cdecl.}  # 4.18
proc gdk_device_get_caps_lock_state*(device: GdkDevice): gboolean {.importc, cdecl.}
proc gdk_device_get_device_tool*(device: GdkDevice): GdkDeviceTool {.importc, cdecl.}
proc gdk_device_get_direction*(device: GdkDevice): cint {.importc, cdecl.}
proc gdk_device_get_display*(device: GdkDevice): GdkDisplay {.importc, cdecl.}
proc gdk_device_get_has_cursor*(device: GdkDevice): gboolean {.importc, cdecl.}
proc gdk_device_get_layout_names*(device: GdkDevice): ptr cstring {.importc, cdecl.}  # 4.18
proc gdk_device_get_modifier_state*(device: GdkDevice): cint {.importc, cdecl.}
proc gdk_device_get_name*(device: GdkDevice): cstring {.importc, cdecl.}
proc gdk_device_get_num_lock_state*(device: GdkDevice): gboolean {.importc, cdecl.}
proc gdk_device_get_num_touches*(device: GdkDevice): guint {.importc, cdecl.}
proc gdk_device_get_product_id*(device: GdkDevice): cstring {.importc, cdecl.}
proc gdk_device_get_scroll_lock_state*(device: GdkDevice): gboolean {.importc, cdecl.}
proc gdk_device_get_seat*(device: GdkDevice): GdkSeat {.importc, cdecl.}
proc gdk_device_get_source*(device: GdkDevice): cint {.importc, cdecl.}
proc gdk_device_get_surface_at_position*(device: GdkDevice, win_x: ptr cdouble, win_y: ptr cdouble): GdkSurface {.importc, cdecl.}
proc gdk_device_get_timestamp*(device: GdkDevice): uint32 {.importc, cdecl.}  # 4.2
proc gdk_device_get_vendor_id*(device: GdkDevice): cstring {.importc, cdecl.}
proc gdk_device_has_bidi_layouts*(device: GdkDevice): gboolean {.importc, cdecl.}

# --- gdkdevicepad.h ---
proc gdk_device_pad_get_feature_group*(pad: GdkDevicePad, feature: cint, feature_idx: cint): cint {.importc, cdecl.}
proc gdk_device_pad_get_group_n_modes*(pad: GdkDevicePad, group_idx: cint): cint {.importc, cdecl.}
proc gdk_device_pad_get_n_features*(pad: GdkDevicePad, feature: cint): cint {.importc, cdecl.}
proc gdk_device_pad_get_n_groups*(pad: GdkDevicePad): cint {.importc, cdecl.}

# --- gdkdevicetool.h ---
proc gdk_device_tool_get_axes*(tool: GdkDeviceTool): cuint {.importc, cdecl.}
proc gdk_device_tool_get_hardware_id*(tool: GdkDeviceTool): uint64 {.importc, cdecl.}
proc gdk_device_tool_get_serial*(tool: GdkDeviceTool): uint64 {.importc, cdecl.}
proc gdk_device_tool_get_tool_type*(tool: GdkDeviceTool): cint {.importc, cdecl.}

# --- gdkdisplay.h ---
proc gdk_display_beep*(display: GdkDisplay) {.importc, cdecl.}
proc gdk_display_close*(display: GdkDisplay) {.importc, cdecl.}
proc gdk_display_create_gl_context*(self: GdkDisplay, error: ptr GError): GdkGLContext {.importc, cdecl.}  # 4.6
proc gdk_display_device_is_grabbed*(display: GdkDisplay, device: GdkDevice): gboolean {.importc, cdecl.}
proc gdk_display_flush*(display: GdkDisplay) {.importc, cdecl.}
proc gdk_display_get_app_launch_context*(display: GdkDisplay): GdkAppLaunchContext {.importc, cdecl.}
proc gdk_display_get_default_seat*(display: GdkDisplay): GdkSeat {.importc, cdecl.}
proc gdk_display_get_dmabuf_formats*(display: GdkDisplay): GdkDmabufFormats {.importc, cdecl.}  # 4.14
proc gdk_display_get_monitor_at_surface*(display: GdkDisplay, surface: GdkSurface): GdkMonitor {.importc, cdecl.}
proc gdk_display_get_monitors*(self: GdkDisplay): GListModel {.importc, cdecl.}
proc gdk_display_get_name*(display: GdkDisplay): cstring {.importc, cdecl.}
proc gdk_display_get_primary_clipboard*(display: GdkDisplay): GdkClipboard {.importc, cdecl.}
proc gdk_display_get_setting*(display: GdkDisplay, name: cstring, value: GValue): gboolean {.importc, cdecl.}
proc gdk_display_is_closed*(display: GdkDisplay): gboolean {.importc, cdecl.}
proc gdk_display_is_composited*(display: GdkDisplay): gboolean {.importc, cdecl.}
proc gdk_display_is_rgba*(display: GdkDisplay): gboolean {.importc, cdecl.}
proc gdk_display_list_seats*(display: GdkDisplay): ptr GList {.importc, cdecl.}
proc gdk_display_map_keycode*(display: GdkDisplay, keycode: guint, keys: ptr GdkKeymapKey, keyvals: ptr ptr guint, n_entries: ptr cint): gboolean {.importc, cdecl.}
proc gdk_display_map_keyval*(display: GdkDisplay, keyval: guint, keys: ptr GdkKeymapKey, n_keys: ptr cint): gboolean {.importc, cdecl.}
proc gdk_display_open*(display_name: cstring): GdkDisplay {.importc, cdecl.}
proc gdk_display_prepare_gl*(self: GdkDisplay, error: ptr GError): gboolean {.importc, cdecl.}  # 4.4
proc gdk_display_supports_input_shapes*(display: GdkDisplay): gboolean {.importc, cdecl.}
proc gdk_display_supports_shadow_width*(display: GdkDisplay): gboolean {.importc, cdecl.}  # 4.14
proc gdk_display_sync*(display: GdkDisplay) {.importc, cdecl.}
proc gdk_display_translate_key*(display: GdkDisplay, keycode: guint, state: cint, group: cint, keyval: ptr guint, effective_group: ptr cint, level: ptr cint, consumed: ptr cint): gboolean {.importc, cdecl.}

# --- gdkdisplaymanager.h ---
proc gdk_display_manager_get*(): GdkDisplayManager {.importc, cdecl.}
proc gdk_display_manager_get_default_display*(manager: GdkDisplayManager): GdkDisplay {.importc, cdecl.}
proc gdk_display_manager_list_displays*(manager: GdkDisplayManager): ptr GSList {.importc, cdecl.}
proc gdk_display_manager_open_display*(manager: GdkDisplayManager, name: cstring): GdkDisplay {.importc, cdecl.}
proc gdk_display_manager_set_default_display*(manager: GdkDisplayManager, display: GdkDisplay) {.importc, cdecl.}
proc gdk_set_allowed_backends*(backends: cstring) {.importc, cdecl.}

# --- gdkdmabufformats.h ---
proc gdk_dmabuf_formats_contains*(formats: GdkDmabufFormats, fourcc: uint32, modifier: uint64): gboolean {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_formats_equal*(formats1: GdkDmabufFormats, formats2: GdkDmabufFormats): gboolean {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_formats_get_format*(formats: GdkDmabufFormats, idx: gsize, fourcc: ptr uint32, modifier: ptr uint64) {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_formats_get_n_formats*(formats: GdkDmabufFormats): gsize {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_formats_get_type*(): GType {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_formats_ref*(formats: GdkDmabufFormats): GdkDmabufFormats {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_formats_unref*(formats: GdkDmabufFormats) {.importc, cdecl.}  # 4.14

# --- gdkdmabuftexture.h ---
proc gdk_dmabuf_error_quark*(): GQuark {.importc, cdecl.}  # 4.14

# --- gdkdmabuftexturebuilder.h ---
proc gdk_dmabuf_texture_builder_build*(self: GdkDmabufTextureBuilder, destroy: pointer, data: pointer, error: ptr GError): GdkTexture {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_get_color_state*(self: GdkDmabufTextureBuilder): GdkColorState {.importc, cdecl.}  # 4.16
proc gdk_dmabuf_texture_builder_get_display*(self: GdkDmabufTextureBuilder): GdkDisplay {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_get_fd*(self: GdkDmabufTextureBuilder, plane: cuint): cint {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_get_fourcc*(self: GdkDmabufTextureBuilder): uint32 {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_get_height*(self: GdkDmabufTextureBuilder): cuint {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_get_modifier*(self: GdkDmabufTextureBuilder): uint64 {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_get_n_planes*(self: GdkDmabufTextureBuilder): cuint {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_get_offset*(self: GdkDmabufTextureBuilder, plane: cuint): cuint {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_get_premultiplied*(self: GdkDmabufTextureBuilder): gboolean {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_get_stride*(self: GdkDmabufTextureBuilder, plane: cuint): cuint {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_get_update_region*(self: GdkDmabufTextureBuilder): pointer {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_get_update_texture*(self: GdkDmabufTextureBuilder): GdkTexture {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_get_width*(self: GdkDmabufTextureBuilder): cuint {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_new*(): GdkDmabufTextureBuilder {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_set_color_state*(self: GdkDmabufTextureBuilder, color_state: GdkColorState) {.importc, cdecl.}  # 4.16
proc gdk_dmabuf_texture_builder_set_display*(self: GdkDmabufTextureBuilder, display: GdkDisplay) {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_set_fd*(self: GdkDmabufTextureBuilder, plane: cuint, fd: cint) {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_set_fourcc*(self: GdkDmabufTextureBuilder, fourcc: uint32) {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_set_height*(self: GdkDmabufTextureBuilder, height: cuint) {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_set_modifier*(self: GdkDmabufTextureBuilder, modifier: uint64) {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_set_n_planes*(self: GdkDmabufTextureBuilder, n_planes: cuint) {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_set_offset*(self: GdkDmabufTextureBuilder, plane: cuint, offset: cuint) {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_set_premultiplied*(self: GdkDmabufTextureBuilder, premultiplied: gboolean) {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_set_stride*(self: GdkDmabufTextureBuilder, plane: cuint, stride: cuint) {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_set_update_region*(self: GdkDmabufTextureBuilder, region: pointer) {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_set_update_texture*(self: GdkDmabufTextureBuilder, texture: GdkTexture) {.importc, cdecl.}  # 4.14
proc gdk_dmabuf_texture_builder_set_width*(self: GdkDmabufTextureBuilder, width: cuint) {.importc, cdecl.}  # 4.14

# --- gdkdrag.h ---
proc gdk_drag_action_is_unique*(action: cint): gboolean {.importc, cdecl.}
proc gdk_drag_begin*(surface: GdkSurface, device: GdkDevice, content: GdkContentProvider, actions: cint, dx: cdouble, dy: cdouble): GdkDrag {.importc, cdecl.}
proc gdk_drag_drop_done*(drag: GdkDrag, success: gboolean) {.importc, cdecl.}
proc gdk_drag_get_actions*(drag: GdkDrag): cint {.importc, cdecl.}
proc gdk_drag_get_content*(drag: GdkDrag): GdkContentProvider {.importc, cdecl.}
proc gdk_drag_get_device*(drag: GdkDrag): GdkDevice {.importc, cdecl.}
proc gdk_drag_get_display*(drag: GdkDrag): GdkDisplay {.importc, cdecl.}
proc gdk_drag_get_drag_surface*(drag: GdkDrag): GdkSurface {.importc, cdecl.}
proc gdk_drag_get_formats*(drag: GdkDrag): GdkContentFormats {.importc, cdecl.}
proc gdk_drag_get_selected_action*(drag: GdkDrag): cint {.importc, cdecl.}
proc gdk_drag_get_surface*(drag: GdkDrag): GdkSurface {.importc, cdecl.}
proc gdk_drag_set_hotspot*(drag: GdkDrag, hot_x: cint, hot_y: cint) {.importc, cdecl.}

# --- gdkdragsurface.h ---
proc gdk_drag_surface_present*(drag_surface: GdkDragSurface, width: cint, height: cint): gboolean {.importc, cdecl.}

# --- gdkdragsurfacesize.h ---
proc gdk_drag_surface_size_get_type*(): GType {.importc, cdecl.}  # 4.12
proc gdk_drag_surface_size_set_size*(size: GdkDragSurfaceSize, width: cint, height: cint) {.importc, cdecl.}  # 4.12

# --- gdkdrawcontext.h ---
proc gdk_draw_context_get_display*(context: GdkDrawContext): GdkDisplay {.importc, cdecl.}
proc gdk_draw_context_get_surface*(context: GdkDrawContext): GdkSurface {.importc, cdecl.}

# --- gdkdrop.h ---
proc gdk_drop_finish*(self: GdkDrop, action: cint) {.importc, cdecl.}
proc gdk_drop_get_actions*(self: GdkDrop): cint {.importc, cdecl.}
proc gdk_drop_get_device*(self: GdkDrop): GdkDevice {.importc, cdecl.}
proc gdk_drop_get_display*(self: GdkDrop): GdkDisplay {.importc, cdecl.}
proc gdk_drop_get_drag*(self: GdkDrop): GdkDrag {.importc, cdecl.}
proc gdk_drop_get_formats*(self: GdkDrop): GdkContentFormats {.importc, cdecl.}
proc gdk_drop_get_surface*(self: GdkDrop): GdkSurface {.importc, cdecl.}
proc gdk_drop_read_async*(self: GdkDrop, mime_types: ptr cstring, io_priority: cint, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}
proc gdk_drop_read_finish*(self: GdkDrop, result: pointer, out_mime_type: ptr cstring, error: ptr GError): pointer {.importc, cdecl.}
proc gdk_drop_read_value_async*(self: GdkDrop, `type`: GType, io_priority: cint, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}
proc gdk_drop_read_value_finish*(self: GdkDrop, result: pointer, error: ptr GError): GValue {.importc, cdecl.}
proc gdk_drop_status*(self: GdkDrop, actions: cint, preferred: cint) {.importc, cdecl.}

# --- gdkevents.h ---
proc gdk_button_event_get_button*(event: GdkEvent): guint {.importc, cdecl.}
proc gdk_button_event_get_type*(): GType {.importc, cdecl.}
proc gdk_crossing_event_get_detail*(event: GdkEvent): cint {.importc, cdecl.}
proc gdk_crossing_event_get_focus*(event: GdkEvent): gboolean {.importc, cdecl.}
proc gdk_crossing_event_get_mode*(event: GdkEvent): cint {.importc, cdecl.}
proc gdk_crossing_event_get_type*(): GType {.importc, cdecl.}
proc gdk_delete_event_get_type*(): GType {.importc, cdecl.}
proc gdk_dnd_event_get_drop*(event: GdkEvent): GdkDrop {.importc, cdecl.}
proc gdk_dnd_event_get_type*(): GType {.importc, cdecl.}
proc gdk_event_get_axes*(event: GdkEvent, axes: ptr ptr cdouble, n_axes: ptr guint): gboolean {.importc, cdecl.}
proc gdk_event_get_axis*(event: GdkEvent, axis_use: cint, value: ptr cdouble): gboolean {.importc, cdecl.}
proc gdk_event_get_device*(event: GdkEvent): GdkDevice {.importc, cdecl.}
proc gdk_event_get_device_tool*(event: GdkEvent): GdkDeviceTool {.importc, cdecl.}
proc gdk_event_get_display*(event: GdkEvent): GdkDisplay {.importc, cdecl.}
proc gdk_event_get_event_sequence*(event: GdkEvent): GdkEventSequence {.importc, cdecl.}
proc gdk_event_get_event_type*(event: GdkEvent): cint {.importc, cdecl.}
proc gdk_event_get_history*(event: GdkEvent, out_n_coords: ptr guint): GdkTimeCoord {.importc, cdecl.}
proc gdk_event_get_modifier_state*(event: GdkEvent): cint {.importc, cdecl.}
proc gdk_event_get_pointer_emulated*(event: GdkEvent): gboolean {.importc, cdecl.}
proc gdk_event_get_position*(event: GdkEvent, x: ptr cdouble, y: ptr cdouble): gboolean {.importc, cdecl.}
proc gdk_event_get_seat*(event: GdkEvent): GdkSeat {.importc, cdecl.}
proc gdk_event_get_surface*(event: GdkEvent): GdkSurface {.importc, cdecl.}
proc gdk_event_get_time*(event: GdkEvent): uint32 {.importc, cdecl.}
proc gdk_event_get_type*(): GType {.importc, cdecl.}
proc gdk_event_ref*(event: GdkEvent): GdkEvent {.importc, cdecl.}
proc gdk_event_sequence_get_type*(): GType {.importc, cdecl.}
proc gdk_event_triggers_context_menu*(event: GdkEvent): gboolean {.importc, cdecl.}
proc gdk_event_unref*(event: GdkEvent) {.importc, cdecl.}
proc gdk_events_get_angle*(event1: GdkEvent, event2: GdkEvent, angle: ptr cdouble): gboolean {.importc, cdecl.}
proc gdk_events_get_center*(event1: GdkEvent, event2: GdkEvent, x: ptr cdouble, y: ptr cdouble): gboolean {.importc, cdecl.}
proc gdk_events_get_distance*(event1: GdkEvent, event2: GdkEvent, distance: ptr cdouble): gboolean {.importc, cdecl.}
proc gdk_focus_event_get_in*(event: GdkEvent): gboolean {.importc, cdecl.}
proc gdk_focus_event_get_type*(): GType {.importc, cdecl.}
proc gdk_grab_broken_event_get_grab_surface*(event: GdkEvent): GdkSurface {.importc, cdecl.}
proc gdk_grab_broken_event_get_implicit*(event: GdkEvent): gboolean {.importc, cdecl.}
proc gdk_grab_broken_event_get_type*(): GType {.importc, cdecl.}
proc gdk_key_event_get_consumed_modifiers*(event: GdkEvent): cint {.importc, cdecl.}
proc gdk_key_event_get_keycode*(event: GdkEvent): guint {.importc, cdecl.}
proc gdk_key_event_get_keyval*(event: GdkEvent): guint {.importc, cdecl.}
proc gdk_key_event_get_layout*(event: GdkEvent): guint {.importc, cdecl.}
proc gdk_key_event_get_level*(event: GdkEvent): guint {.importc, cdecl.}
proc gdk_key_event_get_match*(event: GdkEvent, keyval: ptr guint, modifiers: ptr cint): gboolean {.importc, cdecl.}
proc gdk_key_event_get_type*(): GType {.importc, cdecl.}
proc gdk_key_event_is_modifier*(event: GdkEvent): gboolean {.importc, cdecl.}
proc gdk_key_event_matches*(event: GdkEvent, keyval: guint, modifiers: cint): cint {.importc, cdecl.}
proc gdk_motion_event_get_type*(): GType {.importc, cdecl.}
proc gdk_pad_event_get_axis_value*(event: GdkEvent, index: ptr guint, value: ptr cdouble) {.importc, cdecl.}
proc gdk_pad_event_get_button*(event: GdkEvent): guint {.importc, cdecl.}
proc gdk_pad_event_get_group_mode*(event: GdkEvent, group: ptr guint, mode: ptr guint) {.importc, cdecl.}
proc gdk_pad_event_get_type*(): GType {.importc, cdecl.}
proc gdk_proximity_event_get_type*(): GType {.importc, cdecl.}
proc gdk_scroll_event_get_deltas*(event: GdkEvent, delta_x: ptr cdouble, delta_y: ptr cdouble) {.importc, cdecl.}
proc gdk_scroll_event_get_direction*(event: GdkEvent): cint {.importc, cdecl.}
proc gdk_scroll_event_get_relative_direction*(event: GdkEvent): cint {.importc, cdecl.}  # 4.20
proc gdk_scroll_event_get_type*(): GType {.importc, cdecl.}
proc gdk_scroll_event_get_unit*(event: GdkEvent): cint {.importc, cdecl.}  # 4.8
proc gdk_scroll_event_is_stop*(event: GdkEvent): gboolean {.importc, cdecl.}
proc gdk_touch_event_get_emulating_pointer*(event: GdkEvent): gboolean {.importc, cdecl.}
proc gdk_touch_event_get_type*(): GType {.importc, cdecl.}
proc gdk_touchpad_event_get_deltas*(event: GdkEvent, dx: ptr cdouble, dy: ptr cdouble) {.importc, cdecl.}
proc gdk_touchpad_event_get_gesture_phase*(event: GdkEvent): cint {.importc, cdecl.}
proc gdk_touchpad_event_get_n_fingers*(event: GdkEvent): guint {.importc, cdecl.}
proc gdk_touchpad_event_get_pinch_angle_delta*(event: GdkEvent): cdouble {.importc, cdecl.}
proc gdk_touchpad_event_get_pinch_scale*(event: GdkEvent): cdouble {.importc, cdecl.}
proc gdk_touchpad_event_get_type*(): GType {.importc, cdecl.}

# --- gdkframeclock.h ---
proc gdk_frame_clock_begin_updating*(self: GdkFrameClock) {.importc, cdecl.}
proc gdk_frame_clock_end_updating*(self: GdkFrameClock) {.importc, cdecl.}
proc gdk_frame_clock_get_current_timings*(frame_clock: GdkFrameClock): GdkFrameTimings {.importc, cdecl.}
proc gdk_frame_clock_get_fps*(frame_clock: GdkFrameClock): cdouble {.importc, cdecl.}
proc gdk_frame_clock_get_frame_counter*(frame_clock: GdkFrameClock): int64 {.importc, cdecl.}
proc gdk_frame_clock_get_frame_time*(self: GdkFrameClock): int64 {.importc, cdecl.}
proc gdk_frame_clock_get_history_start*(frame_clock: GdkFrameClock): int64 {.importc, cdecl.}
proc gdk_frame_clock_get_refresh_info*(frame_clock: GdkFrameClock, base_time: int64, refresh_interval_return: ptr int64, presentation_time_return: ptr int64) {.importc, cdecl.}
proc gdk_frame_clock_get_timings*(frame_clock: GdkFrameClock, frame_counter: int64): GdkFrameTimings {.importc, cdecl.}
proc gdk_frame_clock_request_phase*(self: GdkFrameClock, phase: cint) {.importc, cdecl.}

# --- gdkframetimings.h ---
proc gdk_frame_timings_get_complete*(timings: GdkFrameTimings): gboolean {.importc, cdecl.}
proc gdk_frame_timings_get_frame_counter*(timings: GdkFrameTimings): int64 {.importc, cdecl.}
proc gdk_frame_timings_get_frame_time*(timings: GdkFrameTimings): int64 {.importc, cdecl.}
proc gdk_frame_timings_get_predicted_presentation_time*(timings: GdkFrameTimings): int64 {.importc, cdecl.}
proc gdk_frame_timings_get_presentation_time*(timings: GdkFrameTimings): int64 {.importc, cdecl.}
proc gdk_frame_timings_get_refresh_interval*(timings: GdkFrameTimings): int64 {.importc, cdecl.}
proc gdk_frame_timings_get_result*(timings: GdkFrameTimings): cint {.importc, cdecl.}  # 4.24
proc gdk_frame_timings_get_type*(): GType {.importc, cdecl.}
proc gdk_frame_timings_ref*(timings: GdkFrameTimings): GdkFrameTimings {.importc, cdecl.}
proc gdk_frame_timings_unref*(timings: GdkFrameTimings) {.importc, cdecl.}

# --- gdkglcontext.h ---
proc gdk_gl_context_clear_current*() {.importc, cdecl.}
proc gdk_gl_context_get_allowed_apis*(self: GdkGLContext): cint {.importc, cdecl.}  # 4.6
proc gdk_gl_context_get_api*(self: GdkGLContext): cint {.importc, cdecl.}  # 4.6
proc gdk_gl_context_get_current*(): GdkGLContext {.importc, cdecl.}
proc gdk_gl_context_get_debug_enabled*(context: GdkGLContext): gboolean {.importc, cdecl.}
proc gdk_gl_context_get_display*(context: GdkGLContext): GdkDisplay {.importc, cdecl.}
proc gdk_gl_context_get_forward_compatible*(context: GdkGLContext): gboolean {.importc, cdecl.}
proc gdk_gl_context_get_required_version*(context: GdkGLContext, major: ptr cint, minor: ptr cint) {.importc, cdecl.}
proc gdk_gl_context_get_surface*(context: GdkGLContext): GdkSurface {.importc, cdecl.}
proc gdk_gl_context_get_use_es*(context: GdkGLContext): gboolean {.importc, cdecl.}
proc gdk_gl_context_get_version*(context: GdkGLContext, major: ptr cint, minor: ptr cint) {.importc, cdecl.}
proc gdk_gl_context_is_legacy*(context: GdkGLContext): gboolean {.importc, cdecl.}
proc gdk_gl_context_is_shared*(self: GdkGLContext, other: GdkGLContext): gboolean {.importc, cdecl.}  # 4.4
proc gdk_gl_context_make_current*(context: GdkGLContext) {.importc, cdecl.}
proc gdk_gl_context_realize*(context: GdkGLContext, error: ptr GError): gboolean {.importc, cdecl.}
proc gdk_gl_context_set_allowed_apis*(self: GdkGLContext, apis: cint) {.importc, cdecl.}  # 4.6
proc gdk_gl_context_set_debug_enabled*(context: GdkGLContext, enabled: gboolean) {.importc, cdecl.}
proc gdk_gl_context_set_forward_compatible*(context: GdkGLContext, compatible: gboolean) {.importc, cdecl.}
proc gdk_gl_context_set_required_version*(context: GdkGLContext, major: cint, minor: cint) {.importc, cdecl.}
proc gdk_gl_error_quark*(): GQuark {.importc, cdecl.}

# --- gdkgltexture.h ---
proc gdk_gl_texture_release*(self: GdkGLTexture) {.importc, cdecl.}

# --- gdkgltexturebuilder.h ---
proc gdk_gl_texture_builder_build*(self: GdkGLTextureBuilder, destroy: pointer, data: pointer): GdkTexture {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_get_color_state*(self: GdkGLTextureBuilder): GdkColorState {.importc, cdecl.}  # 4.16
proc gdk_gl_texture_builder_get_context*(self: GdkGLTextureBuilder): GdkGLContext {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_get_format*(self: GdkGLTextureBuilder): cint {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_get_has_mipmap*(self: GdkGLTextureBuilder): gboolean {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_get_height*(self: GdkGLTextureBuilder): cint {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_get_id*(self: GdkGLTextureBuilder): guint {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_get_sync*(self: GdkGLTextureBuilder): pointer {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_get_update_region*(self: GdkGLTextureBuilder): pointer {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_get_update_texture*(self: GdkGLTextureBuilder): GdkTexture {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_get_width*(self: GdkGLTextureBuilder): cint {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_new*(): GdkGLTextureBuilder {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_set_color_state*(self: GdkGLTextureBuilder, color_state: GdkColorState) {.importc, cdecl.}  # 4.16
proc gdk_gl_texture_builder_set_context*(self: GdkGLTextureBuilder, context: GdkGLContext) {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_set_format*(self: GdkGLTextureBuilder, format: cint) {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_set_has_mipmap*(self: GdkGLTextureBuilder, has_mipmap: gboolean) {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_set_height*(self: GdkGLTextureBuilder, height: cint) {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_set_id*(self: GdkGLTextureBuilder, id: guint) {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_set_sync*(self: GdkGLTextureBuilder, sync: pointer) {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_set_update_region*(self: GdkGLTextureBuilder, region: pointer) {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_set_update_texture*(self: GdkGLTextureBuilder, texture: GdkTexture) {.importc, cdecl.}  # 4.12
proc gdk_gl_texture_builder_set_width*(self: GdkGLTextureBuilder, width: cint) {.importc, cdecl.}  # 4.12

# --- gdkkeys.h ---
proc gdk_keyval_convert_case*(symbol: guint, lower: ptr guint, upper: ptr guint) {.importc, cdecl.}
proc gdk_keyval_get_aliases*(keyval: guint, n_aliases: ptr guint): ptr guint {.importc, cdecl.}  # 4.24
proc gdk_keyval_is_alias*(keyval_a: guint, keyval_b: guint): gboolean {.importc, cdecl.}  # 4.26

# --- gdkmemorytexture.h ---
proc gdk_memory_texture_new*(width: cint, height: cint, format: cint, bytes: GBytes, stride: gsize): GdkTexture {.importc, cdecl.}

# --- gdkmemorytexturebuilder.h ---
proc gdk_memory_texture_builder_build*(self: GdkMemoryTextureBuilder): GdkTexture {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_get_bytes*(self: GdkMemoryTextureBuilder): GBytes {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_get_color_state*(self: GdkMemoryTextureBuilder): GdkColorState {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_get_format*(self: GdkMemoryTextureBuilder): cint {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_get_height*(self: GdkMemoryTextureBuilder): cint {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_get_offset*(self: GdkMemoryTextureBuilder, plane: cuint): gsize {.importc, cdecl.}  # 4.20
proc gdk_memory_texture_builder_get_stride*(self: GdkMemoryTextureBuilder): gsize {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_get_stride_for_plane*(self: GdkMemoryTextureBuilder, plane: cuint): gsize {.importc, cdecl.}  # 4.20
proc gdk_memory_texture_builder_get_update_region*(self: GdkMemoryTextureBuilder): pointer {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_get_update_texture*(self: GdkMemoryTextureBuilder): GdkTexture {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_get_width*(self: GdkMemoryTextureBuilder): cint {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_new*(): GdkMemoryTextureBuilder {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_set_bytes*(self: GdkMemoryTextureBuilder, bytes: GBytes) {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_set_color_state*(self: GdkMemoryTextureBuilder, color_state: GdkColorState) {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_set_format*(self: GdkMemoryTextureBuilder, format: cint) {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_set_height*(self: GdkMemoryTextureBuilder, height: cint) {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_set_offset*(self: GdkMemoryTextureBuilder, plane: cuint, offset: gsize) {.importc, cdecl.}  # 4.20
proc gdk_memory_texture_builder_set_stride*(self: GdkMemoryTextureBuilder, stride: gsize) {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_set_stride_for_plane*(self: GdkMemoryTextureBuilder, plane: cuint, stride: gsize) {.importc, cdecl.}  # 4.20
proc gdk_memory_texture_builder_set_update_region*(self: GdkMemoryTextureBuilder, region: pointer) {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_set_update_texture*(self: GdkMemoryTextureBuilder, texture: GdkTexture) {.importc, cdecl.}  # 4.16
proc gdk_memory_texture_builder_set_width*(self: GdkMemoryTextureBuilder, width: cint) {.importc, cdecl.}  # 4.16

# --- gdkmonitor.h ---
proc gdk_monitor_get_connector*(monitor: GdkMonitor): cstring {.importc, cdecl.}
proc gdk_monitor_get_description*(monitor: GdkMonitor): cstring {.importc, cdecl.}  # 4.10
proc gdk_monitor_get_display*(monitor: GdkMonitor): GdkDisplay {.importc, cdecl.}
proc gdk_monitor_get_geometry*(monitor: GdkMonitor, geometry: ptr GdkRectangle) {.importc, cdecl.}
proc gdk_monitor_get_height_mm*(monitor: GdkMonitor): cint {.importc, cdecl.}
proc gdk_monitor_get_manufacturer*(monitor: GdkMonitor): cstring {.importc, cdecl.}
proc gdk_monitor_get_model*(monitor: GdkMonitor): cstring {.importc, cdecl.}
proc gdk_monitor_get_refresh_rate*(monitor: GdkMonitor): cint {.importc, cdecl.}
proc gdk_monitor_get_scale*(monitor: GdkMonitor): cdouble {.importc, cdecl.}  # 4.14
proc gdk_monitor_get_scale_factor*(monitor: GdkMonitor): cint {.importc, cdecl.}
proc gdk_monitor_get_subpixel_layout*(monitor: GdkMonitor): cint {.importc, cdecl.}
proc gdk_monitor_get_width_mm*(monitor: GdkMonitor): cint {.importc, cdecl.}
proc gdk_monitor_is_valid*(monitor: GdkMonitor): gboolean {.importc, cdecl.}

# --- gdkpaintable.h ---
proc gdk_paintable_compute_concrete_size*(paintable: GdkPaintable, specified_width: cdouble, specified_height: cdouble, default_width: cdouble, default_height: cdouble, concrete_width: ptr cdouble, concrete_height: ptr cdouble) {.importc, cdecl.}
proc gdk_paintable_get_current_image*(paintable: GdkPaintable): GdkPaintable {.importc, cdecl.}
proc gdk_paintable_get_flags*(paintable: GdkPaintable): cuint {.importc, cdecl.}
proc gdk_paintable_get_intrinsic_aspect_ratio*(paintable: GdkPaintable): cdouble {.importc, cdecl.}
proc gdk_paintable_get_intrinsic_height*(paintable: GdkPaintable): cint {.importc, cdecl.}
proc gdk_paintable_get_intrinsic_width*(paintable: GdkPaintable): cint {.importc, cdecl.}
proc gdk_paintable_invalidate_contents*(paintable: GdkPaintable) {.importc, cdecl.}
proc gdk_paintable_invalidate_size*(paintable: GdkPaintable) {.importc, cdecl.}
proc gdk_paintable_new_empty*(intrinsic_width: cint, intrinsic_height: cint): GdkPaintable {.importc, cdecl.}
proc gdk_paintable_snapshot*(paintable: GdkPaintable, snapshot: GdkSnapshot, width: cdouble, height: cdouble) {.importc, cdecl.}

# --- gdkpango.h ---
proc gdk_pango_layout_get_clip_region*(layout: PangoLayout, x_origin: cint, y_origin: cint, index_ranges: ptr cint, n_ranges: cint): pointer {.importc, cdecl.}
proc gdk_pango_layout_line_get_clip_region*(line: pointer, x_origin: cint, y_origin: cint, index_ranges: ptr cint, n_ranges: cint): pointer {.importc, cdecl.}

# --- gdkpopup.h ---
proc gdk_popup_get_autohide*(popup: GdkPopup): gboolean {.importc, cdecl.}
proc gdk_popup_get_parent*(popup: GdkPopup): GdkSurface {.importc, cdecl.}
proc gdk_popup_get_position_x*(popup: GdkPopup): cint {.importc, cdecl.}
proc gdk_popup_get_position_y*(popup: GdkPopup): cint {.importc, cdecl.}
proc gdk_popup_get_rect_anchor*(popup: GdkPopup): cint {.importc, cdecl.}
proc gdk_popup_get_surface_anchor*(popup: GdkPopup): cint {.importc, cdecl.}
proc gdk_popup_present*(popup: GdkPopup, width: cint, height: cint, layout: GdkPopupLayout): gboolean {.importc, cdecl.}

# --- gdkpopuplayout.h ---
proc gdk_popup_layout_copy*(layout: GdkPopupLayout): GdkPopupLayout {.importc, cdecl.}
proc gdk_popup_layout_equal*(layout: GdkPopupLayout, other: GdkPopupLayout): gboolean {.importc, cdecl.}
proc gdk_popup_layout_get_anchor_hints*(layout: GdkPopupLayout): cint {.importc, cdecl.}
proc gdk_popup_layout_get_anchor_rect*(layout: GdkPopupLayout): ptr GdkRectangle {.importc, cdecl.}
proc gdk_popup_layout_get_offset*(layout: GdkPopupLayout, dx: ptr cint, dy: ptr cint) {.importc, cdecl.}
proc gdk_popup_layout_get_rect_anchor*(layout: GdkPopupLayout): cint {.importc, cdecl.}
proc gdk_popup_layout_get_shadow_width*(layout: GdkPopupLayout, left: ptr cint, right: ptr cint, top: ptr cint, bottom: ptr cint) {.importc, cdecl.}  # 4.2
proc gdk_popup_layout_get_surface_anchor*(layout: GdkPopupLayout): cint {.importc, cdecl.}
proc gdk_popup_layout_get_type*(): GType {.importc, cdecl.}
proc gdk_popup_layout_new*(anchor_rect: ptr GdkRectangle, rect_anchor: cint, surface_anchor: cint): GdkPopupLayout {.importc, cdecl.}
proc gdk_popup_layout_ref*(layout: GdkPopupLayout): GdkPopupLayout {.importc, cdecl.}
proc gdk_popup_layout_set_anchor_hints*(layout: GdkPopupLayout, anchor_hints: cint) {.importc, cdecl.}
proc gdk_popup_layout_set_anchor_rect*(layout: GdkPopupLayout, anchor_rect: ptr GdkRectangle) {.importc, cdecl.}
proc gdk_popup_layout_set_offset*(layout: GdkPopupLayout, dx: cint, dy: cint) {.importc, cdecl.}
proc gdk_popup_layout_set_rect_anchor*(layout: GdkPopupLayout, anchor: cint) {.importc, cdecl.}
proc gdk_popup_layout_set_shadow_width*(layout: GdkPopupLayout, left: cint, right: cint, top: cint, bottom: cint) {.importc, cdecl.}  # 4.2
proc gdk_popup_layout_set_surface_anchor*(layout: GdkPopupLayout, anchor: cint) {.importc, cdecl.}
proc gdk_popup_layout_unref*(layout: GdkPopupLayout) {.importc, cdecl.}

# --- gdkrectangle.h ---
proc gdk_rectangle_contains_point*(rect: ptr GdkRectangle, x: cint, y: cint): gboolean {.importc, cdecl.}
proc gdk_rectangle_equal*(rect1: ptr GdkRectangle, rect2: ptr GdkRectangle): gboolean {.importc, cdecl.}
proc gdk_rectangle_get_type*(): GType {.importc, cdecl.}
proc gdk_rectangle_intersect*(src1: ptr GdkRectangle, src2: ptr GdkRectangle, dest: ptr GdkRectangle): gboolean {.importc, cdecl.}
proc gdk_rectangle_union*(src1: ptr GdkRectangle, src2: ptr GdkRectangle, dest: ptr GdkRectangle) {.importc, cdecl.}

# --- gdkrgba.h ---
proc gdk_rgba_get_type*(): GType {.importc, cdecl.}
proc gdk_rgba_is_clear*(rgba: ptr GdkRGBA): gboolean {.importc, cdecl.}
proc gdk_rgba_is_opaque*(rgba: ptr GdkRGBA): gboolean {.importc, cdecl.}
proc gdk_rgba_print*(rgba: ptr GdkRGBA, `string`: pointer): pointer {.importc, cdecl.}  # 4.22

# --- gdkseat.h ---
proc gdk_seat_get_capabilities*(seat: GdkSeat): cint {.importc, cdecl.}
proc gdk_seat_get_devices*(seat: GdkSeat, capabilities: cint): ptr GList {.importc, cdecl.}
proc gdk_seat_get_display*(seat: GdkSeat): GdkDisplay {.importc, cdecl.}
proc gdk_seat_get_keyboard*(seat: GdkSeat): GdkDevice {.importc, cdecl.}
proc gdk_seat_get_pointer*(seat: GdkSeat): GdkDevice {.importc, cdecl.}
proc gdk_seat_get_tools*(seat: GdkSeat): ptr GList {.importc, cdecl.}

# --- gdksurface.h ---
proc gdk_surface_beep*(surface: GdkSurface) {.importc, cdecl.}
proc gdk_surface_create_gl_context*(surface: GdkSurface, error: ptr GError): GdkGLContext {.importc, cdecl.}
proc gdk_surface_destroy*(surface: GdkSurface) {.importc, cdecl.}
proc gdk_surface_get_cursor*(surface: GdkSurface): GdkCursor {.importc, cdecl.}
proc gdk_surface_get_device_cursor*(surface: GdkSurface, device: GdkDevice): GdkCursor {.importc, cdecl.}
proc gdk_surface_get_device_position*(surface: GdkSurface, device: GdkDevice, x: ptr cdouble, y: ptr cdouble, mask: ptr cint): gboolean {.importc, cdecl.}
proc gdk_surface_get_display*(surface: GdkSurface): GdkDisplay {.importc, cdecl.}
proc gdk_surface_get_frame_clock*(surface: GdkSurface): GdkFrameClock {.importc, cdecl.}
proc gdk_surface_get_height*(surface: GdkSurface): cint {.importc, cdecl.}
proc gdk_surface_get_mapped*(surface: GdkSurface): gboolean {.importc, cdecl.}
proc gdk_surface_get_scale*(surface: GdkSurface): cdouble {.importc, cdecl.}  # 4.12
proc gdk_surface_get_scale_factor*(surface: GdkSurface): cint {.importc, cdecl.}
proc gdk_surface_get_width*(surface: GdkSurface): cint {.importc, cdecl.}
proc gdk_surface_hide*(surface: GdkSurface) {.importc, cdecl.}
proc gdk_surface_is_destroyed*(surface: GdkSurface): gboolean {.importc, cdecl.}
proc gdk_surface_new_popup*(parent: GdkSurface, autohide: gboolean): GdkSurface {.importc, cdecl.}
proc gdk_surface_new_toplevel*(display: GdkDisplay): GdkSurface {.importc, cdecl.}
proc gdk_surface_queue_render*(surface: GdkSurface) {.importc, cdecl.}
proc gdk_surface_request_layout*(surface: GdkSurface) {.importc, cdecl.}
proc gdk_surface_set_cursor*(surface: GdkSurface, cursor: GdkCursor) {.importc, cdecl.}
proc gdk_surface_set_device_cursor*(surface: GdkSurface, device: GdkDevice, cursor: GdkCursor) {.importc, cdecl.}
proc gdk_surface_set_input_region*(surface: GdkSurface, region: pointer) {.importc, cdecl.}
proc gdk_surface_translate_coordinates*(`from`: GdkSurface, to: GdkSurface, x: ptr cdouble, y: ptr cdouble): gboolean {.importc, cdecl.}

# --- gdktexture.h ---
proc gdk_texture_download*(texture: GdkTexture, data: ptr guchar, stride: gsize) {.importc, cdecl.}
proc gdk_texture_error_quark*(): GQuark {.importc, cdecl.}  # 4.6
proc gdk_texture_get_color_state*(self: GdkTexture): GdkColorState {.importc, cdecl.}  # 4.16
proc gdk_texture_get_format*(self: GdkTexture): cint {.importc, cdecl.}  # 4.10
proc gdk_texture_new_from_resource*(resource_path: cstring): GdkTexture {.importc, cdecl.}
proc gdk_texture_save_to_png*(texture: GdkTexture, filename: cstring): gboolean {.importc, cdecl.}
proc gdk_texture_save_to_png_bytes*(texture: GdkTexture): GBytes {.importc, cdecl.}  # 4.6
proc gdk_texture_save_to_tiff*(texture: GdkTexture, filename: cstring): gboolean {.importc, cdecl.}  # 4.6
proc gdk_texture_save_to_tiff_bytes*(texture: GdkTexture): GBytes {.importc, cdecl.}  # 4.6

# --- gdktexturedownloader.h ---
proc gdk_texture_downloader_copy*(self: GdkTextureDownloader): GdkTextureDownloader {.importc, cdecl.}  # 4.10
proc gdk_texture_downloader_download_bytes*(self: GdkTextureDownloader, out_stride: ptr gsize): GBytes {.importc, cdecl.}  # 4.10
proc gdk_texture_downloader_download_bytes_with_planes*(self: GdkTextureDownloader, out_offsets: ptr gsize, out_strides: ptr gsize): GBytes {.importc, cdecl.}  # 4.20
proc gdk_texture_downloader_download_into*(self: GdkTextureDownloader, data: ptr guchar, stride: gsize) {.importc, cdecl.}  # 4.10
proc gdk_texture_downloader_free*(self: GdkTextureDownloader) {.importc, cdecl.}  # 4.10
proc gdk_texture_downloader_get_color_state*(self: GdkTextureDownloader): GdkColorState {.importc, cdecl.}  # 4.16
proc gdk_texture_downloader_get_format*(self: GdkTextureDownloader): cint {.importc, cdecl.}  # 4.10
proc gdk_texture_downloader_get_texture*(self: GdkTextureDownloader): GdkTexture {.importc, cdecl.}  # 4.10
proc gdk_texture_downloader_get_type*(): GType {.importc, cdecl.}  # 4.10
proc gdk_texture_downloader_new*(texture: GdkTexture): GdkTextureDownloader {.importc, cdecl.}  # 4.10
proc gdk_texture_downloader_set_color_state*(self: GdkTextureDownloader, color_state: GdkColorState) {.importc, cdecl.}  # 4.16
proc gdk_texture_downloader_set_format*(self: GdkTextureDownloader, format: cint) {.importc, cdecl.}  # 4.10
proc gdk_texture_downloader_set_texture*(self: GdkTextureDownloader, texture: GdkTexture) {.importc, cdecl.}  # 4.10

# --- gdktoplevel.h ---
proc gdk_toplevel_begin_move*(toplevel: GdkToplevel, device: GdkDevice, button: cint, x: cdouble, y: cdouble, timestamp: uint32) {.importc, cdecl.}
proc gdk_toplevel_begin_resize*(toplevel: GdkToplevel, edge: cint, device: GdkDevice, button: cint, x: cdouble, y: cdouble, timestamp: uint32) {.importc, cdecl.}
proc gdk_toplevel_focus*(toplevel: GdkToplevel, timestamp: uint32) {.importc, cdecl.}
proc gdk_toplevel_get_capabilities*(toplevel: GdkToplevel): cint {.importc, cdecl.}  # 4.20
proc gdk_toplevel_get_gravity*(toplevel: GdkToplevel): cint {.importc, cdecl.}  # 4.20
proc gdk_toplevel_get_state*(toplevel: GdkToplevel): cint {.importc, cdecl.}
proc gdk_toplevel_inhibit_system_shortcuts*(toplevel: GdkToplevel, event: GdkEvent) {.importc, cdecl.}
proc gdk_toplevel_lower*(toplevel: GdkToplevel): gboolean {.importc, cdecl.}
proc gdk_toplevel_minimize*(toplevel: GdkToplevel): gboolean {.importc, cdecl.}
proc gdk_toplevel_present*(toplevel: GdkToplevel, layout: GdkToplevelLayout) {.importc, cdecl.}
proc gdk_toplevel_restore_system_shortcuts*(toplevel: GdkToplevel) {.importc, cdecl.}
proc gdk_toplevel_set_decorated*(toplevel: GdkToplevel, decorated: gboolean) {.importc, cdecl.}
proc gdk_toplevel_set_deletable*(toplevel: GdkToplevel, deletable: gboolean) {.importc, cdecl.}
proc gdk_toplevel_set_gravity*(toplevel: GdkToplevel, gravity: cint) {.importc, cdecl.}  # 4.20
proc gdk_toplevel_set_icon_list*(toplevel: GdkToplevel, surfaces: ptr GList) {.importc, cdecl.}
proc gdk_toplevel_set_modal*(toplevel: GdkToplevel, modal: gboolean) {.importc, cdecl.}
proc gdk_toplevel_set_startup_id*(toplevel: GdkToplevel, startup_id: cstring) {.importc, cdecl.}
proc gdk_toplevel_set_title*(toplevel: GdkToplevel, title: cstring) {.importc, cdecl.}
proc gdk_toplevel_set_transient_for*(toplevel: GdkToplevel, parent: GdkSurface) {.importc, cdecl.}
proc gdk_toplevel_show_window_menu*(toplevel: GdkToplevel, event: GdkEvent): gboolean {.importc, cdecl.}
proc gdk_toplevel_supports_edge_constraints*(toplevel: GdkToplevel): gboolean {.importc, cdecl.}
proc gdk_toplevel_titlebar_gesture*(toplevel: GdkToplevel, gesture: cint): gboolean {.importc, cdecl.}  # 4.4

# --- gdktoplevellayout.h ---
proc gdk_toplevel_layout_copy*(layout: GdkToplevelLayout): GdkToplevelLayout {.importc, cdecl.}
proc gdk_toplevel_layout_equal*(layout: GdkToplevelLayout, other: GdkToplevelLayout): gboolean {.importc, cdecl.}
proc gdk_toplevel_layout_get_fullscreen*(layout: GdkToplevelLayout, fullscreen: ptr gboolean): gboolean {.importc, cdecl.}
proc gdk_toplevel_layout_get_fullscreen_monitor*(layout: GdkToplevelLayout): GdkMonitor {.importc, cdecl.}
proc gdk_toplevel_layout_get_maximized*(layout: GdkToplevelLayout, maximized: ptr gboolean): gboolean {.importc, cdecl.}
proc gdk_toplevel_layout_get_resizable*(layout: GdkToplevelLayout): gboolean {.importc, cdecl.}
proc gdk_toplevel_layout_get_type*(): GType {.importc, cdecl.}
proc gdk_toplevel_layout_new*(): GdkToplevelLayout {.importc, cdecl.}
proc gdk_toplevel_layout_ref*(layout: GdkToplevelLayout): GdkToplevelLayout {.importc, cdecl.}
proc gdk_toplevel_layout_set_fullscreen*(layout: GdkToplevelLayout, fullscreen: gboolean, monitor: GdkMonitor) {.importc, cdecl.}
proc gdk_toplevel_layout_set_maximized*(layout: GdkToplevelLayout, maximized: gboolean) {.importc, cdecl.}
proc gdk_toplevel_layout_set_resizable*(layout: GdkToplevelLayout, resizable: gboolean) {.importc, cdecl.}
proc gdk_toplevel_layout_unref*(layout: GdkToplevelLayout) {.importc, cdecl.}

# --- gdktoplevelsize.h ---
proc gdk_toplevel_size_get_bounds*(size: GdkToplevelSize, bounds_width: ptr cint, bounds_height: ptr cint) {.importc, cdecl.}
proc gdk_toplevel_size_get_type*(): GType {.importc, cdecl.}
proc gdk_toplevel_size_set_min_size*(size: GdkToplevelSize, min_width: cint, min_height: cint) {.importc, cdecl.}
proc gdk_toplevel_size_set_shadow_width*(size: GdkToplevelSize, left: cint, right: cint, top: cint, bottom: cint) {.importc, cdecl.}
proc gdk_toplevel_size_set_size*(size: GdkToplevelSize, width: cint, height: cint) {.importc, cdecl.}

# --- gdkvulkancontext.h ---
proc gdk_vulkan_error_quark*(): GQuark {.importc, cdecl.}

# --- gskblendnode.h ---
proc gsk_blend_node_get_blend_mode*(node: GskRenderNode): cint {.importc, cdecl.}
proc gsk_blend_node_get_bottom_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_blend_node_get_top_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_blend_node_get_type*(): GType {.importc, cdecl.}
proc gsk_blend_node_new*(bottom: GskRenderNode, top: GskRenderNode, blend_mode: cint): GskRenderNode {.importc, cdecl.}

# --- gskblurnode.h ---
proc gsk_blur_node_get_blur_radius*(node: GskRenderNode): graphene_size_t {.importc, cdecl.}  # 4.26
proc gsk_blur_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_blur_node_get_type*(): GType {.importc, cdecl.}
proc gsk_blur_node_new*(child: GskRenderNode, radius: cfloat): GskRenderNode {.importc, cdecl.}

# --- gskbordernode.h ---
proc gsk_border_node_get_border_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_border_node_get_colors*(node: GskRenderNode): ptr GdkRGBA {.importc, cdecl.}
proc gsk_border_node_get_outline*(node: GskRenderNode): GskRoundedRect {.importc, cdecl.}
proc gsk_border_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_border_node_get_type*(): GType {.importc, cdecl.}
proc gsk_border_node_get_widths*(node: GskRenderNode): ptr cfloat {.importc, cdecl.}
proc gsk_border_node_new*(outline: GskRoundedRect, border_width: ptr cfloat, border_color: ptr GdkRGBA): GskRenderNode {.importc, cdecl.}

# --- gskbroadwayrenderer.h ---
proc gsk_broadway_renderer_get_type*(): GType {.importc, cdecl.}

# --- gskcaironode.h ---
proc gsk_cairo_node_get_draw_context*(node: GskRenderNode): cairo_t {.importc, cdecl.}
proc gsk_cairo_node_get_surface*(node: GskRenderNode): cairo_surface_t {.importc, cdecl.}
proc gsk_cairo_node_get_type*(): GType {.importc, cdecl.}
proc gsk_cairo_node_new*(bounds: graphene_rect_t): GskRenderNode {.importc, cdecl.}

# --- gskcairorenderer.h ---
proc gsk_cairo_renderer_get_type*(): GType {.importc, cdecl.}
proc gsk_cairo_renderer_new*(): GskRenderer {.importc, cdecl.}

# --- gskclipnode.h ---
proc gsk_clip_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_clip_node_get_clip*(node: GskRenderNode): graphene_rect_t {.importc, cdecl.}
proc gsk_clip_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_clip_node_get_type*(): GType {.importc, cdecl.}
proc gsk_clip_node_new*(child: GskRenderNode, clip: graphene_rect_t): GskRenderNode {.importc, cdecl.}

# --- gskcolormatrixnode.h ---
proc gsk_color_matrix_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_color_matrix_node_get_color_matrix*(node: GskRenderNode): graphene_matrix_t {.importc, cdecl.}
proc gsk_color_matrix_node_get_color_offset*(node: GskRenderNode): graphene_vec4_t {.importc, cdecl.}
proc gsk_color_matrix_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_color_matrix_node_get_type*(): GType {.importc, cdecl.}
proc gsk_color_matrix_node_new*(child: GskRenderNode, color_matrix: graphene_matrix_t, color_offset: graphene_vec4_t): GskRenderNode {.importc, cdecl.}

# --- gskcolornode.h ---
proc gsk_color_node_get_color*(node: GskRenderNode): ptr GdkRGBA {.importc, cdecl.}
proc gsk_color_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_color_node_get_type*(): GType {.importc, cdecl.}
proc gsk_color_node_new*(rgba: ptr GdkRGBA, bounds: graphene_rect_t): GskRenderNode {.importc, cdecl.}

# --- gskcomponenttransfer.h ---
proc gsk_component_transfer_copy*(other: GskComponentTransfer): GskComponentTransfer {.importc, cdecl.}  # 4.20
proc gsk_component_transfer_equal*(self: pointer, other: pointer): gboolean {.importc, cdecl.}  # 4.20
proc gsk_component_transfer_free*(self: GskComponentTransfer) {.importc, cdecl.}  # 4.20
proc gsk_component_transfer_get_type*(): GType {.importc, cdecl.}  # 4.20
proc gsk_component_transfer_new_discrete*(n: guint, values: ptr cfloat): GskComponentTransfer {.importc, cdecl.}  # 4.20
proc gsk_component_transfer_new_gamma*(amp: cfloat, exp: cfloat, ofs: cfloat): GskComponentTransfer {.importc, cdecl.}  # 4.20
proc gsk_component_transfer_new_identity*(): GskComponentTransfer {.importc, cdecl.}  # 4.20
proc gsk_component_transfer_new_levels*(n: cfloat): GskComponentTransfer {.importc, cdecl.}  # 4.20
proc gsk_component_transfer_new_linear*(m: cfloat, b: cfloat): GskComponentTransfer {.importc, cdecl.}  # 4.20
proc gsk_component_transfer_new_table*(n: guint, values: ptr cfloat): GskComponentTransfer {.importc, cdecl.}  # 4.20

# --- gskcomponenttransfernode.h ---
proc gsk_component_transfer_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}  # 4.20
proc gsk_component_transfer_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.26
proc gsk_component_transfer_node_get_transfer*(node: GskRenderNode, component: cint): GskComponentTransfer {.importc, cdecl.}  # 4.20
proc gsk_component_transfer_node_get_type*(): GType {.importc, cdecl.}  # 4.20
proc gsk_component_transfer_node_new*(child: GskRenderNode, r: GskComponentTransfer, g: GskComponentTransfer, b: GskComponentTransfer, a: GskComponentTransfer): GskRenderNode {.importc, cdecl.}  # 4.20

# --- gskcompositenode.h ---
proc gsk_composite_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}  # 4.22
proc gsk_composite_node_get_mask*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}  # 4.22
proc gsk_composite_node_get_operator*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.22
proc gsk_composite_node_get_type*(): GType {.importc, cdecl.}  # 4.22
proc gsk_composite_node_new*(child: GskRenderNode, mask: GskRenderNode, op: cint): GskRenderNode {.importc, cdecl.}  # 4.22

# --- gskconicgradientnode.h ---
proc gsk_conic_gradient_node_get_angle*(node: GskRenderNode): cfloat {.importc, cdecl.}  # 4.2
proc gsk_conic_gradient_node_get_center*(node: GskRenderNode): graphene_point_t {.importc, cdecl.}
proc gsk_conic_gradient_node_get_color_stops*(node: GskRenderNode, n_stops: ptr gsize): GskColorStop {.importc, cdecl.}
proc gsk_conic_gradient_node_get_n_color_stops*(node: GskRenderNode): gsize {.importc, cdecl.}
proc gsk_conic_gradient_node_get_rotation*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_conic_gradient_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_conic_gradient_node_get_type*(): GType {.importc, cdecl.}
proc gsk_conic_gradient_node_new*(bounds: graphene_rect_t, center: graphene_point_t, rotation: cfloat, color_stops: GskColorStop, n_color_stops: gsize): GskRenderNode {.importc, cdecl.}

# --- gskcontainernode.h ---
proc gsk_container_node_get_child*(node: GskRenderNode, idx: guint): GskRenderNode {.importc, cdecl.}
proc gsk_container_node_get_n_children*(node: GskRenderNode): guint {.importc, cdecl.}
proc gsk_container_node_get_type*(): GType {.importc, cdecl.}
proc gsk_container_node_new*(children: ptr GskRenderNode, n_children: guint): GskRenderNode {.importc, cdecl.}

# --- gskcopynode.h ---
proc gsk_copy_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}  # 4.22
proc gsk_copy_node_get_type*(): GType {.importc, cdecl.}  # 4.22
proc gsk_copy_node_new*(child: GskRenderNode): GskRenderNode {.importc, cdecl.}  # 4.22

# --- gskcrossfadenode.h ---
proc gsk_cross_fade_node_get_end_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_cross_fade_node_get_progress*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_cross_fade_node_get_start_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_cross_fade_node_get_type*(): GType {.importc, cdecl.}
proc gsk_cross_fade_node_new*(start: GskRenderNode, `end`: GskRenderNode, progress: cfloat): GskRenderNode {.importc, cdecl.}

# --- gskdebugnode.h ---
proc gsk_debug_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_debug_node_get_message*(node: GskRenderNode): cstring {.importc, cdecl.}
proc gsk_debug_node_get_type*(): GType {.importc, cdecl.}
proc gsk_debug_node_new*(child: GskRenderNode, message: cstring): GskRenderNode {.importc, cdecl.}

# --- gskfillnode.h ---
proc gsk_fill_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}  # 4.14
proc gsk_fill_node_get_fill_rule*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.14
proc gsk_fill_node_get_path*(node: GskRenderNode): GskPath {.importc, cdecl.}  # 4.14
proc gsk_fill_node_get_type*(): GType {.importc, cdecl.}  # 4.14
proc gsk_fill_node_new*(child: GskRenderNode, path: GskPath, fill_rule: cint): GskRenderNode {.importc, cdecl.}  # 4.14

# --- gskglrenderer.h ---
proc gsk_gl_renderer_get_type*(): GType {.importc, cdecl.}
proc gsk_gl_renderer_new*(): GskRenderer {.importc, cdecl.}

# --- gskgpurenderer.h ---
proc gsk_gpu_renderer_get_type*(): GType {.importc, cdecl.}

# --- gskinsetshadownode.h ---
proc gsk_inset_shadow_node_get_blur_radius*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_inset_shadow_node_get_color*(node: GskRenderNode): ptr GdkRGBA {.importc, cdecl.}
proc gsk_inset_shadow_node_get_dx*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_inset_shadow_node_get_dy*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_inset_shadow_node_get_outline*(node: GskRenderNode): GskRoundedRect {.importc, cdecl.}
proc gsk_inset_shadow_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_inset_shadow_node_get_spread*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_inset_shadow_node_get_type*(): GType {.importc, cdecl.}
proc gsk_inset_shadow_node_new*(outline: GskRoundedRect, color: ptr GdkRGBA, dx: cfloat, dy: cfloat, spread: cfloat, blur_radius: cfloat): GskRenderNode {.importc, cdecl.}

# --- gskisolationnode.h ---
proc gsk_isolation_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}  # 4.22
proc gsk_isolation_node_get_isolations*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.22
proc gsk_isolation_node_get_type*(): GType {.importc, cdecl.}  # 4.22
proc gsk_isolation_node_new*(child: GskRenderNode, isolations: cint): GskRenderNode {.importc, cdecl.}  # 4.22

# --- gsklineargradientnode.h ---
proc gsk_linear_gradient_node_get_color_stops*(node: GskRenderNode, n_stops: ptr gsize): GskColorStop {.importc, cdecl.}
proc gsk_linear_gradient_node_get_end*(node: GskRenderNode): graphene_point_t {.importc, cdecl.}
proc gsk_linear_gradient_node_get_n_color_stops*(node: GskRenderNode): gsize {.importc, cdecl.}
proc gsk_linear_gradient_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_linear_gradient_node_get_start*(node: GskRenderNode): graphene_point_t {.importc, cdecl.}
proc gsk_linear_gradient_node_get_type*(): GType {.importc, cdecl.}
proc gsk_linear_gradient_node_new*(bounds: graphene_rect_t, start: graphene_point_t, `end`: graphene_point_t, color_stops: GskColorStop, n_color_stops: gsize): GskRenderNode {.importc, cdecl.}
proc gsk_repeating_linear_gradient_node_get_type*(): GType {.importc, cdecl.}
proc gsk_repeating_linear_gradient_node_new*(bounds: graphene_rect_t, start: graphene_point_t, `end`: graphene_point_t, color_stops: GskColorStop, n_color_stops: gsize): GskRenderNode {.importc, cdecl.}

# --- gskmasknode.h ---
proc gsk_mask_node_get_mask*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}  # 4.10
proc gsk_mask_node_get_mask_mode*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.10
proc gsk_mask_node_get_source*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}  # 4.10
proc gsk_mask_node_get_type*(): GType {.importc, cdecl.}  # 4.10
proc gsk_mask_node_new*(source: GskRenderNode, mask: GskRenderNode, mask_mode: cint): GskRenderNode {.importc, cdecl.}  # 4.10

# --- gskopacitynode.h ---
proc gsk_opacity_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_opacity_node_get_opacity*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_opacity_node_get_type*(): GType {.importc, cdecl.}
proc gsk_opacity_node_new*(child: GskRenderNode, opacity: cfloat): GskRenderNode {.importc, cdecl.}

# --- gskoutsetshadownode.h ---
proc gsk_outset_shadow_node_get_blur_radius*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_outset_shadow_node_get_color*(node: GskRenderNode): ptr GdkRGBA {.importc, cdecl.}
proc gsk_outset_shadow_node_get_dx*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_outset_shadow_node_get_dy*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_outset_shadow_node_get_outline*(node: GskRenderNode): GskRoundedRect {.importc, cdecl.}
proc gsk_outset_shadow_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_outset_shadow_node_get_spread*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_outset_shadow_node_get_type*(): GType {.importc, cdecl.}
proc gsk_outset_shadow_node_new*(outline: GskRoundedRect, color: ptr GdkRGBA, dx: cfloat, dy: cfloat, spread: cfloat, blur_radius: cfloat): GskRenderNode {.importc, cdecl.}

# --- gskpastenode.h ---
proc gsk_paste_node_get_depth*(node: GskRenderNode): gsize {.importc, cdecl.}  # 4.22
proc gsk_paste_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_paste_node_get_type*(): GType {.importc, cdecl.}  # 4.22
proc gsk_paste_node_new*(bounds: graphene_rect_t, depth: gsize): GskRenderNode {.importc, cdecl.}  # 4.22

# --- gskpath.h ---
proc gsk_path_equal*(path1: GskPath, path2: GskPath): gboolean {.importc, cdecl.}  # 4.22
proc gsk_path_foreach*(self: GskPath, flags: cuint, `func`: pointer, user_data: pointer): gboolean {.importc, cdecl.}  # 4.14
proc gsk_path_foreach_intersection*(path1: GskPath, path2: GskPath, `func`: pointer, user_data: pointer): gboolean {.importc, cdecl.}  # 4.20
proc gsk_path_get_bounds*(self: GskPath, bounds: graphene_rect_t): gboolean {.importc, cdecl.}  # 4.14
proc gsk_path_get_closest_point*(self: GskPath, point: graphene_point_t, threshold: cfloat, result: GskPathPoint, distance: ptr cfloat): gboolean {.importc, cdecl.}  # 4.14
proc gsk_path_get_end_point*(self: GskPath, result: GskPathPoint): gboolean {.importc, cdecl.}  # 4.14
proc gsk_path_get_next*(self: GskPath, point: GskPathPoint): gboolean {.importc, cdecl.}  # 4.22
proc gsk_path_get_previous*(self: GskPath, point: GskPathPoint): gboolean {.importc, cdecl.}  # 4.22
proc gsk_path_get_start_point*(self: GskPath, result: GskPathPoint): gboolean {.importc, cdecl.}  # 4.14
proc gsk_path_get_stroke_bounds*(self: GskPath, stroke: GskStroke, bounds: graphene_rect_t): gboolean {.importc, cdecl.}  # 4.14
proc gsk_path_get_tight_bounds*(self: GskPath, bounds: graphene_rect_t): gboolean {.importc, cdecl.}  # 4.22
proc gsk_path_get_type*(): GType {.importc, cdecl.}  # 4.14
proc gsk_path_hash*(self: GskPath): guint {.importc, cdecl.}  # 4.26
proc gsk_path_in_fill*(self: GskPath, point: graphene_point_t, fill_rule: cint): gboolean {.importc, cdecl.}  # 4.14
proc gsk_path_is_closed*(self: GskPath): gboolean {.importc, cdecl.}  # 4.14
proc gsk_path_is_empty*(self: GskPath): gboolean {.importc, cdecl.}  # 4.14
proc gsk_path_parse*(`string`: cstring): GskPath {.importc, cdecl.}  # 4.14
proc gsk_path_print*(self: GskPath, `string`: pointer) {.importc, cdecl.}  # 4.14
proc gsk_path_ref*(self: GskPath): GskPath {.importc, cdecl.}  # 4.14
proc gsk_path_to_cairo*(self: GskPath, cr: cairo_t) {.importc, cdecl.}  # 4.14
proc gsk_path_to_string*(self: GskPath): cstring {.importc, cdecl.}  # 4.14
proc gsk_path_translatable*(path1: GskPath, path2: GskPath): gboolean {.importc, cdecl.}  # 4.26
proc gsk_path_unref*(self: GskPath) {.importc, cdecl.}  # 4.14

# --- gskpathbuilder.h ---
proc gsk_path_builder_add_cairo_path*(self: GskPathBuilder, path: pointer) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_add_circle*(self: GskPathBuilder, center: graphene_point_t, radius: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_add_layout*(self: GskPathBuilder, layout: PangoLayout) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_add_path*(self: GskPathBuilder, path: GskPath) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_add_rect*(self: GskPathBuilder, rect: graphene_rect_t) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_add_reverse_path*(self: GskPathBuilder, path: GskPath) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_add_rounded_rect*(self: GskPathBuilder, rect: GskRoundedRect) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_add_segment*(self: GskPathBuilder, path: GskPath, start: GskPathPoint, `end`: GskPathPoint) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_arc_to*(self: GskPathBuilder, x1: cfloat, y1: cfloat, x2: cfloat, y2: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_close*(self: GskPathBuilder) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_conic_to*(self: GskPathBuilder, x1: cfloat, y1: cfloat, x2: cfloat, y2: cfloat, weight: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_cubic_to*(self: GskPathBuilder, x1: cfloat, y1: cfloat, x2: cfloat, y2: cfloat, x3: cfloat, y3: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_free_to_path*(self: GskPathBuilder): GskPath {.importc, cdecl.}  # 4.14
proc gsk_path_builder_get_current_point*(self: GskPathBuilder): graphene_point_t {.importc, cdecl.}  # 4.14
proc gsk_path_builder_get_type*(): GType {.importc, cdecl.}  # 4.14
proc gsk_path_builder_html_arc_to*(self: GskPathBuilder, x1: cfloat, y1: cfloat, x2: cfloat, y2: cfloat, radius: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_line_to*(self: GskPathBuilder, x: cfloat, y: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_move_to*(self: GskPathBuilder, x: cfloat, y: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_new*(): GskPathBuilder {.importc, cdecl.}  # 4.14
proc gsk_path_builder_quad_to*(self: GskPathBuilder, x1: cfloat, y1: cfloat, x2: cfloat, y2: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_ref*(self: GskPathBuilder): GskPathBuilder {.importc, cdecl.}  # 4.14
proc gsk_path_builder_rel_arc_to*(self: GskPathBuilder, x1: cfloat, y1: cfloat, x2: cfloat, y2: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_rel_conic_to*(self: GskPathBuilder, x1: cfloat, y1: cfloat, x2: cfloat, y2: cfloat, weight: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_rel_cubic_to*(self: GskPathBuilder, x1: cfloat, y1: cfloat, x2: cfloat, y2: cfloat, x3: cfloat, y3: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_rel_html_arc_to*(self: GskPathBuilder, x1: cfloat, y1: cfloat, x2: cfloat, y2: cfloat, radius: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_rel_line_to*(self: GskPathBuilder, x: cfloat, y: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_rel_move_to*(self: GskPathBuilder, x: cfloat, y: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_rel_quad_to*(self: GskPathBuilder, x1: cfloat, y1: cfloat, x2: cfloat, y2: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_rel_svg_arc_to*(self: GskPathBuilder, rx: cfloat, ry: cfloat, x_axis_rotation: cfloat, large_arc: gboolean, positive_sweep: gboolean, x: cfloat, y: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_svg_arc_to*(self: GskPathBuilder, rx: cfloat, ry: cfloat, x_axis_rotation: cfloat, large_arc: gboolean, positive_sweep: gboolean, x: cfloat, y: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_path_builder_to_path*(self: GskPathBuilder): GskPath {.importc, cdecl.}  # 4.14
proc gsk_path_builder_unref*(self: GskPathBuilder) {.importc, cdecl.}  # 4.14

# --- gskpathmeasure.h ---
proc gsk_path_measure_get_length*(self: GskPathMeasure): cfloat {.importc, cdecl.}  # 4.14
proc gsk_path_measure_get_path*(self: GskPathMeasure): GskPath {.importc, cdecl.}  # 4.14
proc gsk_path_measure_get_point*(self: GskPathMeasure, distance: cfloat, result: GskPathPoint): gboolean {.importc, cdecl.}  # 4.14
proc gsk_path_measure_get_tolerance*(self: GskPathMeasure): cfloat {.importc, cdecl.}  # 4.14
proc gsk_path_measure_get_type*(): GType {.importc, cdecl.}  # 4.14
proc gsk_path_measure_new*(path: GskPath): GskPathMeasure {.importc, cdecl.}  # 4.14
proc gsk_path_measure_new_with_tolerance*(path: GskPath, tolerance: cfloat): GskPathMeasure {.importc, cdecl.}  # 4.14
proc gsk_path_measure_ref*(self: GskPathMeasure): GskPathMeasure {.importc, cdecl.}  # 4.14
proc gsk_path_measure_unref*(self: GskPathMeasure) {.importc, cdecl.}  # 4.14

# --- gskpathpoint.h ---
proc gsk_path_point_compare*(point1: GskPathPoint, point2: GskPathPoint): cint {.importc, cdecl.}  # 4.14
proc gsk_path_point_copy*(point: GskPathPoint): GskPathPoint {.importc, cdecl.}  # 4.14
proc gsk_path_point_equal*(point1: GskPathPoint, point2: GskPathPoint): gboolean {.importc, cdecl.}  # 4.14
proc gsk_path_point_free*(point: GskPathPoint) {.importc, cdecl.}  # 4.14
proc gsk_path_point_get_curvature*(point: GskPathPoint, path: GskPath, direction: cint, center: graphene_point_t): cfloat {.importc, cdecl.}  # 4.14
proc gsk_path_point_get_distance*(point: GskPathPoint, measure: GskPathMeasure): cfloat {.importc, cdecl.}  # 4.14
proc gsk_path_point_get_position*(point: GskPathPoint, path: GskPath, position: graphene_point_t) {.importc, cdecl.}  # 4.14
proc gsk_path_point_get_rotation*(point: GskPathPoint, path: GskPath, direction: cint): cfloat {.importc, cdecl.}  # 4.14
proc gsk_path_point_get_tangent*(point: GskPathPoint, path: GskPath, direction: cint, tangent: graphene_vec2_t) {.importc, cdecl.}  # 4.14
proc gsk_path_point_get_type*(): GType {.importc, cdecl.}  # 4.14

# --- gskradialgradientnode.h ---
proc gsk_radial_gradient_node_get_center*(node: GskRenderNode): graphene_point_t {.importc, cdecl.}
proc gsk_radial_gradient_node_get_color_stops*(node: GskRenderNode, n_stops: ptr gsize): GskColorStop {.importc, cdecl.}
proc gsk_radial_gradient_node_get_end*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_radial_gradient_node_get_hradius*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_radial_gradient_node_get_n_color_stops*(node: GskRenderNode): gsize {.importc, cdecl.}
proc gsk_radial_gradient_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_radial_gradient_node_get_start*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_radial_gradient_node_get_type*(): GType {.importc, cdecl.}
proc gsk_radial_gradient_node_get_vradius*(node: GskRenderNode): cfloat {.importc, cdecl.}
proc gsk_radial_gradient_node_new*(bounds: graphene_rect_t, center: graphene_point_t, hradius: cfloat, vradius: cfloat, start: cfloat, `end`: cfloat, color_stops: GskColorStop, n_color_stops: gsize): GskRenderNode {.importc, cdecl.}
proc gsk_repeating_radial_gradient_node_get_type*(): GType {.importc, cdecl.}
proc gsk_repeating_radial_gradient_node_new*(bounds: graphene_rect_t, center: graphene_point_t, hradius: cfloat, vradius: cfloat, start: cfloat, `end`: cfloat, color_stops: GskColorStop, n_color_stops: gsize): GskRenderNode {.importc, cdecl.}

# --- gskrectsnap.h ---
proc gsk_rect_snap_get_direction*(snap: cint, side: cint): cint {.importc, cdecl.}  # 4.24
proc gsk_rect_snap_new*(top: cint, right: cint, bottom: cint, left: cint): cint {.importc, cdecl.}  # 4.24

# --- gskrenderer.h ---
proc gsk_renderer_get_surface*(renderer: GskRenderer): GdkSurface {.importc, cdecl.}
proc gsk_renderer_get_type*(): GType {.importc, cdecl.}
proc gsk_renderer_is_realized*(renderer: GskRenderer): gboolean {.importc, cdecl.}
proc gsk_renderer_new_for_surface*(surface: GdkSurface): GskRenderer {.importc, cdecl.}
proc gsk_renderer_realize*(renderer: GskRenderer, surface: GdkSurface, error: ptr GError): gboolean {.importc, cdecl.}
proc gsk_renderer_realize_for_display*(renderer: GskRenderer, display: GdkDisplay, error: ptr GError): gboolean {.importc, cdecl.}  # 4.14
proc gsk_renderer_render*(renderer: GskRenderer, root: GskRenderNode, region: pointer) {.importc, cdecl.}
proc gsk_renderer_render_texture*(renderer: GskRenderer, root: GskRenderNode, viewport: graphene_rect_t): GdkTexture {.importc, cdecl.}
proc gsk_renderer_unrealize*(renderer: GskRenderer) {.importc, cdecl.}

# --- gskrendernode.h ---
proc gsk_render_node_deserialize*(bytes: GBytes, error_func: pointer, user_data: pointer): GskRenderNode {.importc, cdecl.}
proc gsk_render_node_draw*(node: GskRenderNode, cr: cairo_t) {.importc, cdecl.}
proc gsk_render_node_get_bounds*(node: GskRenderNode, bounds: graphene_rect_t) {.importc, cdecl.}
proc gsk_render_node_get_children*(self: GskRenderNode, n_children: ptr gsize): ptr GskRenderNode {.importc, cdecl.}  # 4.22
proc gsk_render_node_get_node_type*(node: GskRenderNode): cint {.importc, cdecl.}
proc gsk_render_node_get_opaque_rect*(self: GskRenderNode, out_opaque: graphene_rect_t): gboolean {.importc, cdecl.}  # 4.16
proc gsk_render_node_get_type*(): GType {.importc, cdecl.}
proc gsk_render_node_ref*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_render_node_serialize*(node: GskRenderNode): GBytes {.importc, cdecl.}
proc gsk_render_node_unref*(node: GskRenderNode) {.importc, cdecl.}
proc gsk_render_node_write_to_file*(node: GskRenderNode, filename: cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gsk_serialization_error_quark*(): GQuark {.importc, cdecl.}
proc gsk_value_dup_render_node*(value: GValue): GskRenderNode {.importc, cdecl.}  # 4.6
proc gsk_value_get_render_node*(value: GValue): GskRenderNode {.importc, cdecl.}  # 4.6
proc gsk_value_set_render_node*(value: GValue, node: GskRenderNode) {.importc, cdecl.}  # 4.6
proc gsk_value_take_render_node*(value: GValue, node: GskRenderNode) {.importc, cdecl.}  # 4.6

# --- gskrenderreplay.h ---
proc gsk_render_replay_default*(self: GskRenderReplay, node: GskRenderNode): GskRenderNode {.importc, cdecl.}  # 4.22
proc gsk_render_replay_filter_font*(self: GskRenderReplay, font: pointer): pointer {.importc, cdecl.}  # 4.22
proc gsk_render_replay_filter_node*(self: GskRenderReplay, node: GskRenderNode): GskRenderNode {.importc, cdecl.}  # 4.22
proc gsk_render_replay_filter_texture*(self: GskRenderReplay, texture: GdkTexture): GdkTexture {.importc, cdecl.}  # 4.22
proc gsk_render_replay_free*(self: GskRenderReplay) {.importc, cdecl.}  # 4.22
proc gsk_render_replay_get_type*(): GType {.importc, cdecl.}  # 4.22
proc gsk_render_replay_new*(): GskRenderReplay {.importc, cdecl.}  # 4.22
proc gsk_render_replay_set_font_filter*(self: GskRenderReplay, filter: pointer, user_data: pointer, user_destroy: pointer) {.importc, cdecl.}  # 4.22
proc gsk_render_replay_set_node_filter*(self: GskRenderReplay, filter: pointer, user_data: pointer, user_destroy: pointer) {.importc, cdecl.}  # 4.22
proc gsk_render_replay_set_texture_filter*(self: GskRenderReplay, filter: pointer, user_data: pointer, user_destroy: pointer) {.importc, cdecl.}  # 4.22

# --- gskrepeatnode.h ---
proc gsk_repeat_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_repeat_node_get_child_bounds*(node: GskRenderNode): graphene_rect_t {.importc, cdecl.}
proc gsk_repeat_node_get_child_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_repeat_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_repeat_node_get_type*(): GType {.importc, cdecl.}
proc gsk_repeat_node_new*(bounds: graphene_rect_t, child: GskRenderNode, child_bounds: graphene_rect_t): GskRenderNode {.importc, cdecl.}

# --- gskroundedclipnode.h ---
proc gsk_rounded_clip_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_rounded_clip_node_get_clip*(node: GskRenderNode): GskRoundedRect {.importc, cdecl.}
proc gsk_rounded_clip_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_rounded_clip_node_get_type*(): GType {.importc, cdecl.}
proc gsk_rounded_clip_node_new*(child: GskRenderNode, clip: GskRoundedRect): GskRenderNode {.importc, cdecl.}

# --- gskroundedrect.h ---
proc gsk_rounded_rect_contains_point*(self: GskRoundedRect, point: graphene_point_t): gboolean {.importc, cdecl.}
proc gsk_rounded_rect_contains_rect*(self: GskRoundedRect, rect: graphene_rect_t): gboolean {.importc, cdecl.}
proc gsk_rounded_rect_init*(self: GskRoundedRect, bounds: graphene_rect_t, top_left: graphene_size_t, top_right: graphene_size_t, bottom_right: graphene_size_t, bottom_left: graphene_size_t): GskRoundedRect {.importc, cdecl.}
proc gsk_rounded_rect_init_copy*(self: GskRoundedRect, src: GskRoundedRect): GskRoundedRect {.importc, cdecl.}
proc gsk_rounded_rect_init_from_rect*(self: GskRoundedRect, bounds: graphene_rect_t, radius: cfloat): GskRoundedRect {.importc, cdecl.}
proc gsk_rounded_rect_intersects_rect*(self: GskRoundedRect, rect: graphene_rect_t): gboolean {.importc, cdecl.}
proc gsk_rounded_rect_is_rectilinear*(self: GskRoundedRect): gboolean {.importc, cdecl.}
proc gsk_rounded_rect_normalize*(self: GskRoundedRect): GskRoundedRect {.importc, cdecl.}
proc gsk_rounded_rect_offset*(self: GskRoundedRect, dx: cfloat, dy: cfloat): GskRoundedRect {.importc, cdecl.}
proc gsk_rounded_rect_shrink*(self: GskRoundedRect, top: cfloat, right: cfloat, bottom: cfloat, left: cfloat): GskRoundedRect {.importc, cdecl.}

# --- gskshadownode.h ---
proc gsk_shadow_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_shadow_node_get_n_shadows*(node: GskRenderNode): gsize {.importc, cdecl.}
proc gsk_shadow_node_get_shadow*(node: GskRenderNode, i: gsize): GskShadow {.importc, cdecl.}
proc gsk_shadow_node_get_type*(): GType {.importc, cdecl.}
proc gsk_shadow_node_new*(child: GskRenderNode, shadows: GskShadow, n_shadows: gsize): GskRenderNode {.importc, cdecl.}

# --- gskstroke.h ---
proc gsk_stroke_copy*(other: GskStroke): GskStroke {.importc, cdecl.}  # 4.14
proc gsk_stroke_equal*(stroke1: pointer, stroke2: pointer): gboolean {.importc, cdecl.}  # 4.14
proc gsk_stroke_free*(self: GskStroke) {.importc, cdecl.}  # 4.14
proc gsk_stroke_get_dash*(self: GskStroke, n_dash: ptr gsize): ptr cfloat {.importc, cdecl.}  # 4.14
proc gsk_stroke_get_dash_offset*(self: GskStroke): cfloat {.importc, cdecl.}  # 4.14
proc gsk_stroke_get_line_cap*(self: GskStroke): cint {.importc, cdecl.}  # 4.14
proc gsk_stroke_get_line_join*(self: GskStroke): cint {.importc, cdecl.}  # 4.14
proc gsk_stroke_get_line_width*(self: GskStroke): cfloat {.importc, cdecl.}  # 4.14
proc gsk_stroke_get_miter_limit*(self: GskStroke): cfloat {.importc, cdecl.}  # 4.14
proc gsk_stroke_get_type*(): GType {.importc, cdecl.}  # 4.14
proc gsk_stroke_new*(line_width: cfloat): GskStroke {.importc, cdecl.}  # 4.14
proc gsk_stroke_set_dash*(self: GskStroke, dash: ptr cfloat, n_dash: gsize) {.importc, cdecl.}  # 4.14
proc gsk_stroke_set_dash_offset*(self: GskStroke, offset: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_stroke_set_line_cap*(self: GskStroke, line_cap: cint) {.importc, cdecl.}  # 4.14
proc gsk_stroke_set_line_join*(self: GskStroke, line_join: cint) {.importc, cdecl.}  # 4.14
proc gsk_stroke_set_line_width*(self: GskStroke, line_width: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_stroke_set_miter_limit*(self: GskStroke, limit: cfloat) {.importc, cdecl.}  # 4.14
proc gsk_stroke_to_cairo*(self: GskStroke, cr: cairo_t) {.importc, cdecl.}  # 4.14

# --- gskstrokenode.h ---
proc gsk_stroke_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}  # 4.14
proc gsk_stroke_node_get_path*(node: GskRenderNode): GskPath {.importc, cdecl.}  # 4.14
proc gsk_stroke_node_get_stroke*(node: GskRenderNode): GskStroke {.importc, cdecl.}  # 4.14
proc gsk_stroke_node_get_type*(): GType {.importc, cdecl.}  # 4.14
proc gsk_stroke_node_new*(child: GskRenderNode, path: GskPath, stroke: GskStroke): GskRenderNode {.importc, cdecl.}  # 4.14

# --- gsksubsurfacenode.h ---
proc gsk_subsurface_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}  # 4.14
proc gsk_subsurface_node_get_subsurface*(node: GskRenderNode): pointer {.importc, cdecl.}  # 4.14
proc gsk_subsurface_node_get_type*(): GType {.importc, cdecl.}  # 4.14
proc gsk_subsurface_node_new*(child: GskRenderNode, subsurface: pointer): GskRenderNode {.importc, cdecl.}  # 4.14

# --- gsktextnode.h ---
proc gsk_text_node_get_color*(node: GskRenderNode): ptr GdkRGBA {.importc, cdecl.}
proc gsk_text_node_get_font*(node: GskRenderNode): pointer {.importc, cdecl.}
proc gsk_text_node_get_glyphs*(node: GskRenderNode, n_glyphs: ptr guint): pointer {.importc, cdecl.}
proc gsk_text_node_get_num_glyphs*(node: GskRenderNode): guint {.importc, cdecl.}
proc gsk_text_node_get_offset*(node: GskRenderNode): graphene_point_t {.importc, cdecl.}
proc gsk_text_node_get_type*(): GType {.importc, cdecl.}
proc gsk_text_node_has_color_glyphs*(node: GskRenderNode): gboolean {.importc, cdecl.}  # 4.2
proc gsk_text_node_new*(font: pointer, glyphs: pointer, color: ptr GdkRGBA, offset: graphene_point_t): GskRenderNode {.importc, cdecl.}

# --- gsktexturenode.h ---
proc gsk_texture_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_texture_node_get_texture*(node: GskRenderNode): GdkTexture {.importc, cdecl.}
proc gsk_texture_node_get_type*(): GType {.importc, cdecl.}
proc gsk_texture_node_new*(texture: GdkTexture, bounds: graphene_rect_t): GskRenderNode {.importc, cdecl.}

# --- gsktexturescalenode.h ---
proc gsk_texture_scale_node_get_filter*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.10
proc gsk_texture_scale_node_get_snap*(node: GskRenderNode): cint {.importc, cdecl.}  # 4.24
proc gsk_texture_scale_node_get_texture*(node: GskRenderNode): GdkTexture {.importc, cdecl.}  # 4.10
proc gsk_texture_scale_node_get_type*(): GType {.importc, cdecl.}  # 4.10
proc gsk_texture_scale_node_new*(texture: GdkTexture, bounds: graphene_rect_t, filter: cint): GskRenderNode {.importc, cdecl.}  # 4.10

# --- gsktransform.h ---
proc gsk_transform_equal*(first: GskTransform, second: GskTransform): gboolean {.importc, cdecl.}
proc gsk_transform_get_category*(self: GskTransform): cint {.importc, cdecl.}
proc gsk_transform_get_type*(): GType {.importc, cdecl.}
proc gsk_transform_invert*(self: GskTransform): GskTransform {.importc, cdecl.}
proc gsk_transform_matrix*(next: GskTransform, matrix: graphene_matrix_t): GskTransform {.importc, cdecl.}
proc gsk_transform_matrix_2d*(next: GskTransform, xx: cfloat, yx: cfloat, xy: cfloat, yy: cfloat, dx: cfloat, dy: cfloat): GskTransform {.importc, cdecl.}  # 4.20
proc gsk_transform_new*(): GskTransform {.importc, cdecl.}
proc gsk_transform_parse*(`string`: cstring, out_transform: ptr GskTransform): gboolean {.importc, cdecl.}
proc gsk_transform_perspective*(next: GskTransform, depth: cfloat): GskTransform {.importc, cdecl.}
proc gsk_transform_print*(self: GskTransform, `string`: pointer) {.importc, cdecl.}
proc gsk_transform_ref*(self: GskTransform): GskTransform {.importc, cdecl.}
proc gsk_transform_rotate*(next: GskTransform, angle: cfloat): GskTransform {.importc, cdecl.}
proc gsk_transform_rotate_3d*(next: GskTransform, angle: cfloat, axis: graphene_vec3_t): GskTransform {.importc, cdecl.}
proc gsk_transform_scale*(next: GskTransform, factor_x: cfloat, factor_y: cfloat): GskTransform {.importc, cdecl.}
proc gsk_transform_scale_3d*(next: GskTransform, factor_x: cfloat, factor_y: cfloat, factor_z: cfloat): GskTransform {.importc, cdecl.}
proc gsk_transform_skew*(next: GskTransform, skew_x: cfloat, skew_y: cfloat): GskTransform {.importc, cdecl.}  # 4.6
proc gsk_transform_to_2d*(self: GskTransform, out_xx: ptr cfloat, out_yx: ptr cfloat, out_xy: ptr cfloat, out_yy: ptr cfloat, out_dx: ptr cfloat, out_dy: ptr cfloat) {.importc, cdecl.}
proc gsk_transform_to_2d_components*(self: GskTransform, out_skew_x: ptr cfloat, out_skew_y: ptr cfloat, out_scale_x: ptr cfloat, out_scale_y: ptr cfloat, out_angle: ptr cfloat, out_dx: ptr cfloat, out_dy: ptr cfloat) {.importc, cdecl.}  # 4.6
proc gsk_transform_to_affine*(self: GskTransform, out_scale_x: ptr cfloat, out_scale_y: ptr cfloat, out_dx: ptr cfloat, out_dy: ptr cfloat) {.importc, cdecl.}
proc gsk_transform_to_matrix*(self: GskTransform, out_matrix: graphene_matrix_t) {.importc, cdecl.}
proc gsk_transform_to_string*(self: GskTransform): cstring {.importc, cdecl.}
proc gsk_transform_to_translate*(self: GskTransform, out_dx: ptr cfloat, out_dy: ptr cfloat) {.importc, cdecl.}
proc gsk_transform_transform*(next: GskTransform, other: GskTransform): GskTransform {.importc, cdecl.}
proc gsk_transform_transform_bounds*(self: GskTransform, rect: graphene_rect_t, out_rect: graphene_rect_t) {.importc, cdecl.}
proc gsk_transform_transform_point*(self: GskTransform, point: graphene_point_t, out_point: graphene_point_t) {.importc, cdecl.}
proc gsk_transform_translate*(next: GskTransform, point: graphene_point_t): GskTransform {.importc, cdecl.}
proc gsk_transform_translate_3d*(next: GskTransform, point: graphene_point3d_t): GskTransform {.importc, cdecl.}
proc gsk_transform_unref*(self: GskTransform) {.importc, cdecl.}

# --- gsktransformnode.h ---
proc gsk_transform_node_get_child*(node: GskRenderNode): GskRenderNode {.importc, cdecl.}
proc gsk_transform_node_get_transform*(node: GskRenderNode): GskTransform {.importc, cdecl.}
proc gsk_transform_node_get_type*(): GType {.importc, cdecl.}
proc gsk_transform_node_new*(child: GskRenderNode, transform: GskTransform): GskRenderNode {.importc, cdecl.}

# --- gskvulkanrenderer.h ---
proc gsk_vulkan_renderer_get_type*(): GType {.importc, cdecl.}
proc gsk_vulkan_renderer_new*(): GskRenderer {.importc, cdecl.}

# --- gtkaboutdialog.h ---
proc gtk_about_dialog_add_credit_section*(about: GtkAboutDialog, section_name: cstring, people: ptr cstring) {.importc, cdecl.}
proc gtk_about_dialog_get_type*(): GType {.importc, cdecl.}
proc gtk_about_dialog_set_artists*(about: GtkAboutDialog, artists: ptr cstring) {.importc, cdecl.}
proc gtk_about_dialog_set_documenters*(about: GtkAboutDialog, documenters: ptr cstring) {.importc, cdecl.}
proc gtk_about_dialog_set_license_type*(about: GtkAboutDialog, license_type: cint) {.importc, cdecl.}
proc gtk_about_dialog_set_system_information*(about: GtkAboutDialog, system_information: cstring) {.importc, cdecl.}
proc gtk_about_dialog_set_translator_credits*(about: GtkAboutDialog, translator_credits: cstring) {.importc, cdecl.}
proc gtk_about_dialog_set_wrap_license*(about: GtkAboutDialog, wrap_license: gboolean) {.importc, cdecl.}
proc gtk_show_about_dialog*(parent: GtkWindow, first_property_name: cstring) {.importc, cdecl, varargs.}

# --- gtkaccelgroup.h ---
proc gtk_accelerator_get_accessible_label*(accelerator_key: guint, accelerator_mods: cint): cstring {.importc, cdecl.}  # 4.22
proc gtk_accelerator_get_default_mod_mask*(): cint {.importc, cdecl.}
proc gtk_accelerator_get_label*(accelerator_key: guint, accelerator_mods: cint): cstring {.importc, cdecl.}
proc gtk_accelerator_get_label_with_keycode*(display: GdkDisplay, accelerator_key: guint, keycode: guint, accelerator_mods: cint): cstring {.importc, cdecl.}
proc gtk_accelerator_name*(accelerator_key: guint, accelerator_mods: cint): cstring {.importc, cdecl.}
proc gtk_accelerator_name_with_keycode*(display: GdkDisplay, accelerator_key: guint, keycode: guint, accelerator_mods: cint): cstring {.importc, cdecl.}
proc gtk_accelerator_parse*(accelerator: cstring, accelerator_key: ptr guint, accelerator_mods: ptr cint): gboolean {.importc, cdecl.}
proc gtk_accelerator_parse_with_keycode*(accelerator: cstring, display: GdkDisplay, accelerator_key: ptr guint, accelerator_codes: ptr ptr guint, accelerator_mods: ptr cint): gboolean {.importc, cdecl.}
proc gtk_accelerator_valid*(keyval: guint, modifiers: cint): gboolean {.importc, cdecl.}

# --- gtkaccessible.h ---
proc gtk_accessible_announce*(self: GtkAccessible, message: cstring, priority: cint) {.importc, cdecl.}  # 4.14
proc gtk_accessible_get_accessible_id*(self: GtkAccessible): cstring {.importc, cdecl.}  # 4.22
proc gtk_accessible_get_bounds*(self: GtkAccessible, x: ptr cint, y: ptr cint, width: ptr cint, height: ptr cint): gboolean {.importc, cdecl.}  # 4.10
proc gtk_accessible_get_platform_state*(self: GtkAccessible, state: cint): gboolean {.importc, cdecl.}  # 4.10
proc gtk_accessible_list_new_from_array*(accessibles: ptr GtkAccessible, n_accessibles: gsize): GtkAccessibleList {.importc, cdecl.}  # 4.14
proc gtk_accessible_property_init_value*(property: cint, value: GValue) {.importc, cdecl.}
proc gtk_accessible_relation_init_value*(relation: cint, value: GValue) {.importc, cdecl.}
proc gtk_accessible_reset_property*(self: GtkAccessible, property: cint) {.importc, cdecl.}
proc gtk_accessible_reset_relation*(self: GtkAccessible, relation: cint) {.importc, cdecl.}
proc gtk_accessible_reset_state*(self: GtkAccessible, state: cint) {.importc, cdecl.}
proc gtk_accessible_set_accessible_parent*(self: GtkAccessible, parent: GtkAccessible, next_sibling: GtkAccessible) {.importc, cdecl.}  # 4.10
proc gtk_accessible_state_init_value*(state: cint, value: GValue) {.importc, cdecl.}
proc gtk_accessible_update_next_accessible_sibling*(self: GtkAccessible, new_sibling: GtkAccessible) {.importc, cdecl.}  # 4.10
proc gtk_accessible_update_platform_state*(self: GtkAccessible, state: cint) {.importc, cdecl.}  # 4.18
proc gtk_accessible_update_property*(self: GtkAccessible, first_property: cint) {.importc, cdecl, varargs.}
proc gtk_accessible_update_property_value*(self: GtkAccessible, n_properties: cint, properties: ptr cint, values: GValue) {.importc, cdecl.}
proc gtk_accessible_update_relation*(self: GtkAccessible, first_relation: cint) {.importc, cdecl, varargs.}
proc gtk_accessible_update_relation_value*(self: GtkAccessible, n_relations: cint, relations: ptr cint, values: GValue) {.importc, cdecl.}
proc gtk_accessible_update_state*(self: GtkAccessible, first_state: cint) {.importc, cdecl, varargs.}
proc gtk_accessible_update_state_value*(self: GtkAccessible, n_states: cint, states: ptr cint, values: GValue) {.importc, cdecl.}

# --- gtkaccessiblehypertext.h ---
proc gtk_accessible_hyperlink_new*(parent: GtkAccessibleHypertext, index: cuint, uri: cstring, bounds: GtkAccessibleTextRange): GtkAccessibleHyperlink {.importc, cdecl.}  # 4.22
proc gtk_accessible_hyperlink_set_platform_state*(self: GtkAccessibleHyperlink, state: cint, enabled: gboolean) {.importc, cdecl.}  # 4.22

# --- gtkaccessibletext.h ---
proc gtk_accessible_text_update_contents*(self: GtkAccessibleText, change: cint, start: cuint, `end`: cuint) {.importc, cdecl.}  # 4.14

# --- gtkactionable.h ---
proc gtk_actionable_get_type*(): GType {.importc, cdecl.}
proc gtk_actionable_set_action_target*(actionable: GtkActionable, format_string: cstring) {.importc, cdecl, varargs.}

# --- gtkactionbar.h ---
proc gtk_action_bar_get_type*(): GType {.importc, cdecl.}
proc gtk_action_bar_set_revealed*(action_bar: GtkActionBar, revealed: gboolean) {.importc, cdecl.}

# --- gtkadjustment.h ---
proc gtk_adjustment_clamp_page*(adjustment: GtkAdjustment, lower: cdouble, upper: cdouble) {.importc, cdecl.}
proc gtk_adjustment_configure*(adjustment: GtkAdjustment, value: cdouble, lower: cdouble, upper: cdouble, step_increment: cdouble, page_increment: cdouble, page_size: cdouble) {.importc, cdecl.}
proc gtk_adjustment_get_type*(): GType {.importc, cdecl.}
proc gtk_adjustment_set_page_increment*(adjustment: GtkAdjustment, page_increment: cdouble) {.importc, cdecl.}
proc gtk_adjustment_set_page_size*(adjustment: GtkAdjustment, page_size: cdouble) {.importc, cdecl.}
proc gtk_adjustment_set_step_increment*(adjustment: GtkAdjustment, step_increment: cdouble) {.importc, cdecl.}

# --- gtkallocationdetails.h ---
proc gtk_allocation_details_copy*(other: GtkAllocationDetails): GtkAllocationDetails {.importc, cdecl.}  # 4.26
proc gtk_allocation_details_free*(self: GtkAllocationDetails) {.importc, cdecl.}  # 4.26
proc gtk_allocation_details_get_baseline*(self: GtkAllocationDetails): cint {.importc, cdecl.}  # 4.26
proc gtk_allocation_details_get_transform*(self: GtkAllocationDetails): GskTransform {.importc, cdecl.}  # 4.26
proc gtk_allocation_details_get_type*(): GType {.importc, cdecl.}  # 4.26
proc gtk_allocation_details_new*(): GtkAllocationDetails {.importc, cdecl.}  # 4.26
proc gtk_allocation_details_set_baseline*(self: GtkAllocationDetails, baseline: cint) {.importc, cdecl.}  # 4.26
proc gtk_allocation_details_set_transform*(self: GtkAllocationDetails, transform: GskTransform) {.importc, cdecl.}  # 4.26

# --- gtkappchooser.h ---
proc gtk_app_chooser_get_type*(): GType {.importc, cdecl.}

# --- gtkappchooserbutton.h ---
proc gtk_app_chooser_button_get_type*(): GType {.importc, cdecl.}

# --- gtkappchooserdialog.h ---
proc gtk_app_chooser_dialog_get_type*(): GType {.importc, cdecl.}

# --- gtkappchooserwidget.h ---
proc gtk_app_chooser_widget_get_type*(): GType {.importc, cdecl.}

# --- gtkapplication.h ---
proc gtk_application_get_actions_for_accel*(application: GtkApplication, accel: cstring): ptr cstring {.importc, cdecl.}
proc gtk_application_get_type*(): GType {.importc, cdecl.}

# --- gtkapplicationwindow.h ---
proc gtk_application_window_get_type*(): GType {.importc, cdecl.}

# --- gtkaspectframe.h ---
proc gtk_aspect_frame_get_type*(): GType {.importc, cdecl.}

# --- gtkassistant.h ---
proc gtk_assistant_get_type*(): GType {.importc, cdecl.}
proc gtk_assistant_page_get_type*(): GType {.importc, cdecl.}

# --- gtkatcontext.h ---
proc gtk_at_context_create*(accessible_role: cint, accessible: GtkAccessible, display: GdkDisplay): GtkATContext {.importc, cdecl.}

# --- gtkatspisocket.h ---
proc gtk_at_spi_socket_new*(bus_name: cstring, object_path: cstring, error: ptr GError): GtkAccessible {.importc, cdecl.}  # 4.14

# --- gtkbitset.h ---
proc gtk_bitset_add*(self: GtkBitset, value: guint): gboolean {.importc, cdecl.}
proc gtk_bitset_add_range*(self: GtkBitset, start: guint, n_items: guint) {.importc, cdecl.}
proc gtk_bitset_add_range_closed*(self: GtkBitset, first: guint, last: guint) {.importc, cdecl.}
proc gtk_bitset_add_rectangle*(self: GtkBitset, start: guint, width: guint, height: guint, stride: guint) {.importc, cdecl.}
proc gtk_bitset_contains*(self: GtkBitset, value: guint): gboolean {.importc, cdecl.}
proc gtk_bitset_difference*(self: GtkBitset, other: GtkBitset) {.importc, cdecl.}
proc gtk_bitset_equals*(self: GtkBitset, other: GtkBitset): gboolean {.importc, cdecl.}
proc gtk_bitset_get_nth*(self: GtkBitset, nth: guint): guint {.importc, cdecl.}
proc gtk_bitset_get_size_in_range*(self: GtkBitset, first: guint, last: guint): uint64 {.importc, cdecl.}
proc gtk_bitset_get_type*(): GType {.importc, cdecl.}
proc gtk_bitset_intersect*(self: GtkBitset, other: GtkBitset) {.importc, cdecl.}
proc gtk_bitset_iter_get_type*(): GType {.importc, cdecl.}  # 4.6
proc gtk_bitset_iter_init_at*(iter: GtkBitsetIter, `set`: GtkBitset, target: guint, value: ptr guint): gboolean {.importc, cdecl.}
proc gtk_bitset_iter_init_first*(iter: GtkBitsetIter, `set`: GtkBitset, value: ptr guint): gboolean {.importc, cdecl.}
proc gtk_bitset_iter_init_last*(iter: GtkBitsetIter, `set`: GtkBitset, value: ptr guint): gboolean {.importc, cdecl.}
proc gtk_bitset_iter_next*(iter: GtkBitsetIter, value: ptr guint): gboolean {.importc, cdecl.}
proc gtk_bitset_iter_previous*(iter: GtkBitsetIter, value: ptr guint): gboolean {.importc, cdecl.}
proc gtk_bitset_new_range*(start: guint, n_items: guint): GtkBitset {.importc, cdecl.}
proc gtk_bitset_remove*(self: GtkBitset, value: guint): gboolean {.importc, cdecl.}
proc gtk_bitset_remove_range*(self: GtkBitset, start: guint, n_items: guint) {.importc, cdecl.}
proc gtk_bitset_remove_range_closed*(self: GtkBitset, first: guint, last: guint) {.importc, cdecl.}
proc gtk_bitset_remove_rectangle*(self: GtkBitset, start: guint, width: guint, height: guint, stride: guint) {.importc, cdecl.}
proc gtk_bitset_shift_left*(self: GtkBitset, amount: guint) {.importc, cdecl.}
proc gtk_bitset_shift_right*(self: GtkBitset, amount: guint) {.importc, cdecl.}
proc gtk_bitset_splice*(self: GtkBitset, position: guint, removed: guint, added: guint) {.importc, cdecl.}
proc gtk_bitset_subtract*(self: GtkBitset, other: GtkBitset) {.importc, cdecl.}
proc gtk_bitset_union*(self: GtkBitset, other: GtkBitset) {.importc, cdecl.}

# --- gtkbookmarklist.h ---
proc gtk_bookmark_list_new*(filename: cstring, attributes: cstring): GtkBookmarkList {.importc, cdecl.}
proc gtk_bookmark_list_set_attributes*(self: GtkBookmarkList, attributes: cstring) {.importc, cdecl.}
proc gtk_bookmark_list_set_io_priority*(self: GtkBookmarkList, io_priority: cint) {.importc, cdecl.}

# --- gtkboolfilter.h ---
proc gtk_bool_filter_set_expression*(self: GtkBoolFilter, expression: GtkExpression) {.importc, cdecl.}
proc gtk_bool_filter_set_invert*(self: GtkBoolFilter, invert: gboolean) {.importc, cdecl.}

# --- gtkborder.h ---
proc gtk_border_copy*(border: GtkBorder): GtkBorder {.importc, cdecl.}
proc gtk_border_get_type*(): GType {.importc, cdecl.}
proc gtk_border_new*(): GtkBorder {.importc, cdecl.}

# --- gtkbox.h ---
proc gtk_box_get_type*(): GType {.importc, cdecl.}

# --- gtkboxlayout.h ---
proc gtk_box_layout_set_baseline_child*(box_layout: GtkBoxLayout, child: cint) {.importc, cdecl.}  # 4.12
proc gtk_box_layout_set_baseline_position*(box_layout: GtkBoxLayout, position: cint) {.importc, cdecl.}
proc gtk_box_layout_set_homogeneous*(box_layout: GtkBoxLayout, homogeneous: gboolean) {.importc, cdecl.}
proc gtk_box_layout_set_spacing*(box_layout: GtkBoxLayout, spacing: guint) {.importc, cdecl.}

# --- gtkbuildable.h ---
proc gtk_buildable_get_type*(): GType {.importc, cdecl.}
proc gtk_buildable_parse_context_get_element_stack*(context: GtkBuildableParseContext): pointer {.importc, cdecl.}
proc gtk_buildable_parse_context_get_position*(context: GtkBuildableParseContext, line_number: ptr cint, char_number: ptr cint) {.importc, cdecl.}
proc gtk_buildable_parse_context_push*(context: GtkBuildableParseContext, parser: GtkBuildableParser, user_data: pointer) {.importc, cdecl.}

# --- gtkbuilder.h ---
proc gtk_builder_get_type*(): GType {.importc, cdecl.}

# --- gtkbuilderlistitemfactory.h ---
proc gtk_builder_list_item_factory_get_bytes*(self: GtkBuilderListItemFactory): GBytes {.importc, cdecl.}
proc gtk_builder_list_item_factory_get_resource*(self: GtkBuilderListItemFactory): cstring {.importc, cdecl.}
proc gtk_builder_list_item_factory_get_scope*(self: GtkBuilderListItemFactory): GtkBuilderScope {.importc, cdecl.}
proc gtk_builder_list_item_factory_get_type*(): GType {.importc, cdecl.}
proc gtk_builder_list_item_factory_new_from_bytes*(scope: GtkBuilderScope, bytes: GBytes): GtkListItemFactory {.importc, cdecl.}
proc gtk_builder_list_item_factory_new_from_resource*(scope: GtkBuilderScope, resource_path: cstring): GtkListItemFactory {.importc, cdecl.}

# --- gtkbuilderscope.h ---
proc gtk_builder_cscope_add_callback_symbol*(self: GtkBuilderCScope, callback_name: cstring, callback_symbol: pointer) {.importc, cdecl.}
proc gtk_builder_cscope_add_callback_symbols*(self: GtkBuilderCScope, first_callback_name: cstring, first_callback_symbol: pointer) {.importc, cdecl, varargs.}
proc gtk_builder_cscope_lookup_callback_symbol*(self: GtkBuilderCScope, callback_name: cstring): pointer {.importc, cdecl.}

# --- gtkbutton.h ---
proc gtk_button_get_type*(): GType {.importc, cdecl.}

# --- gtkcalendar.h ---
proc gtk_calendar_get_day_is_marked*(calendar: GtkCalendar, day: guint): gboolean {.importc, cdecl.}
proc gtk_calendar_get_type*(): GType {.importc, cdecl.}
proc gtk_calendar_set_date*(self: GtkCalendar, date: pointer) {.importc, cdecl.}  # 4.20
proc gtk_calendar_set_day*(self: GtkCalendar, day: cint) {.importc, cdecl.}  # 4.14
proc gtk_calendar_set_month*(self: GtkCalendar, month: cint) {.importc, cdecl.}  # 4.14
proc gtk_calendar_set_show_day_names*(self: GtkCalendar, value: gboolean) {.importc, cdecl.}
proc gtk_calendar_set_show_heading*(self: GtkCalendar, value: gboolean) {.importc, cdecl.}
proc gtk_calendar_set_show_week_numbers*(self: GtkCalendar, value: gboolean) {.importc, cdecl.}
proc gtk_calendar_set_year*(self: GtkCalendar, year: cint) {.importc, cdecl.}  # 4.14

# --- gtkcellarea.h ---
proc gtk_cell_area_get_type*(): GType {.importc, cdecl.}

# --- gtkcellareabox.h ---
proc gtk_cell_area_box_get_type*(): GType {.importc, cdecl.}

# --- gtkcellareacontext.h ---
proc gtk_cell_area_context_get_type*(): GType {.importc, cdecl.}

# --- gtkcelleditable.h ---
proc gtk_cell_editable_get_type*(): GType {.importc, cdecl.}

# --- gtkcelllayout.h ---
proc gtk_cell_layout_get_type*(): GType {.importc, cdecl.}

# --- gtkcellrenderer.h ---
proc gtk_cell_renderer_get_type*(): GType {.importc, cdecl.}

# --- gtkcellrendereraccel.h ---
proc gtk_cell_renderer_accel_get_type*(): GType {.importc, cdecl.}

# --- gtkcellrenderercombo.h ---
proc gtk_cell_renderer_combo_get_type*(): GType {.importc, cdecl.}

# --- gtkcellrendererpixbuf.h ---
proc gtk_cell_renderer_pixbuf_get_type*(): GType {.importc, cdecl.}

# --- gtkcellrendererprogress.h ---
proc gtk_cell_renderer_progress_get_type*(): GType {.importc, cdecl.}

# --- gtkcellrendererspin.h ---
proc gtk_cell_renderer_spin_get_type*(): GType {.importc, cdecl.}

# --- gtkcellrendererspinner.h ---
proc gtk_cell_renderer_spinner_get_type*(): GType {.importc, cdecl.}

# --- gtkcellrenderertext.h ---
proc gtk_cell_renderer_text_get_type*(): GType {.importc, cdecl.}

# --- gtkcellrenderertoggle.h ---
proc gtk_cell_renderer_toggle_get_type*(): GType {.importc, cdecl.}

# --- gtkcellview.h ---
proc gtk_cell_view_get_type*(): GType {.importc, cdecl.}

# --- gtkcenterbox.h ---
proc gtk_center_box_get_type*(): GType {.importc, cdecl.}
proc gtk_center_box_set_shrink_center_last*(self: GtkCenterBox, shrink_center_last: gboolean) {.importc, cdecl.}  # 4.12

# --- gtkcenterlayout.h ---
proc gtk_center_layout_set_baseline_position*(self: GtkCenterLayout, baseline_position: cint) {.importc, cdecl.}
proc gtk_center_layout_set_center_widget*(self: GtkCenterLayout, widget: GtkWidget) {.importc, cdecl.}
proc gtk_center_layout_set_end_widget*(self: GtkCenterLayout, widget: GtkWidget) {.importc, cdecl.}
proc gtk_center_layout_set_orientation*(self: GtkCenterLayout, orientation: cint) {.importc, cdecl.}
proc gtk_center_layout_set_shrink_center_last*(self: GtkCenterLayout, shrink_center_last: gboolean) {.importc, cdecl.}  # 4.12
proc gtk_center_layout_set_start_widget*(self: GtkCenterLayout, widget: GtkWidget) {.importc, cdecl.}

# --- gtkcheckbutton.h ---
proc gtk_check_button_get_type*(): GType {.importc, cdecl.}

# --- gtkcolorbutton.h ---
proc gtk_color_button_get_type*(): GType {.importc, cdecl.}

# --- gtkcolorchooser.h ---
proc gtk_color_chooser_get_type*(): GType {.importc, cdecl.}

# --- gtkcolorchooserdialog.h ---
proc gtk_color_chooser_dialog_get_type*(): GType {.importc, cdecl.}

# --- gtkcolorchooserwidget.h ---
proc gtk_color_chooser_widget_get_type*(): GType {.importc, cdecl.}

# --- gtkcolordialog.h ---
proc gtk_color_dialog_choose_rgba*(self: GtkColorDialog, parent: GtkWindow, initial_color: ptr GdkRGBA, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.10
proc gtk_color_dialog_choose_rgba_finish*(self: GtkColorDialog, result: pointer, error: ptr GError): ptr GdkRGBA {.importc, cdecl.}  # 4.10
proc gtk_color_dialog_new*(): GtkColorDialog {.importc, cdecl.}  # 4.10
proc gtk_color_dialog_set_modal*(self: GtkColorDialog, modal: gboolean) {.importc, cdecl.}  # 4.10
proc gtk_color_dialog_set_title*(self: GtkColorDialog, title: cstring) {.importc, cdecl.}  # 4.10
proc gtk_color_dialog_set_with_alpha*(self: GtkColorDialog, with_alpha: gboolean) {.importc, cdecl.}  # 4.10

# --- gtkcolordialogbutton.h ---
proc gtk_color_dialog_button_get_dialog*(self: GtkColorDialogButton): GtkColorDialog {.importc, cdecl.}  # 4.10
proc gtk_color_dialog_button_set_dialog*(self: GtkColorDialogButton, dialog: GtkColorDialog) {.importc, cdecl.}  # 4.10
proc gtk_color_dialog_button_set_rgba*(self: GtkColorDialogButton, color: ptr GdkRGBA) {.importc, cdecl.}  # 4.10

# --- gtkcolorutils.h ---
proc gtk_hsv_to_rgb*(h: cfloat, s: cfloat, v: cfloat, r: ptr cfloat, g: ptr cfloat, b: ptr cfloat) {.importc, cdecl.}
proc gtk_rgb_to_hsv*(r: cfloat, g: cfloat, b: cfloat, h: ptr cfloat, s: ptr cfloat, v: ptr cfloat) {.importc, cdecl.}

# --- gtkcolumnview.h ---
proc gtk_column_view_get_type*(): GType {.importc, cdecl.}
proc gtk_column_view_scroll_to*(self: GtkColumnView, pos: guint, column: GtkColumnViewColumn, flags: cuint, scroll: GtkScrollInfo) {.importc, cdecl.}  # 4.12
proc gtk_column_view_set_header_factory*(self: GtkColumnView, factory: GtkListItemFactory) {.importc, cdecl.}  # 4.12
proc gtk_column_view_set_row_factory*(self: GtkColumnView, factory: GtkListItemFactory) {.importc, cdecl.}  # 4.12
proc gtk_column_view_set_tab_behavior*(self: GtkColumnView, tab_behavior: cint) {.importc, cdecl.}  # 4.12
proc gtk_column_view_sort_by_column*(self: GtkColumnView, column: GtkColumnViewColumn, direction: cint) {.importc, cdecl.}

# --- gtkcolumnviewcell.h ---
proc gtk_column_view_cell_get_focusable*(self: GtkColumnViewCell): gboolean {.importc, cdecl.}  # 4.12
proc gtk_column_view_cell_get_position*(self: GtkColumnViewCell): guint {.importc, cdecl.}  # 4.12
proc gtk_column_view_cell_get_selected*(self: GtkColumnViewCell): gboolean {.importc, cdecl.}  # 4.12
proc gtk_column_view_cell_set_child*(self: GtkColumnViewCell, child: GtkWidget) {.importc, cdecl.}  # 4.12
proc gtk_column_view_cell_set_focusable*(self: GtkColumnViewCell, focusable: gboolean) {.importc, cdecl.}  # 4.12

# --- gtkcolumnviewcolumn.h ---
proc gtk_column_view_column_get_type*(): GType {.importc, cdecl.}
proc gtk_column_view_column_set_header_menu*(self: GtkColumnViewColumn, menu: GMenuModel) {.importc, cdecl.}
proc gtk_column_view_column_set_id*(self: GtkColumnViewColumn, id: cstring) {.importc, cdecl.}  # 4.10
proc gtk_column_view_column_set_sorter*(self: GtkColumnViewColumn, sorter: GtkSorter) {.importc, cdecl.}

# --- gtkcolumnviewrow.h ---
proc gtk_column_view_row_get_activatable*(self: GtkColumnViewRow): gboolean {.importc, cdecl.}  # 4.12
proc gtk_column_view_row_get_focusable*(self: GtkColumnViewRow): gboolean {.importc, cdecl.}  # 4.12
proc gtk_column_view_row_get_position*(self: GtkColumnViewRow): guint {.importc, cdecl.}  # 4.12
proc gtk_column_view_row_get_selectable*(self: GtkColumnViewRow): gboolean {.importc, cdecl.}  # 4.12
proc gtk_column_view_row_get_selected*(self: GtkColumnViewRow): gboolean {.importc, cdecl.}  # 4.12
proc gtk_column_view_row_set_accessible_description*(self: GtkColumnViewRow, description: cstring) {.importc, cdecl.}  # 4.12
proc gtk_column_view_row_set_accessible_label*(self: GtkColumnViewRow, label: cstring) {.importc, cdecl.}  # 4.12
proc gtk_column_view_row_set_activatable*(self: GtkColumnViewRow, activatable: gboolean) {.importc, cdecl.}  # 4.12
proc gtk_column_view_row_set_focusable*(self: GtkColumnViewRow, focusable: gboolean) {.importc, cdecl.}  # 4.12
proc gtk_column_view_row_set_selectable*(self: GtkColumnViewRow, selectable: gboolean) {.importc, cdecl.}  # 4.12

# --- gtkcolumnviewsorter.h ---
proc gtk_column_view_sorter_get_nth_sort_column*(self: GtkColumnViewSorter, position: guint, sort_order: ptr cint): GtkColumnViewColumn {.importc, cdecl.}  # 4.10

# --- gtkcombobox.h ---
proc gtk_combo_box_get_type*(): GType {.importc, cdecl.}

# --- gtkcomboboxtext.h ---
proc gtk_combo_box_text_get_type*(): GType {.importc, cdecl.}

# --- gtkconstraintlayout.h ---
proc gtk_constraint_layout_add_constraints_from_description*(layout: GtkConstraintLayout, lines: ptr cstring, n_lines: gsize, hspacing: cint, vspacing: cint, error: ptr GError, first_view: cstring): ptr GList {.importc, cdecl, varargs.}
proc gtk_constraint_layout_add_constraints_from_descriptionv*(layout: GtkConstraintLayout, lines: ptr cstring, n_lines: gsize, hspacing: cint, vspacing: cint, views: pointer, error: ptr GError): ptr GList {.importc, cdecl.}

# --- gtkcssprovider.h ---
proc gtk_css_provider_get_type*(): GType {.importc, cdecl.}
proc gtk_css_provider_load_from_bytes*(css_provider: GtkCssProvider, data: GBytes) {.importc, cdecl.}  # 4.12
proc gtk_css_provider_load_from_resource*(css_provider: GtkCssProvider, resource_path: cstring) {.importc, cdecl.}
proc gtk_css_provider_load_named*(provider: GtkCssProvider, name: cstring, variant: cstring) {.importc, cdecl.}

# --- gtkcsssection.h ---
proc gtk_css_section_get_bytes*(section: GtkCssSection): GBytes {.importc, cdecl.}  # 4.16
proc gtk_css_section_get_type*(): GType {.importc, cdecl.}
proc gtk_css_section_new*(file: GFile, start: GtkCssLocation, `end`: GtkCssLocation): GtkCssSection {.importc, cdecl.}
proc gtk_css_section_new_with_bytes*(file: GFile, bytes: GBytes, start: GtkCssLocation, `end`: GtkCssLocation): GtkCssSection {.importc, cdecl.}  # 4.16
proc gtk_css_section_print*(section: GtkCssSection, `string`: pointer) {.importc, cdecl.}

# --- gtkcustomlayout.h ---
proc gtk_custom_layout_new*(request_mode: pointer, measure: pointer, allocate: pointer): GtkLayoutManager {.importc, cdecl.}

# --- gtkcustompaperunixdialog.h ---
proc gtk_custom_paper_unix_dialog_get_type*(): GType {.importc, cdecl.}

# --- gtkdialog.h ---
proc gtk_dialog_get_type*(): GType {.importc, cdecl.}

# --- gtkdirectorylist.h ---
proc gtk_directory_list_new*(attributes: cstring, file: GFile): GtkDirectoryList {.importc, cdecl.}
proc gtk_directory_list_set_attributes*(self: GtkDirectoryList, attributes: cstring) {.importc, cdecl.}
proc gtk_directory_list_set_file*(self: GtkDirectoryList, file: GFile) {.importc, cdecl.}
proc gtk_directory_list_set_io_priority*(self: GtkDirectoryList, io_priority: cint) {.importc, cdecl.}
proc gtk_directory_list_set_monitored*(self: GtkDirectoryList, monitored: gboolean) {.importc, cdecl.}

# --- gtkdragicon.h ---
proc gtk_drag_icon_set_child*(self: GtkDragIcon, child: GtkWidget) {.importc, cdecl.}
proc gtk_drag_icon_set_from_paintable*(drag: GdkDrag, paintable: GdkPaintable, hot_x: cint, hot_y: cint) {.importc, cdecl.}

# --- gtkdragsource.h ---
proc gtk_drag_check_threshold*(widget: GtkWidget, start_x: cint, start_y: cint, current_x: cint, current_y: cint): gboolean {.importc, cdecl.}
proc gtk_drag_source_get_type*(): GType {.importc, cdecl.}

# --- gtkdrawingarea.h ---
proc gtk_drawing_area_get_type*(): GType {.importc, cdecl.}

# --- gtkdropcontrollermotion.h ---
proc gtk_drop_controller_motion_get_type*(): GType {.importc, cdecl.}

# --- gtkdropdown.h ---
proc gtk_drop_down_set_header_factory*(self: GtkDropDown, factory: GtkListItemFactory) {.importc, cdecl.}  # 4.12
proc gtk_drop_down_set_search_match_mode*(self: GtkDropDown, search_match_mode: cint) {.importc, cdecl.}  # 4.12

# --- gtkdroptarget.h ---
proc gtk_drop_target_get_type*(): GType {.importc, cdecl.}

# --- gtkdroptargetasync.h ---
proc gtk_drop_target_async_get_type*(): GType {.importc, cdecl.}
proc gtk_drop_target_async_new*(formats: GdkContentFormats, actions: cint): GtkDropTargetAsync {.importc, cdecl.}
proc gtk_drop_target_async_reject_drop*(self: GtkDropTargetAsync, drop: GdkDrop) {.importc, cdecl.}
proc gtk_drop_target_async_set_actions*(self: GtkDropTargetAsync, actions: cint) {.importc, cdecl.}
proc gtk_drop_target_async_set_formats*(self: GtkDropTargetAsync, formats: GdkContentFormats) {.importc, cdecl.}

# --- gtkeditable.h ---
proc gtk_editable_delegate_get_accessible_platform_state*(editable: GtkEditable, state: cint): gboolean {.importc, cdecl.}  # 4.10
proc gtk_editable_delegate_get_property*(`object`: GObject, prop_id: guint, value: GValue, pspec: pointer): gboolean {.importc, cdecl.}
proc gtk_editable_delegate_set_property*(`object`: GObject, prop_id: guint, value: GValue, pspec: pointer): gboolean {.importc, cdecl.}
proc gtk_editable_get_complete_text*(editable: GtkEditable): cstring {.importc, cdecl.}  # 4.24
proc gtk_editable_get_delegate*(editable: GtkEditable): GtkEditable {.importc, cdecl.}
proc gtk_editable_get_input_interceptor*(editable: GtkEditable): GtkWidget {.importc, cdecl.}  # 4.24
proc gtk_editable_get_type*(): GType {.importc, cdecl.}
proc gtk_editable_install_properties*(object_class: pointer, first_prop: guint): guint {.importc, cdecl.}
proc gtk_editable_set_input_interceptor*(editable: GtkEditable, interceptor: GtkWidget) {.importc, cdecl.}  # 4.24

# --- gtkemojichooser.h ---
proc gtk_emoji_chooser_get_type*(): GType {.importc, cdecl.}
proc gtk_emoji_chooser_new*(): GtkWidget {.importc, cdecl.}

# --- gtkentry.h ---
proc gtk_entry_get_icon_area*(entry: GtkEntry, icon_pos: cint, icon_area: ptr GdkRectangle) {.importc, cdecl.}
proc gtk_entry_get_menu_entry_icon_text*(entry: GtkEntry, icon_pos: cint): cstring {.importc, cdecl.}  # 4.20
proc gtk_entry_get_type*(): GType {.importc, cdecl.}
proc gtk_entry_set_icon_drag_source*(entry: GtkEntry, icon_pos: cint, provider: GdkContentProvider, actions: cint) {.importc, cdecl.}
proc gtk_entry_set_menu_entry_icon_text*(entry: GtkEntry, icon_pos: cint, text: cstring) {.importc, cdecl.}  # 4.20
proc gtk_entry_set_overwrite_mode*(entry: GtkEntry, overwrite: gboolean) {.importc, cdecl.}

# --- gtkentrybuffer.h ---
proc gtk_entry_buffer_get_type*(): GType {.importc, cdecl.}

# --- gtkentrycompletion.h ---
proc gtk_entry_completion_get_type*(): GType {.importc, cdecl.}

# --- gtkenumlist.h ---
proc gtk_enum_list_find*(self: GtkEnumList, value: cint): cuint {.importc, cdecl.}  # 4.24
proc gtk_enum_list_get_enum_type*(self: GtkEnumList): GType {.importc, cdecl.}  # 4.24
proc gtk_enum_list_item_get_name*(self: GtkEnumListItem): cstring {.importc, cdecl.}  # 4.24
proc gtk_enum_list_item_get_nick*(self: GtkEnumListItem): cstring {.importc, cdecl.}  # 4.24
proc gtk_enum_list_item_get_value*(self: GtkEnumListItem): cint {.importc, cdecl.}  # 4.24
proc gtk_enum_list_new*(enum_type: GType): GtkEnumList {.importc, cdecl.}  # 4.24

# --- gtkenums.h ---

# --- gtkeventcontroller.h ---
proc gtk_event_controller_get_type*(): GType {.importc, cdecl.}
proc gtk_event_controller_set_static_name*(controller: GtkEventController, name: cstring) {.importc, cdecl.}  # 4.8

# --- gtkeventcontrollerfocus.h ---
proc gtk_event_controller_focus_get_type*(): GType {.importc, cdecl.}

# --- gtkeventcontrollerkey.h ---
proc gtk_event_controller_key_get_type*(): GType {.importc, cdecl.}

# --- gtkeventcontrollerlegacy.h ---
proc gtk_event_controller_legacy_get_type*(): GType {.importc, cdecl.}
proc gtk_event_controller_legacy_new*(): GtkEventController {.importc, cdecl.}

# --- gtkeventcontrollermotion.h ---
proc gtk_event_controller_motion_get_type*(): GType {.importc, cdecl.}

# --- gtkeventcontrollerscroll.h ---
proc gtk_event_controller_scroll_get_type*(): GType {.importc, cdecl.}

# --- gtkexpander.h ---
proc gtk_expander_get_label_widget*(expander: GtkExpander): GtkWidget {.importc, cdecl.}
proc gtk_expander_get_type*(): GType {.importc, cdecl.}
proc gtk_expander_set_label_widget*(expander: GtkExpander, label_widget: GtkWidget) {.importc, cdecl.}
proc gtk_expander_set_resize_toplevel*(expander: GtkExpander, resize_toplevel: gboolean) {.importc, cdecl.}
proc gtk_expander_set_use_markup*(expander: GtkExpander, use_markup: gboolean) {.importc, cdecl.}
proc gtk_expander_set_use_underline*(expander: GtkExpander, use_underline: gboolean) {.importc, cdecl.}

# --- gtkexpression.h ---
proc gtk_cclosure_expression_get_type*(): GType {.importc, cdecl.}
proc gtk_cclosure_expression_new*(value_type: GType, marshal: pointer, n_params: guint, params: ptr GtkExpression, callback_func: pointer, user_data: pointer, user_destroy: pointer): GtkExpression {.importc, cdecl.}
proc gtk_closure_expression_get_type*(): GType {.importc, cdecl.}
proc gtk_constant_expression_get_type*(): GType {.importc, cdecl.}
proc gtk_expression_get_type*(): GType {.importc, cdecl.}
proc gtk_expression_watch_evaluate*(watch: GtkExpressionWatch, value: GValue): gboolean {.importc, cdecl.}
proc gtk_expression_watch_get_type*(): GType {.importc, cdecl.}  # 4.2
proc gtk_object_expression_get_type*(): GType {.importc, cdecl.}
proc gtk_param_expression_get_type*(): GType {.importc, cdecl.}
proc gtk_param_spec_expression*(name: cstring, nick: cstring, blurb: cstring, flags: cuint): pointer {.importc, cdecl.}
proc gtk_property_expression_get_type*(): GType {.importc, cdecl.}
proc gtk_property_expression_new_for_pspec*(expression: GtkExpression, pspec: pointer): GtkExpression {.importc, cdecl.}
proc gtk_try_expression_get_type*(): GType {.importc, cdecl.}  # 4.22
proc gtk_try_expression_new*(n_expressions: guint, expressions: ptr GtkExpression): GtkExpression {.importc, cdecl.}  # 4.22
proc gtk_value_set_expression*(value: GValue, expression: GtkExpression) {.importc, cdecl.}
proc gtk_value_take_expression*(value: GValue, expression: GtkExpression) {.importc, cdecl.}

# --- gtkfilechooser.h ---
proc gtk_file_chooser_get_type*(): GType {.importc, cdecl.}

# --- gtkfilechooserdialog.h ---
proc gtk_file_chooser_dialog_get_type*(): GType {.importc, cdecl.}

# --- gtkfilechooserwidget.h ---
proc gtk_file_chooser_widget_get_type*(): GType {.importc, cdecl.}

# --- gtkfiledialog.h ---
proc gtk_file_dialog_open*(self: GtkFileDialog, parent: GtkWindow, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_open_finish*(self: GtkFileDialog, result: pointer, error: ptr GError): GFile {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_open_multiple*(self: GtkFileDialog, parent: GtkWindow, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_open_multiple_finish*(self: GtkFileDialog, result: pointer, error: ptr GError): GListModel {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_open_multiple_text_files*(self: GtkFileDialog, parent: GtkWindow, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.18
proc gtk_file_dialog_open_multiple_text_files_finish*(self: GtkFileDialog, result: pointer, encoding: ptr cstring, error: ptr GError): GListModel {.importc, cdecl.}  # 4.18
proc gtk_file_dialog_open_text_file*(self: GtkFileDialog, parent: GtkWindow, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.18
proc gtk_file_dialog_open_text_file_finish*(self: GtkFileDialog, result: pointer, encoding: ptr cstring, error: ptr GError): GFile {.importc, cdecl.}  # 4.18
proc gtk_file_dialog_save*(self: GtkFileDialog, parent: GtkWindow, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_save_finish*(self: GtkFileDialog, result: pointer, error: ptr GError): GFile {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_save_text_file*(self: GtkFileDialog, parent: GtkWindow, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.18
proc gtk_file_dialog_save_text_file_finish*(self: GtkFileDialog, result: pointer, encoding: ptr cstring, line_ending: ptr cstring, error: ptr GError): GFile {.importc, cdecl.}  # 4.18
proc gtk_file_dialog_select_folder*(self: GtkFileDialog, parent: GtkWindow, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_select_folder_finish*(self: GtkFileDialog, result: pointer, error: ptr GError): GFile {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_select_multiple_folders*(self: GtkFileDialog, parent: GtkWindow, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_select_multiple_folders_finish*(self: GtkFileDialog, result: pointer, error: ptr GError): GListModel {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_set_accept_label*(self: GtkFileDialog, accept_label: cstring) {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_set_default_filter*(self: GtkFileDialog, filter: GtkFileFilter) {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_set_filters*(self: GtkFileDialog, filters: GListModel) {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_set_initial_file*(self: GtkFileDialog, file: GFile) {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_set_initial_folder*(self: GtkFileDialog, folder: GFile) {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_set_initial_name*(self: GtkFileDialog, name: cstring) {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_set_modal*(self: GtkFileDialog, modal: gboolean) {.importc, cdecl.}  # 4.10
proc gtk_file_dialog_set_title*(self: GtkFileDialog, title: cstring) {.importc, cdecl.}  # 4.10

# --- gtkfilefilter.h ---
proc gtk_file_filter_add_mime_type*(filter: GtkFileFilter, mime_type: cstring) {.importc, cdecl.}
proc gtk_file_filter_add_mime_types*(filter: GtkFileFilter, mime_types: ptr cstring) {.importc, cdecl.}  # 4.22
proc gtk_file_filter_add_pattern*(filter: GtkFileFilter, pattern: cstring) {.importc, cdecl.}
proc gtk_file_filter_add_suffix*(filter: GtkFileFilter, suffix: cstring) {.importc, cdecl.}  # 4.4
proc gtk_file_filter_get_type*(): GType {.importc, cdecl.}
proc gtk_file_filter_set_name*(filter: GtkFileFilter, name: cstring) {.importc, cdecl.}

# --- gtkfilelauncher.h ---
proc gtk_file_launcher_launch*(self: GtkFileLauncher, parent: GtkWindow, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.10
proc gtk_file_launcher_launch_finish*(self: GtkFileLauncher, result: pointer, error: ptr GError): gboolean {.importc, cdecl.}  # 4.10
proc gtk_file_launcher_open_containing_folder*(self: GtkFileLauncher, parent: GtkWindow, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.10
proc gtk_file_launcher_open_containing_folder_finish*(self: GtkFileLauncher, result: pointer, error: ptr GError): gboolean {.importc, cdecl.}  # 4.10
proc gtk_file_launcher_set_always_ask*(self: GtkFileLauncher, always_ask: gboolean) {.importc, cdecl.}  # 4.12
proc gtk_file_launcher_set_file*(self: GtkFileLauncher, file: GFile) {.importc, cdecl.}  # 4.10
proc gtk_file_launcher_set_writable*(self: GtkFileLauncher, writable: gboolean) {.importc, cdecl.}  # 4.14

# --- gtkfilter.h ---
proc gtk_filter_match*(self: GtkFilter, item: pointer): gboolean {.importc, cdecl.}

# --- gtkfilterlistmodel.h ---
proc gtk_filter_list_model_get_watch_items*(self: GtkFilterListModel): gboolean {.importc, cdecl.}  # 4.20
proc gtk_filter_list_model_set_watch_items*(self: GtkFilterListModel, watch_items: gboolean) {.importc, cdecl.}  # 4.20

# --- gtkfixed.h ---
proc gtk_fixed_get_child_position*(fixed: GtkFixed, widget: GtkWidget, x: ptr cdouble, y: ptr cdouble) {.importc, cdecl.}
proc gtk_fixed_get_child_transform*(fixed: GtkFixed, widget: GtkWidget): GskTransform {.importc, cdecl.}
proc gtk_fixed_get_type*(): GType {.importc, cdecl.}
proc gtk_fixed_set_child_transform*(fixed: GtkFixed, widget: GtkWidget, transform: GskTransform) {.importc, cdecl.}

# --- gtkfixedlayout.h ---
proc gtk_fixed_layout_child_set_transform*(child: GtkFixedLayoutChild, transform: GskTransform) {.importc, cdecl.}

# --- gtkflattenlistmodel.h ---
proc gtk_flatten_list_model_get_model_for_item*(self: GtkFlattenListModel, position: guint): GListModel {.importc, cdecl.}
proc gtk_flatten_list_model_set_model*(self: GtkFlattenListModel, model: GListModel) {.importc, cdecl.}

# --- gtkflowbox.h ---
proc gtk_flow_box_bind_model*(box: GtkFlowBox, model: GListModel, create_widget_func: pointer, user_data: pointer, user_data_free_func: pointer) {.importc, cdecl.}
proc gtk_flow_box_child_get_type*(): GType {.importc, cdecl.}
proc gtk_flow_box_get_child_at_index*(box: GtkFlowBox, idx: cint): GtkFlowBoxChild {.importc, cdecl.}
proc gtk_flow_box_get_child_at_pos*(box: GtkFlowBox, x: cint, y: cint): GtkFlowBoxChild {.importc, cdecl.}
proc gtk_flow_box_get_selected_children*(box: GtkFlowBox): ptr GList {.importc, cdecl.}
proc gtk_flow_box_get_type*(): GType {.importc, cdecl.}
proc gtk_flow_box_select_child*(box: GtkFlowBox, child: GtkFlowBoxChild) {.importc, cdecl.}
proc gtk_flow_box_selected_foreach*(box: GtkFlowBox, `func`: pointer, data: pointer) {.importc, cdecl.}
proc gtk_flow_box_set_activate_on_single_click*(box: GtkFlowBox, single: gboolean) {.importc, cdecl.}
proc gtk_flow_box_set_filter_func*(box: GtkFlowBox, filter_func: pointer, user_data: pointer, destroy: pointer) {.importc, cdecl.}
proc gtk_flow_box_set_hadjustment*(box: GtkFlowBox, adjustment: GtkAdjustment) {.importc, cdecl.}
proc gtk_flow_box_set_sort_func*(box: GtkFlowBox, sort_func: pointer, user_data: pointer, destroy: pointer) {.importc, cdecl.}
proc gtk_flow_box_set_vadjustment*(box: GtkFlowBox, adjustment: GtkAdjustment) {.importc, cdecl.}
proc gtk_flow_box_unselect_child*(box: GtkFlowBox, child: GtkFlowBoxChild) {.importc, cdecl.}

# --- gtkfontbutton.h ---
proc gtk_font_button_get_type*(): GType {.importc, cdecl.}

# --- gtkfontchooser.h ---
proc gtk_font_chooser_get_type*(): GType {.importc, cdecl.}

# --- gtkfontchooserdialog.h ---
proc gtk_font_chooser_dialog_get_type*(): GType {.importc, cdecl.}

# --- gtkfontchooserwidget.h ---
proc gtk_font_chooser_widget_get_type*(): GType {.importc, cdecl.}

# --- gtkfontdialog.h ---
proc gtk_font_dialog_choose_face*(self: GtkFontDialog, parent: GtkWindow, initial_value: pointer, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_choose_face_finish*(self: GtkFontDialog, result: pointer, error: ptr GError): pointer {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_choose_family*(self: GtkFontDialog, parent: GtkWindow, initial_value: pointer, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_choose_family_finish*(self: GtkFontDialog, result: pointer, error: ptr GError): pointer {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_choose_font*(self: GtkFontDialog, parent: GtkWindow, initial_value: pointer, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_choose_font_and_features*(self: GtkFontDialog, parent: GtkWindow, initial_value: pointer, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_choose_font_and_features_finish*(self: GtkFontDialog, result: pointer, font_desc: ptr pointer, font_features: ptr cstring, language: ptr pointer, error: ptr GError): gboolean {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_choose_font_finish*(self: GtkFontDialog, result: pointer, error: ptr GError): pointer {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_set_filter*(self: GtkFontDialog, filter: GtkFilter) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_set_font_map*(self: GtkFontDialog, fontmap: pointer) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_set_language*(self: GtkFontDialog, language: pointer) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_set_modal*(self: GtkFontDialog, modal: gboolean) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_set_title*(self: GtkFontDialog, title: cstring) {.importc, cdecl.}  # 4.10

# --- gtkfontdialogbutton.h ---
proc gtk_font_dialog_button_set_dialog*(self: GtkFontDialogButton, dialog: GtkFontDialog) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_button_set_font_desc*(self: GtkFontDialogButton, font_desc: pointer) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_button_set_font_features*(self: GtkFontDialogButton, font_features: cstring) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_button_set_language*(self: GtkFontDialogButton, language: pointer) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_button_set_level*(self: GtkFontDialogButton, level: cint) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_button_set_use_font*(self: GtkFontDialogButton, use_font: gboolean) {.importc, cdecl.}  # 4.10
proc gtk_font_dialog_button_set_use_size*(self: GtkFontDialogButton, use_size: gboolean) {.importc, cdecl.}  # 4.10

# --- gtkframe.h ---
proc gtk_frame_get_type*(): GType {.importc, cdecl.}

# --- gtkgesture.h ---
proc gtk_gesture_get_type*(): GType {.importc, cdecl.}
proc gtk_gesture_handles_sequence*(gesture: GtkGesture, sequence: GdkEventSequence): gboolean {.importc, cdecl.}

# --- gtkgestureclick.h ---
proc gtk_gesture_click_get_type*(): GType {.importc, cdecl.}

# --- gtkgesturedrag.h ---
proc gtk_gesture_drag_get_type*(): GType {.importc, cdecl.}

# --- gtkgesturelongpress.h ---
proc gtk_gesture_long_press_get_type*(): GType {.importc, cdecl.}

# --- gtkgesturepan.h ---
proc gtk_gesture_pan_get_type*(): GType {.importc, cdecl.}
proc gtk_gesture_pan_set_orientation*(gesture: GtkGesturePan, orientation: cint) {.importc, cdecl.}

# --- gtkgesturerotate.h ---
proc gtk_gesture_rotate_get_type*(): GType {.importc, cdecl.}

# --- gtkgesturesingle.h ---
proc gtk_gesture_single_get_type*(): GType {.importc, cdecl.}

# --- gtkgesturestylus.h ---
proc gtk_gesture_stylus_get_axes*(gesture: GtkGestureStylus, axes: ptr cint, values: ptr ptr cdouble): gboolean {.importc, cdecl.}
proc gtk_gesture_stylus_get_axis*(gesture: GtkGestureStylus, axis: cint, value: ptr cdouble): gboolean {.importc, cdecl.}
proc gtk_gesture_stylus_get_backlog*(gesture: GtkGestureStylus, backlog: ptr GdkTimeCoord, n_elems: ptr guint): gboolean {.importc, cdecl.}
proc gtk_gesture_stylus_get_type*(): GType {.importc, cdecl.}
proc gtk_gesture_stylus_set_stylus_only*(gesture: GtkGestureStylus, stylus_only: gboolean) {.importc, cdecl.}  # 4.10

# --- gtkgestureswipe.h ---
proc gtk_gesture_swipe_get_type*(): GType {.importc, cdecl.}

# --- gtkgesturezoom.h ---
proc gtk_gesture_zoom_get_type*(): GType {.importc, cdecl.}

# --- gtkglarea.h ---
proc gtk_gl_area_get_type*(): GType {.importc, cdecl.}
proc gtk_gl_area_set_allowed_apis*(area: GtkGLArea, apis: cint) {.importc, cdecl.}  # 4.12
proc gtk_gl_area_set_auto_render*(area: GtkGLArea, auto_render: gboolean) {.importc, cdecl.}
proc gtk_gl_area_set_error*(area: GtkGLArea, error: GError) {.importc, cdecl.}

# --- gtkgraphicsoffload.h ---
proc gtk_graphics_offload_get_black_background*(self: GtkGraphicsOffload): gboolean {.importc, cdecl.}  # 4.16
proc gtk_graphics_offload_set_black_background*(self: GtkGraphicsOffload, value: gboolean) {.importc, cdecl.}  # 4.16
proc gtk_graphics_offload_set_child*(self: GtkGraphicsOffload, child: GtkWidget) {.importc, cdecl.}  # 4.14
proc gtk_graphics_offload_set_enabled*(self: GtkGraphicsOffload, enabled: cint) {.importc, cdecl.}  # 4.14

# --- gtkgrid.h ---
proc gtk_grid_get_type*(): GType {.importc, cdecl.}

# --- gtkgridlayout.h ---
proc gtk_grid_layout_child_set_column*(child: GtkGridLayoutChild, column: cint) {.importc, cdecl.}
proc gtk_grid_layout_child_set_column_span*(child: GtkGridLayoutChild, span: cint) {.importc, cdecl.}
proc gtk_grid_layout_child_set_row*(child: GtkGridLayoutChild, row: cint) {.importc, cdecl.}
proc gtk_grid_layout_child_set_row_span*(child: GtkGridLayoutChild, span: cint) {.importc, cdecl.}
proc gtk_grid_layout_get_row_baseline_position*(grid: GtkGridLayout, row: cint): cint {.importc, cdecl.}
proc gtk_grid_layout_set_baseline_row*(grid: GtkGridLayout, row: cint) {.importc, cdecl.}
proc gtk_grid_layout_set_column_homogeneous*(grid: GtkGridLayout, homogeneous: gboolean) {.importc, cdecl.}
proc gtk_grid_layout_set_column_spacing*(grid: GtkGridLayout, spacing: guint) {.importc, cdecl.}
proc gtk_grid_layout_set_row_baseline_position*(grid: GtkGridLayout, row: cint, pos: cint) {.importc, cdecl.}
proc gtk_grid_layout_set_row_homogeneous*(grid: GtkGridLayout, homogeneous: gboolean) {.importc, cdecl.}
proc gtk_grid_layout_set_row_spacing*(grid: GtkGridLayout, spacing: guint) {.importc, cdecl.}

# --- gtkgridview.h ---
proc gtk_grid_view_get_header_factory*(self: GtkGridView): GtkListItemFactory {.importc, cdecl.}  # 4.26
proc gtk_grid_view_get_type*(): GType {.importc, cdecl.}
proc gtk_grid_view_scroll_to*(self: GtkGridView, pos: guint, flags: cuint, scroll: GtkScrollInfo) {.importc, cdecl.}  # 4.12
proc gtk_grid_view_set_header_factory*(self: GtkGridView, factory: GtkListItemFactory) {.importc, cdecl.}  # 4.26
proc gtk_grid_view_set_tab_behavior*(self: GtkGridView, tab_behavior: cint) {.importc, cdecl.}  # 4.12

# --- gtkheaderbar.h ---
proc gtk_header_bar_get_type*(): GType {.importc, cdecl.}
proc gtk_header_bar_get_use_native_controls*(bar: GtkHeaderBar): gboolean {.importc, cdecl.}  # 4.18
proc gtk_header_bar_set_use_native_controls*(bar: GtkHeaderBar, setting: gboolean) {.importc, cdecl.}  # 4.18

# --- gtkiconpaintable.h ---
proc gtk_icon_paintable_new_for_file*(file: GFile, size: cint, scale: cint): GtkIconPaintable {.importc, cdecl.}

# --- gtkicontheme.h ---
proc gtk_icon_theme_add_resource_path*(self: GtkIconTheme, path: cstring) {.importc, cdecl.}
proc gtk_icon_theme_add_search_path*(self: GtkIconTheme, path: cstring) {.importc, cdecl.}
proc gtk_icon_theme_get_for_display*(display: GdkDisplay): GtkIconTheme {.importc, cdecl.}
proc gtk_icon_theme_get_icon_sizes*(self: GtkIconTheme, icon_name: cstring): ptr cint {.importc, cdecl.}
proc gtk_icon_theme_get_type*(): GType {.importc, cdecl.}
proc gtk_icon_theme_has_gicon*(self: GtkIconTheme, gicon: GIcon): gboolean {.importc, cdecl.}  # 4.2
proc gtk_icon_theme_has_icon*(self: GtkIconTheme, icon_name: cstring): gboolean {.importc, cdecl.}
proc gtk_icon_theme_lookup_by_gicon*(self: GtkIconTheme, icon: GIcon, size: cint, scale: cint, direction: cint, flags: cuint): GtkIconPaintable {.importc, cdecl.}
proc gtk_icon_theme_lookup_icon*(self: GtkIconTheme, icon_name: cstring, fallbacks: ptr cstring, size: cint, scale: cint, direction: cint, flags: cuint): GtkIconPaintable {.importc, cdecl.}
proc gtk_icon_theme_new*(): GtkIconTheme {.importc, cdecl.}
proc gtk_icon_theme_set_resource_path*(self: GtkIconTheme, path: ptr cstring) {.importc, cdecl.}
proc gtk_icon_theme_set_search_path*(self: GtkIconTheme, path: ptr cstring) {.importc, cdecl.}
proc gtk_icon_theme_set_theme_name*(self: GtkIconTheme, theme_name: cstring) {.importc, cdecl.}

# --- gtkiconview.h ---
proc gtk_icon_view_get_type*(): GType {.importc, cdecl.}

# --- gtkimage.h ---
proc gtk_image_get_icon_name*(image: GtkImage): cstring {.importc, cdecl.}
proc gtk_image_get_type*(): GType {.importc, cdecl.}
proc gtk_image_set_from_gicon*(image: GtkImage, icon: GIcon) {.importc, cdecl.}
proc gtk_image_set_from_resource*(image: GtkImage, resource_path: cstring) {.importc, cdecl.}
proc gtk_image_set_icon_size*(image: GtkImage, icon_size: cint) {.importc, cdecl.}

# --- gtkimcontext.h ---
proc gtk_im_context_activate_osk*(context: GtkIMContext, event: GdkEvent): gboolean {.importc, cdecl.}  # 4.14
proc gtk_im_context_delete_surrounding*(context: GtkIMContext, offset: cint, n_chars: cint): gboolean {.importc, cdecl.}
proc gtk_im_context_filter_key*(context: GtkIMContext, press: gboolean, surface: GdkSurface, device: GdkDevice, time: uint32, keycode: guint, state: cint, group: cint): gboolean {.importc, cdecl.}
proc gtk_im_context_filter_keypress*(context: GtkIMContext, event: GdkEvent): gboolean {.importc, cdecl.}
proc gtk_im_context_get_client_widget*(context: GtkIMContext): GtkWidget {.importc, cdecl.}  # 4.24
proc gtk_im_context_get_preedit_string*(context: GtkIMContext, str: ptr cstring, attrs: ptr PangoAttrList, cursor_pos: ptr cint) {.importc, cdecl.}
proc gtk_im_context_get_surrounding_with_selection*(context: GtkIMContext, text: ptr cstring, cursor_index: ptr cint, anchor_index: ptr cint): gboolean {.importc, cdecl.}  # 4.2
proc gtk_im_context_get_type*(): GType {.importc, cdecl.}
proc gtk_im_context_set_client_widget*(context: GtkIMContext, widget: GtkWidget) {.importc, cdecl.}
proc gtk_im_context_set_cursor_location*(context: GtkIMContext, area: ptr GdkRectangle) {.importc, cdecl.}
proc gtk_im_context_set_surrounding_with_selection*(context: GtkIMContext, text: cstring, len: cint, cursor_index: cint, anchor_index: cint) {.importc, cdecl.}  # 4.2
proc gtk_im_context_set_use_preedit*(context: GtkIMContext, use_preedit: gboolean) {.importc, cdecl.}

# --- gtkimcontextsimple.h ---
proc gtk_im_context_simple_add_compose_file*(context_simple: GtkIMContextSimple, compose_file: cstring) {.importc, cdecl.}
proc gtk_im_context_simple_get_type*(): GType {.importc, cdecl.}
proc gtk_im_context_simple_new*(): GtkIMContext {.importc, cdecl.}

# --- gtkimmulticontext.h ---
proc gtk_im_multicontext_get_type*(): GType {.importc, cdecl.}
proc gtk_im_multicontext_new*(): GtkIMContext {.importc, cdecl.}
proc gtk_im_multicontext_set_context_id*(context: GtkIMMulticontext, context_id: cstring) {.importc, cdecl.}

# --- gtkinfobar.h ---
proc gtk_info_bar_get_type*(): GType {.importc, cdecl.}

# --- gtkinit.h ---

# --- gtklabel.h ---
proc gtk_label_get_type*(): GType {.importc, cdecl.}
proc gtk_label_set_label*(self: GtkLabel, str: cstring) {.importc, cdecl.}
proc gtk_label_set_text_with_mnemonic*(self: GtkLabel, str: cstring) {.importc, cdecl.}

# --- gtklayoutmanager.h ---
proc gtk_layout_manager_allocate*(manager: GtkLayoutManager, widget: GtkWidget, width: cint, height: cint, baseline: cint) {.importc, cdecl.}
proc gtk_layout_manager_get_layout_child*(manager: GtkLayoutManager, child: GtkWidget): GtkLayoutChild {.importc, cdecl.}
proc gtk_layout_manager_measure*(manager: GtkLayoutManager, widget: GtkWidget, orientation: cint, for_size: cint, minimum: ptr cint, natural: ptr cint, minimum_baseline: ptr cint, natural_baseline: ptr cint) {.importc, cdecl.}

# --- gtklevelbar.h ---
proc gtk_level_bar_add_offset_value*(self: GtkLevelBar, name: cstring, value: cdouble) {.importc, cdecl.}
proc gtk_level_bar_get_offset_value*(self: GtkLevelBar, name: cstring, value: ptr cdouble): gboolean {.importc, cdecl.}
proc gtk_level_bar_get_type*(): GType {.importc, cdecl.}
proc gtk_level_bar_remove_offset_value*(self: GtkLevelBar, name: cstring) {.importc, cdecl.}
proc gtk_level_bar_set_inverted*(self: GtkLevelBar, inverted: gboolean) {.importc, cdecl.}
proc gtk_level_bar_set_mode*(self: GtkLevelBar, mode: cint) {.importc, cdecl.}

# --- gtklinkbutton.h ---
proc gtk_link_button_get_type*(): GType {.importc, cdecl.}

# --- gtklistbase.h ---
proc gtk_list_base_get_type*(): GType {.importc, cdecl.}

# --- gtklistbox.h ---
proc gtk_list_box_bind_model*(box: GtkListBox, model: GListModel, create_widget_func: pointer, user_data: pointer, user_data_free_func: pointer) {.importc, cdecl.}
proc gtk_list_box_drag_highlight_row*(box: GtkListBox, row: GtkListBoxRow) {.importc, cdecl.}
proc gtk_list_box_get_adjustment*(box: GtkListBox): GtkAdjustment {.importc, cdecl.}
proc gtk_list_box_get_row_at_index*(box: GtkListBox, index: cint): GtkListBoxRow {.importc, cdecl.}
proc gtk_list_box_get_row_at_y*(box: GtkListBox, y: cint): GtkListBoxRow {.importc, cdecl.}
proc gtk_list_box_get_selected_rows*(box: GtkListBox): ptr GList {.importc, cdecl.}
proc gtk_list_box_get_tab_behavior*(box: GtkListBox): cint {.importc, cdecl.}  # 4.18
proc gtk_list_box_get_type*(): GType {.importc, cdecl.}
proc gtk_list_box_row_get_type*(): GType {.importc, cdecl.}
proc gtk_list_box_row_set_activatable*(row: GtkListBoxRow, activatable: gboolean) {.importc, cdecl.}
proc gtk_list_box_row_set_header*(row: GtkListBoxRow, header: GtkWidget) {.importc, cdecl.}
proc gtk_list_box_row_set_selectable*(row: GtkListBoxRow, selectable: gboolean) {.importc, cdecl.}
proc gtk_list_box_selected_foreach*(box: GtkListBox, `func`: pointer, data: pointer) {.importc, cdecl.}
proc gtk_list_box_set_activate_on_single_click*(box: GtkListBox, single: gboolean) {.importc, cdecl.}
proc gtk_list_box_set_adjustment*(box: GtkListBox, adjustment: GtkAdjustment) {.importc, cdecl.}
proc gtk_list_box_set_filter_func*(box: GtkListBox, filter_func: pointer, user_data: pointer, destroy: pointer) {.importc, cdecl.}
proc gtk_list_box_set_header_func*(box: GtkListBox, update_header: pointer, user_data: pointer, destroy: pointer) {.importc, cdecl.}
proc gtk_list_box_set_placeholder*(box: GtkListBox, placeholder: GtkWidget) {.importc, cdecl.}
proc gtk_list_box_set_show_separators*(box: GtkListBox, show_separators: gboolean) {.importc, cdecl.}
proc gtk_list_box_set_sort_func*(box: GtkListBox, sort_func: pointer, user_data: pointer, destroy: pointer) {.importc, cdecl.}
proc gtk_list_box_set_tab_behavior*(box: GtkListBox, behavior: cint) {.importc, cdecl.}  # 4.18

# --- gtklistheader.h ---
proc gtk_list_header_get_end*(self: GtkListHeader): guint {.importc, cdecl.}  # 4.12
proc gtk_list_header_get_n_items*(self: GtkListHeader): guint {.importc, cdecl.}  # 4.12
proc gtk_list_header_get_start*(self: GtkListHeader): guint {.importc, cdecl.}  # 4.12
proc gtk_list_header_set_child*(self: GtkListHeader, child: GtkWidget) {.importc, cdecl.}  # 4.12

# --- gtklistitem.h ---
proc gtk_list_item_get_focusable*(self: GtkListItem): gboolean {.importc, cdecl.}  # 4.12
proc gtk_list_item_set_accessible_description*(self: GtkListItem, description: cstring) {.importc, cdecl.}  # 4.12
proc gtk_list_item_set_accessible_label*(self: GtkListItem, label: cstring) {.importc, cdecl.}  # 4.12
proc gtk_list_item_set_focusable*(self: GtkListItem, focusable: gboolean) {.importc, cdecl.}  # 4.12

# --- gtklistitemfactory.h ---
proc gtk_list_item_factory_get_type*(): GType {.importc, cdecl.}

# --- gtkliststore.h ---
proc gtk_list_store_get_type*(): GType {.importc, cdecl.}

# --- gtklistview.h ---
proc gtk_list_view_get_type*(): GType {.importc, cdecl.}
proc gtk_list_view_scroll_to*(self: GtkListView, pos: guint, flags: cuint, scroll: GtkScrollInfo) {.importc, cdecl.}  # 4.12
proc gtk_list_view_set_header_factory*(self: GtkListView, factory: GtkListItemFactory) {.importc, cdecl.}  # 4.12
proc gtk_list_view_set_tab_behavior*(self: GtkListView, tab_behavior: cint) {.importc, cdecl.}  # 4.12

# --- gtklockbutton.h ---
proc gtk_lock_button_get_type*(): GType {.importc, cdecl.}

# --- gtkmain.h ---
proc gtk_disable_portal_interfaces*(portal_interfaces: ptr cstring) {.importc, cdecl.}  # 4.22
proc gtk_disable_portals*() {.importc, cdecl.}  # 4.18

# --- gtkmaplistmodel.h ---
proc gtk_map_list_model_new*(model: GListModel, map_func: pointer, user_data: pointer, user_destroy: pointer): GtkMapListModel {.importc, cdecl.}
proc gtk_map_list_model_set_map_func*(self: GtkMapListModel, map_func: pointer, user_data: pointer, user_destroy: pointer) {.importc, cdecl.}
proc gtk_map_list_model_set_model*(self: GtkMapListModel, model: GListModel) {.importc, cdecl.}

# --- gtkmediastream.h ---
proc gtk_media_stream_error*(self: GtkMediaStream, domain: GQuark, code: cint, format: cstring) {.importc, cdecl, varargs.}
proc gtk_media_stream_gerror*(self: GtkMediaStream, error: GError) {.importc, cdecl.}
proc gtk_media_stream_stream_prepared*(self: GtkMediaStream, has_audio: gboolean, has_video: gboolean, seekable: gboolean, duration: int64) {.importc, cdecl.}  # 4.4
proc gtk_media_stream_update*(self: GtkMediaStream, timestamp: int64) {.importc, cdecl.}

# --- gtkmenubutton.h ---
proc gtk_menu_button_get_type*(): GType {.importc, cdecl.}
proc gtk_menu_button_set_can_shrink*(menu_button: GtkMenuButton, can_shrink: gboolean) {.importc, cdecl.}  # 4.12

# --- gtkmessagedialog.h ---
proc gtk_message_dialog_get_type*(): GType {.importc, cdecl.}

# --- gtkmountoperation.h ---
proc gtk_mount_operation_new*(parent: GtkWindow): pointer {.importc, cdecl.}
proc gtk_mount_operation_set_display*(op: GtkMountOperation, display: GdkDisplay) {.importc, cdecl.}
proc gtk_mount_operation_set_parent*(op: GtkMountOperation, parent: GtkWindow) {.importc, cdecl.}

# --- gtkmultifilter.h ---
proc gtk_multi_filter_append*(self: GtkMultiFilter, filter: GtkFilter) {.importc, cdecl.}
proc gtk_multi_filter_remove*(self: GtkMultiFilter, position: guint) {.importc, cdecl.}

# --- gtknative.h ---
proc gtk_native_get_renderer*(self: GtkNative): GskRenderer {.importc, cdecl.}
proc gtk_native_get_surface_transform*(self: GtkNative, x: ptr cdouble, y: ptr cdouble) {.importc, cdecl.}

# --- gtknotebook.h ---
proc gtk_notebook_append_page_menu*(notebook: GtkNotebook, child: GtkWidget, tab_label: GtkWidget, menu_label: GtkWidget): cint {.importc, cdecl.}
proc gtk_notebook_detach_tab*(notebook: GtkNotebook, child: GtkWidget) {.importc, cdecl.}
proc gtk_notebook_get_action_widget*(notebook: GtkNotebook, pack_type: cint): GtkWidget {.importc, cdecl.}
proc gtk_notebook_get_group_name*(notebook: GtkNotebook): cstring {.importc, cdecl.}
proc gtk_notebook_get_menu_label*(notebook: GtkNotebook, child: GtkWidget): GtkWidget {.importc, cdecl.}
proc gtk_notebook_get_menu_label_text*(notebook: GtkNotebook, child: GtkWidget): cstring {.importc, cdecl.}
proc gtk_notebook_get_page*(notebook: GtkNotebook, child: GtkWidget): GtkNotebookPage {.importc, cdecl.}
proc gtk_notebook_get_pages*(notebook: GtkNotebook): GListModel {.importc, cdecl.}
proc gtk_notebook_get_tab_detachable*(notebook: GtkNotebook, child: GtkWidget): gboolean {.importc, cdecl.}
proc gtk_notebook_get_tab_label*(notebook: GtkNotebook, child: GtkWidget): GtkWidget {.importc, cdecl.}
proc gtk_notebook_get_tab_label_text*(notebook: GtkNotebook, child: GtkWidget): cstring {.importc, cdecl.}
proc gtk_notebook_get_tab_reorderable*(notebook: GtkNotebook, child: GtkWidget): gboolean {.importc, cdecl.}
proc gtk_notebook_get_type*(): GType {.importc, cdecl.}
proc gtk_notebook_insert_page_menu*(notebook: GtkNotebook, child: GtkWidget, tab_label: GtkWidget, menu_label: GtkWidget, position: cint): cint {.importc, cdecl.}
proc gtk_notebook_page_get_child*(page: GtkNotebookPage): GtkWidget {.importc, cdecl.}
proc gtk_notebook_page_get_type*(): GType {.importc, cdecl.}
proc gtk_notebook_page_num*(notebook: GtkNotebook, child: GtkWidget): cint {.importc, cdecl.}
proc gtk_notebook_prepend_page_menu*(notebook: GtkNotebook, child: GtkWidget, tab_label: GtkWidget, menu_label: GtkWidget): cint {.importc, cdecl.}
proc gtk_notebook_reorder_child*(notebook: GtkNotebook, child: GtkWidget, position: cint) {.importc, cdecl.}
proc gtk_notebook_set_action_widget*(notebook: GtkNotebook, widget: GtkWidget, pack_type: cint) {.importc, cdecl.}
proc gtk_notebook_set_group_name*(notebook: GtkNotebook, group_name: cstring) {.importc, cdecl.}
proc gtk_notebook_set_menu_label*(notebook: GtkNotebook, child: GtkWidget, menu_label: GtkWidget) {.importc, cdecl.}
proc gtk_notebook_set_menu_label_text*(notebook: GtkNotebook, child: GtkWidget, menu_text: cstring) {.importc, cdecl.}
proc gtk_notebook_set_show_border*(notebook: GtkNotebook, show_border: gboolean) {.importc, cdecl.}
proc gtk_notebook_set_tab_detachable*(notebook: GtkNotebook, child: GtkWidget, detachable: gboolean) {.importc, cdecl.}
proc gtk_notebook_set_tab_label*(notebook: GtkNotebook, child: GtkWidget, tab_label: GtkWidget) {.importc, cdecl.}
proc gtk_notebook_set_tab_label_text*(notebook: GtkNotebook, child: GtkWidget, tab_text: cstring) {.importc, cdecl.}
proc gtk_notebook_set_tab_reorderable*(notebook: GtkNotebook, child: GtkWidget, reorderable: gboolean) {.importc, cdecl.}

# --- gtkorientable.h ---
proc gtk_orientable_get_type*(): GType {.importc, cdecl.}
proc gtk_orientable_set_orientation*(orientable: GtkOrientable, orientation: cint) {.importc, cdecl.}

# --- gtkoverlay.h ---
proc gtk_overlay_get_clip_overlay*(overlay: GtkOverlay, widget: GtkWidget): gboolean {.importc, cdecl.}
proc gtk_overlay_get_measure_overlay*(overlay: GtkOverlay, widget: GtkWidget): gboolean {.importc, cdecl.}
proc gtk_overlay_get_type*(): GType {.importc, cdecl.}
proc gtk_overlay_set_clip_overlay*(overlay: GtkOverlay, widget: GtkWidget, clip_overlay: gboolean) {.importc, cdecl.}
proc gtk_overlay_set_measure_overlay*(overlay: GtkOverlay, widget: GtkWidget, measure: gboolean) {.importc, cdecl.}

# --- gtkoverlaylayout.h ---
proc gtk_overlay_layout_child_set_clip_overlay*(child: GtkOverlayLayoutChild, clip_overlay: gboolean) {.importc, cdecl.}
proc gtk_overlay_layout_child_set_measure*(child: GtkOverlayLayoutChild, measure: gboolean) {.importc, cdecl.}

# --- gtkpadcontroller.h ---
proc gtk_pad_controller_get_type*(): GType {.importc, cdecl.}
proc gtk_pad_controller_new*(group: GActionGroup, pad: GdkDevice): GtkPadController {.importc, cdecl.}
proc gtk_pad_controller_set_action*(controller: GtkPadController, `type`: cint, index: cint, mode: cint, label: cstring, action_name: cstring) {.importc, cdecl.}
proc gtk_pad_controller_set_action_entries*(controller: GtkPadController, entries: GtkPadActionEntry, n_entries: cint) {.importc, cdecl.}

# --- gtkpagesetup.h ---
proc gtk_page_setup_get_bottom_margin*(setup: GtkPageSetup, unit: cint): cdouble {.importc, cdecl.}
proc gtk_page_setup_get_left_margin*(setup: GtkPageSetup, unit: cint): cdouble {.importc, cdecl.}
proc gtk_page_setup_get_page_height*(setup: GtkPageSetup, unit: cint): cdouble {.importc, cdecl.}
proc gtk_page_setup_get_page_width*(setup: GtkPageSetup, unit: cint): cdouble {.importc, cdecl.}
proc gtk_page_setup_get_paper_height*(setup: GtkPageSetup, unit: cint): cdouble {.importc, cdecl.}
proc gtk_page_setup_get_paper_width*(setup: GtkPageSetup, unit: cint): cdouble {.importc, cdecl.}
proc gtk_page_setup_get_right_margin*(setup: GtkPageSetup, unit: cint): cdouble {.importc, cdecl.}
proc gtk_page_setup_get_top_margin*(setup: GtkPageSetup, unit: cint): cdouble {.importc, cdecl.}
proc gtk_page_setup_get_type*(): GType {.importc, cdecl.}
proc gtk_page_setup_load_file*(setup: GtkPageSetup, file_name: cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_page_setup_load_key_file*(setup: GtkPageSetup, key_file: pointer, group_name: cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_page_setup_new_from_file*(file_name: cstring, error: ptr GError): GtkPageSetup {.importc, cdecl.}
proc gtk_page_setup_new_from_gvariant*(variant: GVariant): GtkPageSetup {.importc, cdecl.}
proc gtk_page_setup_new_from_key_file*(key_file: pointer, group_name: cstring, error: ptr GError): GtkPageSetup {.importc, cdecl.}
proc gtk_page_setup_set_bottom_margin*(setup: GtkPageSetup, margin: cdouble, unit: cint) {.importc, cdecl.}
proc gtk_page_setup_set_left_margin*(setup: GtkPageSetup, margin: cdouble, unit: cint) {.importc, cdecl.}
proc gtk_page_setup_set_paper_size*(setup: GtkPageSetup, size: GtkPaperSize) {.importc, cdecl.}
proc gtk_page_setup_set_paper_size_and_default_margins*(setup: GtkPageSetup, size: GtkPaperSize) {.importc, cdecl.}
proc gtk_page_setup_set_right_margin*(setup: GtkPageSetup, margin: cdouble, unit: cint) {.importc, cdecl.}
proc gtk_page_setup_set_top_margin*(setup: GtkPageSetup, margin: cdouble, unit: cint) {.importc, cdecl.}
proc gtk_page_setup_to_file*(setup: GtkPageSetup, file_name: cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_page_setup_to_gvariant*(setup: GtkPageSetup): GVariant {.importc, cdecl.}
proc gtk_page_setup_to_key_file*(setup: GtkPageSetup, key_file: pointer, group_name: cstring) {.importc, cdecl.}

# --- gtkpagesetupunixdialog.h ---
proc gtk_page_setup_unix_dialog_get_print_settings*(dialog: GtkPageSetupUnixDialog): GtkPrintSettings {.importc, cdecl.}
proc gtk_page_setup_unix_dialog_get_type*(): GType {.importc, cdecl.}
proc gtk_page_setup_unix_dialog_new*(title: cstring, parent: GtkWindow): GtkWidget {.importc, cdecl.}
proc gtk_page_setup_unix_dialog_set_page_setup*(dialog: GtkPageSetupUnixDialog, page_setup: GtkPageSetup) {.importc, cdecl.}
proc gtk_page_setup_unix_dialog_set_print_settings*(dialog: GtkPageSetupUnixDialog, print_settings: GtkPrintSettings) {.importc, cdecl.}

# --- gtkpaned.h ---
proc gtk_paned_get_type*(): GType {.importc, cdecl.}
proc gtk_paned_set_resize_end_child*(paned: GtkPaned, resize: gboolean) {.importc, cdecl.}
proc gtk_paned_set_resize_start_child*(paned: GtkPaned, resize: gboolean) {.importc, cdecl.}
proc gtk_paned_set_shrink_end_child*(paned: GtkPaned, resize: gboolean) {.importc, cdecl.}
proc gtk_paned_set_shrink_start_child*(paned: GtkPaned, resize: gboolean) {.importc, cdecl.}
proc gtk_paned_set_wide_handle*(paned: GtkPaned, wide: gboolean) {.importc, cdecl.}

# --- gtkpapersize.h ---
proc gtk_paper_size_copy*(other: GtkPaperSize): GtkPaperSize {.importc, cdecl.}
proc gtk_paper_size_get_default*(): cstring {.importc, cdecl.}
proc gtk_paper_size_get_default_bottom_margin*(size: GtkPaperSize, unit: cint): cdouble {.importc, cdecl.}
proc gtk_paper_size_get_default_left_margin*(size: GtkPaperSize, unit: cint): cdouble {.importc, cdecl.}
proc gtk_paper_size_get_default_right_margin*(size: GtkPaperSize, unit: cint): cdouble {.importc, cdecl.}
proc gtk_paper_size_get_default_top_margin*(size: GtkPaperSize, unit: cint): cdouble {.importc, cdecl.}
proc gtk_paper_size_get_display_name*(size: GtkPaperSize): cstring {.importc, cdecl.}
proc gtk_paper_size_get_name*(size: GtkPaperSize): cstring {.importc, cdecl.}
proc gtk_paper_size_get_paper_sizes*(include_custom: gboolean): ptr GList {.importc, cdecl.}
proc gtk_paper_size_get_ppd_name*(size: GtkPaperSize): cstring {.importc, cdecl.}
proc gtk_paper_size_get_type*(): GType {.importc, cdecl.}
proc gtk_paper_size_is_equal*(size1: GtkPaperSize, size2: GtkPaperSize): gboolean {.importc, cdecl.}
proc gtk_paper_size_new*(name: cstring): GtkPaperSize {.importc, cdecl.}
proc gtk_paper_size_new_custom*(name: cstring, display_name: cstring, width: cdouble, height: cdouble, unit: cint): GtkPaperSize {.importc, cdecl.}
proc gtk_paper_size_new_from_gvariant*(variant: GVariant): GtkPaperSize {.importc, cdecl.}
proc gtk_paper_size_new_from_ipp*(ipp_name: cstring, width: cdouble, height: cdouble): GtkPaperSize {.importc, cdecl.}
proc gtk_paper_size_new_from_key_file*(key_file: pointer, group_name: cstring, error: ptr GError): GtkPaperSize {.importc, cdecl.}
proc gtk_paper_size_new_from_ppd*(ppd_name: cstring, ppd_display_name: cstring, width: cdouble, height: cdouble): GtkPaperSize {.importc, cdecl.}
proc gtk_paper_size_set_size*(size: GtkPaperSize, width: cdouble, height: cdouble, unit: cint) {.importc, cdecl.}
proc gtk_paper_size_to_gvariant*(paper_size: GtkPaperSize): GVariant {.importc, cdecl.}
proc gtk_paper_size_to_key_file*(size: GtkPaperSize, key_file: pointer, group_name: cstring) {.importc, cdecl.}

# --- gtkpasswordentry.h ---
proc gtk_password_entry_get_type*(): GType {.importc, cdecl.}

# --- gtkpicture.h ---
proc gtk_picture_get_isolate_contents*(self: GtkPicture): gboolean {.importc, cdecl.}  # 4.22
proc gtk_picture_set_alternative_text*(self: GtkPicture, alternative_text: cstring) {.importc, cdecl.}
proc gtk_picture_set_content_fit*(self: GtkPicture, content_fit: cint) {.importc, cdecl.}  # 4.8
proc gtk_picture_set_isolate_contents*(self: GtkPicture, isolate_contents: gboolean) {.importc, cdecl.}  # 4.22
proc gtk_picture_set_resource*(self: GtkPicture, resource_path: cstring) {.importc, cdecl.}

# --- gtkpopover.h ---
proc gtk_popover_get_offset*(popover: GtkPopover, x_offset: ptr cint, y_offset: ptr cint) {.importc, cdecl.}
proc gtk_popover_get_pointing_to*(popover: GtkPopover, rect: ptr GdkRectangle): gboolean {.importc, cdecl.}
proc gtk_popover_set_autohide*(popover: GtkPopover, autohide: gboolean) {.importc, cdecl.}
proc gtk_popover_set_cascade_popdown*(popover: GtkPopover, cascade_popdown: gboolean) {.importc, cdecl.}
proc gtk_popover_set_default_widget*(popover: GtkPopover, widget: GtkWidget) {.importc, cdecl.}
proc gtk_popover_set_has_arrow*(popover: GtkPopover, has_arrow: gboolean) {.importc, cdecl.}
proc gtk_popover_set_mnemonics_visible*(popover: GtkPopover, mnemonics_visible: gboolean) {.importc, cdecl.}
proc gtk_popover_set_offset*(popover: GtkPopover, x_offset: cint, y_offset: cint) {.importc, cdecl.}
proc gtk_popover_set_pointing_to*(popover: GtkPopover, rect: ptr GdkRectangle) {.importc, cdecl.}
proc gtk_popover_set_position*(popover: GtkPopover, position: cint) {.importc, cdecl.}

# --- gtkpopoverbin.h ---
proc gtk_popover_bin_get_child*(self: GtkPopoverBin): GtkWidget {.importc, cdecl.}  # 4.22
proc gtk_popover_bin_get_handle_input*(self: GtkPopoverBin): gboolean {.importc, cdecl.}  # 4.22
proc gtk_popover_bin_get_menu_model*(self: GtkPopoverBin): GMenuModel {.importc, cdecl.}  # 4.22
proc gtk_popover_bin_get_popover*(self: GtkPopoverBin): GtkWidget {.importc, cdecl.}  # 4.22
proc gtk_popover_bin_new*(): GtkWidget {.importc, cdecl.}  # 4.22
proc gtk_popover_bin_popdown*(self: GtkPopoverBin) {.importc, cdecl.}  # 4.22
proc gtk_popover_bin_popup*(self: GtkPopoverBin) {.importc, cdecl.}  # 4.22
proc gtk_popover_bin_set_child*(self: GtkPopoverBin, child: GtkWidget) {.importc, cdecl.}  # 4.22
proc gtk_popover_bin_set_handle_input*(self: GtkPopoverBin, handle_input: gboolean) {.importc, cdecl.}  # 4.22
proc gtk_popover_bin_set_menu_model*(self: GtkPopoverBin, model: GMenuModel) {.importc, cdecl.}  # 4.22
proc gtk_popover_bin_set_popover*(self: GtkPopoverBin, popover: GtkWidget) {.importc, cdecl.}  # 4.22

# --- gtkpopovermenu.h ---
proc gtk_popover_menu_get_type*(): GType {.importc, cdecl.}
proc gtk_popover_menu_set_flags*(popover: GtkPopoverMenu, flags: cuint) {.importc, cdecl.}  # 4.14

# --- gtkpopovermenubar.h ---
proc gtk_popover_menu_bar_add_child*(bar: GtkPopoverMenuBar, child: GtkWidget, id: cstring): gboolean {.importc, cdecl.}
proc gtk_popover_menu_bar_get_type*(): GType {.importc, cdecl.}
proc gtk_popover_menu_bar_remove_child*(bar: GtkPopoverMenuBar, child: GtkWidget): gboolean {.importc, cdecl.}
proc gtk_popover_menu_bar_set_menu_model*(bar: GtkPopoverMenuBar, model: GMenuModel) {.importc, cdecl.}


# --- gtkprintcontext.h ---
proc gtk_print_context_create_pango_context*(context: GtkPrintContext): PangoContext {.importc, cdecl.}
proc gtk_print_context_create_pango_layout*(context: GtkPrintContext): PangoLayout {.importc, cdecl.}
proc gtk_print_context_get_hard_margins*(context: GtkPrintContext, top: ptr cdouble, bottom: ptr cdouble, left: ptr cdouble, right: ptr cdouble): gboolean {.importc, cdecl.}
proc gtk_print_context_get_pango_fontmap*(context: GtkPrintContext): pointer {.importc, cdecl.}
proc gtk_print_context_get_type*(): GType {.importc, cdecl.}
proc gtk_print_context_set_cairo_context*(context: GtkPrintContext, cr: cairo_t, dpi_x: cdouble, dpi_y: cdouble) {.importc, cdecl.}

# --- gtkprintdialog.h ---
proc gtk_print_dialog_new*(): GtkPrintDialog {.importc, cdecl.}  # 4.14
proc gtk_print_dialog_print*(self: GtkPrintDialog, parent: GtkWindow, setup: GtkPrintSetup, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.14
proc gtk_print_dialog_print_file*(self: GtkPrintDialog, parent: GtkWindow, setup: GtkPrintSetup, file: GFile, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.14
proc gtk_print_dialog_print_file_finish*(self: GtkPrintDialog, result: pointer, error: ptr GError): gboolean {.importc, cdecl.}  # 4.14
proc gtk_print_dialog_print_finish*(self: GtkPrintDialog, result: pointer, error: ptr GError): pointer {.importc, cdecl.}  # 4.14
proc gtk_print_dialog_set_accept_label*(self: GtkPrintDialog, accept_label: cstring) {.importc, cdecl.}  # 4.14
proc gtk_print_dialog_set_modal*(self: GtkPrintDialog, modal: gboolean) {.importc, cdecl.}  # 4.14
proc gtk_print_dialog_set_page_setup*(self: GtkPrintDialog, page_setup: GtkPageSetup) {.importc, cdecl.}  # 4.14
proc gtk_print_dialog_set_print_settings*(self: GtkPrintDialog, print_settings: GtkPrintSettings) {.importc, cdecl.}  # 4.14
proc gtk_print_dialog_set_title*(self: GtkPrintDialog, title: cstring) {.importc, cdecl.}  # 4.14
proc gtk_print_dialog_setup*(self: GtkPrintDialog, parent: GtkWindow, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.14
proc gtk_print_dialog_setup_finish*(self: GtkPrintDialog, result: pointer, error: ptr GError): GtkPrintSetup {.importc, cdecl.}  # 4.14
proc gtk_print_setup_get_type*(): GType {.importc, cdecl.}  # 4.14
proc gtk_print_setup_ref*(setup: GtkPrintSetup): GtkPrintSetup {.importc, cdecl.}  # 4.14

# --- gtkprinter.h ---
proc gtk_enumerate_printers*(`func`: pointer, data: pointer, destroy: pointer, wait: gboolean) {.importc, cdecl.}
proc gtk_print_capabilities_get_type*(): GType {.importc, cdecl.}
proc gtk_printer_compare*(a: GtkPrinter, b: GtkPrinter): cint {.importc, cdecl.}
proc gtk_printer_get_backend*(printer: GtkPrinter): GtkPrintBackend {.importc, cdecl.}
proc gtk_printer_get_default_page_size*(printer: GtkPrinter): GtkPageSetup {.importc, cdecl.}
proc gtk_printer_get_hard_margins*(printer: GtkPrinter, top: ptr cdouble, bottom: ptr cdouble, left: ptr cdouble, right: ptr cdouble): gboolean {.importc, cdecl.}
proc gtk_printer_get_hard_margins_for_paper_size*(printer: GtkPrinter, paper_size: GtkPaperSize, top: ptr cdouble, bottom: ptr cdouble, left: ptr cdouble, right: ptr cdouble): gboolean {.importc, cdecl.}
proc gtk_printer_get_type*(): GType {.importc, cdecl.}
proc gtk_printer_list_papers*(printer: GtkPrinter): ptr GList {.importc, cdecl.}
proc gtk_printer_new*(name: cstring, backend: GtkPrintBackend, virtual: gboolean): GtkPrinter {.importc, cdecl.}

# --- gtkprintjob.h ---
proc gtk_print_job_get_page_ranges*(job: GtkPrintJob, n_ranges: ptr cint): GtkPageRange {.importc, cdecl.}
proc gtk_print_job_get_printer*(job: GtkPrintJob): GtkPrinter {.importc, cdecl.}
proc gtk_print_job_get_settings*(job: GtkPrintJob): GtkPrintSettings {.importc, cdecl.}
proc gtk_print_job_get_surface*(job: GtkPrintJob, error: ptr GError): cairo_surface_t {.importc, cdecl.}
proc gtk_print_job_get_type*(): GType {.importc, cdecl.}
proc gtk_print_job_new*(title: cstring, printer: GtkPrinter, settings: GtkPrintSettings, page_setup: GtkPageSetup): GtkPrintJob {.importc, cdecl.}
proc gtk_print_job_send*(job: GtkPrintJob, callback: pointer, user_data: pointer, dnotify: pointer) {.importc, cdecl.}
proc gtk_print_job_set_collate*(job: GtkPrintJob, collate: gboolean) {.importc, cdecl.}
proc gtk_print_job_set_n_up*(job: GtkPrintJob, n_up: guint) {.importc, cdecl.}
proc gtk_print_job_set_n_up_layout*(job: GtkPrintJob, layout: cint) {.importc, cdecl.}
proc gtk_print_job_set_num_copies*(job: GtkPrintJob, num_copies: cint) {.importc, cdecl.}
proc gtk_print_job_set_page_ranges*(job: GtkPrintJob, ranges: GtkPageRange, n_ranges: cint) {.importc, cdecl.}
proc gtk_print_job_set_page_set*(job: GtkPrintJob, page_set: cint) {.importc, cdecl.}
proc gtk_print_job_set_pages*(job: GtkPrintJob, pages: cint) {.importc, cdecl.}
proc gtk_print_job_set_reverse*(job: GtkPrintJob, reverse: gboolean) {.importc, cdecl.}
proc gtk_print_job_set_rotate*(job: GtkPrintJob, rotate: gboolean) {.importc, cdecl.}
proc gtk_print_job_set_scale*(job: GtkPrintJob, scale: cdouble) {.importc, cdecl.}
proc gtk_print_job_set_source_fd*(job: GtkPrintJob, fd: cint, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_print_job_set_source_file*(job: GtkPrintJob, filename: cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_print_job_set_track_print_status*(job: GtkPrintJob, track_status: gboolean) {.importc, cdecl.}

# --- gtkprintoperation.h ---
proc gtk_print_operation_get_error*(op: GtkPrintOperation, error: ptr GError) {.importc, cdecl.}
proc gtk_print_operation_get_type*(): GType {.importc, cdecl.}
proc gtk_print_operation_set_allow_async*(op: GtkPrintOperation, allow_async: gboolean) {.importc, cdecl.}
proc gtk_print_operation_set_job_name*(op: GtkPrintOperation, job_name: cstring) {.importc, cdecl.}
proc gtk_print_run_page_setup_dialog*(parent: GtkWindow, page_setup: GtkPageSetup, settings: GtkPrintSettings): GtkPageSetup {.importc, cdecl.}
proc gtk_print_run_page_setup_dialog_async*(parent: GtkWindow, page_setup: GtkPageSetup, settings: GtkPrintSettings, done_cb: pointer, data: pointer) {.importc, cdecl.}

# --- gtkprintoperationpreview.h ---
proc gtk_print_operation_preview_get_type*(): GType {.importc, cdecl.}
proc gtk_print_operation_preview_is_selected*(preview: GtkPrintOperationPreview, page_nr: cint): gboolean {.importc, cdecl.}
proc gtk_print_operation_preview_render_page*(preview: GtkPrintOperationPreview, page_nr: cint) {.importc, cdecl.}

# --- gtkprintsettings.h ---
proc gtk_print_settings_foreach*(settings: GtkPrintSettings, `func`: pointer, user_data: pointer) {.importc, cdecl.}
proc gtk_print_settings_get_bool*(settings: GtkPrintSettings, key: cstring): gboolean {.importc, cdecl.}
proc gtk_print_settings_get_double*(settings: GtkPrintSettings, key: cstring): cdouble {.importc, cdecl.}
proc gtk_print_settings_get_double_with_default*(settings: GtkPrintSettings, key: cstring, def: cdouble): cdouble {.importc, cdecl.}
proc gtk_print_settings_get_int*(settings: GtkPrintSettings, key: cstring): cint {.importc, cdecl.}
proc gtk_print_settings_get_int_with_default*(settings: GtkPrintSettings, key: cstring, def: cint): cint {.importc, cdecl.}
proc gtk_print_settings_get_length*(settings: GtkPrintSettings, key: cstring, unit: cint): cdouble {.importc, cdecl.}
proc gtk_print_settings_get_page_ranges*(settings: GtkPrintSettings, num_ranges: ptr cint): GtkPageRange {.importc, cdecl.}
proc gtk_print_settings_get_paper_height*(settings: GtkPrintSettings, unit: cint): cdouble {.importc, cdecl.}
proc gtk_print_settings_get_paper_width*(settings: GtkPrintSettings, unit: cint): cdouble {.importc, cdecl.}
proc gtk_print_settings_get_type*(): GType {.importc, cdecl.}
proc gtk_print_settings_load_file*(settings: GtkPrintSettings, file_name: cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_print_settings_load_key_file*(settings: GtkPrintSettings, key_file: pointer, group_name: cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_print_settings_new_from_file*(file_name: cstring, error: ptr GError): GtkPrintSettings {.importc, cdecl.}
proc gtk_print_settings_new_from_gvariant*(variant: GVariant): GtkPrintSettings {.importc, cdecl.}
proc gtk_print_settings_new_from_key_file*(key_file: pointer, group_name: cstring, error: ptr GError): GtkPrintSettings {.importc, cdecl.}
proc gtk_print_settings_set_bool*(settings: GtkPrintSettings, key: cstring, value: gboolean) {.importc, cdecl.}
proc gtk_print_settings_set_collate*(settings: GtkPrintSettings, collate: gboolean) {.importc, cdecl.}
proc gtk_print_settings_set_default_source*(settings: GtkPrintSettings, default_source: cstring) {.importc, cdecl.}
proc gtk_print_settings_set_dither*(settings: GtkPrintSettings, dither: cstring) {.importc, cdecl.}
proc gtk_print_settings_set_double*(settings: GtkPrintSettings, key: cstring, value: cdouble) {.importc, cdecl.}
proc gtk_print_settings_set_duplex*(settings: GtkPrintSettings, duplex: cint) {.importc, cdecl.}
proc gtk_print_settings_set_finishings*(settings: GtkPrintSettings, finishings: cstring) {.importc, cdecl.}
proc gtk_print_settings_set_int*(settings: GtkPrintSettings, key: cstring, value: cint) {.importc, cdecl.}
proc gtk_print_settings_set_length*(settings: GtkPrintSettings, key: cstring, value: cdouble, unit: cint) {.importc, cdecl.}
proc gtk_print_settings_set_media_type*(settings: GtkPrintSettings, media_type: cstring) {.importc, cdecl.}
proc gtk_print_settings_set_n_copies*(settings: GtkPrintSettings, num_copies: cint) {.importc, cdecl.}
proc gtk_print_settings_set_number_up*(settings: GtkPrintSettings, number_up: cint) {.importc, cdecl.}
proc gtk_print_settings_set_number_up_layout*(settings: GtkPrintSettings, number_up_layout: cint) {.importc, cdecl.}
proc gtk_print_settings_set_orientation*(settings: GtkPrintSettings, orientation: cint) {.importc, cdecl.}
proc gtk_print_settings_set_output_bin*(settings: GtkPrintSettings, output_bin: cstring) {.importc, cdecl.}
proc gtk_print_settings_set_page_ranges*(settings: GtkPrintSettings, page_ranges: GtkPageRange, num_ranges: cint) {.importc, cdecl.}
proc gtk_print_settings_set_page_set*(settings: GtkPrintSettings, page_set: cint) {.importc, cdecl.}
proc gtk_print_settings_set_paper_height*(settings: GtkPrintSettings, height: cdouble, unit: cint) {.importc, cdecl.}
proc gtk_print_settings_set_paper_size*(settings: GtkPrintSettings, paper_size: GtkPaperSize) {.importc, cdecl.}
proc gtk_print_settings_set_paper_width*(settings: GtkPrintSettings, width: cdouble, unit: cint) {.importc, cdecl.}
proc gtk_print_settings_set_print_pages*(settings: GtkPrintSettings, pages: cint) {.importc, cdecl.}
proc gtk_print_settings_set_printer*(settings: GtkPrintSettings, printer: cstring) {.importc, cdecl.}
proc gtk_print_settings_set_printer_lpi*(settings: GtkPrintSettings, lpi: cdouble) {.importc, cdecl.}
proc gtk_print_settings_set_quality*(settings: GtkPrintSettings, quality: cint) {.importc, cdecl.}
proc gtk_print_settings_set_resolution*(settings: GtkPrintSettings, resolution: cint) {.importc, cdecl.}
proc gtk_print_settings_set_resolution_xy*(settings: GtkPrintSettings, resolution_x: cint, resolution_y: cint) {.importc, cdecl.}
proc gtk_print_settings_set_reverse*(settings: GtkPrintSettings, reverse: gboolean) {.importc, cdecl.}
proc gtk_print_settings_set_scale*(settings: GtkPrintSettings, scale: cdouble) {.importc, cdecl.}
proc gtk_print_settings_set_use_color*(settings: GtkPrintSettings, use_color: gboolean) {.importc, cdecl.}
proc gtk_print_settings_to_file*(settings: GtkPrintSettings, file_name: cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_print_settings_to_gvariant*(settings: GtkPrintSettings): GVariant {.importc, cdecl.}
proc gtk_print_settings_to_key_file*(settings: GtkPrintSettings, key_file: pointer, group_name: cstring) {.importc, cdecl.}

# --- gtkprintunixdialog.h ---
proc gtk_print_unix_dialog_add_custom_tab*(dialog: GtkPrintUnixDialog, child: GtkWidget, tab_label: GtkWidget) {.importc, cdecl.}
proc gtk_print_unix_dialog_get_type*(): GType {.importc, cdecl.}
proc gtk_print_unix_dialog_new*(title: cstring, parent: GtkWindow): GtkWidget {.importc, cdecl.}
proc gtk_print_unix_dialog_set_current_page*(dialog: GtkPrintUnixDialog, current_page: cint) {.importc, cdecl.}
proc gtk_print_unix_dialog_set_embed_page_setup*(dialog: GtkPrintUnixDialog, embed: gboolean) {.importc, cdecl.}
proc gtk_print_unix_dialog_set_has_selection*(dialog: GtkPrintUnixDialog, has_selection: gboolean) {.importc, cdecl.}
proc gtk_print_unix_dialog_set_manual_capabilities*(dialog: GtkPrintUnixDialog, capabilities: cint) {.importc, cdecl.}
proc gtk_print_unix_dialog_set_page_setup*(dialog: GtkPrintUnixDialog, page_setup: GtkPageSetup) {.importc, cdecl.}
proc gtk_print_unix_dialog_set_settings*(dialog: GtkPrintUnixDialog, settings: GtkPrintSettings) {.importc, cdecl.}
proc gtk_print_unix_dialog_set_support_selection*(dialog: GtkPrintUnixDialog, support_selection: gboolean) {.importc, cdecl.}

# --- gtkprogressbar.h ---
proc gtk_progress_bar_get_type*(): GType {.importc, cdecl.}
proc gtk_progress_bar_set_ellipsize*(pbar: GtkProgressBar, mode: cint) {.importc, cdecl.}
proc gtk_progress_bar_set_inverted*(pbar: GtkProgressBar, inverted: gboolean) {.importc, cdecl.}
proc gtk_progress_bar_set_pulse_step*(pbar: GtkProgressBar, fraction: cdouble) {.importc, cdecl.}

# --- gtkrange.h ---
proc gtk_range_get_range_rect*(range: GtkRange, range_rect: ptr GdkRectangle) {.importc, cdecl.}
proc gtk_range_get_slider_range*(range: GtkRange, slider_start: ptr cint, slider_end: ptr cint) {.importc, cdecl.}
proc gtk_range_get_type*(): GType {.importc, cdecl.}
proc gtk_range_set_adjustment*(range: GtkRange, adjustment: GtkAdjustment) {.importc, cdecl.}
proc gtk_range_set_fill_level*(range: GtkRange, fill_level: cdouble) {.importc, cdecl.}
proc gtk_range_set_flippable*(range: GtkRange, flippable: gboolean) {.importc, cdecl.}
proc gtk_range_set_increments*(range: GtkRange, step: cdouble, page: cdouble) {.importc, cdecl.}
proc gtk_range_set_inverted*(range: GtkRange, setting: gboolean) {.importc, cdecl.}
proc gtk_range_set_range*(range: GtkRange, min: cdouble, max: cdouble) {.importc, cdecl.}
proc gtk_range_set_restrict_to_fill_level*(range: GtkRange, restrict_to_fill_level: gboolean) {.importc, cdecl.}
proc gtk_range_set_round_digits*(range: GtkRange, round_digits: cint) {.importc, cdecl.}
proc gtk_range_set_show_fill_level*(range: GtkRange, show_fill_level: gboolean) {.importc, cdecl.}
proc gtk_range_set_slider_size_fixed*(range: GtkRange, size_fixed: gboolean) {.importc, cdecl.}

# --- gtkrecentmanager.h ---
proc gtk_recent_info_create_app_info*(info: GtkRecentInfo, app_name: cstring, error: ptr GError): pointer {.importc, cdecl.}
proc gtk_recent_info_get_application_info*(info: GtkRecentInfo, app_name: cstring, app_exec: ptr cstring, count: ptr guint, stamp: ptr pointer): gboolean {.importc, cdecl.}
proc gtk_recent_info_get_applications*(info: GtkRecentInfo, length: ptr gsize): ptr cstring {.importc, cdecl.}
proc gtk_recent_info_get_groups*(info: GtkRecentInfo, length: ptr gsize): ptr cstring {.importc, cdecl.}
proc gtk_recent_info_get_short_name*(info: GtkRecentInfo): cstring {.importc, cdecl.}
proc gtk_recent_info_get_type*(): GType {.importc, cdecl.}
proc gtk_recent_info_get_uri_display*(info: GtkRecentInfo): cstring {.importc, cdecl.}
proc gtk_recent_info_has_application*(info: GtkRecentInfo, app_name: cstring): gboolean {.importc, cdecl.}
proc gtk_recent_info_has_group*(info: GtkRecentInfo, group_name: cstring): gboolean {.importc, cdecl.}
proc gtk_recent_info_last_application*(info: GtkRecentInfo): cstring {.importc, cdecl.}
proc gtk_recent_info_match*(info_a: GtkRecentInfo, info_b: GtkRecentInfo): gboolean {.importc, cdecl.}
proc gtk_recent_manager_add_full*(manager: GtkRecentManager, uri: cstring, recent_data: GtkRecentData): gboolean {.importc, cdecl.}
proc gtk_recent_manager_add_item*(manager: GtkRecentManager, uri: cstring): gboolean {.importc, cdecl.}
proc gtk_recent_manager_get_default*(): GtkRecentManager {.importc, cdecl.}
proc gtk_recent_manager_get_type*(): GType {.importc, cdecl.}
proc gtk_recent_manager_has_item*(manager: GtkRecentManager, uri: cstring): gboolean {.importc, cdecl.}
proc gtk_recent_manager_lookup_item*(manager: GtkRecentManager, uri: cstring, error: ptr GError): GtkRecentInfo {.importc, cdecl.}
proc gtk_recent_manager_move_item*(manager: GtkRecentManager, uri: cstring, new_uri: cstring, error: ptr GError): gboolean {.importc, cdecl.}
proc gtk_recent_manager_new*(): GtkRecentManager {.importc, cdecl.}
proc gtk_recent_manager_purge_items*(manager: GtkRecentManager, error: ptr GError): cint {.importc, cdecl.}
proc gtk_recent_manager_remove_item*(manager: GtkRecentManager, uri: cstring, error: ptr GError): gboolean {.importc, cdecl.}

# --- gtkrevealer.h ---
proc gtk_revealer_get_type*(): GType {.importc, cdecl.}

# --- gtkroot.h ---
proc gtk_root_set_focus*(self: GtkRoot, focus: GtkWidget) {.importc, cdecl.}

# --- gtkscale.h ---
proc gtk_scale_add_mark*(scale: GtkScale, value: cdouble, position: cint, markup: cstring) {.importc, cdecl.}
proc gtk_scale_get_layout_offsets*(scale: GtkScale, x: ptr cint, y: ptr cint) {.importc, cdecl.}
proc gtk_scale_get_type*(): GType {.importc, cdecl.}
proc gtk_scale_set_format_value_func*(scale: GtkScale, `func`: pointer, user_data: pointer, destroy_notify: pointer) {.importc, cdecl.}
proc gtk_scale_set_has_origin*(scale: GtkScale, has_origin: gboolean) {.importc, cdecl.}

# --- gtkscalebutton.h ---
proc gtk_scale_button_get_type*(): GType {.importc, cdecl.}
proc gtk_scale_button_set_has_frame*(button: GtkScaleButton, has_frame: gboolean) {.importc, cdecl.}  # 4.14
proc gtk_scale_button_set_icons*(button: GtkScaleButton, icons: ptr cstring) {.importc, cdecl.}

# --- gtkscrollable.h ---
proc gtk_scrollable_get_border*(scrollable: GtkScrollable, border: GtkBorder): gboolean {.importc, cdecl.}
proc gtk_scrollable_get_hadjustment*(scrollable: GtkScrollable): GtkAdjustment {.importc, cdecl.}
proc gtk_scrollable_get_type*(): GType {.importc, cdecl.}
proc gtk_scrollable_get_vadjustment*(scrollable: GtkScrollable): GtkAdjustment {.importc, cdecl.}
proc gtk_scrollable_set_hadjustment*(scrollable: GtkScrollable, hadjustment: GtkAdjustment) {.importc, cdecl.}
proc gtk_scrollable_set_hscroll_policy*(scrollable: GtkScrollable, policy: cint) {.importc, cdecl.}
proc gtk_scrollable_set_vadjustment*(scrollable: GtkScrollable, vadjustment: GtkAdjustment) {.importc, cdecl.}
proc gtk_scrollable_set_vscroll_policy*(scrollable: GtkScrollable, policy: cint) {.importc, cdecl.}

# --- gtkscrollbar.h ---
proc gtk_scrollbar_get_adjustment*(self: GtkScrollbar): GtkAdjustment {.importc, cdecl.}
proc gtk_scrollbar_get_type*(): GType {.importc, cdecl.}
proc gtk_scrollbar_new*(orientation: cint, adjustment: GtkAdjustment): GtkWidget {.importc, cdecl.}
proc gtk_scrollbar_set_adjustment*(self: GtkScrollbar, adjustment: GtkAdjustment) {.importc, cdecl.}

# --- gtkscrolledwindow.h ---
proc gtk_scrolled_window_get_type*(): GType {.importc, cdecl.}
proc gtk_scrolled_window_set_hadjustment*(scrolled_window: GtkScrolledWindow, hadjustment: GtkAdjustment) {.importc, cdecl.}
proc gtk_scrolled_window_set_kinetic_scrolling*(scrolled_window: GtkScrolledWindow, kinetic_scrolling: gboolean) {.importc, cdecl.}
proc gtk_scrolled_window_set_max_content_height*(scrolled_window: GtkScrolledWindow, height: cint) {.importc, cdecl.}
proc gtk_scrolled_window_set_max_content_width*(scrolled_window: GtkScrolledWindow, width: cint) {.importc, cdecl.}
proc gtk_scrolled_window_set_min_content_height*(scrolled_window: GtkScrolledWindow, height: cint) {.importc, cdecl.}
proc gtk_scrolled_window_set_min_content_width*(scrolled_window: GtkScrolledWindow, width: cint) {.importc, cdecl.}
proc gtk_scrolled_window_set_overlay_scrolling*(scrolled_window: GtkScrolledWindow, overlay_scrolling: gboolean) {.importc, cdecl.}
proc gtk_scrolled_window_set_placement*(scrolled_window: GtkScrolledWindow, window_placement: cint) {.importc, cdecl.}
proc gtk_scrolled_window_set_propagate_natural_height*(scrolled_window: GtkScrolledWindow, propagate: gboolean) {.importc, cdecl.}
proc gtk_scrolled_window_set_propagate_natural_width*(scrolled_window: GtkScrolledWindow, propagate: gboolean) {.importc, cdecl.}
proc gtk_scrolled_window_set_vadjustment*(scrolled_window: GtkScrolledWindow, vadjustment: GtkAdjustment) {.importc, cdecl.}

# --- gtkscrollinfo.h ---
proc gtk_scroll_info_get_type*(): GType {.importc, cdecl.}  # 4.12
proc gtk_scroll_info_set_enable_horizontal*(self: GtkScrollInfo, horizontal: gboolean) {.importc, cdecl.}  # 4.12
proc gtk_scroll_info_set_enable_vertical*(self: GtkScrollInfo, vertical: gboolean) {.importc, cdecl.}  # 4.12

# --- gtksearchbar.h ---
proc gtk_search_bar_connect_entry*(bar: GtkSearchBar, entry: GtkEditable) {.importc, cdecl.}
proc gtk_search_bar_get_type*(): GType {.importc, cdecl.}
proc gtk_search_bar_set_key_capture_widget*(bar: GtkSearchBar, widget: GtkWidget) {.importc, cdecl.}

# --- gtksearchentry.h ---
proc gtk_search_entry_get_type*(): GType {.importc, cdecl.}

# --- gtksectionmodel.h ---
proc gtk_section_model_get_section*(self: GtkSectionModel, position: guint, out_start: ptr guint, out_end: ptr guint) {.importc, cdecl.}  # 4.12
proc gtk_section_model_sections_changed*(self: GtkSectionModel, position: guint, n_items: guint) {.importc, cdecl.}  # 4.12

# --- gtkselectionfiltermodel.h ---
proc gtk_selection_filter_model_set_model*(self: GtkSelectionFilterModel, model: GtkSelectionModel) {.importc, cdecl.}

# --- gtkselectionmodel.h ---
proc gtk_selection_model_selection_changed*(model: GtkSelectionModel, position: guint, n_items: guint) {.importc, cdecl.}

# --- gtkseparator.h ---
proc gtk_separator_get_type*(): GType {.importc, cdecl.}

# --- gtksettings.h ---
proc gtk_settings_get_type*(): GType {.importc, cdecl.}

# --- gtkshortcut.h ---
proc gtk_shortcut_new_with_arguments*(trigger: GtkShortcutTrigger, action: GtkShortcutAction, format_string: cstring): GtkShortcut {.importc, cdecl, varargs.}

# --- gtkshortcutaction.h ---
proc gtk_callback_action_new*(callback: pointer, data: pointer, destroy: pointer): GtkShortcutAction {.importc, cdecl.}
proc gtk_shortcut_action_activate*(self: GtkShortcutAction, flags: cuint, widget: GtkWidget, args: GVariant): gboolean {.importc, cdecl.}
proc gtk_shortcut_action_print*(self: GtkShortcutAction, `string`: pointer) {.importc, cdecl.}

# --- gtkshortcutcontroller.h ---
proc gtk_shortcut_controller_get_type*(): GType {.importc, cdecl.}

# --- gtkshortcutlabel.h ---
proc gtk_shortcut_label_get_accelerator*(self: GtkShortcutLabel): cstring {.importc, cdecl.}
proc gtk_shortcut_label_get_disabled_text*(self: GtkShortcutLabel): cstring {.importc, cdecl.}
proc gtk_shortcut_label_get_type*(): GType {.importc, cdecl.}
proc gtk_shortcut_label_new*(accelerator: cstring): GtkWidget {.importc, cdecl.}
proc gtk_shortcut_label_set_accelerator*(self: GtkShortcutLabel, accelerator: cstring) {.importc, cdecl.}
proc gtk_shortcut_label_set_disabled_text*(self: GtkShortcutLabel, disabled_text: cstring) {.importc, cdecl.}

# --- gtkshortcutsgroup.h ---
proc gtk_shortcuts_group_get_type*(): GType {.importc, cdecl.}

# --- gtkshortcutssection.h ---
proc gtk_shortcuts_section_get_type*(): GType {.importc, cdecl.}

# --- gtkshortcutsshortcut.h ---
proc gtk_shortcuts_shortcut_get_type*(): GType {.importc, cdecl.}

# --- gtkshortcutswindow.h ---
proc gtk_shortcuts_window_get_type*(): GType {.importc, cdecl.}

# --- gtkshortcuttrigger.h ---
proc gtk_alternative_trigger_new*(first: GtkShortcutTrigger, second: GtkShortcutTrigger): GtkShortcutTrigger {.importc, cdecl.}
proc gtk_alternative_trigger_newv*(triggers: ptr GtkShortcutTrigger, n_triggers: csize_t): GtkShortcutTrigger {.importc, cdecl.}  # 4.24
proc gtk_keyval_trigger_new*(keyval: guint, modifiers: cint): GtkShortcutTrigger {.importc, cdecl.}
proc gtk_shortcut_trigger_compare*(trigger1: pointer, trigger2: pointer): cint {.importc, cdecl.}
proc gtk_shortcut_trigger_create_for_menu*(): GtkShortcutTrigger {.importc, cdecl.}  # 4.24
proc gtk_shortcut_trigger_create_with_aliases*(keyval: cuint, modifiers: cint): GtkShortcutTrigger {.importc, cdecl.}  # 4.24
proc gtk_shortcut_trigger_equal*(trigger1: pointer, trigger2: pointer): gboolean {.importc, cdecl.}
proc gtk_shortcut_trigger_print*(self: GtkShortcutTrigger, `string`: pointer) {.importc, cdecl.}
proc gtk_shortcut_trigger_print_label*(self: GtkShortcutTrigger, display: GdkDisplay, `string`: pointer): gboolean {.importc, cdecl.}
proc gtk_shortcut_trigger_to_label*(self: GtkShortcutTrigger, display: GdkDisplay): cstring {.importc, cdecl.}
proc gtk_shortcut_trigger_trigger*(self: GtkShortcutTrigger, event: GdkEvent, enable_mnemonics: gboolean): cint {.importc, cdecl.}

# --- gtksignallistitemfactory.h ---
proc gtk_signal_list_item_factory_get_type*(): GType {.importc, cdecl.}

# --- gtksizegroup.h ---
proc gtk_size_group_get_type*(): GType {.importc, cdecl.}

# --- gtksizerequest.h ---
proc gtk_distribute_natural_allocation*(extra_space: cint, n_requested_sizes: guint, sizes: GtkRequestedSize): cint {.importc, cdecl.}

# --- gtkslicelistmodel.h ---
proc gtk_slice_list_model_new*(model: GListModel, offset: guint, size: guint): GtkSliceListModel {.importc, cdecl.}
proc gtk_slice_list_model_set_model*(self: GtkSliceListModel, model: GListModel) {.importc, cdecl.}
proc gtk_slice_list_model_set_offset*(self: GtkSliceListModel, offset: guint) {.importc, cdecl.}
proc gtk_slice_list_model_set_size*(self: GtkSliceListModel, size: guint) {.importc, cdecl.}

# --- gtksnapshot.h ---
proc gtk_snapshot_append_conic_gradient*(snapshot: GtkSnapshot, bounds: graphene_rect_t, center: graphene_point_t, rotation: cfloat, stops: GskColorStop, n_stops: gsize) {.importc, cdecl.}
proc gtk_snapshot_append_fill*(snapshot: GtkSnapshot, path: GskPath, fill_rule: cint, color: ptr GdkRGBA) {.importc, cdecl.}  # 4.14
proc gtk_snapshot_append_inset_shadow*(snapshot: GtkSnapshot, outline: GskRoundedRect, color: ptr GdkRGBA, dx: cfloat, dy: cfloat, spread: cfloat, blur_radius: cfloat) {.importc, cdecl.}
proc gtk_snapshot_append_layout*(snapshot: GtkSnapshot, layout: PangoLayout, color: ptr GdkRGBA) {.importc, cdecl.}
proc gtk_snapshot_append_linear_gradient*(snapshot: GtkSnapshot, bounds: graphene_rect_t, start_point: graphene_point_t, end_point: graphene_point_t, stops: GskColorStop, n_stops: gsize) {.importc, cdecl.}
proc gtk_snapshot_append_outset_shadow*(snapshot: GtkSnapshot, outline: GskRoundedRect, color: ptr GdkRGBA, dx: cfloat, dy: cfloat, spread: cfloat, blur_radius: cfloat) {.importc, cdecl.}
proc gtk_snapshot_append_paste*(snapshot: GtkSnapshot, bounds: graphene_rect_t, nth: gsize) {.importc, cdecl.}  # 4.22
proc gtk_snapshot_append_radial_gradient*(snapshot: GtkSnapshot, bounds: graphene_rect_t, center: graphene_point_t, hradius: cfloat, vradius: cfloat, start: cfloat, `end`: cfloat, stops: GskColorStop, n_stops: gsize) {.importc, cdecl.}
proc gtk_snapshot_append_repeating_linear_gradient*(snapshot: GtkSnapshot, bounds: graphene_rect_t, start_point: graphene_point_t, end_point: graphene_point_t, stops: GskColorStop, n_stops: gsize) {.importc, cdecl.}
proc gtk_snapshot_append_repeating_radial_gradient*(snapshot: GtkSnapshot, bounds: graphene_rect_t, center: graphene_point_t, hradius: cfloat, vradius: cfloat, start: cfloat, `end`: cfloat, stops: GskColorStop, n_stops: gsize) {.importc, cdecl.}
proc gtk_snapshot_append_scaled_texture*(snapshot: GtkSnapshot, texture: GdkTexture, filter: cint, bounds: graphene_rect_t) {.importc, cdecl.}  # 4.10
proc gtk_snapshot_append_stroke*(snapshot: GtkSnapshot, path: GskPath, stroke: GskStroke, color: ptr GdkRGBA) {.importc, cdecl.}  # 4.14
proc gtk_snapshot_get_type*(): GType {.importc, cdecl.}
proc gtk_snapshot_perspective*(snapshot: GtkSnapshot, depth: cfloat) {.importc, cdecl.}
proc gtk_snapshot_push_blend*(snapshot: GtkSnapshot, blend_mode: cint) {.importc, cdecl.}
proc gtk_snapshot_push_color_matrix*(snapshot: GtkSnapshot, color_matrix: graphene_matrix_t, color_offset: graphene_vec4_t) {.importc, cdecl.}
proc gtk_snapshot_push_component_transfer*(snapshot: GtkSnapshot, red: GskComponentTransfer, green: GskComponentTransfer, blue: GskComponentTransfer, alpha: GskComponentTransfer) {.importc, cdecl.}  # 4.20
proc gtk_snapshot_push_composite*(snapshot: GtkSnapshot, op: cint) {.importc, cdecl.}  # 4.22
proc gtk_snapshot_push_copy*(snapshot: GtkSnapshot) {.importc, cdecl.}  # 4.22
proc gtk_snapshot_push_debug*(snapshot: GtkSnapshot, message: cstring) {.importc, cdecl, varargs.}
proc gtk_snapshot_push_fill*(snapshot: GtkSnapshot, path: GskPath, fill_rule: cint) {.importc, cdecl.}  # 4.14
proc gtk_snapshot_push_isolation*(snapshot: GtkSnapshot, features: cint) {.importc, cdecl.}  # 4.22
proc gtk_snapshot_push_mask*(snapshot: GtkSnapshot, mask_mode: cint) {.importc, cdecl.}  # 4.10
proc gtk_snapshot_push_repeat*(snapshot: GtkSnapshot, bounds: graphene_rect_t, child_bounds: graphene_rect_t) {.importc, cdecl.}
proc gtk_snapshot_push_rounded_clip*(snapshot: GtkSnapshot, bounds: GskRoundedRect) {.importc, cdecl.}
proc gtk_snapshot_push_shadow*(snapshot: GtkSnapshot, shadow: GskShadow, n_shadows: gsize) {.importc, cdecl.}
proc gtk_snapshot_push_stroke*(snapshot: GtkSnapshot, path: GskPath, stroke: GskStroke) {.importc, cdecl.}  # 4.14
proc gtk_snapshot_rotate_3d*(snapshot: GtkSnapshot, angle: cfloat, axis: graphene_vec3_t) {.importc, cdecl.}
proc gtk_snapshot_scale_3d*(snapshot: GtkSnapshot, factor_x: cfloat, factor_y: cfloat, factor_z: cfloat) {.importc, cdecl.}
proc gtk_snapshot_set_snap*(self: GtkSnapshot, snap: cint) {.importc, cdecl.}  # 4.24
proc gtk_snapshot_transform_matrix*(snapshot: GtkSnapshot, matrix: graphene_matrix_t) {.importc, cdecl.}
proc gtk_snapshot_translate_3d*(snapshot: GtkSnapshot, point: graphene_point3d_t) {.importc, cdecl.}

# --- gtksorter.h ---
proc gtk_sorter_compare*(self: GtkSorter, item1: pointer, item2: pointer): cint {.importc, cdecl.}

# --- gtksortlistmodel.h ---
proc gtk_sort_list_model_set_section_sorter*(self: GtkSortListModel, sorter: GtkSorter) {.importc, cdecl.}  # 4.12

# --- gtkspinbutton.h ---
proc gtk_spin_button_configure*(spin_button: GtkSpinButton, adjustment: GtkAdjustment, climb_rate: cdouble, digits: guint) {.importc, cdecl.}
proc gtk_spin_button_get_increments*(spin_button: GtkSpinButton, step: ptr cdouble, page: ptr cdouble) {.importc, cdecl.}
proc gtk_spin_button_get_type*(): GType {.importc, cdecl.}
proc gtk_spin_button_set_activates_default*(spin_button: GtkSpinButton, activates_default: gboolean) {.importc, cdecl.}  # 4.14
proc gtk_spin_button_set_climb_rate*(spin_button: GtkSpinButton, climb_rate: cdouble) {.importc, cdecl.}
proc gtk_spin_button_set_increments*(spin_button: GtkSpinButton, step: cdouble, page: cdouble) {.importc, cdecl.}
proc gtk_spin_button_set_numeric*(spin_button: GtkSpinButton, numeric: gboolean) {.importc, cdecl.}
proc gtk_spin_button_set_snap_to_ticks*(spin_button: GtkSpinButton, snap_to_ticks: gboolean) {.importc, cdecl.}
proc gtk_spin_button_set_update_policy*(spin_button: GtkSpinButton, policy: cint) {.importc, cdecl.}
proc gtk_spin_button_set_wrap*(spin_button: GtkSpinButton, wrap: gboolean) {.importc, cdecl.}
proc gtk_spin_button_spin*(spin_button: GtkSpinButton, direction: cint, increment: cdouble) {.importc, cdecl.}

# --- gtkspinner.h ---
proc gtk_spinner_get_type*(): GType {.importc, cdecl.}
proc gtk_spinner_set_spinning*(spinner: GtkSpinner, spinning: gboolean) {.importc, cdecl.}

# --- gtkstack.h ---
proc gtk_stack_get_page*(stack: GtkStack, child: GtkWidget): GtkStackPage {.importc, cdecl.}
proc gtk_stack_get_type*(): GType {.importc, cdecl.}
proc gtk_stack_page_get_type*(): GType {.importc, cdecl.}
proc gtk_stack_page_set_icon_name*(self: GtkStackPage, setting: cstring) {.importc, cdecl.}
proc gtk_stack_page_set_name*(self: GtkStackPage, setting: cstring) {.importc, cdecl.}
proc gtk_stack_page_set_needs_attention*(self: GtkStackPage, setting: gboolean) {.importc, cdecl.}
proc gtk_stack_page_set_title*(self: GtkStackPage, setting: cstring) {.importc, cdecl.}
proc gtk_stack_page_set_use_underline*(self: GtkStackPage, setting: gboolean) {.importc, cdecl.}
proc gtk_stack_page_set_visible*(self: GtkStackPage, visible: gboolean) {.importc, cdecl.}
proc gtk_stack_set_hhomogeneous*(stack: GtkStack, hhomogeneous: gboolean) {.importc, cdecl.}
proc gtk_stack_set_interpolate_size*(stack: GtkStack, interpolate_size: gboolean) {.importc, cdecl.}
proc gtk_stack_set_vhomogeneous*(stack: GtkStack, vhomogeneous: gboolean) {.importc, cdecl.}
proc gtk_stack_set_visible_child_full*(stack: GtkStack, name: cstring, transition: cint) {.importc, cdecl.}

# --- gtkstacksidebar.h ---
proc gtk_stack_sidebar_get_type*(): GType {.importc, cdecl.}
proc gtk_stack_sidebar_set_stack*(self: GtkStackSidebar, stack: GtkStack) {.importc, cdecl.}

# --- gtkstackswitcher.h ---
proc gtk_stack_switcher_get_type*(): GType {.importc, cdecl.}

# --- gtkstatusbar.h ---
proc gtk_statusbar_get_type*(): GType {.importc, cdecl.}

# --- gtkstringlist.h ---
proc gtk_string_list_find*(self: GtkStringList, `string`: cstring): guint {.importc, cdecl.}  # 4.18

# --- gtkstringsorter.h ---
proc gtk_string_sorter_set_collation*(self: GtkStringSorter, collation: cint) {.importc, cdecl.}  # 4.10

# --- gtkstylecontext.h ---
proc gtk_style_context_get_type*(): GType {.importc, cdecl.}

# --- gtkstyleprovider.h ---
proc gtk_style_context_remove_provider_for_display*(display: GdkDisplay, provider: GtkStyleProvider) {.importc, cdecl.}
proc gtk_style_provider_get_type*(): GType {.importc, cdecl.}

# --- gtksvg.h ---
proc gtk_svg_error_get_attribute*(error: GError): cstring {.importc, cdecl.}  # 4.22
proc gtk_svg_error_get_element*(error: GError): cstring {.importc, cdecl.}  # 4.22
proc gtk_svg_error_get_end*(error: GError): GtkSvgLocation {.importc, cdecl.}  # 4.22
proc gtk_svg_error_get_input*(error: GError): cstring {.importc, cdecl.}  # 4.24
proc gtk_svg_error_get_start*(error: GError): GtkSvgLocation {.importc, cdecl.}  # 4.22
proc gtk_svg_error_quark*(): GQuark {.importc, cdecl.}  # 4.22
proc gtk_svg_get_features*(self: GtkSvg): cint {.importc, cdecl.}  # 4.22
proc gtk_svg_get_overflow*(self: GtkSvg): cint {.importc, cdecl.}  # 4.24
proc gtk_svg_get_state*(self: GtkSvg): cuint {.importc, cdecl.}  # 4.22
proc gtk_svg_get_state_names*(self: GtkSvg, length: ptr cuint): ptr cstring {.importc, cdecl.}  # 4.22
proc gtk_svg_get_stylesheet*(self: GtkSvg): GBytes {.importc, cdecl.}  # 4.24
proc gtk_svg_get_weight*(self: GtkSvg): cdouble {.importc, cdecl.}  # 4.22
proc gtk_svg_load_from_bytes*(self: GtkSvg, bytes: GBytes) {.importc, cdecl.}  # 4.22
proc gtk_svg_load_from_resource*(self: GtkSvg, path: cstring) {.importc, cdecl.}  # 4.22
proc gtk_svg_new*(): GtkSvg {.importc, cdecl.}  # 4.22
proc gtk_svg_new_from_bytes*(bytes: GBytes): GtkSvg {.importc, cdecl.}  # 4.22
proc gtk_svg_new_from_resource*(path: cstring): GtkSvg {.importc, cdecl.}  # 4.22
proc gtk_svg_pause*(self: GtkSvg) {.importc, cdecl.}  # 4.22
proc gtk_svg_play*(self: GtkSvg) {.importc, cdecl.}  # 4.22
proc gtk_svg_serialize*(self: GtkSvg): GBytes {.importc, cdecl.}  # 4.22
proc gtk_svg_set_features*(self: GtkSvg, features: cint) {.importc, cdecl.}  # 4.22
proc gtk_svg_set_frame_clock*(self: GtkSvg, clock: GdkFrameClock) {.importc, cdecl.}  # 4.22
proc gtk_svg_set_overflow*(self: GtkSvg, overflow: cint) {.importc, cdecl.}  # 4.24
proc gtk_svg_set_settings*(self: GtkSvg, settings: GtkSettings) {.importc, cdecl.}  # 4.24
proc gtk_svg_set_state*(self: GtkSvg, state: cuint) {.importc, cdecl.}  # 4.22
proc gtk_svg_set_stylesheet*(self: GtkSvg, bytes: GBytes) {.importc, cdecl.}  # 4.24
proc gtk_svg_set_weight*(self: GtkSvg, weight: cdouble) {.importc, cdecl.}  # 4.22
proc gtk_svg_write_to_file*(self: GtkSvg, filename: cstring, error: ptr GError): gboolean {.importc, cdecl.}  # 4.22

# --- gtksvgwidget.h ---
proc gtk_svg_widget_get_state*(self: GtkSvgWidget): cuint {.importc, cdecl.}  # 4.24
proc gtk_svg_widget_get_stylesheet*(self: GtkSvgWidget): GBytes {.importc, cdecl.}  # 4.24
proc gtk_svg_widget_get_view*(self: GtkSvgWidget): cstring {.importc, cdecl.}  # 4.26
proc gtk_svg_widget_load_from_bytes*(self: GtkSvgWidget, bytes: GBytes) {.importc, cdecl.}  # 4.24
proc gtk_svg_widget_new*(): GtkSvgWidget {.importc, cdecl.}  # 4.24
proc gtk_svg_widget_set_state*(self: GtkSvgWidget, state: cuint) {.importc, cdecl.}  # 4.24
proc gtk_svg_widget_set_stylesheet*(self: GtkSvgWidget, bytes: GBytes) {.importc, cdecl.}  # 4.24
proc gtk_svg_widget_set_view*(self: GtkSvgWidget, view: cstring) {.importc, cdecl.}  # 4.26

# --- gtkswitch.h ---
proc gtk_switch_get_type*(): GType {.importc, cdecl.}

# --- gtksymbolicpaintable.h ---
proc gtk_symbolic_paintable_snapshot_symbolic*(paintable: GtkSymbolicPaintable, snapshot: GdkSnapshot, width: cdouble, height: cdouble, colors: ptr GdkRGBA, n_colors: gsize) {.importc, cdecl.}  # 4.6
proc gtk_symbolic_paintable_snapshot_with_weight*(paintable: GtkSymbolicPaintable, snapshot: GdkSnapshot, width: cdouble, height: cdouble, colors: ptr GdkRGBA, n_colors: gsize, weight: cdouble) {.importc, cdecl.}  # 4.22

# --- gtktext.h ---
proc gtk_text_compute_cursor_extents*(self: GtkText, position: gsize, strong: graphene_rect_t, weak: graphene_rect_t) {.importc, cdecl.}  # 4.4
proc gtk_text_get_buffer*(self: GtkText): GtkEntryBuffer {.importc, cdecl.}
proc gtk_text_get_type*(): GType {.importc, cdecl.}
proc gtk_text_set_activates_default*(self: GtkText, activates: gboolean) {.importc, cdecl.}
proc gtk_text_set_attributes*(self: GtkText, attrs: PangoAttrList) {.importc, cdecl.}
proc gtk_text_set_buffer*(self: GtkText, buffer: GtkEntryBuffer) {.importc, cdecl.}
proc gtk_text_set_enable_emoji_completion*(self: GtkText, enable_emoji_completion: gboolean) {.importc, cdecl.}
proc gtk_text_set_extra_menu*(self: GtkText, model: GMenuModel) {.importc, cdecl.}
proc gtk_text_set_input_hints*(self: GtkText, hints: cint) {.importc, cdecl.}
proc gtk_text_set_input_purpose*(self: GtkText, purpose: cint) {.importc, cdecl.}
proc gtk_text_set_invisible_char*(self: GtkText, ch: gunichar) {.importc, cdecl.}
proc gtk_text_set_max_length*(self: GtkText, length: cint) {.importc, cdecl.}
proc gtk_text_set_overwrite_mode*(self: GtkText, overwrite: gboolean) {.importc, cdecl.}
proc gtk_text_set_placeholder_text*(self: GtkText, text: cstring) {.importc, cdecl.}
proc gtk_text_set_propagate_text_width*(self: GtkText, propagate_text_width: gboolean) {.importc, cdecl.}
proc gtk_text_set_tabs*(self: GtkText, tabs: PangoTabArray) {.importc, cdecl.}
proc gtk_text_set_truncate_multiline*(self: GtkText, truncate_multiline: gboolean) {.importc, cdecl.}
proc gtk_text_set_visibility*(self: GtkText, visible: gboolean) {.importc, cdecl.}

# --- gtktextbuffer.h ---
proc gtk_text_buffer_add_commit_notify*(buffer: GtkTextBuffer, flags: cuint, commit_notify: pointer, user_data: pointer, destroy: pointer): guint {.importc, cdecl.}  # 4.16
proc gtk_text_buffer_get_type*(): GType {.importc, cdecl.}
proc gtk_text_buffer_insert_child_anchor*(buffer: GtkTextBuffer, iter: ptr GtkTextIter, anchor: GtkTextChildAnchor) {.importc, cdecl.}
proc gtk_text_buffer_remove_commit_notify*(buffer: GtkTextBuffer, commit_notify_handler: guint) {.importc, cdecl.}  # 4.16

# --- gtktextchild.h ---
proc gtk_text_child_anchor_get_type*(): GType {.importc, cdecl.}
proc gtk_text_child_anchor_get_widgets*(anchor: GtkTextChildAnchor, out_len: ptr guint): ptr GtkWidget {.importc, cdecl.}
proc gtk_text_child_anchor_new*(): GtkTextChildAnchor {.importc, cdecl.}
proc gtk_text_child_anchor_new_with_replacement*(character: cstring): GtkTextChildAnchor {.importc, cdecl.}  # 4.6

# --- gtktextiter.h ---
proc gtk_text_iter_assign*(iter: ptr GtkTextIter, other: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_iter_backward_find_char*(iter: ptr GtkTextIter, pred: pointer, user_data: pointer, limit: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_backward_visible_lines*(iter: ptr GtkTextIter, count: cint): gboolean {.importc, cdecl.}
proc gtk_text_iter_copy*(iter: ptr GtkTextIter): ptr GtkTextIter {.importc, cdecl.}
proc gtk_text_iter_ends_tag*(iter: ptr GtkTextIter, tag: GtkTextTag): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_find_char*(iter: ptr GtkTextIter, pred: pointer, user_data: pointer, limit: ptr GtkTextIter): gboolean {.importc, cdecl.}
proc gtk_text_iter_forward_to_tag_toggle_with_limit*(iter: ptr GtkTextIter, tag: GtkTextTag, limit: ptr GtkTextIter): gboolean {.importc, cdecl.}  # 4.26
proc gtk_text_iter_forward_visible_lines*(iter: ptr GtkTextIter, count: cint): gboolean {.importc, cdecl.}
proc gtk_text_iter_get_buffer*(iter: ptr GtkTextIter): GtkTextBuffer {.importc, cdecl.}
proc gtk_text_iter_get_marks*(iter: ptr GtkTextIter): ptr GSList {.importc, cdecl.}
proc gtk_text_iter_get_paintable*(iter: ptr GtkTextIter): GdkPaintable {.importc, cdecl.}
proc gtk_text_iter_get_tags*(iter: ptr GtkTextIter): ptr GSList {.importc, cdecl.}
proc gtk_text_iter_get_toggled_tags*(iter: ptr GtkTextIter, toggled_on: gboolean): ptr GSList {.importc, cdecl.}
proc gtk_text_iter_get_type*(): GType {.importc, cdecl.}
proc gtk_text_iter_has_tag*(iter: ptr GtkTextIter, tag: GtkTextTag): gboolean {.importc, cdecl.}
proc gtk_text_iter_order*(first: ptr GtkTextIter, second: ptr GtkTextIter) {.importc, cdecl.}
proc gtk_text_iter_starts_tag*(iter: ptr GtkTextIter, tag: GtkTextTag): gboolean {.importc, cdecl.}
proc gtk_text_iter_toggles_tag*(iter: ptr GtkTextIter, tag: GtkTextTag): gboolean {.importc, cdecl.}

# --- gtktextmark.h ---
proc gtk_text_mark_get_type*(): GType {.importc, cdecl.}

# --- gtktexttag.h ---
proc gtk_text_tag_changed*(tag: GtkTextTag, size_changed: gboolean) {.importc, cdecl.}
proc gtk_text_tag_get_type*(): GType {.importc, cdecl.}

# --- gtktexttagtable.h ---
proc gtk_text_tag_table_foreach*(table: GtkTextTagTable, `func`: pointer, data: pointer) {.importc, cdecl.}
proc gtk_text_tag_table_get_type*(): GType {.importc, cdecl.}

# --- gtktextview.h ---
proc gtk_text_view_get_type*(): GType {.importc, cdecl.}
proc gtk_text_view_get_visible_offset*(text_view: GtkTextView, x_offset: ptr cdouble, y_offset: ptr cdouble) {.importc, cdecl.}  # 4.18

# --- gtktogglebutton.h ---
proc gtk_toggle_button_get_type*(): GType {.importc, cdecl.}

# --- gtktreeexpander.h ---
proc gtk_tree_expander_set_child*(self: GtkTreeExpander, child: GtkWidget) {.importc, cdecl.}
proc gtk_tree_expander_set_hide_expander*(self: GtkTreeExpander, hide_expander: gboolean) {.importc, cdecl.}  # 4.10
proc gtk_tree_expander_set_indent_for_depth*(self: GtkTreeExpander, indent_for_depth: gboolean) {.importc, cdecl.}  # 4.10
proc gtk_tree_expander_set_indent_for_icon*(self: GtkTreeExpander, indent_for_icon: gboolean) {.importc, cdecl.}  # 4.6
proc gtk_tree_expander_set_list_row*(self: GtkTreeExpander, list_row: GtkTreeListRow) {.importc, cdecl.}

# --- gtktreelistmodel.h ---
proc gtk_tree_list_model_get_child_row*(self: GtkTreeListModel, position: guint): GtkTreeListRow {.importc, cdecl.}
proc gtk_tree_list_model_get_row*(self: GtkTreeListModel, position: guint): GtkTreeListRow {.importc, cdecl.}
proc gtk_tree_list_model_new*(root: GListModel, passthrough: gboolean, autoexpand: gboolean, create_func: pointer, user_data: pointer, user_destroy: pointer): GtkTreeListModel {.importc, cdecl.}
proc gtk_tree_list_model_set_autoexpand*(self: GtkTreeListModel, autoexpand: gboolean) {.importc, cdecl.}
proc gtk_tree_list_row_get_child_row*(self: GtkTreeListRow, position: guint): GtkTreeListRow {.importc, cdecl.}
proc gtk_tree_list_row_set_expanded*(self: GtkTreeListRow, expanded: gboolean) {.importc, cdecl.}

# --- gtktreelistrowsorter.h ---
proc gtk_tree_list_row_sorter_set_sorter*(self: GtkTreeListRowSorter, sorter: GtkSorter) {.importc, cdecl.}

# --- gtktreemodel.h ---
proc gtk_tree_iter_get_type*(): GType {.importc, cdecl.}
proc gtk_tree_model_get_type*(): GType {.importc, cdecl.}
proc gtk_tree_path_get_type*(): GType {.importc, cdecl.}
proc gtk_tree_row_reference_get_type*(): GType {.importc, cdecl.}

# --- gtktreemodelfilter.h ---
proc gtk_tree_model_filter_get_type*(): GType {.importc, cdecl.}

# --- gtktreemodelsort.h ---
proc gtk_tree_model_sort_get_type*(): GType {.importc, cdecl.}

# --- gtktreeselection.h ---
proc gtk_tree_selection_get_type*(): GType {.importc, cdecl.}

# --- gtktreesortable.h ---
proc gtk_tree_sortable_get_type*(): GType {.importc, cdecl.}

# --- gtktreestore.h ---
proc gtk_tree_store_get_type*(): GType {.importc, cdecl.}

# --- gtktreeview.h ---
proc gtk_tree_view_get_type*(): GType {.importc, cdecl.}

# --- gtktreeviewcolumn.h ---
proc gtk_tree_view_column_get_type*(): GType {.importc, cdecl.}

# --- gtkurilauncher.h ---
proc gtk_uri_launcher_can_launch*(self: GtkUriLauncher, parent: GtkWindow): gboolean {.importc, cdecl.}  # 4.20
proc gtk_uri_launcher_launch*(self: GtkUriLauncher, parent: GtkWindow, cancellable: pointer, callback: pointer, user_data: pointer) {.importc, cdecl.}  # 4.10
proc gtk_uri_launcher_launch_finish*(self: GtkUriLauncher, result: pointer, error: ptr GError): gboolean {.importc, cdecl.}  # 4.10
proc gtk_uri_launcher_set_uri*(self: GtkUriLauncher, uri: cstring) {.importc, cdecl.}  # 4.10

# --- gtkvideo.h ---
proc gtk_video_set_graphics_offload*(self: GtkVideo, enabled: cint) {.importc, cdecl.}  # 4.14

# --- gtkviewport.h ---
proc gtk_viewport_get_type*(): GType {.importc, cdecl.}
proc gtk_viewport_scroll_to*(viewport: GtkViewport, descendant: GtkWidget, scroll: GtkScrollInfo) {.importc, cdecl.}  # 4.12

# --- gtkvolumebutton.h ---
proc gtk_volume_button_get_type*(): GType {.importc, cdecl.}

# --- gtkwidget.h ---
proc gtk_requisition_copy*(requisition: GtkRequisition): GtkRequisition {.importc, cdecl.}
proc gtk_requisition_get_type*(): GType {.importc, cdecl.}
proc gtk_requisition_new*(): GtkRequisition {.importc, cdecl.}
proc gtk_widget_activate_action*(widget: GtkWidget, name: cstring, format_string: cstring): gboolean {.importc, cdecl, varargs.}
proc gtk_widget_activate_action_variant*(widget: GtkWidget, name: cstring, args: GVariant): gboolean {.importc, cdecl.}
proc gtk_widget_add_mnemonic_label*(widget: GtkWidget, label: GtkWidget) {.importc, cdecl.}
proc gtk_widget_add_tick_callback*(widget: GtkWidget, callback: pointer, user_data: pointer, notify: pointer): guint {.importc, cdecl.}
proc gtk_widget_allocate*(widget: GtkWidget, width: cint, height: cint, baseline: cint, transform: GskTransform) {.importc, cdecl.}
proc gtk_widget_allocate_detailed*(widget: GtkWidget, x: cint, y: cint, width: cint, height: cint, details: GtkAllocationDetails) {.importc, cdecl.}  # 4.26
proc gtk_widget_child_focus*(widget: GtkWidget, direction: cint): gboolean {.importc, cdecl.}
proc gtk_widget_class_add_binding*(widget_class: GtkWidgetClass, keyval: guint, mods: cint, callback: pointer, format_string: cstring) {.importc, cdecl, varargs.}
proc gtk_widget_class_add_binding_action*(widget_class: GtkWidgetClass, keyval: guint, mods: cint, action_name: cstring, format_string: cstring) {.importc, cdecl, varargs.}
proc gtk_widget_class_add_binding_signal*(widget_class: GtkWidgetClass, keyval: guint, mods: cint, signal: cstring, format_string: cstring) {.importc, cdecl, varargs.}
proc gtk_widget_class_add_shortcut*(widget_class: GtkWidgetClass, shortcut: GtkShortcut) {.importc, cdecl.}
proc gtk_widget_class_bind_template_callback_full*(widget_class: GtkWidgetClass, callback_name: cstring, callback_symbol: pointer) {.importc, cdecl.}
proc gtk_widget_class_bind_template_child_full*(widget_class: GtkWidgetClass, name: cstring, internal_child: gboolean, struct_offset: gssize) {.importc, cdecl.}
proc gtk_widget_class_install_action*(widget_class: GtkWidgetClass, action_name: cstring, parameter_type: cstring, activate: pointer) {.importc, cdecl.}
proc gtk_widget_class_install_property_action*(widget_class: GtkWidgetClass, action_name: cstring, property_name: cstring) {.importc, cdecl.}
proc gtk_widget_class_query_action*(widget_class: GtkWidgetClass, index: guint, owner: ptr GType, action_name: ptr cstring, parameter_type: ptr GVariantType, property_name: ptr cstring): gboolean {.importc, cdecl.}
proc gtk_widget_class_set_accessible_role*(widget_class: GtkWidgetClass, accessible_role: cint) {.importc, cdecl.}
proc gtk_widget_class_set_activate_signal*(widget_class: GtkWidgetClass, signal_id: guint) {.importc, cdecl.}
proc gtk_widget_class_set_activate_signal_from_name*(widget_class: GtkWidgetClass, signal_name: cstring) {.importc, cdecl.}
proc gtk_widget_class_set_css_name*(widget_class: GtkWidgetClass, name: cstring) {.importc, cdecl.}
proc gtk_widget_class_set_layout_manager_type*(widget_class: GtkWidgetClass, `type`: GType) {.importc, cdecl.}
proc gtk_widget_class_set_template*(widget_class: GtkWidgetClass, template_bytes: GBytes) {.importc, cdecl.}
proc gtk_widget_class_set_template_from_resource*(widget_class: GtkWidgetClass, resource_name: cstring) {.importc, cdecl.}
proc gtk_widget_class_set_template_scope*(widget_class: GtkWidgetClass, scope: GtkBuilderScope) {.importc, cdecl.}
proc gtk_widget_compute_bounds*(widget: GtkWidget, target: GtkWidget, out_bounds: graphene_rect_t): gboolean {.importc, cdecl.}
proc gtk_widget_compute_expand*(widget: GtkWidget, orientation: cint): gboolean {.importc, cdecl.}
proc gtk_widget_compute_point*(widget: GtkWidget, target: GtkWidget, point: graphene_point_t, out_point: graphene_point_t): gboolean {.importc, cdecl.}
proc gtk_widget_compute_transform*(widget: GtkWidget, target: GtkWidget, out_transform: graphene_matrix_t): gboolean {.importc, cdecl.}
proc gtk_widget_contains*(widget: GtkWidget, x: cdouble, y: cdouble): gboolean {.importc, cdecl.}
proc gtk_widget_create_pango_context*(widget: GtkWidget): PangoContext {.importc, cdecl.}
proc gtk_widget_create_pango_layout*(widget: GtkWidget, text: cstring): PangoLayout {.importc, cdecl.}
proc gtk_widget_dispose_template*(widget: GtkWidget, widget_type: GType) {.importc, cdecl.}  # 4.8
proc gtk_widget_get_clipboard*(widget: GtkWidget): GdkClipboard {.importc, cdecl.}
proc gtk_widget_get_color*(widget: GtkWidget, color: ptr GdkRGBA) {.importc, cdecl.}  # 4.10
proc gtk_widget_get_css_name*(self: GtkWidget): cstring {.importc, cdecl.}
proc gtk_widget_get_limit_events*(widget: GtkWidget): gboolean {.importc, cdecl.}  # 4.18
proc gtk_widget_get_pango_context*(widget: GtkWidget): PangoContext {.importc, cdecl.}
proc gtk_widget_get_preferred_size*(widget: GtkWidget, minimum_size: GtkRequisition, natural_size: GtkRequisition) {.importc, cdecl.}
proc gtk_widget_get_primary_clipboard*(widget: GtkWidget): GdkClipboard {.importc, cdecl.}
proc gtk_widget_get_size*(widget: GtkWidget, orientation: cint): cint {.importc, cdecl.}
proc gtk_widget_get_template_child*(widget: GtkWidget, widget_type: GType, name: cstring): GObject {.importc, cdecl.}
proc gtk_widget_get_type*(): GType {.importc, cdecl.}
proc gtk_widget_insert_after*(widget: GtkWidget, parent: GtkWidget, previous_sibling: GtkWidget) {.importc, cdecl.}
proc gtk_widget_insert_before*(widget: GtkWidget, parent: GtkWidget, next_sibling: GtkWidget) {.importc, cdecl.}
proc gtk_widget_is_ancestor*(widget: GtkWidget, ancestor: GtkWidget): gboolean {.importc, cdecl.}
proc gtk_widget_keynav_failed*(widget: GtkWidget, direction: cint): gboolean {.importc, cdecl.}
proc gtk_widget_measure*(widget: GtkWidget, orientation: cint, for_size: cint, minimum: ptr cint, natural: ptr cint, minimum_baseline: ptr cint, natural_baseline: ptr cint) {.importc, cdecl.}
proc gtk_widget_mnemonic_activate*(widget: GtkWidget, group_cycling: gboolean): gboolean {.importc, cdecl.}
proc gtk_widget_pick*(widget: GtkWidget, x: cdouble, y: cdouble, flags: cuint): GtkWidget {.importc, cdecl.}
proc gtk_widget_remove_mnemonic_label*(widget: GtkWidget, label: GtkWidget) {.importc, cdecl.}
proc gtk_widget_remove_tick_callback*(widget: GtkWidget, id: guint) {.importc, cdecl.}
proc gtk_widget_set_can_target*(widget: GtkWidget, can_target: gboolean) {.importc, cdecl.}
proc gtk_widget_set_child_visible*(widget: GtkWidget, child_visible: gboolean) {.importc, cdecl.}
proc gtk_widget_set_css_classes*(widget: GtkWidget, classes: ptr cstring) {.importc, cdecl.}
proc gtk_widget_set_cursor*(widget: GtkWidget, cursor: GdkCursor) {.importc, cdecl.}
proc gtk_widget_set_cursor_from_name*(widget: GtkWidget, name: cstring) {.importc, cdecl.}
proc gtk_widget_set_direction*(widget: GtkWidget, dir: cint) {.importc, cdecl.}
proc gtk_widget_set_focus_child*(widget: GtkWidget, child: GtkWidget) {.importc, cdecl.}
proc gtk_widget_set_focus_on_click*(widget: GtkWidget, focus_on_click: gboolean) {.importc, cdecl.}
proc gtk_widget_set_focusable*(widget: GtkWidget, focusable: gboolean) {.importc, cdecl.}
proc gtk_widget_set_font_map*(widget: GtkWidget, font_map: pointer) {.importc, cdecl.}
proc gtk_widget_set_has_tooltip*(widget: GtkWidget, has_tooltip: gboolean) {.importc, cdecl.}
proc gtk_widget_set_hexpand_set*(widget: GtkWidget, `set`: gboolean) {.importc, cdecl.}
proc gtk_widget_set_layout_manager*(widget: GtkWidget, layout_manager: GtkLayoutManager) {.importc, cdecl.}
proc gtk_widget_set_limit_events*(widget: GtkWidget, limit_events: gboolean) {.importc, cdecl.}  # 4.18
proc gtk_widget_set_opacity*(widget: GtkWidget, opacity: cdouble) {.importc, cdecl.}
proc gtk_widget_set_overflow*(widget: GtkWidget, overflow: cint) {.importc, cdecl.}
proc gtk_widget_set_parent*(widget: GtkWidget, parent: GtkWidget) {.importc, cdecl.}
proc gtk_widget_set_receives_default*(widget: GtkWidget, receives_default: gboolean) {.importc, cdecl.}
proc gtk_widget_set_state_flags*(widget: GtkWidget, flags: cuint, clear: gboolean) {.importc, cdecl.}
proc gtk_widget_set_vexpand_set*(widget: GtkWidget, `set`: gboolean) {.importc, cdecl.}
proc gtk_widget_size_allocate*(widget: GtkWidget, allocation: GtkAllocation, baseline: cint) {.importc, cdecl.}
proc gtk_widget_snapshot_child*(widget: GtkWidget, child: GtkWidget, snapshot: GtkSnapshot) {.importc, cdecl.}
proc gtk_widget_unset_state_flags*(widget: GtkWidget, flags: cuint) {.importc, cdecl.}

# --- gtkwidgetpaintable.h ---
proc gtk_widget_paintable_set_widget*(self: GtkWidgetPaintable, widget: GtkWidget) {.importc, cdecl.}

# --- gtkwindow.h ---
proc gtk_window_fullscreen_on_monitor*(window: GtkWindow, monitor: GdkMonitor) {.importc, cdecl.}
proc gtk_window_get_application*(window: GtkWindow): GtkApplication {.importc, cdecl.}
proc gtk_window_get_default_widget*(window: GtkWindow): GtkWidget {.importc, cdecl.}
proc gtk_window_get_focus*(window: GtkWindow): GtkWidget {.importc, cdecl.}
proc gtk_window_get_gravity*(window: GtkWindow): cint {.importc, cdecl.}  # 4.20
proc gtk_window_get_group*(window: GtkWindow): GtkWindowGroup {.importc, cdecl.}
proc gtk_window_get_toplevels*(): GListModel {.importc, cdecl.}
proc gtk_window_set_application*(window: GtkWindow, application: GtkApplication) {.importc, cdecl.}
proc gtk_window_set_default_widget*(window: GtkWindow, default_widget: GtkWidget) {.importc, cdecl.}
proc gtk_window_set_destroy_with_parent*(window: GtkWindow, setting: gboolean) {.importc, cdecl.}
proc gtk_window_set_display*(window: GtkWindow, display: GdkDisplay) {.importc, cdecl.}
proc gtk_window_set_focus*(window: GtkWindow, focus: GtkWidget) {.importc, cdecl.}
proc gtk_window_set_focus_visible*(window: GtkWindow, setting: gboolean) {.importc, cdecl.}
proc gtk_window_set_gravity*(window: GtkWindow, gravity: cint) {.importc, cdecl.}  # 4.20
proc gtk_window_set_handle_menubar_accel*(window: GtkWindow, handle_menubar_accel: gboolean) {.importc, cdecl.}  # 4.2
proc gtk_window_set_hide_on_close*(window: GtkWindow, setting: gboolean) {.importc, cdecl.}
proc gtk_window_set_mnemonics_visible*(window: GtkWindow, setting: gboolean) {.importc, cdecl.}
proc gtk_window_set_startup_id*(window: GtkWindow, startup_id: cstring) {.importc, cdecl.}

# --- gtkwindowcontrols.h ---
proc gtk_window_controls_get_use_native_controls*(self: GtkWindowControls): gboolean {.importc, cdecl.}  # 4.18
proc gtk_window_controls_set_use_native_controls*(self: GtkWindowControls, setting: gboolean) {.importc, cdecl.}  # 4.18

# --- gtkwindowgroup.h ---
proc gtk_window_group_get_type*(): GType {.importc, cdecl.}


# ============================================================================
# CAIRO — рисование (ядро cairo.h: контекст, пути, источники, паттерны, текст, матрицы)
# ============================================================================
# Нужно для GtkDrawingArea; сгенерировано по заголовкам Cairo.
# Правила отображения типов C -> Nim:
#   GObject-классы -> одноимённые алиасы pointer;  enum -> cint, флаги -> cuint;
#   указатели на функции -> pointer;  структуры по значению (graphene_*, GskRoundedRect...)
#   не поддерживаются — такие функции пропущены.
# Комментарий "# 4.NN" — версия GTK, в которой появилась функция (если указана
# в заголовке). Объявления «ленивые»: символ линкуется только при вызове.
# ============================================================================


# --- cairo.h ---
proc cairo_append_path*(cr: cairo_t, path: pointer) {.importc, cdecl.}
proc cairo_arc*(cr: cairo_t, xc: cdouble, yc: cdouble, radius: cdouble, angle1: cdouble, angle2: cdouble) {.importc, cdecl.}
proc cairo_arc_negative*(cr: cairo_t, xc: cdouble, yc: cdouble, radius: cdouble, angle1: cdouble, angle2: cdouble) {.importc, cdecl.}
proc cairo_clip*(cr: cairo_t) {.importc, cdecl.}
proc cairo_clip_extents*(cr: cairo_t, x1: ptr cdouble, y1: ptr cdouble, x2: ptr cdouble, y2: ptr cdouble) {.importc, cdecl.}
proc cairo_clip_preserve*(cr: cairo_t) {.importc, cdecl.}
proc cairo_close_path*(cr: cairo_t) {.importc, cdecl.}
proc cairo_copy_clip_rectangle_list*(cr: cairo_t): pointer {.importc, cdecl.}
proc cairo_copy_page*(cr: cairo_t) {.importc, cdecl.}
proc cairo_copy_path*(cr: cairo_t): pointer {.importc, cdecl.}
proc cairo_copy_path_flat*(cr: cairo_t): pointer {.importc, cdecl.}
proc cairo_create*(target: cairo_surface_t): cairo_t {.importc, cdecl.}
proc cairo_curve_to*(cr: cairo_t, x1: cdouble, y1: cdouble, x2: cdouble, y2: cdouble, x3: cdouble, y3: cdouble) {.importc, cdecl.}
proc cairo_debug_reset_static_data*() {.importc, cdecl.}
proc cairo_destroy*(cr: cairo_t) {.importc, cdecl.}
proc cairo_device_acquire*(device: pointer): cint {.importc, cdecl.}
proc cairo_device_destroy*(device: pointer) {.importc, cdecl.}
proc cairo_device_finish*(device: pointer) {.importc, cdecl.}
proc cairo_device_flush*(device: pointer) {.importc, cdecl.}
proc cairo_device_get_reference_count*(device: pointer): cuint {.importc, cdecl.}
proc cairo_device_get_type*(device: pointer): cint {.importc, cdecl.}
proc cairo_device_get_user_data*(device: pointer, key: pointer): pointer {.importc, cdecl.}
proc cairo_device_observer_elapsed*(abstract_device: pointer): cdouble {.importc, cdecl.}
proc cairo_device_observer_fill_elapsed*(abstract_device: pointer): cdouble {.importc, cdecl.}
proc cairo_device_observer_glyphs_elapsed*(abstract_device: pointer): cdouble {.importc, cdecl.}
proc cairo_device_observer_mask_elapsed*(abstract_device: pointer): cdouble {.importc, cdecl.}
proc cairo_device_observer_paint_elapsed*(abstract_device: pointer): cdouble {.importc, cdecl.}
proc cairo_device_observer_print*(abstract_device: pointer, write_func: pointer, closure: pointer): cint {.importc, cdecl.}
proc cairo_device_observer_stroke_elapsed*(abstract_device: pointer): cdouble {.importc, cdecl.}
proc cairo_device_reference*(device: pointer): pointer {.importc, cdecl.}
proc cairo_device_release*(device: pointer) {.importc, cdecl.}
proc cairo_device_set_user_data*(device: pointer, key: pointer, user_data: pointer, destroy: pointer): cint {.importc, cdecl.}
proc cairo_device_status*(device: pointer): cint {.importc, cdecl.}
proc cairo_device_to_user*(cr: cairo_t, x: ptr cdouble, y: ptr cdouble) {.importc, cdecl.}
proc cairo_device_to_user_distance*(cr: cairo_t, dx: ptr cdouble, dy: ptr cdouble) {.importc, cdecl.}
proc cairo_fill*(cr: cairo_t) {.importc, cdecl.}
proc cairo_fill_extents*(cr: cairo_t, x1: ptr cdouble, y1: ptr cdouble, x2: ptr cdouble, y2: ptr cdouble) {.importc, cdecl.}
proc cairo_fill_preserve*(cr: cairo_t) {.importc, cdecl.}
proc cairo_font_extents*(cr: cairo_t, extents: pointer) {.importc, cdecl.}
proc cairo_font_face_destroy*(font_face: pointer) {.importc, cdecl.}
proc cairo_font_face_get_reference_count*(font_face: pointer): cuint {.importc, cdecl.}
proc cairo_font_face_get_type*(font_face: pointer): cint {.importc, cdecl.}
proc cairo_font_face_get_user_data*(font_face: pointer, key: pointer): pointer {.importc, cdecl.}
proc cairo_font_face_reference*(font_face: pointer): pointer {.importc, cdecl.}
proc cairo_font_face_set_user_data*(font_face: pointer, key: pointer, user_data: pointer, destroy: pointer): cint {.importc, cdecl.}
proc cairo_font_face_status*(font_face: pointer): cint {.importc, cdecl.}
proc cairo_font_options_copy*(original: pointer): pointer {.importc, cdecl.}
proc cairo_font_options_create*(): pointer {.importc, cdecl.}
proc cairo_font_options_destroy*(options: pointer) {.importc, cdecl.}
proc cairo_font_options_equal*(options: pointer, other: pointer): cint {.importc, cdecl.}
proc cairo_font_options_get_antialias*(options: pointer): cint {.importc, cdecl.}
proc cairo_font_options_get_color_mode*(options: pointer): cint {.importc, cdecl.}
proc cairo_font_options_get_color_palette*(options: pointer): cuint {.importc, cdecl.}
proc cairo_font_options_get_custom_palette_color*(options: pointer, index: cuint, red: ptr cdouble, green: ptr cdouble, blue: ptr cdouble, alpha: ptr cdouble): cint {.importc, cdecl.}
proc cairo_font_options_get_hint_metrics*(options: pointer): cint {.importc, cdecl.}
proc cairo_font_options_get_hint_style*(options: pointer): cint {.importc, cdecl.}
proc cairo_font_options_get_subpixel_order*(options: pointer): cint {.importc, cdecl.}
proc cairo_font_options_get_variations*(options: pointer): cstring {.importc, cdecl.}
proc cairo_font_options_hash*(options: pointer): culong {.importc, cdecl.}
proc cairo_font_options_merge*(options: pointer, other: pointer) {.importc, cdecl.}
proc cairo_font_options_set_antialias*(options: pointer, antialias: cint) {.importc, cdecl.}
proc cairo_font_options_set_color_mode*(options: pointer, color_mode: cint) {.importc, cdecl.}
proc cairo_font_options_set_color_palette*(options: pointer, palette_index: cuint) {.importc, cdecl.}
proc cairo_font_options_set_custom_palette_color*(options: pointer, index: cuint, red: cdouble, green: cdouble, blue: cdouble, alpha: cdouble) {.importc, cdecl.}
proc cairo_font_options_set_hint_metrics*(options: pointer, hint_metrics: cint) {.importc, cdecl.}
proc cairo_font_options_set_hint_style*(options: pointer, hint_style: cint) {.importc, cdecl.}
proc cairo_font_options_set_subpixel_order*(options: pointer, subpixel_order: cint) {.importc, cdecl.}
proc cairo_font_options_set_variations*(options: pointer, variations: cstring) {.importc, cdecl.}
proc cairo_font_options_status*(options: pointer): cint {.importc, cdecl.}
proc cairo_format_stride_for_width*(format: cint, width: cint): cint {.importc, cdecl.}
proc cairo_get_antialias*(cr: cairo_t): cint {.importc, cdecl.}
proc cairo_get_current_point*(cr: cairo_t, x: ptr cdouble, y: ptr cdouble) {.importc, cdecl.}
proc cairo_get_dash*(cr: cairo_t, dashes: ptr cdouble, offset: ptr cdouble) {.importc, cdecl.}
proc cairo_get_dash_count*(cr: cairo_t): cint {.importc, cdecl.}
proc cairo_get_fill_rule*(cr: cairo_t): cint {.importc, cdecl.}
proc cairo_get_font_face*(cr: cairo_t): pointer {.importc, cdecl.}
proc cairo_get_font_matrix*(cr: cairo_t, matrix: pointer) {.importc, cdecl.}
proc cairo_get_font_options*(cr: cairo_t, options: pointer) {.importc, cdecl.}
proc cairo_get_group_target*(cr: cairo_t): cairo_surface_t {.importc, cdecl.}
proc cairo_get_hairline*(cr: cairo_t): cint {.importc, cdecl.}
proc cairo_get_line_cap*(cr: cairo_t): cint {.importc, cdecl.}
proc cairo_get_line_join*(cr: cairo_t): cint {.importc, cdecl.}
proc cairo_get_line_width*(cr: cairo_t): cdouble {.importc, cdecl.}
proc cairo_get_matrix*(cr: cairo_t, matrix: pointer) {.importc, cdecl.}
proc cairo_get_miter_limit*(cr: cairo_t): cdouble {.importc, cdecl.}
proc cairo_get_operator*(cr: cairo_t): cint {.importc, cdecl.}
proc cairo_get_reference_count*(cr: cairo_t): cuint {.importc, cdecl.}
proc cairo_get_scaled_font*(cr: cairo_t): pointer {.importc, cdecl.}
proc cairo_get_source*(cr: cairo_t): pointer {.importc, cdecl.}
proc cairo_get_target*(cr: cairo_t): cairo_surface_t {.importc, cdecl.}
proc cairo_get_tolerance*(cr: cairo_t): cdouble {.importc, cdecl.}
proc cairo_get_user_data*(cr: cairo_t, key: pointer): pointer {.importc, cdecl.}
proc cairo_glyph_allocate*(num_glyphs: cint): pointer {.importc, cdecl.}
proc cairo_glyph_extents*(cr: cairo_t, glyphs: pointer, num_glyphs: cint, extents: pointer) {.importc, cdecl.}
proc cairo_glyph_free*(glyphs: pointer) {.importc, cdecl.}
proc cairo_glyph_path*(cr: cairo_t, glyphs: pointer, num_glyphs: cint) {.importc, cdecl.}
proc cairo_has_current_point*(cr: cairo_t): cint {.importc, cdecl.}
proc cairo_identity_matrix*(cr: cairo_t) {.importc, cdecl.}
proc cairo_image_surface_create*(format: cint, width: cint, height: cint): cairo_surface_t {.importc, cdecl.}
proc cairo_image_surface_create_for_data*(data: ptr uint8, format: cint, width: cint, height: cint, stride: cint): cairo_surface_t {.importc, cdecl.}
proc cairo_image_surface_create_from_png*(filename: cstring): cairo_surface_t {.importc, cdecl.}
proc cairo_image_surface_create_from_png_stream*(read_func: pointer, closure: pointer): cairo_surface_t {.importc, cdecl.}
proc cairo_image_surface_get_data*(surface: cairo_surface_t): ptr uint8 {.importc, cdecl.}
proc cairo_image_surface_get_format*(surface: cairo_surface_t): cint {.importc, cdecl.}
proc cairo_image_surface_get_height*(surface: cairo_surface_t): cint {.importc, cdecl.}
proc cairo_image_surface_get_stride*(surface: cairo_surface_t): cint {.importc, cdecl.}
proc cairo_image_surface_get_width*(surface: cairo_surface_t): cint {.importc, cdecl.}
proc cairo_in_clip*(cr: cairo_t, x: cdouble, y: cdouble): cint {.importc, cdecl.}
proc cairo_in_fill*(cr: cairo_t, x: cdouble, y: cdouble): cint {.importc, cdecl.}
proc cairo_in_stroke*(cr: cairo_t, x: cdouble, y: cdouble): cint {.importc, cdecl.}
proc cairo_mask*(cr: cairo_t, pattern: pointer) {.importc, cdecl.}
proc cairo_mask_surface*(cr: cairo_t, surface: cairo_surface_t, surface_x: cdouble, surface_y: cdouble) {.importc, cdecl.}
proc cairo_matrix_init*(matrix: pointer, xx: cdouble, yx: cdouble, xy: cdouble, yy: cdouble, x0: cdouble, y0: cdouble) {.importc, cdecl.}
proc cairo_matrix_init_identity*(matrix: pointer) {.importc, cdecl.}
proc cairo_matrix_init_rotate*(matrix: pointer, radians: cdouble) {.importc, cdecl.}
proc cairo_matrix_init_scale*(matrix: pointer, sx: cdouble, sy: cdouble) {.importc, cdecl.}
proc cairo_matrix_init_translate*(matrix: pointer, tx: cdouble, ty: cdouble) {.importc, cdecl.}
proc cairo_matrix_invert*(matrix: pointer): cint {.importc, cdecl.}
proc cairo_matrix_multiply*(result: pointer, a: pointer, b: pointer) {.importc, cdecl.}
proc cairo_matrix_rotate*(matrix: pointer, radians: cdouble) {.importc, cdecl.}
proc cairo_matrix_scale*(matrix: pointer, sx: cdouble, sy: cdouble) {.importc, cdecl.}
proc cairo_matrix_transform_distance*(matrix: pointer, dx: ptr cdouble, dy: ptr cdouble) {.importc, cdecl.}
proc cairo_matrix_transform_point*(matrix: pointer, x: ptr cdouble, y: ptr cdouble) {.importc, cdecl.}
proc cairo_matrix_translate*(matrix: pointer, tx: cdouble, ty: cdouble) {.importc, cdecl.}
proc cairo_mesh_pattern_begin_patch*(pattern: pointer) {.importc, cdecl.}
proc cairo_mesh_pattern_curve_to*(pattern: pointer, x1: cdouble, y1: cdouble, x2: cdouble, y2: cdouble, x3: cdouble, y3: cdouble) {.importc, cdecl.}
proc cairo_mesh_pattern_end_patch*(pattern: pointer) {.importc, cdecl.}
proc cairo_mesh_pattern_get_control_point*(pattern: pointer, patch_num: cuint, point_num: cuint, x: ptr cdouble, y: ptr cdouble): cint {.importc, cdecl.}
proc cairo_mesh_pattern_get_corner_color_rgba*(pattern: pointer, patch_num: cuint, corner_num: cuint, red: ptr cdouble, green: ptr cdouble, blue: ptr cdouble, alpha: ptr cdouble): cint {.importc, cdecl.}
proc cairo_mesh_pattern_get_patch_count*(pattern: pointer, count: ptr cuint): cint {.importc, cdecl.}
proc cairo_mesh_pattern_get_path*(pattern: pointer, patch_num: cuint): pointer {.importc, cdecl.}
proc cairo_mesh_pattern_line_to*(pattern: pointer, x: cdouble, y: cdouble) {.importc, cdecl.}
proc cairo_mesh_pattern_move_to*(pattern: pointer, x: cdouble, y: cdouble) {.importc, cdecl.}
proc cairo_mesh_pattern_set_control_point*(pattern: pointer, point_num: cuint, x: cdouble, y: cdouble) {.importc, cdecl.}
proc cairo_mesh_pattern_set_corner_color_rgb*(pattern: pointer, corner_num: cuint, red: cdouble, green: cdouble, blue: cdouble) {.importc, cdecl.}
proc cairo_mesh_pattern_set_corner_color_rgba*(pattern: pointer, corner_num: cuint, red: cdouble, green: cdouble, blue: cdouble, alpha: cdouble) {.importc, cdecl.}
proc cairo_new_path*(cr: cairo_t) {.importc, cdecl.}
proc cairo_new_sub_path*(cr: cairo_t) {.importc, cdecl.}
proc cairo_paint_with_alpha*(cr: cairo_t, alpha: cdouble) {.importc, cdecl.}
proc cairo_path_destroy*(path: pointer) {.importc, cdecl.}
proc cairo_path_extents*(cr: cairo_t, x1: ptr cdouble, y1: ptr cdouble, x2: ptr cdouble, y2: ptr cdouble) {.importc, cdecl.}
proc cairo_pattern_add_color_stop_rgb*(pattern: pointer, offset: cdouble, red: cdouble, green: cdouble, blue: cdouble) {.importc, cdecl.}
proc cairo_pattern_add_color_stop_rgba*(pattern: pointer, offset: cdouble, red: cdouble, green: cdouble, blue: cdouble, alpha: cdouble) {.importc, cdecl.}
proc cairo_pattern_create_for_surface*(surface: cairo_surface_t): pointer {.importc, cdecl.}
proc cairo_pattern_create_linear*(x0: cdouble, y0: cdouble, x1: cdouble, y1: cdouble): pointer {.importc, cdecl.}
proc cairo_pattern_create_mesh*(): pointer {.importc, cdecl.}
proc cairo_pattern_create_radial*(cx0: cdouble, cy0: cdouble, radius0: cdouble, cx1: cdouble, cy1: cdouble, radius1: cdouble): pointer {.importc, cdecl.}
proc cairo_pattern_create_raster_source*(user_data: pointer, content: cint, width: cint, height: cint): pointer {.importc, cdecl.}
proc cairo_pattern_create_rgb*(red: cdouble, green: cdouble, blue: cdouble): pointer {.importc, cdecl.}
proc cairo_pattern_create_rgba*(red: cdouble, green: cdouble, blue: cdouble, alpha: cdouble): pointer {.importc, cdecl.}
proc cairo_pattern_destroy*(pattern: pointer) {.importc, cdecl.}
proc cairo_pattern_get_color_stop_count*(pattern: pointer, count: ptr cint): cint {.importc, cdecl.}
proc cairo_pattern_get_color_stop_rgba*(pattern: pointer, index: cint, offset: ptr cdouble, red: ptr cdouble, green: ptr cdouble, blue: ptr cdouble, alpha: ptr cdouble): cint {.importc, cdecl.}
proc cairo_pattern_get_dither*(pattern: pointer): cint {.importc, cdecl.}
proc cairo_pattern_get_extend*(pattern: pointer): cint {.importc, cdecl.}
proc cairo_pattern_get_filter*(pattern: pointer): cint {.importc, cdecl.}
proc cairo_pattern_get_linear_points*(pattern: pointer, x0: ptr cdouble, y0: ptr cdouble, x1: ptr cdouble, y1: ptr cdouble): cint {.importc, cdecl.}
proc cairo_pattern_get_matrix*(pattern: pointer, matrix: pointer) {.importc, cdecl.}
proc cairo_pattern_get_radial_circles*(pattern: pointer, x0: ptr cdouble, y0: ptr cdouble, r0: ptr cdouble, x1: ptr cdouble, y1: ptr cdouble, r1: ptr cdouble): cint {.importc, cdecl.}
proc cairo_pattern_get_reference_count*(pattern: pointer): cuint {.importc, cdecl.}
proc cairo_pattern_get_rgba*(pattern: pointer, red: ptr cdouble, green: ptr cdouble, blue: ptr cdouble, alpha: ptr cdouble): cint {.importc, cdecl.}
proc cairo_pattern_get_surface*(pattern: pointer, surface: ptr cairo_surface_t): cint {.importc, cdecl.}
proc cairo_pattern_get_type*(pattern: pointer): cint {.importc, cdecl.}
proc cairo_pattern_get_user_data*(pattern: pointer, key: pointer): pointer {.importc, cdecl.}
proc cairo_pattern_reference*(pattern: pointer): pointer {.importc, cdecl.}
proc cairo_pattern_set_dither*(pattern: pointer, dither: cint) {.importc, cdecl.}
proc cairo_pattern_set_extend*(pattern: pointer, extend: cint) {.importc, cdecl.}
proc cairo_pattern_set_filter*(pattern: pointer, filter: cint) {.importc, cdecl.}
proc cairo_pattern_set_matrix*(pattern: pointer, matrix: pointer) {.importc, cdecl.}
proc cairo_pattern_set_user_data*(pattern: pointer, key: pointer, user_data: pointer, destroy: pointer): cint {.importc, cdecl.}
proc cairo_pattern_status*(pattern: pointer): cint {.importc, cdecl.}
proc cairo_pop_group*(cr: cairo_t): pointer {.importc, cdecl.}
proc cairo_pop_group_to_source*(cr: cairo_t) {.importc, cdecl.}
proc cairo_push_group*(cr: cairo_t) {.importc, cdecl.}
proc cairo_push_group_with_content*(cr: cairo_t, content: cint) {.importc, cdecl.}
proc cairo_raster_source_pattern_get_acquire*(pattern: pointer, acquire: ptr pointer, release: ptr pointer) {.importc, cdecl.}
proc cairo_raster_source_pattern_get_callback_data*(pattern: pointer): pointer {.importc, cdecl.}
proc cairo_raster_source_pattern_get_copy*(pattern: pointer): pointer {.importc, cdecl.}
proc cairo_raster_source_pattern_get_finish*(pattern: pointer): pointer {.importc, cdecl.}
proc cairo_raster_source_pattern_get_snapshot*(pattern: pointer): pointer {.importc, cdecl.}
proc cairo_raster_source_pattern_set_acquire*(pattern: pointer, acquire: pointer, release: pointer) {.importc, cdecl.}
proc cairo_raster_source_pattern_set_callback_data*(pattern: pointer, data: pointer) {.importc, cdecl.}
proc cairo_raster_source_pattern_set_copy*(pattern: pointer, copy: pointer) {.importc, cdecl.}
proc cairo_raster_source_pattern_set_finish*(pattern: pointer, finish: pointer) {.importc, cdecl.}
proc cairo_raster_source_pattern_set_snapshot*(pattern: pointer, snapshot: pointer) {.importc, cdecl.}
proc cairo_recording_surface_create*(content: cint, extents: pointer): cairo_surface_t {.importc, cdecl.}
proc cairo_recording_surface_get_extents*(surface: cairo_surface_t, extents: pointer): cint {.importc, cdecl.}
proc cairo_recording_surface_ink_extents*(surface: cairo_surface_t, x0: ptr cdouble, y0: ptr cdouble, width: ptr cdouble, height: ptr cdouble) {.importc, cdecl.}
proc cairo_rectangle*(cr: cairo_t, x: cdouble, y: cdouble, width: cdouble, height: cdouble) {.importc, cdecl.}
proc cairo_rectangle_list_destroy*(rectangle_list: pointer) {.importc, cdecl.}
proc cairo_reference*(cr: cairo_t): cairo_t {.importc, cdecl.}
proc cairo_region_contains_point*(region: pointer, x: cint, y: cint): cint {.importc, cdecl.}
proc cairo_region_contains_rectangle*(region: pointer, rectangle: pointer): cint {.importc, cdecl.}
proc cairo_region_copy*(original: pointer): pointer {.importc, cdecl.}
proc cairo_region_create*(): pointer {.importc, cdecl.}
proc cairo_region_create_rectangle*(rectangle: pointer): pointer {.importc, cdecl.}
proc cairo_region_create_rectangles*(rects: pointer, count: cint): pointer {.importc, cdecl.}
proc cairo_region_destroy*(region: pointer) {.importc, cdecl.}
proc cairo_region_equal*(a: pointer, b: pointer): cint {.importc, cdecl.}
proc cairo_region_get_extents*(region: pointer, extents: pointer) {.importc, cdecl.}
proc cairo_region_get_rectangle*(region: pointer, nth: cint, rectangle: pointer) {.importc, cdecl.}
proc cairo_region_intersect*(dst: pointer, other: pointer): cint {.importc, cdecl.}
proc cairo_region_intersect_rectangle*(dst: pointer, rectangle: pointer): cint {.importc, cdecl.}
proc cairo_region_is_empty*(region: pointer): cint {.importc, cdecl.}
proc cairo_region_num_rectangles*(region: pointer): cint {.importc, cdecl.}
proc cairo_region_reference*(region: pointer): pointer {.importc, cdecl.}
proc cairo_region_status*(region: pointer): cint {.importc, cdecl.}
proc cairo_region_subtract*(dst: pointer, other: pointer): cint {.importc, cdecl.}
proc cairo_region_subtract_rectangle*(dst: pointer, rectangle: pointer): cint {.importc, cdecl.}
proc cairo_region_translate*(region: pointer, dx: cint, dy: cint) {.importc, cdecl.}
proc cairo_region_union*(dst: pointer, other: pointer): cint {.importc, cdecl.}
proc cairo_region_union_rectangle*(dst: pointer, rectangle: pointer): cint {.importc, cdecl.}
proc cairo_region_xor*(dst: pointer, other: pointer): cint {.importc, cdecl.}
proc cairo_region_xor_rectangle*(dst: pointer, rectangle: pointer): cint {.importc, cdecl.}
proc cairo_rel_curve_to*(cr: cairo_t, dx1: cdouble, dy1: cdouble, dx2: cdouble, dy2: cdouble, dx3: cdouble, dy3: cdouble) {.importc, cdecl.}
proc cairo_rel_line_to*(cr: cairo_t, dx: cdouble, dy: cdouble) {.importc, cdecl.}
proc cairo_rel_move_to*(cr: cairo_t, dx: cdouble, dy: cdouble) {.importc, cdecl.}
proc cairo_reset_clip*(cr: cairo_t) {.importc, cdecl.}
proc cairo_restore*(cr: cairo_t) {.importc, cdecl.}
proc cairo_rotate*(cr: cairo_t, angle: cdouble) {.importc, cdecl.}
proc cairo_save*(cr: cairo_t) {.importc, cdecl.}
proc cairo_scale*(cr: cairo_t, sx: cdouble, sy: cdouble) {.importc, cdecl.}
proc cairo_scaled_font_create*(font_face: pointer, font_matrix: pointer, ctm: pointer, options: pointer): pointer {.importc, cdecl.}
proc cairo_scaled_font_destroy*(scaled_font: pointer) {.importc, cdecl.}
proc cairo_scaled_font_extents*(scaled_font: pointer, extents: pointer) {.importc, cdecl.}
proc cairo_scaled_font_get_ctm*(scaled_font: pointer, ctm: pointer) {.importc, cdecl.}
proc cairo_scaled_font_get_font_face*(scaled_font: pointer): pointer {.importc, cdecl.}
proc cairo_scaled_font_get_font_matrix*(scaled_font: pointer, font_matrix: pointer) {.importc, cdecl.}
proc cairo_scaled_font_get_font_options*(scaled_font: pointer, options: pointer) {.importc, cdecl.}
proc cairo_scaled_font_get_reference_count*(scaled_font: pointer): cuint {.importc, cdecl.}
proc cairo_scaled_font_get_scale_matrix*(scaled_font: pointer, scale_matrix: pointer) {.importc, cdecl.}
proc cairo_scaled_font_get_type*(scaled_font: pointer): cint {.importc, cdecl.}
proc cairo_scaled_font_get_user_data*(scaled_font: pointer, key: pointer): pointer {.importc, cdecl.}
proc cairo_scaled_font_glyph_extents*(scaled_font: pointer, glyphs: pointer, num_glyphs: cint, extents: pointer) {.importc, cdecl.}
proc cairo_scaled_font_reference*(scaled_font: pointer): pointer {.importc, cdecl.}
proc cairo_scaled_font_set_user_data*(scaled_font: pointer, key: pointer, user_data: pointer, destroy: pointer): cint {.importc, cdecl.}
proc cairo_scaled_font_status*(scaled_font: pointer): cint {.importc, cdecl.}
proc cairo_scaled_font_text_extents*(scaled_font: pointer, utf8: cstring, extents: pointer) {.importc, cdecl.}
proc cairo_scaled_font_text_to_glyphs*(scaled_font: pointer, x: cdouble, y: cdouble, utf8: cstring, utf8_len: cint, glyphs: ptr pointer, num_glyphs: ptr cint, clusters: ptr pointer, num_clusters: ptr cint, cluster_flags: ptr cint): cint {.importc, cdecl.}
proc cairo_select_font_face*(cr: cairo_t, family: cstring, slant: cint, weight: cint) {.importc, cdecl.}
proc cairo_set_antialias*(cr: cairo_t, antialias: cint) {.importc, cdecl.}
proc cairo_set_dash*(cr: cairo_t, dashes: ptr cdouble, num_dashes: cint, offset: cdouble) {.importc, cdecl.}
proc cairo_set_fill_rule*(cr: cairo_t, fill_rule: cint) {.importc, cdecl.}
proc cairo_set_font_face*(cr: cairo_t, font_face: pointer) {.importc, cdecl.}
proc cairo_set_font_matrix*(cr: cairo_t, matrix: pointer) {.importc, cdecl.}
proc cairo_set_font_options*(cr: cairo_t, options: pointer) {.importc, cdecl.}
proc cairo_set_font_size*(cr: cairo_t, size: cdouble) {.importc, cdecl.}
proc cairo_set_hairline*(cr: cairo_t, set_hairline: cint) {.importc, cdecl.}
proc cairo_set_line_cap*(cr: cairo_t, line_cap: cint) {.importc, cdecl.}
proc cairo_set_line_join*(cr: cairo_t, line_join: cint) {.importc, cdecl.}
proc cairo_set_matrix*(cr: cairo_t, matrix: pointer) {.importc, cdecl.}
proc cairo_set_miter_limit*(cr: cairo_t, limit: cdouble) {.importc, cdecl.}
proc cairo_set_operator*(cr: cairo_t, op: cint) {.importc, cdecl.}
proc cairo_set_scaled_font*(cr: cairo_t, scaled_font: pointer) {.importc, cdecl.}
proc cairo_set_source*(cr: cairo_t, source: pointer) {.importc, cdecl.}
proc cairo_set_source_rgba*(cr: cairo_t, red: cdouble, green: cdouble, blue: cdouble, alpha: cdouble) {.importc, cdecl.}
proc cairo_set_source_surface*(cr: cairo_t, surface: cairo_surface_t, x: cdouble, y: cdouble) {.importc, cdecl.}
proc cairo_set_tolerance*(cr: cairo_t, tolerance: cdouble) {.importc, cdecl.}
proc cairo_set_user_data*(cr: cairo_t, key: pointer, user_data: pointer, destroy: pointer): cint {.importc, cdecl.}
proc cairo_show_glyphs*(cr: cairo_t, glyphs: pointer, num_glyphs: cint) {.importc, cdecl.}
proc cairo_show_page*(cr: cairo_t) {.importc, cdecl.}
proc cairo_show_text*(cr: cairo_t, utf8: cstring) {.importc, cdecl.}
proc cairo_show_text_glyphs*(cr: cairo_t, utf8: cstring, utf8_len: cint, glyphs: pointer, num_glyphs: cint, clusters: pointer, num_clusters: cint, cluster_flags: cint) {.importc, cdecl.}
proc cairo_status*(cr: cairo_t): cint {.importc, cdecl.}
proc cairo_status_to_string*(status: cint): cstring {.importc, cdecl.}
proc cairo_stroke_extents*(cr: cairo_t, x1: ptr cdouble, y1: ptr cdouble, x2: ptr cdouble, y2: ptr cdouble) {.importc, cdecl.}
proc cairo_stroke_preserve*(cr: cairo_t) {.importc, cdecl.}
proc cairo_surface_copy_page*(surface: cairo_surface_t) {.importc, cdecl.}
proc cairo_surface_create_for_rectangle*(target: cairo_surface_t, x: cdouble, y: cdouble, width: cdouble, height: cdouble): cairo_surface_t {.importc, cdecl.}
proc cairo_surface_create_observer*(target: cairo_surface_t, mode: cint): cairo_surface_t {.importc, cdecl.}
proc cairo_surface_create_similar*(other: cairo_surface_t, content: cint, width: cint, height: cint): cairo_surface_t {.importc, cdecl.}
proc cairo_surface_create_similar_image*(other: cairo_surface_t, format: cint, width: cint, height: cint): cairo_surface_t {.importc, cdecl.}
proc cairo_surface_destroy*(surface: cairo_surface_t) {.importc, cdecl.}
proc cairo_surface_finish*(surface: cairo_surface_t) {.importc, cdecl.}
proc cairo_surface_flush*(surface: cairo_surface_t) {.importc, cdecl.}
proc cairo_surface_get_content*(surface: cairo_surface_t): cint {.importc, cdecl.}
proc cairo_surface_get_device*(surface: cairo_surface_t): pointer {.importc, cdecl.}
proc cairo_surface_get_device_offset*(surface: cairo_surface_t, x_offset: ptr cdouble, y_offset: ptr cdouble) {.importc, cdecl.}
proc cairo_surface_get_device_scale*(surface: cairo_surface_t, x_scale: ptr cdouble, y_scale: ptr cdouble) {.importc, cdecl.}
proc cairo_surface_get_fallback_resolution*(surface: cairo_surface_t, x_pixels_per_inch: ptr cdouble, y_pixels_per_inch: ptr cdouble) {.importc, cdecl.}
proc cairo_surface_get_font_options*(surface: cairo_surface_t, options: pointer) {.importc, cdecl.}
proc cairo_surface_get_mime_data*(surface: cairo_surface_t, mime_type: cstring, data: ptr ptr uint8, length: ptr culong) {.importc, cdecl.}
proc cairo_surface_get_reference_count*(surface: cairo_surface_t): cuint {.importc, cdecl.}
proc cairo_surface_get_type*(surface: cairo_surface_t): cint {.importc, cdecl.}
proc cairo_surface_get_user_data*(surface: cairo_surface_t, key: pointer): pointer {.importc, cdecl.}
proc cairo_surface_has_show_text_glyphs*(surface: cairo_surface_t): cint {.importc, cdecl.}
proc cairo_surface_map_to_image*(surface: cairo_surface_t, extents: pointer): cairo_surface_t {.importc, cdecl.}
proc cairo_surface_mark_dirty*(surface: cairo_surface_t) {.importc, cdecl.}
proc cairo_surface_mark_dirty_rectangle*(surface: cairo_surface_t, x: cint, y: cint, width: cint, height: cint) {.importc, cdecl.}
proc cairo_surface_observer_add_fill_callback*(abstract_surface: cairo_surface_t, `func`: pointer, data: pointer): cint {.importc, cdecl.}
proc cairo_surface_observer_add_finish_callback*(abstract_surface: cairo_surface_t, `func`: pointer, data: pointer): cint {.importc, cdecl.}
proc cairo_surface_observer_add_flush_callback*(abstract_surface: cairo_surface_t, `func`: pointer, data: pointer): cint {.importc, cdecl.}
proc cairo_surface_observer_add_glyphs_callback*(abstract_surface: cairo_surface_t, `func`: pointer, data: pointer): cint {.importc, cdecl.}
proc cairo_surface_observer_add_mask_callback*(abstract_surface: cairo_surface_t, `func`: pointer, data: pointer): cint {.importc, cdecl.}
proc cairo_surface_observer_add_paint_callback*(abstract_surface: cairo_surface_t, `func`: pointer, data: pointer): cint {.importc, cdecl.}
proc cairo_surface_observer_add_stroke_callback*(abstract_surface: cairo_surface_t, `func`: pointer, data: pointer): cint {.importc, cdecl.}
proc cairo_surface_observer_elapsed*(abstract_surface: cairo_surface_t): cdouble {.importc, cdecl.}
proc cairo_surface_observer_print*(abstract_surface: cairo_surface_t, write_func: pointer, closure: pointer): cint {.importc, cdecl.}
proc cairo_surface_reference*(surface: cairo_surface_t): cairo_surface_t {.importc, cdecl.}
proc cairo_surface_set_device_offset*(surface: cairo_surface_t, x_offset: cdouble, y_offset: cdouble) {.importc, cdecl.}
proc cairo_surface_set_device_scale*(surface: cairo_surface_t, x_scale: cdouble, y_scale: cdouble) {.importc, cdecl.}
proc cairo_surface_set_fallback_resolution*(surface: cairo_surface_t, x_pixels_per_inch: cdouble, y_pixels_per_inch: cdouble) {.importc, cdecl.}
proc cairo_surface_set_mime_data*(surface: cairo_surface_t, mime_type: cstring, data: ptr uint8, length: culong, destroy: pointer, closure: pointer): cint {.importc, cdecl.}
proc cairo_surface_set_user_data*(surface: cairo_surface_t, key: pointer, user_data: pointer, destroy: pointer): cint {.importc, cdecl.}
proc cairo_surface_show_page*(surface: cairo_surface_t) {.importc, cdecl.}
proc cairo_surface_status*(surface: cairo_surface_t): cint {.importc, cdecl.}
proc cairo_surface_supports_mime_type*(surface: cairo_surface_t, mime_type: cstring): cint {.importc, cdecl.}
proc cairo_surface_unmap_image*(surface: cairo_surface_t, image: cairo_surface_t) {.importc, cdecl.}
proc cairo_surface_write_to_png*(surface: cairo_surface_t, filename: cstring): cint {.importc, cdecl.}
proc cairo_surface_write_to_png_stream*(surface: cairo_surface_t, write_func: pointer, closure: pointer): cint {.importc, cdecl.}
proc cairo_tag_begin*(cr: cairo_t, tag_name: cstring, attributes: cstring) {.importc, cdecl.}
proc cairo_tag_end*(cr: cairo_t, tag_name: cstring) {.importc, cdecl.}
proc cairo_text_cluster_allocate*(num_clusters: cint): pointer {.importc, cdecl.}
proc cairo_text_cluster_free*(clusters: pointer) {.importc, cdecl.}
proc cairo_text_extents*(cr: cairo_t, utf8: cstring, extents: pointer) {.importc, cdecl.}
proc cairo_text_path*(cr: cairo_t, utf8: cstring) {.importc, cdecl.}
proc cairo_toy_font_face_create*(family: cstring, slant: cint, weight: cint): pointer {.importc, cdecl.}
proc cairo_toy_font_face_get_family*(font_face: pointer): cstring {.importc, cdecl.}
proc cairo_toy_font_face_get_slant*(font_face: pointer): cint {.importc, cdecl.}
proc cairo_toy_font_face_get_weight*(font_face: pointer): cint {.importc, cdecl.}
proc cairo_transform*(cr: cairo_t, matrix: pointer) {.importc, cdecl.}
proc cairo_translate*(cr: cairo_t, tx: cdouble, ty: cdouble) {.importc, cdecl.}
proc cairo_user_font_face_create*(): pointer {.importc, cdecl.}
proc cairo_user_font_face_get_init_func*(font_face: pointer): pointer {.importc, cdecl.}
proc cairo_user_font_face_get_render_color_glyph_func*(font_face: pointer): pointer {.importc, cdecl.}
proc cairo_user_font_face_get_render_glyph_func*(font_face: pointer): pointer {.importc, cdecl.}
proc cairo_user_font_face_get_text_to_glyphs_func*(font_face: pointer): pointer {.importc, cdecl.}
proc cairo_user_font_face_get_unicode_to_glyph_func*(font_face: pointer): pointer {.importc, cdecl.}
proc cairo_user_font_face_set_init_func*(font_face: pointer, init_func: pointer) {.importc, cdecl.}
proc cairo_user_font_face_set_render_color_glyph_func*(font_face: pointer, render_glyph_func: pointer) {.importc, cdecl.}
proc cairo_user_font_face_set_render_glyph_func*(font_face: pointer, render_glyph_func: pointer) {.importc, cdecl.}
proc cairo_user_font_face_set_text_to_glyphs_func*(font_face: pointer, text_to_glyphs_func: pointer) {.importc, cdecl.}
proc cairo_user_font_face_set_unicode_to_glyph_func*(font_face: pointer, unicode_to_glyph_func: pointer) {.importc, cdecl.}
proc cairo_user_scaled_font_get_foreground_marker*(scaled_font: pointer): pointer {.importc, cdecl.}
proc cairo_user_scaled_font_get_foreground_source*(scaled_font: pointer): pointer {.importc, cdecl.}
proc cairo_user_to_device*(cr: cairo_t, x: ptr cdouble, y: ptr cdouble) {.importc, cdecl.}
proc cairo_user_to_device_distance*(cr: cairo_t, dx: ptr cdouble, dy: ptr cdouble) {.importc, cdecl.}
proc cairo_version_string*(): cstring {.importc, cdecl.}


# ############################################################################
# ############################################################################
# ##                                                                        ##
# ##   СЛОЙ УДОБСТВА (helpers)                                              ##
# ##   Идиоматичные Nim-обёртки поверх сырых привязок выше.                 ##
# ##   Всё, что находится ниже, написано на Nim, а не импортировано из C.   ##
# ##                                                                        ##
# ############################################################################
# ############################################################################

# ============================================================================
# ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ и ШАБЛОНЫ
# ============================================================================
# ----------------------------------------------------------------------------
# Совместимость с GTK3 (этих функций в GTK4 нет)
# ----------------------------------------------------------------------------
proc gtk_widget_destroy*(widget: GtkWidget)
    {.deprecated: "в GTK4 нет gtk_widget_destroy: для окон используйте gtk_window_destroy, для остальных виджетов — gtk_widget_unparent".} =
  ## Эмуляция GTK3-функции. Прежняя реализация просто вызывала g_object_unref,
  ## что для окон и для виджетов внутри контейнера нарушает счётчик ссылок.
  ## Теперь выбирается корректный способ уничтожения:
  ##   окно            -> gtk_window_destroy
  ##   виджет в дереве -> gtk_widget_unparent
  ##   «висячий» виджет -> g_object_unref (снимает единственную ссылку)
  if widget == nil: return
  if g_type_check_instance_is_a(widget, gtk_window_get_type()) != 0:
    gtk_window_destroy(widget)
  elif gtk_widget_get_parent(widget) != nil:
    gtk_widget_unparent(widget)
  else:
    g_object_unref(widget)

template gtk_main_quit*() {.deprecated: "в GTK4 нет главного цикла gtk_main: используйте g_application_quit".} =
  ## Раньше была пустой заглушкой (приложение молча не завершалось).
  ## Теперь завершает приложение по умолчанию (GtkApplication / GApplication).
  block:
    let defaultApp = g_application_get_default()
    if defaultApp != nil:
      g_application_quit(defaultApp)


# ----------------------------------------------------------------------------
# Преобразование типов
# ----------------------------------------------------------------------------

template toGtkWidget*(w: pointer): GtkWidget = cast[GtkWidget](w)
template toGtkWindow*(w: pointer): GtkWindow = cast[GtkWindow](w)
template toGtkButton*(w: pointer): GtkButton = cast[GtkButton](w)
template toGtkLabel*(w: pointer): GtkLabel = cast[GtkLabel](w)
template toGtkEntry*(w: pointer): GtkEntry = cast[GtkEntry](w)
template toGtkBox*(w: pointer): GtkBox = cast[GtkBox](w)
template toGtkGrid*(w: pointer): GtkGrid = cast[GtkGrid](w)
template toGtkApplication*(a: pointer): GtkApplication = cast[GtkApplication](a)
template toGApplication*(a: pointer): GApplication = cast[GApplication](a)
template toGObject*(o: pointer): GObject = cast[GObject](o)

# Обратные преобразования
template toPointer*(w: typed): pointer = cast[pointer](w)

# ----------------------------------------------------------------------------
# Работа со строками (безопасное преобразование)
# ----------------------------------------------------------------------------

proc toGtkString*(s: string): cstring =
  ## Безопасное преобразование Nim string в cstring для GTK
  if len(s) > 0:
    result = cstring(s)
  else:
    result = nil

proc fromGtkString*(s: cstring): string =
  ## Безопасное преобразование cstring из GTK в Nim string
  if s != nil:
    result = $s
  else:
    result = ""

proc freeGtkString*(s: cstring) =
  ## Освобождение строки, выделенной GTK
  if s != nil:
    g_free(cast[gpointer](s))


# ----------------------------------------------------------------------------
# Callback-хелперы
# ----------------------------------------------------------------------------
type
  GtkCallback0* = proc() {.cdecl.}
  GtkCallback1*[T] = proc(arg: T) {.cdecl.}
  GtkCallback2*[T, U] = proc(arg1: T, arg2: U) {.cdecl.}
  GtkCallback3*[T, U, V] = proc(arg1: T, arg2: U, arg3: V) {.cdecl.}

# Обёртки для удобного подключения сигналов
proc connect*(widget: GtkWidget, signal: string, callback: GCallback, data: pointer = nil): gulong =
  ## Упрощенное подключение сигнала
  result = g_signal_connect(widget, cstring(signal), callback, data)

proc disconnect*(widget: GtkWidget, handlerId: gulong) =
  ## Отключение сигнала
  g_signal_handler_disconnect(widget, handlerId)

proc connectAfter*(widget: GtkWidget, signal: string, callback: GCallback, data: pointer = nil): gulong =
  ## Подключение сигнала, который вызывается после основного обработчика
  result = g_signal_connect_data(widget, cstring(signal), callback, data, nil, G_CONNECT_AFTER)

# Макрос для создания безопасных callback'ов
template makeCallback*(name: untyped, body: untyped): untyped =
  proc name() {.cdecl.} =
    try:
      body
    except:
      echo "Error in callback: ", getCurrentExceptionMsg()

# ----------------------------------------------------------------------------
# Работа с boolean значениями
# ----------------------------------------------------------------------------
proc toGboolean*(b: bool): gboolean =
  if b: TRUE else: FALSE

proc fromGboolean*(gb: gboolean): bool =
  gb != FALSE

converter boolToGboolean*(b: bool): gboolean = toGboolean(b)
converter gbooleanToBool*(gb: gboolean): bool = fromGboolean(gb)

# ----------------------------------------------------------------------------
# Утилиты для работы с виджетами
# ----------------------------------------------------------------------------
proc setMargins*(widget: GtkWidget, top, right, bottom, left: int) =
  ## Установка отступов со всех сторон
  gtk_widget_set_margin_top(widget, gint(top))
  gtk_widget_set_margin_end(widget, gint(right))
  gtk_widget_set_margin_bottom(widget, gint(bottom))
  gtk_widget_set_margin_start(widget, gint(left))

proc setMargins*(widget: GtkWidget, all: int) =
  ## Установка одинаковых отступов со всех сторон
  setMargins(widget, all, all, all, all)

proc setSizeHints*(widget: GtkWidget, width, height: int) =
  ## Установка минимального размера виджета
  gtk_widget_set_size_request(widget, gint(width), gint(height))

proc setExpand*(widget: GtkWidget, horizontal, vertical: bool) =
  ## Установка расширения по осям
  gtk_widget_set_hexpand(widget, toGboolean(horizontal))
  gtk_widget_set_vexpand(widget, toGboolean(vertical))

proc setAlign*(widget: GtkWidget, halign, valign: GtkAlign) =
  ## Установка выравнивания
  gtk_widget_set_halign(widget, halign)
  gtk_widget_set_valign(widget, valign)

proc addCssClass*(widget: GtkWidget, classes: varargs[string]) =
  ## Добавление нескольких CSS классов
  for class in classes:
    gtk_widget_add_css_class(widget, cstring(class))

proc removeCssClass*(widget: GtkWidget, classes: varargs[string]) =
  ## Удаление нескольких CSS классов
  for class in classes:
    gtk_widget_remove_css_class(widget, cstring(class))


# ----------------------------------------------------------------------------
# Хелперы для контейнеров
# ----------------------------------------------------------------------------

proc addChildren*(box: GtkBox, children: varargs[GtkWidget]) =
  ## Добавление нескольких дочерних элементов в Box
  for child in children:
    gtk_box_append(box, child)

const gtkPackEndKey = "libGTK4-pack-end"   # метка на потомках, упакованных «с конца»

proc packFirstFromEnd(box: GtkBox): GtkWidget =
  ## Первый потомок box, упакованный через packEnd (или nil)
  var child = gtk_widget_get_first_child(box)
  while child != nil:
    if g_object_get_data(child, gtkPackEndKey) != nil: return child
    child = gtk_widget_get_next_sibling(child)
  result = nil

proc packExpand(box: GtkBox, child: GtkWidget) =
  ## В GTK3 expand действовал только вдоль ориентации контейнера
  if gtk_orientable_get_orientation(box) == cint(ord(GTK_ORIENTATION_HORIZONTAL)):
    gtk_widget_set_hexpand(child, TRUE)
  else:
    gtk_widget_set_vexpand(child, TRUE)

proc packStart*(box: GtkBox, child: GtkWidget, expand: bool = false) =
  ## Аналог gtk_box_pack_start из GTK3: потомки идут от начала в порядке
  ## вызовов и всегда перед потомками, добавленными через packEnd.
  ## (Раньше использовался gtk_box_prepend, что переворачивало порядок.)
  let firstEnd = packFirstFromEnd(box)
  if firstEnd == nil:
    gtk_box_append(box, child)
  else:
    gtk_box_insert_child_after(box, child, gtk_widget_get_prev_sibling(firstEnd))
  if expand: packExpand(box, child)

proc packEnd*(box: GtkBox, child: GtkWidget, expand: bool = false) =
  ## Аналог gtk_box_pack_end из GTK3: потомки прижимаются к концу, причём
  ## каждый следующий оказывается ближе к началу, чем предыдущий.
  g_object_set_data(child, gtkPackEndKey, cast[gpointer](1))
  let firstEnd = packFirstFromEnd(box)
  if firstEnd == nil:
    gtk_box_append(box, child)
  else:
    gtk_box_insert_child_after(box, child, gtk_widget_get_prev_sibling(firstEnd))
  if expand: packExpand(box, child)

proc attachGrid*(grid: GtkGrid, child: GtkWidget,
            x = 0, y = 0, width = 1, height = 1) =
  ## Упрощенное добавление в Grid (координаты ячеек отсчитываются от нуля;
  ## раньше по умолчанию использовалась ячейка (1, 1))
  gtk_grid_attach(grid, child, gint(x), gint(y), gint(width), gint(height))

# ----------------------------------------------------------------------------
# Работа с окнами
# ----------------------------------------------------------------------------

proc createWindow*(title: string, width = 400, height = 300): GtkWindow =
  ## Создание окна с базовыми настройками
  result = gtk_window_new()
  gtk_window_set_title(result, cstring(title))
  gtk_window_set_default_size(result, gint(width), gint(height))

proc createAppWindow*(app: GtkApplication, title: string, width = 400, height = 300): GtkWindow =
  ## Создание окна приложения
  result = gtk_application_window_new(app)
  gtk_window_set_title(result, cstring(title))
  gtk_window_set_default_size(result, gint(width), gint(height))

proc centerWindow*(window: GtkWindow) =
  ## Центрирование окна (устанавливает position в center через CSS или свойства)
  # В GTK4 центрирование делается через default-width/height автоматически
  discard

# ----------------------------------------------------------------------------
# Создание распространенных виджетов
# ----------------------------------------------------------------------------

proc createButton*(label: string, onClick: GCallback = nil, data: pointer = nil): GtkButton =
  ## Создание кнопки с текстом и опциональным обработчиком
  result = gtk_button_new_with_label(cstring(label))
  if onClick != nil:
    discard g_signal_connect(result, "clicked", onClick, data)

proc createLabel*(text: string, markup = false): GtkLabel =
  ## Создание метки
  result = gtk_label_new(cstring(text))
  if markup:
    gtk_label_set_use_markup(result, TRUE)

proc createEntry*(placeholder = "", maxLength = 0): GtkEntry =
  ## Создание поля ввода
  result = gtk_entry_new()
  if len(placeholder) > 0:
    gtk_entry_set_placeholder_text(result, cstring(placeholder))
  if maxLength > 0:
    gtk_entry_set_max_length(result, gint(maxLength))

proc createPasswordEntry*(placeholder = ""): GtkPasswordEntry =
  ## Создание поля для пароля
  result = gtk_password_entry_new()
  if len(placeholder) > 0:
    gtk_entry_set_placeholder_text(cast[GtkEntry](result), cstring(placeholder))

proc createCheckButton*(label: string, active = false): GtkCheckButton =
  ## Создание чекбокса
  result = gtk_check_button_new_with_label(cstring(label))
  gtk_check_button_set_active(result, toGboolean(active))

proc createSwitch*(active = false): GtkSwitch =
  ## Создание переключателя
  result = gtk_switch_new()
  gtk_switch_set_active(result, toGboolean(active))

proc createSpinButton*(min, max, step: float, value = 0.0, digits = 0): GtkSpinButton =
  ## Создание числового поля
  result = gtk_spin_button_new_with_range(min, max, step)
  gtk_spin_button_set_value(result, value)
  gtk_spin_button_set_digits(result, guint(digits))

proc createScale*(min, max, step: float, value = 0.0, orientation = GTK_ORIENTATION_HORIZONTAL): GtkScale =
  ## Создание ползунка
  result = gtk_scale_new_with_range(orientation, min, max, step)
  gtk_range_set_value(cast[GtkRange](result), value)

proc createProgressBar*(fraction = 0.0, showText = false): GtkProgressBar =
  ## Создание прогресс-бара
  result = gtk_progress_bar_new()
  gtk_progress_bar_set_fraction(result, fraction)
  gtk_progress_bar_set_show_text(result, toGboolean(showText))

# ----------------------------------------------------------------------------
# Создание контейнеров
# ----------------------------------------------------------------------------

proc createHBox*(spacing = 0, homogeneous = false): GtkBox =
  ## Создание горизонтального контейнера
  result = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, gint(spacing))
  gtk_box_set_homogeneous(result, toGboolean(homogeneous))

proc createVBox*(spacing = 0, homogeneous = false): GtkBox =
  ## Создание вертикального контейнера
  result = gtk_box_new(GTK_ORIENTATION_VERTICAL, gint(spacing))
  gtk_box_set_homogeneous(result, toGboolean(homogeneous))

proc createGrid*(rowSpacing = 0, columnSpacing = 0, homogeneous = false): GtkGrid =
  ## Создание сетки
  result = gtk_grid_new()
  gtk_grid_set_row_spacing(result, guint(rowSpacing))
  gtk_grid_set_column_spacing(result, guint(columnSpacing))
  gtk_grid_set_row_homogeneous(result, toGboolean(homogeneous))
  gtk_grid_set_column_homogeneous(result, toGboolean(homogeneous))

proc createScrolledWindow*(child: GtkWidget = nil, hpolicy = GTK_POLICY_AUTOMATIC, vpolicy = GTK_POLICY_AUTOMATIC): GtkScrolledWindow =
  ## Создание прокручиваемого окна
  result = gtk_scrolled_window_new()
  gtk_scrolled_window_set_policy(result, hpolicy, vpolicy)
  if child != nil:
    gtk_scrolled_window_set_child(result, child)

proc createFrame*(label = "", child: GtkWidget = nil): GtkFrame =
  ## Создание рамки
  result = gtk_frame_new(if len(label) > 0: cstring(label) else: nil)
  if child != nil:
    gtk_frame_set_child(result, child)

proc createNotebook*(): GtkNotebook =
  ## Создание вкладок
  result = gtk_notebook_new()

proc addTab*(notebook: GtkNotebook, child: GtkWidget, label: string): int =
  ## Добавление вкладки
  let tabLabel = gtk_label_new(cstring(label))
  result = int(gtk_notebook_append_page(notebook, child, tabLabel))

proc createPaned*(orientation = GTK_ORIENTATION_HORIZONTAL): GtkPaned =
  ## Создание разделяемой панели
  result = gtk_paned_new(orientation)

proc createStack*(): GtkStack =
  ## Создание стека
  result = gtk_stack_new()

proc addToStack*(stack: GtkStack, child: GtkWidget, name, title: string): GtkWidget =
  ## Добавление виджета в стек
  result = gtk_stack_add_titled(stack, child, cstring(name), cstring(title))



# ----------------------------------------------------------------------------
# Диалоги
# ----------------------------------------------------------------------------

proc showMessageDialog*(parent: GtkWindow, title, message: string, msgType = GTK_MESSAGE_INFO) =
  ## Показать простое сообщение.
  ## Текст передаётся через формат "%s": раньше сообщение подставлялось как
  ## printf-формат, и любой символ '%' в тексте приводил к ошибке/падению.
  when not defined(GTK_DISABLE_DEPRECATED):
    let dialog = gtk_message_dialog_new(parent, 0, msgType, GTK_BUTTONS_OK, "%s", cstring(message))
    gtk_window_set_title(cast[GtkWindow](dialog), cstring(title))
    discard g_signal_connect(dialog, "response", cast[GCallback](gtk_window_destroy), nil)
    gtk_window_present(cast[GtkWindow](dialog))
  else:
    # GtkMessageDialog объявлен устаревшим (GTK 4.10) — используем GtkAlertDialog;
    # заголовок становится основным сообщением, текст — пояснением
    let dialog = gtk_alert_dialog_new("%s", cstring(title))
    gtk_alert_dialog_set_detail(dialog, cstring(message))
    gtk_alert_dialog_show(dialog, parent)
    g_object_unref(dialog)

proc showErrorDialog*(parent: GtkWindow, title, message: string) =
  ## Показать диалог ошибки
  showMessageDialog(parent, title, message, GTK_MESSAGE_ERROR)

proc showWarningDialog*(parent: GtkWindow, title, message: string) =
  ## Показать диалог предупреждения
  showMessageDialog(parent, title, message, GTK_MESSAGE_WARNING)

proc showInfoDialog*(parent: GtkWindow, title, message: string) =
  ## Показать информационный диалог
  showMessageDialog(parent, title, message, GTK_MESSAGE_INFO)

# ----------------------------------------------------------------------------
# Работа с CSS
# ----------------------------------------------------------------------------

proc loadCssFromString*(css: string): GtkCssProvider =
  ## Загрузка CSS из строки и подключение ко всему дисплею
  result = gtk_css_provider_new()
  when GTK_CHECK_VERSION(4, 12, 0):
    gtk_css_provider_load_from_string(result, cstring(css))
  else:
    gtk_css_provider_load_from_data(result, cstring(css), gssize(len(css)))
  let display = gdk_display_get_default()
  gtk_style_context_add_provider_for_display(display, cast[pointer](result),
                                               guint(GTK_STYLE_PROVIDER_PRIORITY_APPLICATION))

proc loadCssFromFile*(filename: string): GtkCssProvider =
  ## Загрузка CSS из файла и подключение ко всему дисплею
  result = gtk_css_provider_new()
  gtk_css_provider_load_from_path(result, cstring(filename))
  let display = gdk_display_get_default()
  gtk_style_context_add_provider_for_display(display, cast[pointer](result),
                                               guint(GTK_STYLE_PROVIDER_PRIORITY_APPLICATION))

when not defined(GTK_DISABLE_DEPRECATED):
  proc applyCss*(widget: GtkWidget, css: string) =
    ## Применение CSS к конкретному виджету.
    ## GtkStyleContext устарел (GTK 4.10): при -d:GTK_DISABLE_DEPRECATED процедура
    ## недоступна — вместо неё добавьте CSS-класс виджету (addCssClass) и
    ## подключите стили ко всему дисплею через loadCssFromString.
    let provider = gtk_css_provider_new()
    when GTK_CHECK_VERSION(4, 12, 0):
      gtk_css_provider_load_from_string(provider, cstring(css))
    else:
      gtk_css_provider_load_from_data(provider, cstring(css), gssize(len(css)))
    let context = gtk_widget_get_style_context(widget)
    gtk_style_context_add_provider(context, cast[pointer](provider),
                                    guint(GTK_STYLE_PROVIDER_PRIORITY_APPLICATION))

# ----------------------------------------------------------------------------
# Работа с изображениями
# ----------------------------------------------------------------------------

proc createImage*(filename: string): GtkImage =
  ## Создание изображения из файла
  result = gtk_image_new_from_file(cstring(filename))

proc createImageFromIcon*(iconName: string, size = 32): GtkImage =
  ## Создание изображения из иконки
  result = gtk_image_new_from_icon_name(cstring(iconName))
  gtk_image_set_pixel_size(result, gint(size))

proc setImageFromFile*(image: GtkImage, filename: string) =
  ## Установка изображения из файла
  gtk_image_set_from_file(image, cstring(filename))

# ----------------------------------------------------------------------------
# Работа с цветами
# ----------------------------------------------------------------------------

proc parseColor*(colorStr: string): GdkRGBA =
  ## Парсинг цвета из строки (например, "#FF0000", "red", "rgb(255,0,0)")
  discard gdk_rgba_parse(addr result, cstring(colorStr))

proc rgba*(r, g, b: float, a = 1.0): GdkRGBA =
  ## Создание цвета из компонентов (0.0 - 1.0)
  result.red = r
  result.green = g
  result.blue = b
  result.alpha = a

proc rgb*(r, g, b: int): GdkRGBA =
  ## Создание цвета из компонентов (0 - 255)
  result.red = float(r) / 255.0
  result.green = float(g) / 255.0
  result.blue = float(b) / 255.0
  result.alpha = 1.0

# ----------------------------------------------------------------------------
# Таймеры и задержки
# ----------------------------------------------------------------------------

proc addTimeout*(interval: int, callback: GSourceFunc, data: pointer = nil): guint =
  ## Добавление таймера (интервал в миллисекундах)
  result = g_timeout_add(guint(interval), callback, data)

proc addTimeoutSeconds*(interval: int, callback: GSourceFunc, data: pointer = nil): guint =
  ## Добавление таймера (интервал в секундах)
  result = g_timeout_add_seconds(guint(interval), callback, data)

proc removeTimeout*(timeoutId: guint): bool =
  ## Удаление таймера
  result = g_source_remove(timeoutId) != 0

proc addIdle*(callback: GSourceFunc, data: pointer = nil): guint =
  ## Добавление idle callback (вызывается когда система не занята)
  result = g_idle_add(callback, data)

# ----------------------------------------------------------------------------
# Работа с буфером обмена
# ----------------------------------------------------------------------------

proc setClipboardText*(text: string) =
  ## Копирование текста в буфер обмена
  let display = gdk_display_get_default()
  let clipboard = gdk_display_get_clipboard(display)
  gdk_clipboard_set_text(clipboard, cstring(text))

proc getClipboardText*(callback: GAsyncReadyCallback, userData: pointer = nil) =
  ## Получение текста из буфера обмена (асинхронно)
  ## Callback получает (sourceObject: pointer, res: pointer, userData: gpointer)
  ## Используйте gdk_clipboard_read_text_finish для получения текста из res
  let display = gdk_display_get_default()
  let clipboard = gdk_display_get_clipboard(display)
  gdk_clipboard_read_text_async(clipboard, nil, callback, userData)

# ----------------------------------------------------------------------------
# Утилиты для TreeView (совместимость с GTK3)
# WARNING: These utilities are for deprecated GTK3 TreeView API
# ----------------------------------------------------------------------------

when not defined(GTK_DISABLE_DEPRECATED):
  proc createListStore*(columnTypes: varargs[GType]): GtkListStore =
    ## Создание ListStore
    var types = newSeq[GType](len(columnTypes))
    for i, t in columnTypes:
      types[i] = t
    # у пустой последовательности нет элемента [0] — передаём nil
    result = gtk_list_store_newv(gint(len(columnTypes)),
                                 if len(types) > 0: addr(types[0]) else: nil)

  proc createTreeView*(model: GtkTreeModel = nil): GtkTreeView =
    ## Создание TreeView
    if model != nil:
      result = gtk_tree_view_new_with_model(model)
    else:
      result = gtk_tree_view_new()

  proc addColumn*(treeView: GtkTreeView, title: string, columnIndex: int): GtkTreeViewColumn =
    ## Добавление текстовой колонки
    let renderer = gtk_cell_renderer_text_new()
    result = gtk_tree_view_column_new_with_attributes(cstring(title), renderer, "text", gint(columnIndex), nil)
    discard gtk_tree_view_append_column(treeView, result)

when not defined(GTK_DISABLE_DEPRECATED):
  proc appendRow*(listStore: GtkListStore): GtkTreeIter =
    ## Добавление строки в ListStore
    gtk_list_store_append(listStore, addr result)

# ----------------------------------------------------------------------------
# Работа с файлами
# ----------------------------------------------------------------------------

proc createFile*(path: string): GFile =
  ## Создание GFile из пути
  result = g_file_new_for_path(cstring(path))

proc getFilePath*(file: GFile): string =
  ## Получение пути из GFile
  let path = g_file_get_path(file)
  if path != nil:
    result = $path
    g_free(cast[gpointer](path))
  else:
    result = ""

# ----------------------------------------------------------------------------
# Утилиты для отладки
# ----------------------------------------------------------------------------

proc printWidgetTree*(widget: GtkWidget, indent = 0) =
  ## Вывод дерева виджетов (для отладки)
  let name = gtk_widget_get_name(widget)
  echo repeat("  ", indent), if name != nil: $name else: "unnamed"
  
  var child = gtk_widget_get_first_child(widget)
  while child != nil:
    printWidgetTree(child, indent + 1)
    child = gtk_widget_get_next_sibling(child)

proc dumpWidgetInfo*(widget: GtkWidget) =
  ## Вывод информации о виджете
  echo "Widget Info:"
  echo "  Name: ", gtk_widget_get_name(widget)
  echo "  Visible: ", gtk_widget_get_visible(widget)
  echo "  Sensitive: ", gtk_widget_get_sensitive(widget)
  echo "  Can Focus: ", gtk_widget_get_can_focus(widget)
  
  var w, h: gint
  gtk_widget_get_size_request(widget, addr w, addr h)
  echo "  Size Request: ", w, "x", h

# ----------------------------------------------------------------------------
# Builder утилиты
# ----------------------------------------------------------------------------

proc loadBuilder*(filename: string): GtkBuilder =
  ## Загрузка UI из файла
  result = gtk_builder_new_from_file(cstring(filename))

proc loadBuilderFromString*(uiDefinition: string): GtkBuilder =
  ## Загрузка UI из строки
  result = gtk_builder_new_from_string(cstring(uiDefinition), gssize(len(uiDefinition)))

proc getWidget*(builder: GtkBuilder, name: string): GtkWidget =
  ## Получение виджета по имени из Builder
  result = cast[GtkWidget](gtk_builder_get_object(builder, cstring(name)))

proc getObject*[T](builder: GtkBuilder, name: string): T =
  ## Получение объекта по имени из Builder с приведением типа
  result = cast[T](gtk_builder_get_object(builder, cstring(name)))

# ----------------------------------------------------------------------------
# Gesture утилиты
# ----------------------------------------------------------------------------

proc addClickGesture*(widget: GtkWidget, button = 1'u): GtkGestureClick =
  ## Добавление обработчика кликов
  result = gtk_gesture_click_new()
  gtk_gesture_single_set_button(result, guint(button))
  gtk_widget_add_controller(widget, cast[GtkEventController](result))

proc addDragGesture*(widget: GtkWidget): GtkGestureDrag =
  ## Добавление обработчика перетаскивания
  result = gtk_gesture_drag_new()
  gtk_widget_add_controller(widget, cast[GtkEventController](result))

proc addKeyController*(widget: GtkWidget): GtkEventControllerKey =
  ## Добавление обработчика клавиатуры
  result = gtk_event_controller_key_new()
  gtk_widget_add_controller(widget, cast[GtkEventController](result))

# ----------------------------------------------------------------------------
# Удобные константы
# ----------------------------------------------------------------------------

const
  # Стандартные иконки
  ICON_DOCUMENT_NEW* = "document-new"
  ICON_DOCUMENT_OPEN* = "document-open"
  ICON_DOCUMENT_SAVE* = "document-save"
  ICON_DOCUMENT_SAVE_AS* = "document-save-as"
  ICON_EDIT_COPY* = "edit-copy"
  ICON_EDIT_CUT* = "edit-cut"
  ICON_EDIT_PASTE* = "edit-paste"
  ICON_EDIT_DELETE* = "edit-delete"
  ICON_EDIT_UNDO* = "edit-undo"
  ICON_EDIT_REDO* = "edit-redo"
  ICON_EDIT_FIND* = "edit-find"
  ICON_GO_HOME* = "go-home"
  ICON_GO_PREVIOUS* = "go-previous"
  ICON_GO_NEXT* = "go-next"
  ICON_GO_UP* = "go-up"
  ICON_GO_DOWN* = "go-down"
  ICON_LIST_ADD* = "list-add"
  ICON_LIST_REMOVE* = "list-remove"
  ICON_DIALOG_ERROR* = "dialog-error"
  ICON_DIALOG_WARNING* = "dialog-warning"
  ICON_DIALOG_INFORMATION* = "dialog-information"
  ICON_DIALOG_QUESTION* = "dialog-question"







# ----------------------------------------------------------------------------
# Экспортируемые шаблоны для упрощения кода
# ----------------------------------------------------------------------------

template withSignalBlock*(widget: GtkWidget, handlerId: gulong, body: untyped) =
  ## Временная блокировка сигнала
  g_signal_handler_block(widget, handlerId)
  try:
    body
  finally:
    g_signal_handler_unblock(widget, handlerId)

template connectSimple*(widget: GtkWidget, signal: string, code: untyped): gulong =
  ## Упрощенное подключение сигнала с inline кодом
  block:
    proc callback(w: GtkWidget, userData: pointer) {.cdecl.} =
      try:
        code
      except:
        echo "Error in signal handler: ", getCurrentExceptionMsg()
    g_signal_connect(widget, cstring(signal), cast[GCallback](callback), nil)

# G_CONNECT_AFTER
template g_signal_connect_after*(instance, signal, callback, data: untyped): untyped =
  g_signal_connect_data(instance, signal, cast[GCallback](callback), data, nil, G_CONNECT_AFTER)

# G_CONNECT_SWAPPED
template g_signal_connect_swapped*(instance, signal, callback, data: untyped): untyped =
  g_signal_connect_data(instance, signal, cast[GCallback](callback), data, nil, G_CONNECT_SWAPPED)


# ----------------------------------------------------------------------------
# Работа с настройками приложения
# ----------------------------------------------------------------------------

proc getDefaultSettings*(): GtkSettings =
  ## Получение настроек по умолчанию
  result = gtk_settings_get_default()


proc isDarkTheme*(): bool =
  ## Проверка, используется ли тёмная тема.
  ## Читает булево GObject-свойство "gtk-application-prefer-dark-theme"
  ## у объекта настроек по умолчанию (GtkSettings) через универсальный
  ## g_object_get — отдельного getter'а для этого свойства в GTK4 нет.
  let settings = getDefaultSettings()

  # Настроек может не быть, если не инициализирован дисплей —
  # в этом случае считаем, что тёмная тема не используется
  if settings == nil:
    return false

  # g_object_get заполняет переданный по адресу буфер значением
  # свойства; список аргументов должен завершаться nil (аналог
  # NULL-терминатора в оригинальном C API)
  var preferDark: gboolean = 0
  g_object_get(toGObject(settings), "gtk-application-prefer-dark-theme", addr preferDark, nil)

  result = preferDark != 0


## ----------------------------------------------------------------------------
## Утилиты для работы с памятью
## ----------------------------------------------------------------------------

proc safeUnref*[T](obj: var T) =
  ## Безопасное уменьшение счетчика ссылок
  if obj != nil:
    g_object_unref(obj)
    obj = nil

proc safeRef*[T](obj: T): T =
  ## Увеличение счетчика ссылок
  if obj != nil:
    result = cast[T](g_object_ref(obj))
  else:
    result = nil
