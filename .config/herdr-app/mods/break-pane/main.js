// Move the focused pane's terminal into its own new tab, asking for a tab name first.
// Port of ~/.config/herdr/scripts/break-pane.sh. Blank name: Herdr's default (its number).
import { View, div } from "gpui-kit";
import { v_flex, h_flex, InputState, Input } from "gpui-base";
import { run, props, closeOverlay, theme, focused, spaces, panes } from "herdr";

export default class BreakPane extends View {
  init(_props, cx) {
    const f = focused();
    this.terminal = f?.pane ? f.terminal : null;
    this.input = InputState.new({ value: "" });
    this.input.on("submit", (_e, cx) => this.submit(cx));
    this.input.focus();
    cx.timer.after(600, () => this.input.focus());
    this.handle = cx.focus_handle();
  }

  submit(cx) {
    const name = this.input.value().trim();
    const terminal = this.terminal;
    const overlay = props().overlay;
    if (!terminal || this.busy) return closeOverlay(overlay);
    this.busy = true;
    const before = new Set(spaces().flatMap((s) => s.tabs.map((t) => t.id)));
    run("terminal.park", { terminal });
    // park answers "pending"; keep sent before it lands loses the terminal. So: wait for
    // the pane to go, keep it as a new tab, wait for that tab, rename it. The dialog stays
    // open meanwhile: closing it would cancel this timer.
    let step = "park", tries = 0;
    const tick = cx.timer.every(100, () => {
      if (step === "park" && !panes().some((p) => p.terminal === terminal)) {
        run("terminal.keep", { terminal, place: "tab" });
        step = "keep";
      } else if (step === "keep") {
        const fresh = spaces().flatMap((s) => s.tabs).find((t) => !before.has(t.id));
        if (fresh) { if (name) run("tab.rename", { id: fresh.id, name }); step = "done"; }
      }
      if (step === "done" || ++tries > 50) { tick.cancel(); closeOverlay(overlay); }
    });
  }

  render() {
    const t = theme();
    const p = props() ?? {};
    const button = (id, text, primary, action) => h_flex().id(id).h(32).px(14).items_center().rounded(8)
      .border_1().border_color(primary ? t.solid : t.input).bg(primary ? t.solid : t.raised)
      .text_color(primary ? t.solid_foreground : t.foreground).text_size(12.5).font_medium().cursor_pointer()
      .hover((s) => s.opacity(0.88)).on_click(action).child(text);
    return v_flex().id("break-pane").track_focus(this.handle)
      .on_key_down((e, cx) => { if (e.key === "escape") { closeOverlay(p.overlay); cx.stop_propagation(); } })
      .w_full().min_h(0).p(18).bg(t.popover).text_color(t.foreground)
      .child(div().text_size(15).font_semibold().child(this.terminal ? "Move pane to a new tab" : "No pane focused"))
      .child(div().pt(12).pb(7).text_size(11.5).text_color(t.dim).child("New tab name (blank = default)"))
      .child(Input.new(this.input).h(36).px(10).rounded(9).border_1().border_color(t.accent).bg(t.background).text_size(12.8).text_color(t.foreground))
      .child(h_flex().pt(16).gap(8).justify_end()
        .child(button("bp-cancel", "Cancel", false, () => closeOverlay(p.overlay)))
        .child(button("bp-move", "Move", true, (_e, cx) => this.submit(cx))));
  }
}
