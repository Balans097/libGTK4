################################################################
##  docmodel.nim — модель документа и состояние приложения
##
##  Модуль называется docmodel, а не state, намеренно: модуль с
##  тем же именем, что и его главная экспортируемая переменная
##  (`state`), даёт неоднозначность — `state.window` из другого
##  модуля Nim трактует как "искать символ window в модуле state",
##  а не как обращение к полю переменной.
##
##  Здесь хранится единственный источник истины о текущем
##  документе (буфер, путь, флаг изменений) и о виджетах,
##  которые показывают его статус (заголовок окна, статусбар).
##
##  Модуль работает с GtkTextBuffer напрямую — без этого не
##  обойтись, буфер и есть модель текста в GTK, — но НЕ строит
##  диалоги и не содержит обработчиков действий: это задача
##  dialogs.nim и actions.nim соответственно.
################################################################

import libGTK4, i18n


# ============================================================================
# Состояние приложения
# ============================================================================

const pageCount* = 3               ## страниц в центральной области: редактор, заметки, статистика

type
  AppState* = object
    app*:           GtkApplication  ## само GTK-приложение
    window*:        GtkWindow       ## главное окно
    mainBox*:       GtkBox          ## вертикальный контейнер верхнего уровня
                                    ## (меню + редактор + статусбар) — нужен,
                                    ## чтобы заменить виджет меню на лету
    menuBarWidget*: GtkWidget       ## текущий виджет меню (GtkPopoverMenuBar),
                                    ## пересобирается при смене языка
    toolRevealer*:  GtkRevealer     ## выезжающая панель инструментов (сверху)
    sideRevealer*:  GtkRevealer     ## выезжающая боковая панель (слева)
    sideToggle*:    GtkToggleButton ## кнопка ☰ на панели инструментов; её
                                    ## состояние зеркалит видимость боковой панели
    infoRevealer*:  GtkRevealer     ## выезжающая правая панель сведений
    infoToggle*:    GtkToggleButton ## кнопка ☰ справа на панели инструментов
    infoValues*:    array[4, GtkLabel]
                                    ## значения на панели сведений: имя, путь,
                                    ## состояние, объём
    pageStack*:     GtkStack        ## центральная область: страницы редактор / заметки / статистика
    modeButtons*:   array[pageCount, GtkToggleButton]
                                    ## кнопки переключения страниц на панели инструментов
    textBuffer*:    GtkTextBuffer   ## буфер текстового редактора
    notesBuffer*:   GtkTextBuffer   ## буфер страницы «Заметки» (в файл не сохраняется)
    notesCaption*:  GtkLabel        ## заголовок страницы заметок (переводится на лету)
    statValues*:    array[4, GtkLabel]
                                    ## числа на странице статистики
    statusLabel*:   GtkLabel        ## строка состояния — левая часть статусбара
    hintLabel*:     GtkLabel        ## подсказка — правая часть; хранится отдельно,
                                    ## чтобы её можно было перевести при смене языка
    isModified*:    bool            ## документ изменён с последнего сохранения?
    docTitle*:      string          ## отображаемое имя (basename либо "Без имени")
    docPath*:       string          ## полный путь к файлу; "" — ещё не сохранён


var state*: AppState                ## глобальный синглтон состояния приложения


# ============================================================================
# Статус и заголовок окна
# ============================================================================

proc refreshInfo*()
  ## Обновить правую панель сведений (определена ниже, после countWords).


proc setStatus*(msg: string) =
  ## Показать сообщение в левой части статусбара.
  if state.statusLabel != nil:
    gtk_label_set_text(state.statusLabel, cstring(msg))


proc markModified*(modified: bool) =
  ## Обновить флаг изменений и, вместе с ним, заголовок окна
  ## (звёздочка "*" — признак несохранённых изменений).
  state.isModified = modified
  let
    star  = if modified: " *" else: ""
    title = tr("app.title") & " — " & state.docTitle & star
  gtk_window_set_title(state.window, cstring(title))
  refreshInfo()


proc refreshHint*() =
  ## Обновить текст подсказки в статусбаре текущим переводом.
  ## Вызывается после смены языка (см. actions.switchLanguage).
  if state.hintLabel != nil:
    gtk_label_set_text(state.hintLabel, cstring(tr("status.hint")))


# ============================================================================
# Работа с текстовым буфером
# ============================================================================

proc showEditorPage*() =
  ## Переключить центральную область на страницу «Редактор» — через
  ## кнопку на панели инструментов, чтобы кнопка и страница не расходились.
  ## Нужна всем операциям, которые меняют основной текст.
  if state.modeButtons[0] != nil:
    gtk_toggle_button_set_active(state.modeButtons[0], TRUE)


proc bufferText*(): string =
  ## Вернуть всё содержимое текстового буфера одной строкой.
  var
    startIter: GtkTextIter
    endIter:   GtkTextIter
  gtk_text_buffer_get_start_iter(state.textBuffer, addr(startIter))
  gtk_text_buffer_get_end_iter(state.textBuffer, addr(endIter))
  let raw = gtk_text_buffer_get_text(
    state.textBuffer, addr(startIter), addr(endIter), FALSE)
  result = if raw != nil: $raw else: ""


proc setBufferText*(text: string) =
  ## Заменить всё содержимое буфера.
  showEditorPage()
  gtk_text_buffer_set_text(state.textBuffer, cstring(text), gint(len(text)))


proc appendText*(text: string) =
  ## Дописать текст в конец документа.
  showEditorPage()
  var iter: GtkTextIter
  gtk_text_buffer_get_end_iter(state.textBuffer, addr(iter))
  gtk_text_buffer_insert(state.textBuffer, addr(iter), cstring(text), -1)
  markModified(true)
  setStatus(tr("status.textAdded"))


proc clearText*() =
  ## Очистить документ и сбросить имя файла.
  setBufferText("")
  state.docTitle = tr("app.title.untitled")
  state.docPath  = ""
  markModified(false)
  setStatus(tr("status.cleared"))


proc countWords*(): int =
  ## Простой подсчёт слов — разделитель: пробел, таб, перевод строки.
  var
    count  = 0
    inWord = false
  for ch in bufferText():
    if ch in {' ', '\n', '\t', '\r'}:
      inWord = false
    elif not inWord:
      inc(count)
      inWord = true
  result = count


proc refreshInfo*() =
  ## Заполнить панель сведений: имя, путь, состояние и объём документа.
  ## Пока панель закрыта или ещё не построена, ничего не считаем — иначе
  ## подсчёт слов шёл бы на каждое нажатие клавиши зря.
  if state.infoValues[0] == nil or state.textBuffer == nil:
    return
  if gtk_revealer_get_reveal_child(state.infoRevealer) == FALSE:
    return
  let
    path  = if state.docPath == "": tr("info.notSaved") else: state.docPath
    stat  = if state.isModified: tr("info.modified") else: tr("info.saved")
    chars = int(gtk_text_buffer_get_char_count(state.textBuffer))
    size  = $countWords() & " " & tr("info.words") & "\n" & $chars & " " & tr("info.chars")
    texts = [state.docTitle, path, stat, size]
  for i in 0 ..< len(texts):
    gtk_label_set_text(state.infoValues[i], cstring(texts[i]))
