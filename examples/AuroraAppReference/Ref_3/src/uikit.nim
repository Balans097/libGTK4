################################################################
##  uikit.nim — мелкие помощники для построения виджетов
##
##  Тонкая обёртка над libGTK4: сокращает самые повторяющиеся
##  операции (контейнеры, метки, отступы, CSS-классы). Ни от
##  чего, кроме libGTK4, не зависит — поэтому его безопасно
##  импортировать откуда угодно (gui, toast и т.д.).
################################################################

import std/strutils, std/os, libGTK4


# Папка icons лежит в корне проекта, рядом с main.nim: на уровень выше src/.
# Путь запоминается при компиляции — запасной вариант, если готовую
# программу запускают не из папки проекта.
const sourceIconsDir = parentDir(parentDir(currentSourcePath())) / "icons"


proc css*(w: GtkWidget, classes: string) =
  ## Добавить виджету сразу несколько CSS-классов, разделённых пробелом:
  ## css(box, "glass clip").
  var cur = ""
  for ch in classes & " ":
    if ch == ' ':
      if len(cur) > 0:
        gtk_widget_add_css_class(w, cstring(cur))
      cur = ""
    else:
      add(cur, ch)


proc vbox*(spacing = 0, classes = ""): GtkBox =
  ## Вертикальный контейнер. Если среди классов есть "clip" — содержимое
  ## обрезается по скруглённым углам (overflow = hidden).
  result = gtk_box_new(GTK_ORIENTATION_VERTICAL, gint(spacing))
  if len(classes) > 0:
    css(result, classes)
  if "clip" in classes:
    gtk_widget_set_overflow(result, 1)


proc hbox*(spacing = 0, classes = ""): GtkBox =
  ## Горизонтальный контейнер.
  result = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, gint(spacing))
  if len(classes) > 0:
    css(result, classes)


proc label*(text: string, classes = "", center = false): GtkLabel =
  ## Текстовая метка; по умолчанию выровнена по левому краю.
  result = gtk_label_new(cstring(text))
  gtk_label_set_xalign(result, if center: 0.5 else: 0.0)
  if len(classes) > 0:
    css(result, classes)


proc margins*(w: GtkWidget, m: int) =
  ## Одинаковый отступ со всех четырёх сторон.
  gtk_widget_set_margin_top(w, gint(m))
  gtk_widget_set_margin_bottom(w, gint(m))
  gtk_widget_set_margin_start(w, gint(m))
  gtk_widget_set_margin_end(w, gint(m))


proc expand*(w: GtkWidget) =
  ## Занять всё доступное место по обеим осям.
  gtk_widget_set_hexpand(w, TRUE)
  gtk_widget_set_vexpand(w, TRUE)


proc findIcon(name: string): string =
  ## Найти файл иконки icons/<name>.svg: сначала рядом с запущенной
  ## программой, затем в папке проекта, где её собирали. "" — не найден.
  for dir in [getAppDir() / "icons", sourceIconsDir]:
    let path = dir / (name & ".svg")
    if fileExists(path):
      return path
  result = ""


proc gdk_pixbuf_new_from_file_at_size(filename: cstring, width: gint, height: gint,
                                      error: ptr GError): GdkPixbuf {.importc, cdecl.}
  ## Загрузка с масштабированием: SVG при этом перерисовывается в нужном
  ## размере (а не растягивается), поэтому иконка остаётся чёткой.


proc iconImage*(name: string, size = 24): GtkWidget =
  ## Цветная иконка из файла icons/<name>.svg размером size x size px.
  ## Если файла нет, вместо неё показывается значок «картинка не найдена» —
  ## это сразу заметно.
  let path = findIcon(name)
  if len(path) == 0:
    return gtk_image_new_from_icon_name("image-missing")
  let pixbuf = gdk_pixbuf_new_from_file_at_size(cstring(path), gint(size), gint(size), nil)
  if pixbuf == nil:
    return gtk_image_new_from_file(cstring(path))
  let texture = gdk_texture_new_for_pixbuf(pixbuf)
  result = gtk_image_new_from_paintable(texture)
  g_object_unref(cast[gpointer](texture))
  g_object_unref(cast[gpointer](pixbuf))
