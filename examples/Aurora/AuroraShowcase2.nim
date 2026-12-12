# nim c -d:release AuroraShowcase.nim
#
# Aurora 2 (светлая тема) — витрина современных эффектов появления и скрытия виджетов в GTK4.
#
#   1. «Revealer»   — все 9 переходов GtkRevealer + живая регулировка длительности
#                     и каскадное (staggered) появление плиток.
#   2. «Каскад»     — CSS-переходы: плавное проявление с blur, сдвигом и «пружиной»
#                     (cubic-bezier с перелётом), без единой строки анимационного кода.
#   3. «Stack»      — 15 типов переходов GtkStack (crossfade, slide, over, under…).
#   4. «Радиальное» — пружинное радиальное меню: GtkFixed + GskTransform (масштаб),
#                     opacity, свой тик по кадровым часам и easeOutBack.
#
# Поверх всего: анимированное северное сияние (Cairo + tick-callback),
# сайдбар на GtkRevealer (slide-right), «тосты» на GtkRevealer (swing-down).

import std/[math, strutils]
import libGTK4


# ============================================================================
# ПРИВЯЗКИ, КОТОРЫХ НЕТ В ОБЁРТКЕ (объявлены под другими именами — без конфликтов)
# ============================================================================
type
  GraphenePoint = object
    x, y: cfloat

proc cairoArc(cr: cairo_t, xc, yc, r, a1, a2: cdouble)
  {.importc: "cairo_arc", cdecl.}
proc cairoFill(cr: cairo_t) {.importc: "cairo_fill", cdecl.}
proc cairoRgba(cr: cairo_t, r, g, b, a: cdouble)
  {.importc: "cairo_set_source_rgba", cdecl.}
proc cairoSetSource(cr: cairo_t, pat: pointer)
  {.importc: "cairo_set_source", cdecl.}
proc cairoRadial(x0, y0, r0, x1, y1, r1: cdouble): pointer
  {.importc: "cairo_pattern_create_radial", cdecl.}
proc cairoStop(pat: pointer, offset, r, g, b, a: cdouble)
  {.importc: "cairo_pattern_add_color_stop_rgba", cdecl.}
proc cairoPatternFree(pat: pointer)
  {.importc: "cairo_pattern_destroy", cdecl.}

proc addTick(w: GtkWidget, cb: pointer, data: gpointer, notify: pointer): guint
  {.importc: "gtk_widget_add_tick_callback", cdecl.}
proc frameTime(clock: pointer): int64
  {.importc: "gdk_frame_clock_get_frame_time", cdecl.}
proc setOpacity(w: GtkWidget, o: cdouble)
  {.importc: "gtk_widget_set_opacity", cdecl.}

proc fixedSetTransform(f: GtkFixed, w: GtkWidget, t: pointer)
  {.importc: "gtk_fixed_set_child_transform", cdecl.}
proc gskTranslate(next: pointer, p: ptr GraphenePoint): pointer
  {.importc: "gsk_transform_translate", cdecl.}
proc gskScale(next: pointer, fx, fy: cfloat): pointer
  {.importc: "gsk_transform_scale", cdecl.}
proc gskUnref(t: pointer) {.importc: "gsk_transform_unref", cdecl.}
proc setOverflow(w: GtkWidget, o: cint)
  {.importc: "gtk_widget_set_overflow", cdecl.}   # 1 = GTK_OVERFLOW_HIDDEN


# ============================================================================
# МЕЛКИЕ ХЕЛПЕРЫ
# ============================================================================
proc clamp01(x: float): float = max(0.0, min(1.0, x))

proc easeOutBack(t: float): float =
  ## «Пружина»: короткий перелёт за целевое значение и возврат.
  const c1 = 1.70158
  const c3 = c1 + 1.0
  let u = t - 1.0
  result = 1.0 + c3 * u * u * u + c1 * u * u

template on(inst: untyped, sig: cstring, handler: untyped, data: untyped = nil) =
  discard g_signal_connect_data(inst, sig, cast[GCallback](handler), data, nil, 0)

proc css(w: GtkWidget, classes: string) =
  ## Добавляет сразу несколько CSS-классов, разделённых пробелом.
  var cur = ""
  for ch in classes & " ":
    if ch == ' ':
      if cur.len > 0: gtk_widget_add_css_class(w, cur.cstring)
      cur = ""
    else: cur.add ch

proc vbox(spacing = 0, classes = ""): GtkBox =
  result = gtk_box_new(GTK_ORIENTATION_VERTICAL, spacing.gint)
  if classes.len > 0: css(result, classes)
  if "holder" in classes or "clip" in classes:
    setOverflow(result, 1)   # обрезаем содержимое по скруглённым углам

proc hbox(spacing = 0, classes = ""): GtkBox =
  result = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, spacing.gint)
  if classes.len > 0: css(result, classes)

proc label(text: string, classes = "", center = false): GtkLabel =
  result = gtk_label_new(text.cstring)
  gtk_label_set_xalign(result, if center: 0.5 else: 0.0)
  if classes.len > 0: css(result, classes)

proc margins(w: GtkWidget, m: int) =
  gtk_widget_set_margin_top(w, m.gint)
  gtk_widget_set_margin_bottom(w, m.gint)
  gtk_widget_set_margin_start(w, m.gint)
  gtk_widget_set_margin_end(w, m.gint)

proc expand(w: GtkWidget) =
  gtk_widget_set_hexpand(w, 1)
  gtk_widget_set_vexpand(w, 1)


# ============================================================================
# CSS — вся «красота» оформления и CSS-анимации
# ============================================================================
const appCss = """
window { background: #f3f5ff; }
label  { color: #1d2142; }
headerbar { background: transparent; box-shadow: none; border: none; }
headerbar button { color: #1d2142; background: rgba(255,255,255,0.7); border: 1px solid rgba(60,70,140,0.14); box-shadow: none; }

.page-title { font-size: 30px; font-weight: 800; }
.page-sub   { font-size: 14px; color: rgba(29,33,66,0.62); }
.hint       { font-size: 13px; color: rgba(29,33,66,0.58); }
.brand      { font-size: 22px; font-weight: 800; letter-spacing: 1px; }

.glass {
  background: rgba(255,255,255,0.52);
  border: 1px solid rgba(255,255,255,0.95);
  border-radius: 24px;
  box-shadow: 0 12px 40px rgba(70,80,160,0.18);
}
.clip { border-radius: 24px; }

/* ---------- навигация ---------- */
.nav-btn {
  background: transparent; border: none; box-shadow: none;
  border-radius: 14px; padding: 12px 16px;
  color: rgba(29,33,66,0.75);
  transition: all 260ms cubic-bezier(.2,.8,.2,1);
}
.nav-btn label { color: inherit; font-weight: 600; }
.nav-btn:hover { background: rgba(124,92,255,0.12); color: #1d2142; }
.nav-btn.active {
  background-image: linear-gradient(135deg, #7c5cff, #19b8f5);
  color: white;
  box-shadow: 0 8px 24px rgba(124,92,255,0.38);
}

/* ---------- «пилюли» ---------- */
.pill {
  background: rgba(255,255,255,0.8);
  border: 1px solid rgba(60,70,140,0.18);
  border-radius: 999px; padding: 6px 16px; box-shadow: none;
  transition: all 220ms ease;
}
.pill:hover   { background: rgba(255,255,255,1); border-color: rgba(124,92,255,0.5); }
.pill:checked {
  background-image: linear-gradient(135deg, #7c5cff, #19b8f5);
  border-color: transparent;
  box-shadow: 0 6px 18px rgba(124,92,255,0.35);
}
.pill:checked label { color: white; }

/* ---------- Revealer-плитки ---------- */
.holder {
  border-radius: 18px;
  background: rgba(255,255,255,0.45);
  border: 1px dashed rgba(60,70,140,0.28);
}
.tile-card { border-radius: 16px; padding: 8px; }
.tile-card label { color: white; }
.tile-emoji { font-size: 30px; }
.tile-name  { font-size: 12px; font-weight: 700; }
.tile-0 { background-image: linear-gradient(135deg,#ff6b9d,#c44cff); }
.tile-1 { background-image: linear-gradient(135deg,#7c5cff,#19b8f5); }
.tile-2 { background-image: linear-gradient(135deg,#19b8f5,#2bd9a5); }
.tile-3 { background-image: linear-gradient(135deg,#ffb347,#ff5e62); }
.tile-4 { background-image: linear-gradient(135deg,#f857a6,#ff5858); }
.tile-5 { background-image: linear-gradient(135deg,#34d399,#14b8a6); }
.tile-6 { background-image: linear-gradient(135deg,#667eea,#764ba2); }
.tile-7 { background-image: linear-gradient(135deg,#fddb92,#ffc3a0); }
.tile-7 label { color: #3a2a40; }
.tile-8 { background-image: linear-gradient(135deg,#fa709a,#fee140); }
.tile-8 label { color: #3a2a40; }

/* ---------- каскад на CSS-переходах ---------- */
.cascade-card {
  background: rgba(255,255,255,0.78);
  border: 1px solid rgba(60,70,140,0.12);
  border-radius: 18px; padding: 12px 18px;
  box-shadow: 0 6px 20px rgba(70,80,160,0.10);
  opacity: 1; filter: blur(0px); margin-left: 0px;
  transition: opacity 650ms ease,
              filter 650ms ease,
              margin-left 750ms cubic-bezier(.2,1.1,.3,1.15);
}
.cascade-card.off { opacity: 0; filter: blur(14px); margin-left: 110px; }
.badge {
  min-width: 46px; min-height: 46px; border-radius: 15px;
  font-size: 22px; font-weight: 800;
  background-image: linear-gradient(135deg,#7c5cff,#19b8f5);
}
.badge { color: white; }
.card-title { font-size: 16px; font-weight: 700; }
.card-sub   { font-size: 13px; color: rgba(29,33,66,0.6); }

/* ---------- Stack-демо ---------- */
.stack-card { border-radius: 24px; }
.sc-0 { background-image: linear-gradient(135deg,#7c5cff,#19b8f5); }
.sc-1 { background-image: linear-gradient(135deg,#ff6b9d,#c44cff); }
.sc-2 { background-image: linear-gradient(135deg,#ffb347,#ff5e62); }
.sc-3 { background-image: linear-gradient(135deg,#19b8f5,#2bd9a5); }
.sc-4 { background-image: linear-gradient(135deg,#f857a6,#7c5cff); }
.big-num { font-size: 88px; font-weight: 900; color: white; }
.sc-title { font-size: 20px; font-weight: 700; color: rgba(255,255,255,0.95); }

/* ---------- радиальное меню ---------- */
.fab {
  min-width: 64px; min-height: 64px; padding: 0; border-radius: 32px;
  font-size: 28px; color: white; border: none;
  background-image: linear-gradient(135deg,#7c5cff,#19b8f5);
  box-shadow: 0 10px 30px rgba(124,92,255,0.5);
}
.fab label { color: white; }
.sat {
  min-width: 56px; min-height: 56px; padding: 0; border-radius: 28px;
  font-size: 22px; border: 1px solid rgba(60,70,140,0.16);
  background-image: linear-gradient(135deg,rgba(255,255,255,1),rgba(235,238,255,0.9));
  box-shadow: 0 8px 22px rgba(70,80,160,0.28);
  transition: background-color 200ms ease;
}
.sat label { color: #4b3fd1; }
.sat:hover { background-color: rgba(124,92,255,0.25); }

/* ---------- тост ---------- */
.toast {
  background: rgba(255,255,255,0.97);
  border: 1px solid rgba(124,92,255,0.55);
  border-radius: 999px; padding: 12px 26px;
  box-shadow: 0 12px 34px rgba(124,92,255,0.32);
}
.toast label { font-weight: 700; }

/* ---------- слайдер ---------- */
scale trough { background: rgba(60,70,140,0.18); border-radius: 99px; min-height: 6px; }
scale highlight { background-image: linear-gradient(90deg,#7c5cff,#19b8f5); border-radius: 99px; }
scale slider {
  background: white; border: 1px solid rgba(60,70,140,0.2); border-radius: 99px;
  min-width: 18px; min-height: 18px;
  box-shadow: 0 2px 8px rgba(70,80,160,0.35);
}
"""


# ============================================================================
# ГЛОБАЛЬНОЕ СОСТОЯНИЕ
# ============================================================================
const
  pageNames  = ["Revealer", "Каскад", "Stack", "Радиальное меню"]
  pageIcons  = ["◐", "≋", "❏", "✺"]

var
  window:      GtkWindow
  mainStack:   GtkStack
  sideRev:     GtkRevealer
  navButtons:  seq[GtkWidget]
  currentPage = -1

  aurora:      GtkDrawingArea
  animTime:    int64            ## кадровое время, мкс

  toastRev:    GtkRevealer
  toastLabel:  GtkLabel
  toastTimer:  guint

  # страница 1
  galleryRevs:    seq[GtkRevealer]
  galleryToggles: seq[GtkToggleButton]
  galleryAllBtn:  GtkToggleButton

  # страница 2
  cascadeCards: seq[GtkWidget]
  cascadeBtn:   GtkToggleButton
  cascadeTarget: bool

  # страница 3
  demoStack:    GtkStack
  demoIdx:      int
  demoLabel:    GtkLabel
  demoLastType = GTK_STACK_TRANSITION_TYPE_CROSSFADE

  # страница 4
  fixedArea:  GtkFixed
  ringArea:   GtkDrawingArea
  fabButton:  GtkButton
  satellites: seq[GtkWidget]
  fabP:       float             ## общий прогресс 0..1
  fabDir:     float             ## +1 открываем, -1 закрываем
  fabLast:    int64
  fabTick:    guint


# ============================================================================
# ФОН: СЕВЕРНОЕ СИЯНИЕ (Cairo + кадровые часы)
# ============================================================================
type Blob = tuple[fx, fy, px, py, r, g, b: float]
const blobs: array[5, Blob] = [
  (0.23, 0.17, 0.0, 1.0, 0.45, 0.30, 1.00),   # фиолетовый
  (0.17, 0.29, 2.1, 0.3, 0.10, 0.75, 1.00),   # голубой
  (0.31, 0.21, 4.0, 2.2, 0.15, 0.95, 0.70),   # бирюзовый
  (0.19, 0.26, 5.3, 4.1, 1.00, 0.30, 0.65),   # розовый
  (0.27, 0.13, 3.2, 5.0, 0.35, 0.45, 1.00)]   # индиго

proc drawAurora(area: GtkDrawingArea, cr: cairo_t,
                w, h: gint, data: gpointer) {.cdecl.} =
  let
    t = float(animTime) / 1_000_000.0
    fw = float(w)
    fh = float(h)
  cairo_set_source_rgb(cr, 0.955, 0.965, 1.0)
  cairo_paint(cr)
  for b in blobs:
    let
      x = fw * (0.5 + 0.42 * sin(t * b.fx + b.px))
      y = fh * (0.5 + 0.40 * cos(t * b.fy + b.py))
      r = max(fw, fh) * (0.36 + 0.06 * sin(t * 0.5 + b.px))
      pat = cairoRadial(x, y, 0, x, y, r)
    cairoStop(pat, 0.0, b.r, b.g, b.b, 0.70)
    cairoStop(pat, 1.0, b.r, b.g, b.b, 0.0)
    cairoSetSource(cr, pat)
    cairoArc(cr, x, y, r, 0, 2 * PI)
    cairoFill(cr)
    cairoPatternFree(pat)

proc onAuroraTick(w: GtkWidget, clock: pointer, data: gpointer): gboolean {.cdecl.} =
  animTime = frameTime(clock)
  discard gtk_widget_queue_draw(w)
  return 1


# ============================================================================
# ТОСТ (Revealer SWING_DOWN)
# ============================================================================
proc hideToast(data: gpointer): gboolean {.cdecl.} =
  toastTimer = 0
  gtk_revealer_set_reveal_child(toastRev, 0)
  return 0

proc showToast(msg: string) =
  gtk_label_set_text(toastLabel, msg.cstring)
  if toastTimer != 0:
    discard g_source_remove(toastTimer)
  gtk_revealer_set_reveal_child(toastRev, 1)
  toastTimer = g_timeout_add(2300, hideToast, nil)

proc onBell(btn: GtkButton, data: gpointer) {.cdecl.} =
  showToast("✦ Привет от Aurora!")


# ============================================================================
# СТРАНИЦА 1: GALLERY REVEALER
# ============================================================================
const revTypes = [
  ("Crossfade",  GTK_REVEALER_TRANSITION_TYPE_CROSSFADE, "◌"),
  ("Slide →",    GTK_REVEALER_TRANSITION_TYPE_SLIDE_RIGHT, "➜"),
  ("Slide ←",    GTK_REVEALER_TRANSITION_TYPE_SLIDE_LEFT, "⬅"),
  ("Slide ↑",    GTK_REVEALER_TRANSITION_TYPE_SLIDE_UP, "⬆"),
  ("Slide ↓",    GTK_REVEALER_TRANSITION_TYPE_SLIDE_DOWN, "⬇"),
  ("Swing →",    GTK_REVEALER_TRANSITION_TYPE_SWING_RIGHT, "↬"),
  ("Swing ←",    GTK_REVEALER_TRANSITION_TYPE_SWING_LEFT, "↫"),
  ("Swing ↑",    GTK_REVEALER_TRANSITION_TYPE_SWING_UP, "↥"),
  ("Swing ↓",    GTK_REVEALER_TRANSITION_TYPE_SWING_DOWN, "↧")]

proc onTileToggled(btn: GtkToggleButton, data: gpointer) {.cdecl.} =
  let i = cast[int](data)
  gtk_revealer_set_reveal_child(galleryRevs[i], gtk_toggle_button_get_active(btn))

proc galleryStep(data: gpointer): gboolean {.cdecl.} =
  ## Один шаг каскада: data = индекс плитки (старший бит — целевое состояние).
  let code = cast[int](data)
  let i = code and 0xFF
  let on = (code shr 8) == 1
  gtk_toggle_button_set_active(galleryToggles[i], on.int32)
  return 0

proc runGalleryCascade(on: bool) =
  for i in 0..<galleryToggles.len:
    let order = if on: i else: galleryToggles.len - 1 - i
    discard g_timeout_add(guint(order * 85),
                          galleryStep, cast[pointer](i or (on.int shl 8)))

proc onGalleryAll(btn: GtkToggleButton, data: gpointer) {.cdecl.} =
  let on = gtk_toggle_button_get_active(btn) != 0
  gtk_button_set_label(btn, (if on: "Скрыть все" else: "Показать все").cstring)
  runGalleryCascade(on)

proc onDuration(range: GtkRange, data: gpointer) {.cdecl.} =
  let ms = guint(gtk_range_get_value(range))
  for rev in galleryRevs:
    gtk_revealer_set_transition_duration(rev, ms)

proc pageHeader(page: GtkBox, title, sub: string) =
  gtk_box_append(page, label(title, "page-title"))
  gtk_box_append(page, label(sub, "page-sub"))

proc buildGalleryPage(): GtkWidget =
  let page = vbox(14)
  margins(page, 26)
  pageHeader(page, "GtkRevealer",
    "Девять встроенных переходов. Нажмите на «пилюлю» — плитка появится или исчезнет.")

  let ctl = hbox(14)
  galleryAllBtn = gtk_toggle_button_new_with_label("Показать все")
  css(galleryAllBtn, "pill")
  gtk_widget_set_valign(galleryAllBtn, GTK_ALIGN_CENTER)
  on(galleryAllBtn, "toggled", onGalleryAll)
  gtk_box_append(ctl, galleryAllBtn)
  let sp = label("Длительность, мс", "hint")
  gtk_widget_set_margin_start(sp, 16)
  gtk_widget_set_valign(sp, GTK_ALIGN_CENTER)
  gtk_box_append(ctl, sp)
  let sc = gtk_scale_new_with_range(GTK_ORIENTATION_HORIZONTAL, 150, 2000, 50)
  gtk_range_set_value(sc, 700)
  gtk_scale_set_draw_value(sc, 1)
  gtk_widget_set_size_request(sc, 260, -1)
  on(sc, "value-changed", onDuration)
  gtk_box_append(ctl, sc)
  gtk_box_append(page, ctl)

  let grid = gtk_grid_new()
  gtk_grid_set_row_spacing(grid, 14)
  gtk_grid_set_column_spacing(grid, 14)
  for i in 0..<revTypes.len:
    let (name, tr, icon) = revTypes[i]
    let cell = vbox(8)
    let tb = gtk_toggle_button_new_with_label(name.cstring)
    css(tb, "pill")
    gtk_widget_set_halign(tb, GTK_ALIGN_CENTER)
    on(tb, "toggled", onTileToggled, cast[pointer](i))

    let holder = vbox(0, "holder")
    gtk_widget_set_size_request(holder, 210, 104)
    let rev = gtk_revealer_new()
    gtk_revealer_set_transition_type(rev, tr)
    gtk_revealer_set_transition_duration(rev, 700)
    expand(rev)

    let card = vbox(2, "tile-card tile-" & $i)
    expand(card)
    let em = label(icon, "tile-emoji", true)
    gtk_widget_set_vexpand(em, 1)
    gtk_widget_set_valign(em, GTK_ALIGN_END)
    let nm = label(name, "tile-name", true)
    gtk_widget_set_vexpand(nm, 1)
    gtk_widget_set_valign(nm, GTK_ALIGN_START)
    gtk_box_append(card, em)
    gtk_box_append(card, nm)
    gtk_revealer_set_child(rev, card)
    gtk_box_append(holder, rev)

    gtk_box_append(cell, tb)
    gtk_box_append(cell, holder)
    gtk_grid_attach(grid, cell, gint(i mod 3), gint(i div 3), 1, 1)
    galleryRevs.add rev
    galleryToggles.add tb
  gtk_box_append(page, grid)
  result = page


# ============================================================================
# СТРАНИЦА 2: КАСКАД НА CSS-ПЕРЕХОДАХ
# ============================================================================
const cascadeData = [
  ("1", "Прозрачность",   "opacity: 0 → 1 за 650 мс"),
  ("2", "Размытие",       "filter: blur(14px) → blur(0)"),
  ("3", "Пружинный сдвиг", "margin-left + cubic-bezier с перелётом"),
  ("4", "Каскад",         "задержка 90 мс между карточками"),
  ("5", "Реверс",         "скрытие идёт в обратном порядке"),
  ("6", "Ноль кода",      "всю анимацию делает движок CSS в GTK")]

proc cascadeStep(data: gpointer): gboolean {.cdecl.} =
  let code = cast[int](data)
  let card = cascadeCards[code and 0xFF]
  if (code shr 8) == 1: gtk_widget_remove_css_class(card, "off")
  else: gtk_widget_add_css_class(card, "off")
  return 0

proc onCascadeToggled(btn: GtkToggleButton, data: gpointer) {.cdecl.} =
  let on = gtk_toggle_button_get_active(btn) != 0
  gtk_button_set_label(btn, (if on: "Скрыть каскад" else: "Показать каскад").cstring)
  let n = cascadeCards.len
  for i in 0..<n:
    let order = if on: i else: n - 1 - i
    discard g_timeout_add(guint(order * 90),
                          cascadeStep, cast[pointer](i or (ord(on) shl 8)))

proc buildCascadePage(): GtkWidget =
  let page = vbox(12)
  margins(page, 26)
  pageHeader(page, "Каскад на CSS",
    "Проявление с размытием, сдвигом и «пружиной» — только transition в таблице стилей.")
  cascadeBtn = gtk_toggle_button_new_with_label("Показать каскад")
  css(cascadeBtn, "pill")
  gtk_widget_set_halign(cascadeBtn, GTK_ALIGN_START)
  on(cascadeBtn, "toggled", onCascadeToggled)
  gtk_box_append(page, cascadeBtn)

  let list = vbox(10)
  gtk_widget_set_margin_top(list, 6)
  for i in 0..<cascadeData.len:
    let (num, title, sub) = cascadeData[i]
    let card = hbox(14, "cascade-card off")
    let badge = label(num, "badge", true)
    gtk_widget_set_valign(badge, GTK_ALIGN_CENTER)
    let txt = vbox(2)
    gtk_box_append(txt, label(title, "card-title"))
    gtk_box_append(txt, label(sub, "card-sub"))
    gtk_box_append(card, badge)
    gtk_box_append(card, txt)
    gtk_box_append(list, card)
    cascadeCards.add card
  gtk_box_append(page, list)
  result = page


# ============================================================================
# СТРАНИЦА 3: ПЕРЕХОДЫ GtkStack
# ============================================================================
const stackTypes = [
  ("Crossfade", GTK_STACK_TRANSITION_TYPE_CROSSFADE),
  ("Slide ↔",   GTK_STACK_TRANSITION_TYPE_SLIDE_LEFT_RIGHT),
  ("Slide ↕",   GTK_STACK_TRANSITION_TYPE_SLIDE_UP_DOWN),
  ("Over ↑",    GTK_STACK_TRANSITION_TYPE_OVER_UP),
  ("Over ↓",    GTK_STACK_TRANSITION_TYPE_OVER_DOWN),
  ("Over ←",    GTK_STACK_TRANSITION_TYPE_OVER_LEFT),
  ("Over →",    GTK_STACK_TRANSITION_TYPE_OVER_RIGHT),
  ("Under ↑",   GTK_STACK_TRANSITION_TYPE_UNDER_UP),
  ("Under ↓",   GTK_STACK_TRANSITION_TYPE_UNDER_DOWN),
  ("Under ←",   GTK_STACK_TRANSITION_TYPE_UNDER_LEFT),
  ("Under →",   GTK_STACK_TRANSITION_TYPE_UNDER_RIGHT),
  ("Over ↑↓",   GTK_STACK_TRANSITION_TYPE_OVER_UP_DOWN),
  ("Over ↓↑",   GTK_STACK_TRANSITION_TYPE_OVER_DOWN_UP),
  ("Over ←→",   GTK_STACK_TRANSITION_TYPE_OVER_LEFT_RIGHT),
  ("Over →←",   GTK_STACK_TRANSITION_TYPE_OVER_RIGHT_LEFT)]

const stackTitles = ["Аврора", "Рассвет", "Закат", "Лагуна", "Неон"]

proc advanceDemo() =
  demoIdx = (demoIdx + 1) mod stackTitles.len
  gtk_stack_set_visible_child_name(demoStack, ("p" & $demoIdx).cstring)

proc onStackChip(btn: GtkButton, data: gpointer) {.cdecl.} =
  let i = cast[int](data)
  demoLastType = stackTypes[i][1]
  gtk_stack_set_transition_type(demoStack, demoLastType)
  gtk_label_set_markup(demoLabel,
    ("Переход: <b>" & stackTypes[i][0] & "</b>").cstring)
  advanceDemo()

proc onStackNext(btn: GtkButton, data: gpointer) {.cdecl.} =
  advanceDemo()

proc buildStackPage(): GtkWidget =
  let page = vbox(14)
  margins(page, 26)
  pageHeader(page, "GtkStack",
    "Выберите тип перехода — страница сразу переключится, и вы увидите эффект.")

  let clip = vbox(0, "clip")
  gtk_widget_set_size_request(clip, -1, 270)
  demoStack = gtk_stack_new()
  gtk_stack_set_transition_type(demoStack, demoLastType)
  gtk_stack_set_transition_duration(demoStack, 750)
  expand(demoStack)
  for i in 0..<stackTitles.len:
    let card = vbox(0, "stack-card sc-" & $i)
    gtk_widget_set_valign(card, GTK_ALIGN_FILL)
    let inner = vbox(0)
    gtk_widget_set_valign(inner, GTK_ALIGN_CENTER)
    gtk_widget_set_vexpand(inner, 1)
    gtk_box_append(inner, label($(i + 1), "big-num", true))
    gtk_box_append(inner, label(stackTitles[i], "sc-title", true))
    gtk_box_append(card, inner)
    discard gtk_stack_add_named(demoStack, card, ("p" & $i).cstring)
  gtk_box_append(clip, demoStack)
  gtk_box_append(page, clip)

  let row = hbox(14)
  let next = gtk_button_new_with_label("▶  Далее")
  css(next, "pill")
  on(next, "clicked", onStackNext)
  demoLabel = label("Переход: <b>Crossfade</b>", "hint")
  gtk_label_set_use_markup(demoLabel, 1)
  gtk_widget_set_valign(demoLabel, GTK_ALIGN_CENTER)
  gtk_box_append(row, next)
  gtk_box_append(row, demoLabel)
  gtk_box_append(page, row)

  let chips = gtk_flow_box_new()
  gtk_flow_box_set_selection_mode(chips, GTK_SELECTION_NONE)
  gtk_flow_box_set_max_children_per_line(chips, 8)
  gtk_flow_box_set_row_spacing(chips, 8)
  gtk_flow_box_set_column_spacing(chips, 8)
  for i in 0..<stackTypes.len:
    let chip = gtk_button_new_with_label(stackTypes[i][0].cstring)
    css(chip, "pill")
    on(chip, "clicked", onStackChip, cast[pointer](i))
    gtk_flow_box_append(chips, chip)
  gtk_box_append(page, chips)
  result = page


# ============================================================================
# СТРАНИЦА 4: ПРУЖИННОЕ РАДИАЛЬНОЕ МЕНЮ
# ============================================================================
const
  satSymbols = ["✉", "★", "☀", "♫", "⚑", "✎"]
  satNames   = ["Почта", "Избранное", "Тема", "Музыка", "Флажок", "Заметка"]
  areaSize   = 400.0
  satRadius  = 140.0
  satHalf    = 28.0

proc applyFab() =
  ## Раскладывает спутники по окружности: у каждого своя задержка и «пружина».
  let c = areaSize / 2
  for i in 0..<satellites.len:
    let
      local = clamp01((fabP - float(i) * 0.07) / 0.5)
      e     = easeOutBack(local)
      ang   = -PI / 2 + float(i) * 2 * PI / float(satellites.len)
      sc    = max(e, 0.001).cfloat
    var
      pos = GraphenePoint(x: cfloat(c + cos(ang) * satRadius * e),
                          y: cfloat(c + sin(ang) * satRadius * e))
      back = GraphenePoint(x: cfloat(-satHalf), y: cfloat(-satHalf))
    # В GtkFixed трансформация ребёнка заменяет позицию, поэтому
    # перенос в точку + масштаб относительно центра собираем вместе.
    var t = gskTranslate(nil, addr pos)
    t = gskScale(t, sc, sc)
    t = gskTranslate(t, addr back)
    fixedSetTransform(fixedArea, satellites[i], t)
    gskUnref(t)
    setOpacity(satellites[i], clamp01(local * 1.8))

proc drawRing(area: GtkDrawingArea, cr: cairo_t,
              w, h: gint, data: gpointer) {.cdecl.} =
  let
    cx = float(w) / 2
    cy = float(h) / 2
    p  = clamp01(fabP)
    r  = 195.0 * p
  if r > 2:
    let pat = cairoRadial(cx, cy, 0, cx, cy, r)
    cairoStop(pat, 0.00, 0.49, 0.36, 1.0, 0.00)
    cairoStop(pat, 0.70, 0.49, 0.36, 1.0, 0.26 * p)
    cairoStop(pat, 1.00, 0.10, 0.76, 1.0, 0.00)
    cairoSetSource(cr, pat)
    cairoArc(cr, cx, cy, r, 0, 2 * PI)
    cairoFill(cr)
    cairoPatternFree(pat)
    cairoRgba(cr, 0.30, 0.25, 0.80, 0.30 * p)
    cairo_set_line_width(cr, 1.5)
    cairoArc(cr, cx, cy, satRadius * p, 0, 2 * PI)
    cairo_stroke(cr)

proc onFabTick(w: GtkWidget, clock: pointer, data: gpointer): gboolean {.cdecl.} =
  let now = frameTime(clock)
  let dt = if fabLast == 0: 0.016 else: float(now - fabLast) / 1_000_000.0
  fabLast = now
  fabP = clamp01(fabP + fabDir * dt / 0.95)
  applyFab()
  discard gtk_widget_queue_draw(ringArea)
  if (fabDir > 0 and fabP >= 1.0) or (fabDir < 0 and fabP <= 0.0):
    fabTick = 0
    fabLast = 0
    return 0
  return 1

proc setFab(open: bool) =
  fabDir = if open: 1.0 else: -1.0
  gtk_button_set_label(fabButton, (if open: "✕" else: "＋").cstring)
  if fabTick == 0:
    fabLast = 0
    fabTick = addTick(fixedArea, onFabTick, nil, nil)

proc onFab(btn: GtkButton, data: gpointer) {.cdecl.} =
  setFab(fabDir <= 0)

proc onSatellite(btn: GtkButton, data: gpointer) {.cdecl.} =
  showToast("✦ " & satNames[cast[int](data)])

proc buildFabPage(): GtkWidget =
  let page = vbox(8)
  margins(page, 26)
  pageHeader(page, "Пружинное радиальное меню",
    "GtkFixed + GskTransform: масштаб, прозрачность и easeOutBack по кадровым часам.")

  let ov = gtk_overlay_new()
  gtk_widget_set_halign(ov, GTK_ALIGN_CENTER)
  gtk_widget_set_valign(ov, GTK_ALIGN_CENTER)
  gtk_widget_set_vexpand(ov, 1)
  ringArea = gtk_drawing_area_new()
  gtk_widget_set_size_request(ringArea, areaSize.gint, areaSize.gint)
  gtk_drawing_area_set_draw_func(ringArea, drawRing, nil, nil)
  gtk_overlay_set_child(ov, ringArea)

  fixedArea = gtk_fixed_new()
  for i in 0..<satSymbols.len:
    let sat = gtk_button_new_with_label(satSymbols[i].cstring)
    css(sat, "sat")
    gtk_widget_set_size_request(sat, 56, 56)
    gtk_widget_set_tooltip_text(sat, satNames[i].cstring)
    on(sat, "clicked", onSatellite, cast[pointer](i))
    gtk_fixed_put(fixedArea, sat, 0, 0)
    satellites.add sat
  fabButton = gtk_button_new_with_label("＋")
  css(fabButton, "fab")
  gtk_widget_set_size_request(fabButton, 64, 64)
  on(fabButton, "clicked", onFab)
  gtk_fixed_put(fixedArea, fabButton, areaSize / 2 - 32, areaSize / 2 - 32)
  gtk_overlay_add_overlay(ov, fixedArea)
  gtk_box_append(page, ov)
  fabDir = -1.0
  applyFab()
  result = page


# ============================================================================
# НАВИГАЦИЯ И СМЕНА СТРАНИЦ
# ============================================================================
proc enterPage(data: gpointer): gboolean {.cdecl.} =
  ## Через 0,5 с после смены страницы запускаем её «приветственную» анимацию.
  let i = cast[int](data)
  if i != currentPage: return 0
  case i
  of 0: gtk_toggle_button_set_active(galleryAllBtn, 1)
  of 1: gtk_toggle_button_set_active(cascadeBtn, 1)
  else: discard
  return 0

proc leavePage(i: int) =
  case i
  of 0:
    gtk_toggle_button_set_active(galleryAllBtn, 0)
    for tb in galleryToggles: gtk_toggle_button_set_active(tb, 0)
  of 1: gtk_toggle_button_set_active(cascadeBtn, 0)
  of 3: (if fabDir > 0: setFab(false))
  else: discard

proc goPage(i: int) =
  if i == currentPage: return
  if currentPage >= 0:
    leavePage(currentPage)
    gtk_widget_remove_css_class(navButtons[currentPage], "active")
  currentPage = i
  gtk_widget_add_css_class(navButtons[i], "active")
  gtk_stack_set_visible_child_name(mainStack, ("page" & $i).cstring)
  discard g_timeout_add(520, enterPage, cast[pointer](i))

proc onNav(btn: GtkButton, data: gpointer) {.cdecl.} =
  goPage(cast[int](data))

proc onBurger(btn: GtkToggleButton, data: gpointer) {.cdecl.} =
  gtk_revealer_set_reveal_child(sideRev, gtk_toggle_button_get_active(btn))


# ============================================================================
# СБОРКА ОКНА
# ============================================================================
proc buildSidebar(): GtkWidget =
  let side = vbox(6, "glass")
  gtk_widget_set_size_request(side, 224, -1)
  gtk_widget_set_hexpand(side, 0)
  margins(side, 0)
  gtk_widget_set_margin_start(side, 14)
  gtk_widget_set_margin_top(side, 14)
  gtk_widget_set_margin_bottom(side, 14)
  let inner = vbox(6)
  margins(inner, 14)
  gtk_widget_set_vexpand(inner, 1)
  gtk_box_append(inner, label("✦ AURORA", "brand"))
  let sub = label("эффекты показа и скрытия", "hint")
  gtk_widget_set_margin_bottom(sub, 14)
  gtk_box_append(inner, sub)
  for i in 0..<pageNames.len:
    let btn = gtk_button_new()
    css(btn, "nav-btn")
    gtk_button_set_child(btn, label(pageIcons[i] & "   " & pageNames[i]))
    on(btn, "clicked", onNav, cast[pointer](i))
    gtk_box_append(inner, btn)
    navButtons.add btn
  let spacer = vbox(0)
  gtk_widget_set_vexpand(spacer, 1)
  gtk_box_append(inner, spacer)
  gtk_box_append(inner, label("☰ в заголовке скрывает\nэту панель (slide-right)", "hint"))
  gtk_box_append(side, inner)
  result = side

proc activate(app: GtkApplication, userData: gpointer) {.cdecl.} =
  g_object_set(gtk_settings_get_default(), "gtk-application-prefer-dark-theme", 0.cint, nil)
  discard loadCssFromString(appCss)

  window = gtk_application_window_new(app)
  gtk_window_set_title(window, "Aurora 2 — светлая тема")
  gtk_window_set_default_size(window, 1180, 800)

  # --- заголовок
  let bar = gtk_header_bar_new()
  let burger = gtk_toggle_button_new_with_label("☰")
  gtk_toggle_button_set_active(burger, 1)
  on(burger, "toggled", onBurger)
  gtk_header_bar_pack_start(bar, burger)
  let bell = gtk_button_new_with_label("🔔")
  on(bell, "clicked", onBell)
  gtk_header_bar_pack_end(bar, bell)
  gtk_header_bar_set_title_widget(bar, label("Aurora", "brand", true))
  gtk_window_set_titlebar(window, bar)

  # --- страницы
  mainStack = gtk_stack_new()
  gtk_stack_set_transition_type(mainStack, GTK_STACK_TRANSITION_TYPE_SLIDE_UP_DOWN)
  gtk_stack_set_transition_duration(mainStack, 480)
  expand(mainStack)
  let pages = [buildGalleryPage(), buildCascadePage(),
               buildStackPage(), buildFabPage()]
  for i in 0..<pages.len:
    discard gtk_stack_add_named(mainStack, createScrolledWindow(pages[i]),
                                ("page" & $i).cstring)

  let content = vbox(0, "glass clip")
  gtk_widget_set_margin_top(content, 14)
  gtk_widget_set_margin_bottom(content, 14)
  gtk_widget_set_margin_start(content, 14)
  gtk_widget_set_margin_end(content, 14)
  expand(content)
  gtk_box_append(content, mainStack)

  # --- сайдбар на Revealer
  sideRev = gtk_revealer_new()
  gtk_revealer_set_transition_type(sideRev, GTK_REVEALER_TRANSITION_TYPE_SLIDE_RIGHT)
  gtk_revealer_set_transition_duration(sideRev, 450)
  gtk_revealer_set_child(sideRev, buildSidebar())
  gtk_revealer_set_reveal_child(sideRev, 1)

  let root = hbox(0)
  gtk_box_append(root, sideRev)
  gtk_box_append(root, content)

  # --- тост
  toastLabel = label("", "", true)
  let toast = hbox(0, "toast")
  gtk_box_append(toast, toastLabel)
  toastRev = gtk_revealer_new()
  gtk_revealer_set_transition_type(toastRev, GTK_REVEALER_TRANSITION_TYPE_SWING_DOWN)
  gtk_revealer_set_transition_duration(toastRev, 520)
  gtk_revealer_set_child(toastRev, toast)
  gtk_widget_set_halign(toastRev, GTK_ALIGN_CENTER)
  gtk_widget_set_valign(toastRev, GTK_ALIGN_START)
  gtk_widget_set_margin_top(toastRev, 12)

  # --- фон + слои
  aurora = gtk_drawing_area_new()
  expand(aurora)
  gtk_drawing_area_set_draw_func(aurora, drawAurora, nil, nil)
  discard addTick(aurora, onAuroraTick, nil, nil)

  let overlay = gtk_overlay_new()
  gtk_overlay_set_child(overlay, aurora)
  gtk_overlay_add_overlay(overlay, root)
  gtk_overlay_add_overlay(overlay, toastRev)
  gtk_window_set_child(window, overlay)

  goPage(0)
  gtk_window_present(window)

proc main() =
  let app = gtk_application_new("org.example.aurora2", G_APPLICATION_DEFAULT_FLAGS)
  on(app, "activate", activate)
  let status = g_application_run(app, 0, nil)
  g_object_unref(app)
  quit(status)

main()
