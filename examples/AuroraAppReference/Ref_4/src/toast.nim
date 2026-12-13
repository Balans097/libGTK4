################################################################
##  toast.nim — всплывающие уведомления («тосты»)
##
##  Тост — белая «пилюля» с акцентной рамкой, которая выезжает
##  сверху по центру окна (GtkRevealer, переход SWING_DOWN),
##  держится пару секунд и сама прячется. Новый тост поверх
##  старого сбрасывает таймер скрытия.
##
##  Модуль ни от чего, кроме libGTK4/config/uikit, не зависит,
##  поэтому showToast можно вызывать из любого другого модуля.
################################################################

import libGTK4, config, uikit


var
  toastRev:   GtkRevealer    ## контейнер с анимацией появления
  toastLabel: GtkLabel       ## текст тоста
  toastTimer: guint          ## id активного таймера скрытия; 0 — нет


proc hideToast(data: gpointer): gboolean {.cdecl.} =
  ## Таймер: прячем тост и возвращаем FALSE, чтобы таймер не повторялся.
  toastTimer = 0
  gtk_revealer_set_reveal_child(toastRev, FALSE)
  result = FALSE


proc showToast*(msg: string) =
  ## Показать тост с текстом msg на toastShowMs миллисекунд.
  if toastRev == nil:
    return
  gtk_label_set_text(toastLabel, cstring("✦ " & msg))
  if toastTimer != 0:
    discard g_source_remove(toastTimer)
  gtk_revealer_set_reveal_child(toastRev, TRUE)
  toastTimer = g_timeout_add(guint(toastShowMs), hideToast, nil)


proc buildToast*(): GtkWidget =
  ## Собрать виджет тоста — его кладут поверх всего остального
  ## (gtk_overlay_add_overlay), он сам выравнивается по верху-центру.
  toastLabel = label("", "", true)

  let pill = hbox(0, "toast")
  gtk_box_append(pill, toastLabel)

  toastRev = gtk_revealer_new()
  gtk_revealer_set_transition_type(toastRev, GTK_REVEALER_TRANSITION_TYPE_SWING_DOWN)
  gtk_revealer_set_transition_duration(toastRev, guint(toastTransitionMs))
  gtk_revealer_set_child(toastRev, pill)
  gtk_widget_set_halign(toastRev, GTK_ALIGN_CENTER)
  gtk_widget_set_valign(toastRev, GTK_ALIGN_START)
  gtk_widget_set_margin_top(toastRev, 12)
  result = toastRev
