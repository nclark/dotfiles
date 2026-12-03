// List the URLs in the focused terminal's screen and recent history; open the picked one
// in casty (a terminal browser) in a split beside it. Enter or click opens, Esc closes.
import { View, div } from "gpui-kit";
import { v_flex, h_flex } from "gpui-base";
import { hc, exec, home, run, props, closeOverlay, theme, focused, writeTextFile, appHome } from "herdr";

// Herdr hands link clicks to the system browser and has no hook for them, so this is
// the way into casty. ~/bin/casty is a wrapper that fixes casty's cell size in Herdr.
const URL_RE = /\bhttps?:\/\/[^\s<>"'`\]\[(){}│]+/g;
const TRAILING = /[.,;:!?]+$/;

export default class UrlPicker extends View {
  init(_props, cx) {
    const f = focused();
    this.pane = f?.pane ?? null;
    this.terminal = f?.terminal ?? null;
    this.urls = null;
    this.at = 0;
    this.handle = cx.focus_handle();
    this.handle.focus();
    if (!props()?.overlay || !this.terminal) { this.urls = []; return; }
    const t0 = Date.now(); // TIMING PROBE
    cx.spawn(async (cx) => {
      const t1 = Date.now(); await exec("/usr/bin/true", []); const t2 = Date.now(); // TIMING PROBE
      const r = await hc(["read", this.terminal, "--lines", "500"]);
      const t3 = Date.now(); // TIMING PROBE
      const seen = new Set();
      // Newest first: the bottom of the screen is what the person just saw.
      for (const m of (r.stdout.match(URL_RE) ?? []).reverse()) {
        const url = m.replace(TRAILING, "");
        if (!seen.has(url)) seen.add(url);
      }
      this.urls = [...seen];
      writeTextFile(`${appHome()}/mods/url-picker/.timing`, `spawn-start=${t1 - t0}ms exec-true=${t2 - t1}ms hc-read=${t3 - t2}ms total=${Date.now() - t0}ms urls=${this.urls.length}\n`, null).catch(() => {}); // TIMING PROBE
      cx.notify();
    });
  }

  close() { closeOverlay(props().overlay); }

  open(url) {
    this.close();
    const args = { direction: "right", argv: [`${home()}/bin/casty`, url] };
    if (this.pane) args.pane = this.pane;
    run("pane.split", args);
  }

  render() {
    const t = theme();
    const urls = this.urls ?? [];
    const row = (url, i) => h_flex().id(`u-${i}`).h(30).px(10).items_center().rounded(7).cursor_pointer()
      .bg(i === this.at ? t.selected : t.popover).hover((s) => s.bg(t.hover))
      .text_color(i === this.at ? t.foreground : t.muted)
      .on_click(() => this.open(url))
      .child(div().flex_1().truncate().child(url));
    const empty = this.urls === null ? "Reading…" : !this.terminal ? "No terminal focused" : "No links on this screen";
    return v_flex().id("url-picker").track_focus(this.handle)
      .w_full().min_h(0).p(18).gap(10).bg(t.popover).text_size(13)
      .on_key_down((e, cx) => {
        const k = e.key;
        if (k === "escape") this.close();
        else if (k === "enter" && urls.length) this.open(urls[this.at]);
        else if ((k === "down" || k === "j") && urls.length) this.at = (this.at + 1) % urls.length;
        else if ((k === "up" || k === "k") && urls.length) this.at = (this.at + urls.length - 1) % urls.length;
        else return;
        cx.stop_propagation();
        cx.notify();
      })
      .child(h_flex().items_center()
        .child(div().flex_1().text_size(15).font_semibold().text_color(t.foreground).child("Open link in casty"))
        .child(div().text_size(11).text_color(t.dim).child("↑↓ / j k · Enter · Esc")))
      .child(urls.length
        // The popup sizes to its content: give the list a height, or it collapses to 0.
        ? v_flex().h(Math.min(384, urls.length * 32)).flex_none().overflow_y_scrollbar().gap(2).children(urls.map(row))
        : div().py(8).text_color(t.dim).child(empty));
  }
}
