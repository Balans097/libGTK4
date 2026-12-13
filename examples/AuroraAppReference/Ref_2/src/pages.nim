################################################################
##  pages.nim — страницы центральной области
##
##  Под панелью инструментов лежит GtkStack с тремя страницами,
##  которые переключают кнопки панели (и пункты меню «Вид», и
##  Ctrl+1/2/3):
##    editor — основной текстовый редактор (строится в gui.nim)
##    notes  — отдельное поле «Заметки»: другой буфер, тёплый
##             фон и другой шрифт; в файл не сохраняется
##    stats  — статистика документа: плитки со словами,
##             символами и строками
##
##  Страницы различаются фоном и цветом верхней полосы, чтобы
##  сразу было видно, что кнопка действительно что-то переключила.
################################################################

import libGTK4, config, i18n, docmodel, uikit


type
  PageDef* = tuple[name, icon, labelKey, tipKey, statusKey: string]

const pageDefs*: array[pageCount, PageDef] = [
  ("editor", "document-edit-symbolic",  "menu.view.editor", "tool.page.editor", "status.page.editor"),
  ("notes",  "text-x-generic-symbolic", "menu.view.notes",  "tool.page.notes",  "status.page.notes"),
  ("stats",  "view-grid-symbolic",      "menu.view.stats",  "tool.page.stats",  "status.page.stats"),
]

const
  statsIndex = 2
  statKeys: array[4, string] = ["stat.words", "stat.chars", "stat.lines", "stat.notes"]


# ============================================================================
# Статистика
# ============================================================================

proc refreshStats*() =
  ## Пересчитать числа на странице статистики по текущим буферам.
  if state.statValues[0] == nil:
    return
  let
    chars  = int(gtk_text_buffer_get_char_count(state.textBuffer))
    lines  = if chars == 0: 0 else: int(gtk_text_buffer_get_line_count(state.textBuffer))
    notes  = int(gtk_text_buffer_get_char_count(state.notesBuffer))
    values = [countWords(), chars, lines, notes]
  for i in 0 ..< len(values):
    gtk_label_set_text(state.statValues[i], cstring($values[i]))


proc statsVisible(): bool =
  if state.pageStack == nil:
    return false
  let name = gtk_stack_get_visible_child_name(state.pageStack)
  result = name != nil and $name == pageDefs[statsIndex].name


proc refreshStatsIfVisible*() =
  ## Обновить статистику, только если она сейчас на экране
  ## (вызывается при каждом изменении текста — должна быть дешёвой).
  if statsVisible():
    refreshStats()


# ============================================================================
# Переключение страниц
# ============================================================================

proc showPage*(idx: int) =
  ## Показать страницу номер `idx` (порядок — как в pageDefs) и сказать об
  ## этом в статусбаре.
  gtk_stack_set_visible_child_name(state.pageStack, cstring(pageDefs[idx].name))
  if idx == statsIndex:
    refreshStats()
  setStatus(tr(pageDefs[idx].statusKey))


# ============================================================================
# Построение страниц
# ============================================================================

proc buildNotesPage(): GtkWidget =
  let
    panel    = vbox(0, "glass clip page-notes")
    caption  = label(tr("page.notes.caption"), "page-caption")
    scrolled = gtk_scrolled_window_new()
    view     = gtk_text_view_new()

  gtk_widget_add_css_class(view, "notes-view")
  gtk_text_view_set_wrap_mode(cast[GtkTextView](view), PANGO_WRAP_WORD)
  gtk_text_view_set_left_margin(cast[GtkTextView](view), 20)
  gtk_text_view_set_right_margin(cast[GtkTextView](view), 20)
  gtk_text_view_set_top_margin(cast[GtkTextView](view), 14)
  gtk_text_view_set_bottom_margin(cast[GtkTextView](view), 14)

  state.notesBuffer  = gtk_text_view_get_buffer(cast[GtkTextView](view))
  state.notesCaption = caption

  gtk_scrolled_window_set_child(cast[GtkScrolledWindow](scrolled), view)
  gtk_widget_set_vexpand(scrolled, TRUE)

  gtk_box_append(panel, vbox(0, "accent-line accent-warm"))
  gtk_box_append(panel, caption)
  gtk_box_append(panel, scrolled)

  expand(panel)
  margins(panel, panelMargin)
  result = panel


proc buildStatsPage(): GtkWidget =
  let
    panel   = vbox(0, "glass clip page-stats")
    caption = label(tr("page.stats.caption"), "page-caption")
    grid    = gtk_grid_new()

  gtk_grid_set_row_spacing(grid, guint(14))
  gtk_grid_set_column_spacing(grid, guint(14))
  gtk_grid_set_row_homogeneous(grid, TRUE)
  gtk_grid_set_column_homogeneous(grid, TRUE)
  margins(grid, 20)
  expand(grid)

  for i in 0 ..< len(statKeys):
    let
      card    = vbox(2, "stat-card")
      value   = label("0", "stat-value", true)
      name    = label(tr(statKeys[i]), "stat-name", true)
      topGap  = vbox(0)
      lowGap  = vbox(0)
    gtk_widget_set_vexpand(topGap, TRUE)
    gtk_widget_set_vexpand(lowGap, TRUE)
    gtk_box_append(card, topGap)
    gtk_box_append(card, value)
    gtk_box_append(card, name)
    gtk_box_append(card, lowGap)
    gtk_grid_attach(grid, card, gint(i mod 2), gint(i div 2), 1, 1)
    state.statValues[i] = value

  gtk_box_append(panel, vbox(0, "accent-line accent-cool"))
  gtk_box_append(panel, caption)
  gtk_box_append(panel, grid)

  expand(panel)
  margins(panel, panelMargin)
  refreshStats()
  result = panel


proc buildPageStack*(editor: GtkWidget): GtkWidget =
  ## Собрать центральную область: страницы «Редактор» (готовый виджет
  ## из gui.nim), «Заметки» и «Статистика».
  let stack = gtk_stack_new()
  gtk_stack_set_transition_type(stack, GTK_STACK_TRANSITION_TYPE_CROSSFADE)
  gtk_stack_set_transition_duration(stack, guint(pageTransitionMs))
  expand(stack)

  discard gtk_stack_add_named(stack, editor, "editor")
  discard gtk_stack_add_named(stack, buildNotesPage(), "notes")
  discard gtk_stack_add_named(stack, buildStatsPage(), "stats")

  state.pageStack = stack
  result = stack


proc rebuildPagesLocalized*() =
  ## Перевести страницы на текущий язык. Тексты пользователя (буферы
  ## редактора и заметок) не трогаем: заметки меняют только заголовок,
  ## а страница статистики, где нет пользовательского текста, строится заново.
  gtk_label_set_text(state.notesCaption, cstring(tr("page.notes.caption")))
  let
    current = $gtk_stack_get_visible_child_name(state.pageStack)
    oldPage = gtk_stack_get_child_by_name(state.pageStack, "stats")
  gtk_stack_remove(state.pageStack, oldPage)
  discard gtk_stack_add_named(state.pageStack, buildStatsPage(), "stats")
  gtk_stack_set_visible_child_name(state.pageStack, cstring(current))
