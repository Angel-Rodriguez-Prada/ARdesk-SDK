/* ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
 * MIT License: see the file LICENSE-PROG.
 *
 * hello.c - The first example: a window in the middle of the screen, with
 * two buttons and a status line. It counts the clicks and puts a mark where
 * each one was. The same program works on ARdesk and on ARdesk HD. */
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

/* What the buttons do */
#define ID_ABOUT  1
#define ID_QUIT   2

static const AR_Button buttons[] = {
    { "About...", ID_ABOUT },
    { "Quit", ID_QUIT },
    { 0, 0 }
};

static const AR_Window window = {
    AR_CENTER, AR_CENTER, 320, 130,
    "Hello from C",
    AR_W_BUTTONS + AR_W_STATUS + AR_W_MOVE,
    buttons
};

static const char * const yes_no[] = { "Yes", "No", 0 };

static char count[] = "Clicks: 0";
static int mark_x = -1, mark_y;         /* the last click (-1: none) */

static void draw(void)
{
    AR_FillRect(AR_C_WINDOW, 0, 0, 640, 480);   /* (the rest is cut) */
    AR_DrawFrame(AR_C_FRAME, 8, 6, 200, 28);
    /* in the middle of the frame: the letters of the HD are taller */
    AR_DrawTextColor(16, 6 + (28 - AR_screen.char_height) / 2, count, AR_BLACK, AR_C_WINDOW, AR_BOLD);
    AR_DrawText(16, 40, AR_IsHD() ? "ARdesk HD" : "ARdesk");
    if (mark_x >= 0) {
        AR_DrawLine(AR_BLACK, mark_x - 6, mark_y - 3, mark_x + 6, mark_y + 3);
        AR_DrawLine(AR_BLACK, mark_x - 6, mark_y + 3, mark_x + 6, mark_y - 3);
    }
    AR_SetStatus("Click inside the window");
}

void main(void)
{
    AR_Event ev;

    if (!AR_OpenWindow(&window))
        return;
    draw();
    for (;;) {
        switch (AR_NextEvent(&ev)) {
        case AR_EV_CLICK:
            if (count[8] == '9')
                count[8] = '0';
            else
                count[8]++;
            mark_x = ev.x;
            mark_y = ev.y;
            draw();
            break;
        case AR_EV_DRAW:
        case AR_EV_RESIZE:
            draw();
            break;
        case AR_EV_BUTTON:
            if (ev.value == ID_ABOUT)
                AR_Message("A program for ARdesk, written in C.");
            else if (AR_Alert("Do you want to quit?", yes_no) == 0)
                return;
            break;
        case AR_EV_KEY:
            if (ev.code == AR_KEY_ESC)
                return;
            break;
        case AR_EV_CLOSE:
            return;
        }
    }
}
