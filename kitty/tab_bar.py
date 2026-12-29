from kitty.tab_bar import as_rgb
from kitty.utils import color_as_int

active_index = 1
total_tabs = 1

def draw_tab(draw_data, screen, tab, before, max_tab_length,
             index, is_last, extra_data):

    global active_index, total_tabs

    # Kitty performs a layout pass before drawing.
    if extra_data.for_layout:
        if tab.is_active:
            active_index = index

        if is_last:
            total_tabs = index
            screen.draw(" 99/99 ")

        return screen.cursor.x

    # Only render the indicator once.
    if not is_last:
        return before

    old_fg = screen.cursor.fg
    old_bg = screen.cursor.bg
    old_bold = screen.cursor.bold
    screen.cursor.bg = as_rgb(color_as_int(draw_data.default_bg))
    screen.cursor.fg = as_rgb(0x585B70)
    screen.cursor.bold = False
    screen.draw(f" {active_index}/{total_tabs} ")
    screen.cursor.fg = old_fg
    screen.cursor.bg = old_bg
    screen.cursor.bold = old_bold

    return screen.cursor.x
