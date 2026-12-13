################################################################
##  aurora.nim — анимированный фон «северное сияние»
##
##  Фон рисуется через Cairo: пять мягких радиальных пятен
##  (фиолетовое, голубое, бирюзовое, розовое, индиго) плавно
##  плавают по окну по синусоидам с разными частотами и фазами.
##  Анимацию крутит tick-callback виджета — он вызывается на
##  каждый кадр по часам GdkFrameClock и просит перерисовку.
##
##  В отличие от оригинала (Aurora Showcase 2), пятна здесь
##  очень бледные (config.auroraAlpha), а подложка почти белая:
##  получается нежный светлый фон без серых полутонов.
################################################################

import std/math
import libGTK4, config, uikit


# ============================================================================
# Пятна
# ============================================================================

type
  Blob = tuple[fx, fy, px, py, r, g, b: float]
    ## fx, fy — частоты движения по x и y;
    ## px, py — начальные фазы (чтобы пятна не двигались синхронно);
    ## r, g, b — цвет пятна, 0..1.

const blobs: array[5, Blob] = [
  (0.23, 0.17, 0.0, 1.0, 0.45, 0.30, 1.00),   # фиолетовое
  (0.17, 0.29, 2.1, 0.3, 0.10, 0.75, 1.00),   # голубое
  (0.31, 0.21, 4.0, 2.2, 0.15, 0.95, 0.70),   # бирюзовое
  (0.19, 0.26, 5.3, 4.1, 1.00, 0.30, 0.65),   # розовое
  (0.27, 0.13, 3.2, 5.0, 0.35, 0.45, 1.00)]   # индиго


var animTime: int64     ## кадровое время часов GTK, микросекунды


# ============================================================================
# Рисование
# ============================================================================

proc drawAurora(area: GtkDrawingArea, cr: cairo_t,
                w, h: gint, data: gpointer) {.cdecl.} =
  ## Функция рисования: вызывается GTK на каждую перерисовку.
  let
    t  = float(animTime) / 1_000_000.0 * auroraSpeed   # время в секундах
    fw = float(w)
    fh = float(h)

  # Подложка — почти белая, с едва заметным лавандовым оттенком.
  cairo_set_source_rgb(cr, 0.988, 0.984, 1.0)
  cairo_paint(cr)

  for b in blobs:
    let
      x   = fw * (0.5 + 0.42 * sin(t * b.fx + b.px))
      y   = fh * (0.5 + 0.40 * cos(t * b.fy + b.py))
      r   = max(fw, fh) * (0.36 + 0.06 * sin(t * 0.5 + b.px))
      pat = cairo_pattern_create_radial(x, y, 0, x, y, r)
    # От центра пятна (alpha = auroraAlpha) к краю (прозрачно).
    cairo_pattern_add_color_stop_rgba(pat, 0.0, b.r, b.g, b.b, auroraAlpha)
    cairo_pattern_add_color_stop_rgba(pat, 1.0, b.r, b.g, b.b, 0.0)
    cairo_set_source(cr, pat)
    cairo_arc(cr, x, y, r, 0, 2 * PI)
    cairo_fill(cr)
    cairo_pattern_destroy(pat)


proc onAuroraTick(w: GtkWidget, clock: pointer, data: gpointer): gboolean {.cdecl.} =
  ## Вызывается на каждый кадр: запоминает время и просит перерисовку.
  animTime = gdk_frame_clock_get_frame_time(clock)
  discard gtk_widget_queue_draw(w)
  result = TRUE


# ============================================================================
# Публичный интерфейс
# ============================================================================

proc buildAuroraBackground*(): GtkWidget =
  ## Вернуть виджет-фон. При auroraEnabled = false — просто пустой
  ## контейнер (фон тогда берётся из CSS: window { background }).
  when auroraEnabled:
    let area = gtk_drawing_area_new()
    expand(area)
    gtk_drawing_area_set_draw_func(area, drawAurora, nil, nil)
    discard gtk_widget_add_tick_callback(area, onAuroraTick, nil, nil)
    result = area
  else:
    let plain = vbox(0)
    expand(plain)
    result = plain
