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
##    2. раскладка: меню, редактор, статусбар — «стеклянные» панели
##    3. тост — всплывающее уведомление (toast.nim)
##  Слои складываются через GtkOverlay.
##
##  Подписи меню и виджетов берутся через i18n.tr() — этот модуль
##  ничего не хардкодит на конкретном языке.
################################################################

import libGTK4, config, i18n, docmodel, actions, uikit, aurora, toast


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
  ## Собрать модель меню и обернуть её в виджет GtkPopoverMenuBar,
  ## оформленный как стеклянная «пилюля» (класс glass-bar), прижатая
  ## к левому краю. Виджет держит собственную ссылку на модель,
  ## поэтому нашу можно сразу освободить.
  let model = buildMenuModel()
  result = cast[GtkWidget](gtk_popover_menu_bar_new_from_model(cast[pointer](model)))
  g_object_unref(cast[gpointer](model))

  css(result, "glass-bar")
  gtk_widget_set_halign(result, GTK_ALIGN_START)
  gtk_widget_set_margin_top(result, gint(panelMargin))
  gtk_widget_set_margin_start(result, gint(panelMargin))
  gtk_widget_set_margin_end(result, gint(panelMargin))


proc rebuildMenuBar*() =
  ## Пересобрать виджет меню на текущем языке и заменить им старый
  ## прямо в раскладке — вызывается из actions.switchLanguage через
  ## хук onLanguageChanged.
  let newWidget = buildMenuBarWidget()
  gtk_box_insert_child_after(state.mainBox, newWidget, state.menuBarWidget)
  gtk_box_remove(state.mainBox, state.menuBarWidget)
  state.menuBarWidget = newWidget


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
  gtk_widget_set_margin_start(panel, gint(panelMargin))
  gtk_widget_set_margin_end(panel, gint(panelMargin))
  gtk_widget_set_margin_top(panel, 10)
  gtk_widget_set_margin_bottom(panel, 10)
  result = panel


# ============================================================================
# Статусбар — стеклянная «пилюля» на всю ширину окна
# ============================================================================

proc buildStatusBar(): GtkWidget =
  let
    bar  = hbox(0, "glass-bar statusbar")
    lbl  = label(tr("app.welcome"), "status-main")
    hint = label(tr("status.hint"), "status-hint")

  gtk_widget_set_hexpand(lbl, TRUE)
  gtk_label_set_xalign(hint, 1.0)
  gtk_widget_set_margin_end(hint, 4)
  gtk_box_append(bar, lbl)
  gtk_box_append(bar, hint)

  gtk_widget_set_margin_start(bar, gint(panelMargin))
  gtk_widget_set_margin_end(bar, gint(panelMargin))
  gtk_widget_set_margin_bottom(bar, gint(panelMargin))

  state.statusLabel = lbl
  state.hintLabel   = hint
  result = bar


# ============================================================================
# Компоновка главного окна
# ============================================================================

proc buildMainLayout(): GtkWidget =
  let box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 0)
  state.mainBox = box

  state.menuBarWidget = buildMenuBarWidget()
  gtk_box_append(box, state.menuBarWidget)

  gtk_box_append(box, buildEditor())
  gtk_box_append(box, buildStatusBar())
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
  # на процедуру, а саму пересборку меню делает gui.rebuildMenuBar.
  onLanguageChanged = rebuildMenuBar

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
