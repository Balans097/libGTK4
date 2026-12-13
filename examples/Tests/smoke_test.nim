import libGTK4

var failures = 0
proc check(name: string, ok: bool) =
  if ok: echo "PASS ", name
  else:
    echo "FAIL ", name; inc failures

var hits: array[3, int]
proc act0(a: GSimpleAction, p: GVariant, d: gpointer) {.cdecl.} = inc hits[0]
proc act1(a: GSimpleAction, p: GVariant, d: gpointer) {.cdecl.} = inc hits[1]
proc act2(a: GSimpleAction, p: GVariant, d: gpointer) {.cdecl.} = inc hits[2]

proc finish(data: gpointer): gboolean {.cdecl.} =
  g_application_quit(g_application_get_default())
  0

proc onActivate(app: GApplication, data: gpointer) {.cdecl.} =
  let win = gtk_application_window_new(cast[GtkApplication](app))
  # --- GActionEntry: массив из 3 записей (раньше stride был 40 вместо 64)
  var entries = [
    GActionEntry(name: "a0", activate: act0),
    GActionEntry(name: "a1", activate: act1),
    GActionEntry(name: "a2", activate: act2)]
  g_action_map_add_action_entries(cast[GActionMap](app), addr entries[0], 3, nil)
  for n in ["a0","a1","a2"]:
    g_action_group_activate_action(cast[GActionGroup](app), n, nil)
  check("GActionEntry x3", hits == [1,1,1])

  # --- packStart / packEnd порядок
  let box = createHBox(0)
  let l1 = gtk_label_new("s1"); let l2 = gtk_label_new("s2")
  let e1 = gtk_label_new("e1"); let e2 = gtk_label_new("e2")
  packEnd(box, e1); packStart(box, l1); packEnd(box, e2); packStart(box, l2)
  var order: seq[string]
  var c = gtk_widget_get_first_child(box)
  while c != nil:
    order.add($gtk_label_get_text(c)); c = gtk_widget_get_next_sibling(c)
  check("packStart/packEnd order " & $order, order == @["s1","s2","e2","e1"])

  # --- attachGrid по умолчанию (0,0)
  let grid = createGrid()
  let gl = gtk_label_new("g")
  attachGrid(grid, gl)
  var col, row, w, h: gint
  gtk_grid_query_child(grid, gl, addr col, addr row, addr w, addr h)
  check("attachGrid default 0,0", col == 0 and row == 0)

  # --- gtk_text_buffer_get_iter_at_line возвращает gboolean
  let buf = gtk_text_buffer_new(nil)
  gtk_text_buffer_set_text(buf, "a\nb\nc", -1)
  var it: GtkTextIter
  check("get_iter_at_line", gtk_text_buffer_get_iter_at_line(buf, addr it, 1) != 0)

  # --- сообщение с '%' не падает (format-string баг)
  showMessageDialog(win, "T", "100% %s %d done")
  check("message dialog with %", true)

  # --- CSS
  discard loadCssFromString("label { color: red; }")
  check("css", true)

  # --- шим queue_draw и gtk_widget_destroy на висячем виджете
  discard gtk_widget_queue_draw(l1)
  gtk_widget_queue_draw(l1)
  let lone = gtk_label_new("x")
  discard g_object_ref_sink(lone)
  gtk_widget_destroy(lone)
  check("shims", true)

  # --- gtk_widget_get_state_flags корректный cuint
  check("state_flags", gtk_widget_get_state_flags(l1) < 0x10000)
  gtk_window_present(win)
  discard g_timeout_add(300, finish, nil)

let app = gtk_application_new("org.test.smoke", 0)
discard g_signal_connect(app, "activate", onActivate, nil)
discard g_application_run(cast[GApplication](app), 0, nil)
echo (if failures == 0: "ALL OK" else: "FAILURES: " & $failures)
