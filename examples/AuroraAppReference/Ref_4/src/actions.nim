################################################################
##  actions.nim — обработчики действий приложения
##
##  Это тонкий связующий слой: каждый обработчик отвечает на
##  сигнал GSimpleAction и вызывает готовые функции из docmodel.nim /
##  fileio.nim / dialogs.nim / i18n.nim. Сам модуль НЕ строит
##  виджеты и НЕ содержит файлового I/O — только их вызывает.
##
##  Смена языка (switchLanguage) — особый случай: обработчику нужно
##  попросить gui.nim перестроить меню, но actions.nim не должен
##  импортировать gui.nim (иначе выйдет цикл gui <-> actions).
##  Решение — инверсия зависимости через хук `onLanguageChanged`:
##  gui.nim при инициализации окна сам подставляет туда нужный
##  ему код (см. gui.setupWindow).
################################################################

import libGTK4, i18n, docmodel, fileio, dialogs, toast


# ============================================================================
# Хук на смену языка — заполняется в gui.setupWindow
# ============================================================================

var onLanguageChanged*: proc() {.closure.} = nil


proc switchLanguage(lang: Lang) =
  setLanguage(lang)
  refreshHint()
  markModified(state.isModified)     # чтобы заголовок окна тоже перевёлся
  if onLanguageChanged != nil:
    onLanguageChanged()
  setStatus(tr("status.langChanged"))
  showToast(tr("status.langChanged"))


# ============================================================================
# Файл
# ============================================================================

proc onNew(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  if state.isModified:
    showInfoDialog(state.window, tr("dialog.unsaved.title"), tr("dialog.unsaved.body"))
  clearText()
  setStatus(tr("status.newDoc"))
  showToast(tr("status.newDoc"))


proc onOpen(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  runOpenDialog()


proc onSave(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  if state.docPath == "":
    runSaveAsDialog()
  else:
    let res = saveToPath(state.docPath, bufferText())
    if res.ok:
      markModified(false)
      setStatus(tr("status.saved") & state.docTitle)
      showToast(tr("status.saved") & state.docTitle)
    else:
      showErrorDialog(state.window, tr("dialog.error.write"), res.error)


proc onSaveAs(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  runSaveAsDialog()


proc onQuit(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  if state.isModified:
    showInfoDialog(state.window, tr("dialog.unsaved.title"), tr("dialog.unsaved.quit"))
  g_application_quit(cast[GApplication](state.app))


# ============================================================================
# Правка
# ============================================================================

proc onSelectAll(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  showEditorPage()
  var
    startIter: GtkTextIter
    endIter:   GtkTextIter
  gtk_text_buffer_get_start_iter(state.textBuffer, addr(startIter))
  gtk_text_buffer_get_end_iter(state.textBuffer, addr(endIter))
  gtk_text_buffer_select_range(state.textBuffer, addr(startIter), addr(endIter))
  setStatus(tr("status.allSelected"))


# ============================================================================
# Инструменты
# ============================================================================

proc onWordCount(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  let n = countWords()
  showInfoDialog(state.window, tr("dialog.wordCount.title"),
                 tr("dialog.wordCount.body") & $n)
  setStatus(tr("status.wordCount") & $n)


proc onInsertDemo(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  appendText("Nim + GTK4\n")


# ============================================================================
# Вид — показать/скрыть боковую панель и панель инструментов
#
# Боковая панель управляется кнопкой ☰ (GtkToggleButton): её обработчик
# "toggled" сам открывает/закрывает ревилер. Поэтому из меню и по F9
# мы лишь переключаем кнопку — так кнопка и панель никогда не расходятся.
# ============================================================================

proc onToggleSidebar(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  let show = gtk_revealer_get_reveal_child(state.sideRevealer) == FALSE
  gtk_toggle_button_set_active(state.sideToggle, if show: TRUE else: FALSE)


proc onToggleToolbar(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  let show = gtk_revealer_get_reveal_child(state.toolRevealer) == FALSE
  gtk_revealer_set_reveal_child(state.toolRevealer, if show: TRUE else: FALSE)


proc onToggleInfo(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  ## Как и левая панель, правая управляется своей кнопкой на панели инструментов.
  let show = gtk_revealer_get_reveal_child(state.infoRevealer) == FALSE
  gtk_toggle_button_set_active(state.infoToggle, if show: TRUE else: FALSE)


# ============================================================================
# Вид — страницы центральной области
#
# Как и боковая панель, страницы переключаются через кнопки на панели
# инструментов: действие лишь нажимает нужную кнопку, а сама смена
# страницы делается в её обработчике (gui.onModeToggled). Порядок
# кнопок: 0 — редактор, 1 — заметки, 2 — статистика.
# ============================================================================

proc activateMode(idx: int) =
  if state.modeButtons[idx] != nil:
    gtk_toggle_button_set_active(state.modeButtons[idx], TRUE)


proc onShowEditor(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  activateMode(0)


proc onShowNotes(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  activateMode(1)


proc onShowStats(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  activateMode(2)


# ============================================================================
# Настройки — переключение языка
#
# Одно stateful-действие "app.language" вместо двух отдельных: пункты
# меню "English"/"Русский" — это один и тот же action с разным target
# (GVariant-строка "en"/"ru"). Пока состояние действия совпадает с
# target конкретного пункта — GTK сам рисует его отмеченным (радио-
# кнопка), обновлять "галочку" вручную не нужно нигде, кроме
# g_simple_action_set_state ниже, которая и задаёт это состояние.
# ============================================================================

proc onLanguageAction(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  let
    raw  = g_variant_get_string(param, nil)
    code = if raw != nil: $raw else: "en"
  switchLanguage(langFromCode(code))
  g_simple_action_set_state(action, param)


# ============================================================================
# Справка
# ============================================================================

proc onDocs(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  showInfoDialog(state.window, tr("dialog.docs.title"), tr("dialog.docs.body"))
  setStatus(tr("status.docsOpened"))


proc onAbout(action: GSimpleAction, param: GVariant, userData: gpointer) {.cdecl.} =
  runAboutDialog()
  setStatus(tr("status.about"))


# ============================================================================
# Регистрация действий в приложении
#
# Табличный подход: одно место, где перечислены все пары
# "имя действия" -> обработчик — вместо повторяющихся вызовов
# g_simple_action_new/g_signal_connect/g_action_map_add_action.
# ============================================================================

type
  ActionDef = tuple[name: string, callback: GCallback]

const actionDefs: array[16, ActionDef] = [
  ("new",        cast[GCallback](onNew)),
  ("open",       cast[GCallback](onOpen)),
  ("save",       cast[GCallback](onSave)),
  ("saveAs",     cast[GCallback](onSaveAs)),
  ("quit",       cast[GCallback](onQuit)),
  ("selectAll",  cast[GCallback](onSelectAll)),
  ("wordCount",  cast[GCallback](onWordCount)),
  ("insertDemo", cast[GCallback](onInsertDemo)),
  ("toggleSidebar", cast[GCallback](onToggleSidebar)),
  ("toggleToolbar", cast[GCallback](onToggleToolbar)),
  ("toggleInfo", cast[GCallback](onToggleInfo)),
  ("showEditor", cast[GCallback](onShowEditor)),
  ("showNotes",  cast[GCallback](onShowNotes)),
  ("showStats",  cast[GCallback](onShowStats)),
  ("docs",       cast[GCallback](onDocs)),
  ("about",      cast[GCallback](onAbout)),
]


# ============================================================================
# Горячие клавиши
#
# Они соответствуют подсказке в статусбаре (status.hint) и пунктам меню:
# GTK сам вызывает действие, когда нажата комбинация. Строки комбинаций
# GTK копирует, поэтому временный массив можно не хранить.
# ============================================================================

type
  AccelDef = tuple[action: string, key: string]

const accelDefs: array[13, AccelDef] = [
  ("app.new",       "<Control>n"),
  ("app.open",      "<Control>o"),
  ("app.save",      "<Control>s"),
  ("app.saveAs",    "<Control><Shift>s"),
  ("app.quit",      "<Control>q"),
  ("app.wordCount", "F5"),
  ("app.docs",      "F1"),
  ("app.toggleSidebar", "F9"),
  ("app.toggleToolbar", "F8"),
  ("app.toggleInfo", "<Control>i"),
  ("app.showEditor", "<Control>1"),
  ("app.showNotes",  "<Control>2"),
  ("app.showStats",  "<Control>3"),
]


proc registerAccels(app: GtkApplication) =
  for ad in accelDefs:
    # Массив обязан заканчиваться nil — так GTK понимает, где конец.
    var keys: array[2, cstring] = [cstring(ad.key), nil]
    gtk_application_set_accels_for_action(app, cstring(ad.action), addr(keys[0]))


proc registerActions*(app: GtkApplication) =
  for ad in actionDefs:
    let action = g_simple_action_new(cstring(ad.name), nil)
    discard g_signal_connect(action, "activate", ad.callback, nil)
    g_action_map_add_action(cast[GActionMap](app), cast[GAction](action))

  # "app.language" — отдельно от таблицы выше: это stateful-действие
  # (у него есть параметр и текущее состояние), а не простой обработчик
  # без аргументов.
  #
  # GVariantType для параметра/состояния строится вручную: библиотека
  # не оборачивает g_variant_type_new/G_VARIANT_TYPE_STRING, но в GLib
  # GVariantType для базовых типов — это буквально указатель на строку
  # формата ("s" для строки), поэтому cast[GVariantType] от cstring "s"
  # даёт ровно то же значение, что и настоящий G_VARIANT_TYPE_STRING в C.
  let
    stringType   = cast[GVariantType](cstring("s"))
    initialState = g_variant_new_string(cstring(langCode(currentLang)))
    langAction   = g_simple_action_new_stateful(cstring("language"), stringType, initialState)
  discard g_signal_connect(langAction, "activate", cast[GCallback](onLanguageAction), nil)
  g_action_map_add_action(cast[GActionMap](app), cast[GAction](langAction))

  registerAccels(app)
