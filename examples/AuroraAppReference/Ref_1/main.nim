################################################################
##  main.nim — точка входа
##
##  Только: определение языка системы, создание GTK-приложения
##  и запуск главного цикла. Всё остальное — в других модулях:
##    src/i18n.nim     — локализация (EN/RU)
##    src/config.nim   — константы и CSS (theme.css)
##    src/uikit.nim    — мелкие помощники для виджетов
##    src/aurora.nim   — анимированный фон «северное сияние»
##    src/toast.nim    — всплывающие уведомления
##    src/docmodel.nim — модель документа
##    src/fileio.nim   — чтение/запись файлов
##    src/dialogs.nim  — диалоговые окна
##    src/actions.nim  — обработчики действий
##    src/gui.nim      — построение виджетов и раскладки
##
##  Сборка:
##    nim c -d:release main.nim
################################################################

import libGTK4
import src/[config, i18n, gui]


proc onActivate(app: GtkApplication, userData: gpointer) {.cdecl.} =
  setupWindow(app)


proc main() =
  # Язык определяется один раз, до создания каких-либо виджетов —
  # к моменту первого buildMenuBar() tr() уже должен отвечать на
  # правильном языке.
  setLanguage(detectSystemLocale())

  let app = gtk_application_new(
    cstring(appId),
    gint(G_APPLICATION_DEFAULT_FLAGS))

  discard g_signal_connect(app, "activate", cast[GCallback](onActivate), nil)

  let status = g_application_run(cast[GApplication](app), 0, nil)
  g_object_unref(cast[gpointer](app))
  quit(status)


main()
