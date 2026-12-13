################################################################
##  gui.nim — построение интерфейса
##
##  Строит виджеты и раскладку: меню, текстовый редактор,
##  статусбар, фон и главное окно. Логику (что происходит по
##  действию) этот модуль не содержит — она подключается через
##  actions.registerActions; здесь только "из чего состоит экран".
##
##  Слои окна (снизу вверх), как в Aurora Showcase 2:
##    1. фон «северное сияние»          (aurora.nim)
##    2. раскладка (сверху вниз):
##         меню            — классическая полоса вплотную к верху и левому краю
##         панель инструментов — выезжает сверху (GtkRevealer), скрываемая
##         [боковая | страницы | сведения] — боковая выезжает слева, сведения справа (GtkRevealer);
##                         страницы (pages.nim) переключают кнопки панели
##                         инструментов: редактор / заметки / статистика
##         статусбар       — полоса вплотную к низу окна на всю ширину
##    3. тост — всплывающее уведомление (toast.nim)
##  Слои складываются через GtkOverlay.
##
##  Подписи меню и виджетов берутся через i18n.tr() — этот модуль
##  ничего не хардкодит на конкретном языке.
################################################################

import libGTK4, config, i18n, docmodel, actions, uikit, aurora, toast, pages


# ============================================================================
# Меню
#
# Модель меню (GMenu) собирается отдельно от виджета. Сам виджет —
# GtkPopoverMenuBar — встраивается в раскладку окна как обычный
# дочерний виджет (buildMainLayout), а не через "автоматическое" меню
# окна (gtk_application_set_menubar + show-menubar). Это осознанный
# выбор: у второго варианта на практике оказалось ненадёжным
# обновление уже показанного окна при подмене модели — а виджет,
# которым владеем мы сами, можно физически удалить и вставить заново
# (см. rebuildMenuBar), и тогда обновление гарантированно видно.
# ============================================================================

proc buildMenuModel(): GMenu =
  let menuBar = g_menu_new()

  # ── Файл ──
  let fileMenu = g_menu_new()
  g_menu_append(fileMenu, cstring(tr("menu.file.new")),    "app.new")
  g_menu_append(fileMenu, cstring(tr("menu.file.open")),   "app.open")
  g_menu_append(fileMenu, cstring(tr("menu.file.save")),   "app.save")
  g_menu_append(fileMenu, cstring(tr("menu.file.saveAs")), "app.saveAs")

  let exportMenu = g_menu_new()
  g_menu_append(exportMenu, cstring(tr("menu.file.exportPdf")),  "app.saveAs")
  g_menu_append(exportMenu, cstring(tr("menu.file.exportHtml")), "app.saveAs")
  g_menu_append_submenu(fileMenu, cstring(tr("menu.file.export")), cast[GMenuModel](exportMenu))
  g_object_unref(cast[gpointer](exportMenu))

  g_menu_append(fileMenu, cstring(tr("menu.file.quit")), "app.quit")
  g_menu_append_submenu(menuBar, cstring(tr("menu.file")), cast[GMenuModel](fileMenu))
  g_object_unref(cast[gpointer](fileMenu))

  # ── Правка ──
  let editMenu = g_menu_new()
  g_menu_append(editMenu, cstring(tr("menu.edit.selectAll")), "app.selectAll")
  g_menu_append_submenu(menuBar, cstring(tr("menu.edit")), cast[GMenuModel](editMenu))
  g_object_unref(cast[gpointer](editMenu))

  # ── Вид ──
  let viewMenu = g_menu_new()
  g_menu_append(viewMenu, cstring(tr("menu.view.sidebar")), "app.toggleSidebar")
  g_menu_append(viewMenu, cstring(tr("menu.view.toolbar")), "app.toggleToolbar")
  g_menu_append(viewMenu, cstring(tr("menu.view.info")),    "app.toggleInfo")
  g_menu_append(viewMenu, cstring(tr("menu.view.editor")),  "app.showEditor")
  g_menu_append(viewMenu, cstring(tr("menu.view.notes")),   "app.showNotes")
  g_menu_append(viewMenu, cstring(tr("menu.view.stats")),   "app.showStats")
  g_menu_append_submenu(menuBar, cstring(tr("menu.view")), cast[GMenuModel](viewMenu))
  g_object_unref(cast[gpointer](viewMenu))

  # ── Инструменты ──
  let toolsMenu = g_menu_new()
  g_menu_append(toolsMenu, cstring(tr("menu.tools.wordCount")),  "app.wordCount")
  g_menu_append(toolsMenu, cstring(tr("menu.tools.insertDemo")), "app.insertDemo")
  g_menu_append_submenu(menuBar, cstring(tr("menu.tools")), cast[GMenuModel](toolsMenu))
  g_object_unref(cast[gpointer](toolsMenu))

  # ── Настройки (язык) ──
  #
  # Оба пункта — один и тот же action "app.language", разный target
  # ("en"/"ru"). Пока target пункта совпадает с текущим состоянием
  # действия, GTK показывает его отмеченным — вручную рисовать
  # галочку не нужно.
  let
    settingsMenu = g_menu_new()
    itemEN       = g_menu_item_new(cstring(tr("menu.settings.langEn")), nil)
    itemRU       = g_menu_item_new(cstring(tr("menu.settings.langRu")), nil)

  g_menu_item_set_action_and_target_value(
    itemEN, cstring("app.language"), g_variant_new_string(cstring("en")))
  g_menu_append_item(settingsMenu, itemEN)
  g_object_unref(cast[gpointer](itemEN))

  g_menu_item_set_action_and_target_value(
    itemRU, cstring("app.language"), g_variant_new_string(cstring("ru")))
  g_menu_append_item(settingsMenu, itemRU)
  g_object_unref(cast[gpointer](itemRU))

  g_menu_append_submenu(menuBar, cstring(tr("menu.settings")), cast[GMenuModel](settingsMenu))
  g_object_unref(cast[gpointer](settingsMenu))

  # ── Справка ──
  let helpMenu = g_menu_new()
  g_menu_append(helpMenu, cstring(tr("menu.help.docs")),  "app.docs")
  g_menu_append(helpMenu, cstring(tr("menu.help.about")), "app.about")
  g_menu_append_submenu(menuBar, cstring(tr("menu.help")), cast[GMenuModel](helpMenu))
  g_object_unref(cast[gpointer](helpMenu))

  result = menuBar


proc buildMenuBarWidget(): GtkWidget =
  ## Собрать модель меню и обернуть её в виджет GtkPopoverMenuBar —
  ## классическую компактную полосу (класс menu-strip) на всю ширину
  ## окна, без внешних отступов: она плотно прилегает к верхнему и
  ## левому краю. Виджет держит собственную ссылку на модель,
  ## поэтому нашу можно сразу освободить.
  let model = buildMenuModel()
  result = cast[GtkWidget](gtk_popover_menu_bar_new_from_model(cast[pointer](model)))
  g_object_unref(cast[gpointer](model))
  css(result, "menu-strip")


# ============================================================================
# Панель инструментов (сверху, скрываемая)
#
# Слева направо: ☰ (боковая панель) | кнопки действий с иконками |
# справа — переключатель страниц (Редактор / Заметки / Статистика).
#
# Кнопки действий не имеют своих обработчиков: каждой назначено имя
# действия (gtk_actionable_set_action_name), и GTK сам вызывает то же
# действие, что и пункт меню или горячая клавиша — логика остаётся в
# actions.nim. Переключатель страниц — группа GtkToggleButton: в каждый
# момент нажата ровно одна кнопка, а под панелью показана её страница.
# ============================================================================

type
  ToolDef = tuple[icon, labelKey, action: string]

const toolDefs: array[6, ToolDef] = [
  ("new",      "menu.file.new",         "app.new"),
  ("open",     "menu.file.open",        "app.open"),
  ("save",     "menu.file.save",        "app.save"),
  ("saveas",   "menu.file.saveAs",      "app.saveAs"),
  ("selectall","menu.edit.selectAll",   "app.selectAll"),
  ("wordcount", "menu.tools.wordCount", "app.wordCount"),
]


proc onSidebarToggled(btn: GtkToggleButton, userData: gpointer) {.cdecl.} =
  ## Кнопка ☰ нажата/отжата — открыть/закрыть боковую панель.
  gtk_revealer_set_reveal_child(state.sideRevealer, gtk_toggle_button_get_active(btn))


proc onInfoToggled(btn: GtkToggleButton, userData: gpointer) {.cdecl.} =
  ## Правая кнопка ☰ нажата/отжата — открыть/закрыть панель сведений
  ## и сразу показать в ней актуальные данные.
  gtk_revealer_set_reveal_child(state.infoRevealer, gtk_toggle_button_get_active(btn))
  refreshInfo()


proc onModeToggled(btn: GtkToggleButton, userData: gpointer) {.cdecl.} =
  ## Кнопка страницы нажата. Сигнал приходит и от кнопки, которая в группе
  ## отжалась, — на неё не реагируем, показываем только нажатую.
  if gtk_toggle_button_get_active(btn) == FALSE:
    return
  showPage(cast[int](userData))


proc buttonContent(icon: GtkWidget, text: string): GtkWidget =
  ## Содержимое кнопки: иконка и, если текст не пустой, подпись справа.
  let box = hbox(6)
  gtk_box_append(box, icon)
  if len(text) > 0:
    gtk_box_append(box, label(text))
  result = box


proc buildModeSwitcher(): GtkWidget =
  ## Группа кнопок-переключателей страниц. Начальная нажатая кнопка —
  ## та, чья страница сейчас показана (важно при пересборке панели на
  ## смене языка); обработчик подключаем уже после этого.
  let
    group   = hbox(2)
    current = if state.pageStack != nil: $gtk_stack_get_visible_child_name(state.pageStack) else: ""
  for i in 0 ..< pageCount:
    let btn = gtk_toggle_button_new()
    css(btn, "tool-btn mode-btn")
    gtk_button_set_child(btn, buttonContent(iconImage(pageDefs[i].icon, toolIconSize), tr(pageDefs[i].labelKey)))
    gtk_widget_set_tooltip_text(btn, cstring(tr(pageDefs[i].tipKey)))
    if i > 0:
      gtk_toggle_button_set_group(btn, state.modeButtons[0])
    state.modeButtons[i] = btn
    gtk_box_append(group, btn)

  var active = 0
  for i in 0 ..< pageCount:
    if pageDefs[i].name == current:
      active = i
  gtk_toggle_button_set_active(state.modeButtons[active], TRUE)

  for i in 0 ..< pageCount:
    discard g_signal_connect(state.modeButtons[i], "toggled",
                             cast[GCallback](onModeToggled), cast[gpointer](i))
  result = group


proc buildToolbar(): GtkWidget =
  let bar = hbox(4, "tool-strip")

  # ☰ — переключатель боковой панели. Начальное состояние берём у
  # ревилера (важно при пересборке панели на смене языка), и только
  # потом подключаем обработчик.
  let burger = gtk_toggle_button_new()
  css(burger, "tool-btn")
  gtk_button_set_child(burger, buttonContent(gtk_image_new_from_icon_name("open-menu-symbolic"), ""))
  gtk_widget_set_tooltip_text(burger, cstring(tr("tool.sidebar")))
  gtk_toggle_button_set_active(burger, gtk_revealer_get_reveal_child(state.sideRevealer))
  discard g_signal_connect(burger, "toggled", cast[GCallback](onSidebarToggled), nil)
  gtk_box_append(bar, burger)
  state.sideToggle = burger

  gtk_box_append(bar, gtk_separator_new(GTK_ORIENTATION_VERTICAL))

  for td in toolDefs:
    let
      btn  = gtk_button_new()
      text = if toolbarLabels: tr(td.labelKey) else: ""
    css(btn, "tool-btn")
    gtk_button_set_child(btn, buttonContent(iconImage(td.icon, toolIconSize), text))
    gtk_widget_set_tooltip_text(btn, cstring(tr(td.labelKey)))
    gtk_actionable_set_action_name(cast[pointer](btn), cstring(td.action))
    gtk_box_append(bar, btn)

  # Распорка отодвигает переключатель страниц к правому краю.
  let spacer = hbox(0)
  gtk_widget_set_hexpand(spacer, TRUE)
  gtk_box_append(bar, spacer)
  gtk_box_append(bar, buildModeSwitcher())

  # Правая ☰ — переключатель панели сведений, такая же, как левая.
  let infoBtn = gtk_toggle_button_new()
  css(infoBtn, "tool-btn")
  gtk_button_set_child(infoBtn, buttonContent(gtk_image_new_from_icon_name("open-menu-symbolic"), ""))
  gtk_widget_set_tooltip_text(infoBtn, cstring(tr("tool.info")))
  gtk_toggle_button_set_active(infoBtn, gtk_revealer_get_reveal_child(state.infoRevealer))
  discard g_signal_connect(infoBtn, "toggled", cast[GCallback](onInfoToggled), nil)
  gtk_box_append(bar, infoBtn)
  state.infoToggle = infoBtn
  result = bar


# ============================================================================
# Боковая панель (слева, выезжающая)
#
# Стеклянная панель с быстрыми действиями. Кнопки — через имена
# действий, как и на панели инструментов.
# ============================================================================

type
  NavDef = tuple[icon: string, labelKey: string, action: string]

const navDefs: array[6, NavDef] = [
  ("new",       "menu.file.new",         "app.new"),
  ("open",      "menu.file.open",        "app.open"),
  ("save",      "menu.file.save",        "app.save"),
  ("saveas",    "menu.file.saveAs",      "app.saveAs"),
  ("wordcount", "menu.tools.wordCount",  "app.wordCount"),
  ("demo",      "menu.tools.insertDemo", "app.insertDemo"),
]


proc buildSidebar(): GtkWidget =
  let
    side  = vbox(6, "glass")
    inner = vbox(6)

  gtk_widget_set_size_request(side, gint(sidebarWidth), -1)
  gtk_widget_set_hexpand(side, FALSE)
  gtk_widget_set_margin_start(side, gint(panelMargin))
  gtk_widget_set_margin_top(side, gint(panelMargin))
  gtk_widget_set_margin_bottom(side, gint(panelMargin))

  margins(inner, 14)
  gtk_widget_set_vexpand(inner, TRUE)

  gtk_box_append(inner, label(tr("side.title"), "brand"))
  let sub = label(tr("side.sub"), "side-sub")
  gtk_widget_set_margin_bottom(sub, 12)
  gtk_box_append(inner, sub)

  for nd in navDefs:
    let btn = gtk_button_new()
    css(btn, "nav-btn")
    gtk_button_set_child(btn, buttonContent(iconImage(nd.icon, sideIconSize), tr(nd.labelKey)))
    gtk_actionable_set_action_name(cast[pointer](btn), cstring(nd.action))
    gtk_box_append(inner, btn)

  # Распорка прижимает подсказку к низу панели.
  let spacer = vbox(0)
  gtk_widget_set_vexpand(spacer, TRUE)
  gtk_box_append(inner, spacer)
  gtk_box_append(inner, label(tr("side.hint"), "side-hint"))

  gtk_box_append(side, inner)
  result = side


# ============================================================================
# Правая панель сведений (выезжающая справа)
#
# Зеркало боковой панели: тоже стеклянная, но справа. Показывает имя,
# путь, состояние и объём документа; значения обновляет
# docmodel.refreshInfo при каждом изменении документа.
# ============================================================================

const infoKeys: array[4, string] = ["info.name", "info.path", "info.state", "info.size"]


proc buildInfoPanel(): GtkWidget =
  let
    side  = vbox(6, "glass")
    inner = vbox(6)

  gtk_widget_set_size_request(side, gint(infoWidth), -1)
  gtk_widget_set_hexpand(side, FALSE)
  gtk_widget_set_margin_end(side, gint(panelMargin))
  gtk_widget_set_margin_top(side, gint(panelMargin))
  gtk_widget_set_margin_bottom(side, gint(panelMargin))

  margins(inner, 14)
  gtk_widget_set_vexpand(inner, TRUE)

  gtk_box_append(inner, label(tr("info.title"), "brand"))
  let sub = label(tr("info.sub"), "side-sub")
  gtk_widget_set_margin_bottom(sub, 12)
  gtk_box_append(inner, sub)

  for i in 0 ..< len(infoKeys):
    let
      caption = label(tr(infoKeys[i]), "info-name")
      value   = label("", "info-value")
    gtk_label_set_wrap(value, TRUE)
    gtk_label_set_wrap_mode(value, PANGO_WRAP_WORD_CHAR)
    gtk_label_set_max_width_chars(value, 22)
    gtk_label_set_selectable(value, TRUE)
    gtk_widget_set_margin_bottom(value, 10)
    gtk_box_append(inner, caption)
    gtk_box_append(inner, value)
    state.infoValues[i] = value

  gtk_box_append(side, inner)
  result = side


# ============================================================================
# Пересборка локализованных частей
# ============================================================================

proc rebuildLocalized*() =
  ## Пересобрать на текущем языке всё, что содержит переведённые подписи:
  ## меню (заменяется сам виджет в раскладке), панель инструментов и
  ## боковую панель (заменяется содержимое их ревилеров). Вызывается из
  ## actions.switchLanguage через хук onLanguageChanged.
  let newMenu = buildMenuBarWidget()
  gtk_box_insert_child_after(state.mainBox, newMenu, state.menuBarWidget)
  gtk_box_remove(state.mainBox, state.menuBarWidget)
  state.menuBarWidget = newMenu

  gtk_revealer_set_child(state.toolRevealer, buildToolbar())
  gtk_revealer_set_child(state.sideRevealer, buildSidebar())
  gtk_revealer_set_child(state.infoRevealer, buildInfoPanel())
  refreshInfo()
  rebuildPagesLocalized()


# ============================================================================
# Текстовый редактор
#
# Редактор лежит внутри стеклянной панели со скруглёнными углами
# (классы "glass clip"): сверху — тонкая градиентная полоса,
# под ней прокручиваемый GtkTextView с прозрачным фоном, чтобы
# сквозь стекло слегка просвечивал фон Aurora.
# ============================================================================

proc onBufferChanged(buf: GtkTextBuffer, userData: gpointer) {.cdecl.} =
  markModified(true)
  setStatus(tr("status.editing"))
  refreshStatsIfVisible()


proc buildEditor(): GtkWidget =
  let
    panel    = vbox(0, "glass clip")
    scrolled = gtk_scrolled_window_new()
    view     = gtk_text_view_new()

  gtk_widget_add_css_class(view, "editor")
  gtk_text_view_set_wrap_mode(cast[GtkTextView](view), PANGO_WRAP_WORD)
  gtk_text_view_set_left_margin(cast[GtkTextView](view), 20)
  gtk_text_view_set_right_margin(cast[GtkTextView](view), 20)
  gtk_text_view_set_top_margin(cast[GtkTextView](view), 16)
  gtk_text_view_set_bottom_margin(cast[GtkTextView](view), 16)

  state.textBuffer = gtk_text_view_get_buffer(cast[GtkTextView](view))
  discard g_signal_connect(state.textBuffer, "changed", cast[GCallback](onBufferChanged), nil)

  gtk_scrolled_window_set_child(cast[GtkScrolledWindow](scrolled), view)
  gtk_widget_set_vexpand(scrolled, TRUE)

  gtk_box_append(panel, vbox(0, "accent-line"))
  gtk_box_append(panel, scrolled)

  expand(panel)
  margins(panel, panelMargin)
  result = panel


# ============================================================================
# Статусбар — компактная полоса на всю ширину, вплотную к нижнему краю
# ============================================================================

proc buildStatusBar(): GtkWidget =
  let
    bar  = hbox(0, "status-strip")
    lbl  = label(tr("app.welcome"), "status-main")
    hint = label(tr("status.hint"), "status-hint")

  gtk_widget_set_hexpand(lbl, TRUE)
  gtk_label_set_xalign(hint, 1.0)
  gtk_box_append(bar, lbl)
  gtk_box_append(bar, hint)

  state.statusLabel = lbl
  state.hintLabel   = hint
  result = bar


# ============================================================================
# Компоновка главного окна
# ============================================================================

proc buildMainLayout(): GtkWidget =
  let box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 0)
  state.mainBox = box

  # Ревилеры создаём до панелей: панель инструментов при сборке читает
  # состояние боковой панели. Боковая и инструментов по умолчанию открыты.
  let
    toolRev = gtk_revealer_new()
    sideRev = gtk_revealer_new()
    infoRev = gtk_revealer_new()
  state.toolRevealer = toolRev
  state.sideRevealer = sideRev
  state.infoRevealer = infoRev

  gtk_revealer_set_transition_type(toolRev, GTK_REVEALER_TRANSITION_TYPE_SLIDE_DOWN)
  gtk_revealer_set_transition_duration(toolRev, guint(toolbarTransitionMs))
  gtk_revealer_set_reveal_child(toolRev, TRUE)

  gtk_revealer_set_transition_type(sideRev, GTK_REVEALER_TRANSITION_TYPE_SLIDE_RIGHT)
  gtk_revealer_set_transition_duration(sideRev, guint(sidebarTransitionMs))
  gtk_revealer_set_reveal_child(sideRev, TRUE)

  # Правая панель сведений: выезжает справа, по умолчанию закрыта.
  gtk_revealer_set_transition_type(infoRev, GTK_REVEALER_TRANSITION_TYPE_SLIDE_LEFT)
  gtk_revealer_set_transition_duration(infoRev, guint(infoTransitionMs))
  gtk_revealer_set_reveal_child(infoRev, FALSE)

  gtk_revealer_set_child(sideRev, buildSidebar())
  gtk_revealer_set_child(infoRev, buildInfoPanel())
  gtk_revealer_set_child(toolRev, buildToolbar())

  # Средняя часть: [боковая панель | страницы]. Редактор — одна из
  # страниц; остальные (заметки, статистика) добавляет buildPageStack.
  let middle = hbox(0)
  expand(middle)
  gtk_box_append(middle, sideRev)
  gtk_box_append(middle, buildPageStack(buildEditor()))
  gtk_box_append(middle, infoRev)

  state.menuBarWidget = buildMenuBarWidget()
  gtk_box_append(box, state.menuBarWidget)
  gtk_box_append(box, toolRev)
  gtk_box_append(box, middle)
  gtk_box_append(box, buildStatusBar())
  refreshInfo()
  result = box


# ============================================================================
# Инициализация окна приложения
# ============================================================================

proc setupWindow*(app: GtkApplication) =
  # Тема — всегда светлая, даже если вся система настроена на тёмную.
  g_object_set(gtk_settings_get_default(), "gtk-application-prefer-dark-theme", cint(0), nil)
  discard loadCssFromString(appCSS)

  state.app = app
  registerActions(app)

  # Хук на смену языка: actions.nim не импортирует gui.nim (иначе был
  # бы цикл), поэтому он лишь дёргает этот хук через переменную-указатель
  # на процедуру, а саму пересборку делает gui.rebuildLocalized.
  onLanguageChanged = rebuildLocalized

  let win = createAppWindow(
    app,
    tr("app.title") & " — " & tr("app.title.untitled"),
    windowDefaultWidth,
    windowDefaultHeight)

  state.window   = win
  state.docTitle = tr("app.title.untitled")

  # Слои: фон -> раскладка -> тост.
  let overlay = gtk_overlay_new()
  gtk_overlay_set_child(overlay, buildAuroraBackground())
  gtk_overlay_add_overlay(overlay, buildMainLayout())
  gtk_overlay_add_overlay(overlay, buildToast())

  gtk_window_set_child(win, overlay)
  gtk_window_present(win)

  setStatus(tr("app.welcome"))
