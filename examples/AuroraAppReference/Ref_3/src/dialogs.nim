################################################################
##  dialogs.nim — диалоговые окна
##
##  Всё, что открывает отдельное GTK-окно поверх главного:
##  открытие/сохранение файла и окно "О программе". Простые
##  информационные диалоги и диалоги ошибки (showInfoDialog,
##  showErrorDialog, showWarningDialog) уже есть в libGTK4 —
##  здесь они не дублируются, а вызываются напрямую.
##
##  Логика файлового ввода-вывода сюда НЕ переносится — только
##  вызывается из fileio.nim; сам этот модуль лишь решает, что
##  показать пользователю по результату.
################################################################

import libGTK4, config, i18n, docmodel, fileio, toast


# ============================================================================
# Диалог «Открыть файл»
# ============================================================================

proc runOpenDialog*() =
  let dlg = gtk_file_chooser_dialog_new(
    cstring(tr("dialog.open.title")),
    state.window,
    GTK_FILE_CHOOSER_ACTION_OPEN,
    cstring(tr("dialog.open.cancel")), gint(GTK_RESPONSE_CANCEL),
    cstring(tr("dialog.open.accept")), gint(GTK_RESPONSE_ACCEPT),
    nil)
  gtk_window_set_modal(cast[GtkWindow](dlg), TRUE)

  proc onResponse(dialog: GtkFileChooserDialog, responseId: gint,
                  userData: gpointer) {.cdecl.} =
    if responseId == gint(GTK_RESPONSE_ACCEPT):
      let gfile = gtk_file_chooser_get_file(cast[GtkFileChooser](dialog))
      if gfile != nil:
        let cpath = g_file_get_path(gfile)
        if cpath != nil:
          let fullPath = $cpath
          g_free(cast[gpointer](cpath))
          let (content, res) = loadFromPath(fullPath)
          if res.ok:
            setBufferText(content)
            state.docPath  = fullPath
            state.docTitle = baseName(fullPath)
            markModified(false)
            setStatus(tr("status.opened") & state.docTitle)
            showToast(tr("status.opened") & state.docTitle)
          else:
            showErrorDialog(state.window, tr("dialog.error.read"), res.error)
        g_object_unref(cast[gpointer](gfile))
    gtk_window_destroy(cast[GtkWindow](dialog))

  discard g_signal_connect(dlg, "response", cast[GCallback](onResponse), nil)
  gtk_window_present(cast[GtkWindow](dlg))


# ============================================================================
# Диалог «Сохранить как»
# ============================================================================

proc runSaveAsDialog*() =
  let dlg = gtk_file_chooser_dialog_new(
    cstring(tr("dialog.saveAs.title")),
    state.window,
    GTK_FILE_CHOOSER_ACTION_SAVE,
    cstring(tr("dialog.saveAs.cancel")), gint(GTK_RESPONSE_CANCEL),
    cstring(tr("dialog.saveAs.accept")), gint(GTK_RESPONSE_ACCEPT),
    nil)
  gtk_window_set_modal(cast[GtkWindow](dlg), TRUE)

  let suggested = suggestedFileName(
    state.docTitle, tr("app.title.untitled"), tr("dialog.saveAs.defaultName"))
  gtk_file_chooser_set_current_name(cast[GtkFileChooser](dlg), cstring(suggested))

  proc onResponse(dialog: GtkFileChooserDialog, responseId: gint,
                  userData: gpointer) {.cdecl.} =
    if responseId == gint(GTK_RESPONSE_ACCEPT):
      let gfile = gtk_file_chooser_get_file(cast[GtkFileChooser](dialog))
      if gfile != nil:
        let cpath = g_file_get_path(gfile)
        if cpath != nil:
          let fullPath = $cpath
          g_free(cast[gpointer](cpath))
          let res = saveToPath(fullPath, bufferText())
          if res.ok:
            state.docPath  = fullPath
            state.docTitle = baseName(fullPath)
            markModified(false)
            setStatus(tr("status.saved") & state.docTitle)
            showToast(tr("status.saved") & state.docTitle)
          else:
            showErrorDialog(state.window, tr("dialog.error.write"), res.error)
        g_object_unref(cast[gpointer](gfile))
    gtk_window_destroy(cast[GtkWindow](dialog))

  discard g_signal_connect(dlg, "response", cast[GCallback](onResponse), nil)
  gtk_window_present(cast[GtkWindow](dlg))


# ============================================================================
# Диалог «О программе»
# ============================================================================

proc runAboutDialog*() =
  let dlg = gtk_about_dialog_new()
  gtk_about_dialog_set_program_name(dlg, cstring(tr("app.title")))
  gtk_about_dialog_set_version(dlg, cstring(appVersion))
  gtk_about_dialog_set_comments(dlg, cstring(tr("about.comments")))
  gtk_window_set_transient_for(cast[GtkWindow](dlg), state.window)
  gtk_window_set_modal(cast[GtkWindow](dlg), TRUE)

  proc onClose(w: GtkWindow, ud: gpointer): gboolean {.cdecl.} =
    gtk_window_destroy(w)
    result = TRUE

  discard g_signal_connect(dlg, "close-request", cast[GCallback](onClose), nil)
  gtk_window_present(cast[GtkWindow](dlg))
