/* ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
 * MIT License: see the file LICENSE-PROG.
 *
 * hello.c - The first example: a window with a menu, a button and a status
 * line, which counts the clicks. It is the program of TEMPLATE, in C. The
 * same file works on ARdesk and on ARdesk HD. */
#include "ardesk.h"
#include "ardesk_icon.h"

AR_PROGRAM("Hello C", AR_CLASSIC + AR_HD);

AR_ICON = {
    AR_ROW(____,____,____,____,____,____,____,____),
    AR_ROW(____,____,____,____,____,____,____,____),
    AR_ROW(_XXX,XXXX,XXXX,XXXX,XXXX,XXXX,XXX_,____),
    AR_ROW(_XOO,OOOO,OOOO,OOOO,OOOO,OOOO,OOXX,____),
    AR_ROW(_XOO,OOOO,OXXX,XXXX,XXOO,OOOO,OOXX,____),
    AR_ROW(_XOO,OOOX,XXXX,XXXX,XXXX,OOOO,OOXX,____),
    AR_ROW(_XOO,OOXX,XXXO,OOOO,XXXX,XOOO,OOXX,____),
    AR_ROW(_XOO,OXXX,XXOO,OOOO,OOXX,XOOO,OOXX,____),
    AR_ROW(_XOO,OXXX,XOOO,OOOO,OOOO,OOOO,OOXX,____),
    AR_ROW(_XOO,OXXX,XOOO,OOOO,OOOO,OOOO,OOXX,____),
    AR_ROW(_XOO,OXXX,XOOO,OOOO,OOOO,OOOO,OOXX,____),
    AR_ROW(_XOO,OXXX,XXOO,OOOO,OOXX,XOOO,OOXX,____),
    AR_ROW(_XOO,OOXX,XXXO,OOOO,XXXX,XOOO,OOXX,____),
    AR_ROW(_XOO,OOOX,XXXX,XXXX,XXXX,OOOO,OOXX,____),
    AR_ROW(_XOO,OOOO,OXXX,XXXX,XXOO,OOOO,OOXX,____),
    AR_ROW(_XOO,OOOO,OOOO,OOOO,OOOO,OOOO,OOXX,____),
    AR_ROW(_XXX,XXXX,XXXX,XXXX,XXXX,XXXX,XXXX,____),
    AR_ROW(__GG,GGGG,GGGG,GGGG,GGGG,GGGG,GGGG,____),
    AR_ROW(____,____,____,____,____,____,____,____),
    AR_ROW(____,____,____,____,____,____,____,____)
};

static char count[] = "Clicks: 0";

/* What is inside the window: ARdesk calls it each time it is needed */
static void draw(void)
{
    AR_DrawFrame(AR_C_FRAME, 8, 6, 200, 30);
    AR_DrawTextColor(16, 16, count, AR_BLACK, AR_C_WINDOW, AR_BOLD);
}

static void click(void)
{
    char *digit = count + sizeof(count) - 2;    /* the last letter */

    if (*digit == '9')                          /* from 0 to 9 */
        *digit = '0';
    else
        ++*digit;
    AR_Redraw();
}

static void greet(void)
{
    AR_Message("Hello from an ARdesk program.");
}

/* Each option of the menu: text, shortcut, function, condition */
static const AR_MenuItem file_items[] = {
    { "Say hello", 0, greet, 0 },
    AR_MENU_LINE,
    { "Quit", "ESC", AR_Quit, 0 },
    AR_MENU_END
};

static const AR_Menu menus[] = {
    { "File", file_items },
    { 0, 0 }
};

static const AR_Button buttons[] = {
    { "Say hello", greet },
    { 0, 0 }
};

static const AR_Window window = {
    .title = "Example",
    .width = 320,
    .height = 140,
    .draw = draw,
    .click = click,
    .buttons = buttons,
    .menus = menus,
    .status = "Click in the window"
};

void main(void)
{
    AR_Run(&window);
}
