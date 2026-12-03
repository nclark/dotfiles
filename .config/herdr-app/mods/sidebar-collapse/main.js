// Toggle the sidebar exactly like the button above it: hide it fully or fold it to a
// rail, as Settings > Look > Sidebar button says. sidebar.js is copied from sheet-side.
// Bound to a key with mod.open: it acts once and closes itself.
import { View, div } from "gpui-kit";
import { props, closeOverlay } from "herdr";
import { toggleSidebar } from "./sidebar.js";

export default class SidebarCollapse extends View {
  init() {
    // Only act when opened by the key (mod.open gives overlay props); herdr-app check
    // runs init too, and would otherwise flip the real sidebar.
    if (!props()?.overlay) return;
    toggleSidebar();
    closeOverlay(props().overlay);
  }

  render() {
    return div();
  }
}
