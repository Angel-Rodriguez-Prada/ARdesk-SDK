/* ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
 * MIT License: see the file LICENSE-PROG.
 *
 * ardesk.h - The ARdesk library for C (SDCC): windows, events, menus,
 * controls, lists, alerts, drawing, files, clipboard and printer. The same
 * program works on ARdesk (MSX2, 512 x 212) and on ARdesk HD (V9990,
 * 640 x 480).
 *
 * - Every public name starts with AR_ ; the private ones, with _ar_ .
 * - The program starts in main(), with ARdesk's screen already open.
 *   Returning from main() goes back to ARdesk.
 * - Functions that return "an error" give 0 (AR_OK) or AR_ERR_*. The last
 *   one is also in AR_error.
 * - Texts end with 0 and use the MSX character set.
 */
#ifndef ARDESK_H
#define ARDESK_H

/* SDCC 4.2 changed how the parameters are passed; the library uses the
 * old way (all of them on the stack) with every version. */
#if defined(__SDCC_VERSION_MAJOR)
#if (__SDCC_VERSION_MAJOR > 4) || (__SDCC_VERSION_MAJOR == 4 && __SDCC_VERSION_MINOR >= 2)
#define AR_API __sdcccall(0)
#endif
#endif
#ifndef AR_API
#define AR_API
#endif

/* ---- The program: its name and its icon (the .ARP header) ------------- */

#define AR_CLASSIC      4       /* a program for ARdesk */
#define AR_HD           8       /* and for ARdesk HD */
#define AR_NETWORK      2       /* it needs the network */
#define AR_FULLSCREEN   1       /* it takes over the whole screen */

typedef struct {
    char magic[4];
    unsigned char version;
    unsigned char flags;        /* AR_CLASSIC + AR_HD... */
    unsigned char action;
    unsigned char memory;       /* 16 KB segments it needs (0: the usual) */
    unsigned char order;
    unsigned char hd_icon;
    unsigned char reserved[6];
    char extensions[16];        /* documents it opens: "TXTDOC", 5 at most
                                   (ARdesk does not look at it yet: "") */
    char name[4][16];           /* Spanish, English, Galician, Basque: 12
                                   letters at most (an empty one: Spanish) */
} AR_Info;

/* Once, in one of the .c files, outside any function:
 *     AR_PROGRAM("My program", AR_CLASSIC + AR_HD);
 * AR_ICON (ardesk_icon.h) is optional. */
#define AR_PROGRAM(name, flags) \
    const __at (0x0000) AR_Info AR_info = { \
        {'A', 'R', 'D', 'P'}, 1, (flags), 0, 0, 128, 0, \
        {0, 0, 0, 0, 0, 0}, "", { name, "", "", "" } }

/* ---- Errors ------------------------------------------------------------ */

#define AR_OK             0
#define AR_ERR_SERVICE    1     /* this ARdesk does not have it */
#define AR_ERR_MEMORY     2     /* no memory, or it does not fit */
#define AR_ERR_FILE       3     /* another disk error, or a wrong file */
#define AR_ERR_NOT_FOUND  4
#define AR_ERR_DISK_FULL  5
#define AR_ERR_END        6     /* end of file */
#define AR_ERR_DISK       7     /* no disk, write protected... */
#define AR_ERR_EXISTS     8
#define AR_ERR_NAME       9     /* wrong name, path or drive */

extern unsigned char AR_error;

#define AR_NONE         255     /* no control, no file... */
#define AR_FAILED       255

/* ---- The screen -------------------------------------------------------- */

typedef struct {
    unsigned int width, height;     /* 512 x 212, or 640 x 480 */
    unsigned char menu_height;      /* the menu bar */
    unsigned char control_height;   /* a control of a form */
    unsigned char row_height;       /* a row of a list */
    unsigned char scroll_width;     /* the scroll bar of a list */
    unsigned char tab_height;
    unsigned char char_width, char_height;
    unsigned char colors;           /* 4 or 16 */
    unsigned char fixed_width, fixed_height;    /* the 80 column font */
} AR_Screen;

extern const AR_Screen AR_screen;

/* 1 on ARdesk HD, 0 on ARdesk */
unsigned char AR_IsHD(void) AR_API;

/* ---- Windows ----------------------------------------------------------- */

typedef struct {
    const char *text;           /* 0: the end of the list */
    unsigned int id;            /* what AR_EV_BUTTON gives in .value */
} AR_Button;

/* The parts of a window, added together */
#define AR_W_BUTTONS    1       /* a row of buttons, under the title */
#define AR_W_STATUS     2       /* a status line, at the bottom */
#define AR_W_VSCROLL    4       /* scroll bars */
#define AR_W_HSCROLL    8
#define AR_W_MOVE       16      /* the user can move it */
#define AR_W_RESIZE     32      /* and change its size */
#define AR_W_MENUS      64      /* a menu bar */
#define AR_W_NO_FRAME   128

#define AR_CENTER       (-32767 - 1)    /* x or y: in the middle */

/* The unused fields at the end can be left out: they are 0. The system
 * keeps the pointers (title, buttons): what they point to must stay while
 * the window is open. */
typedef struct {
    int x, y;                   /* x: multiple of 8 (or AR_CENTER) */
    int width, height;          /* the whole window; width: multiple of 8 */
    const char *title;          /* 0: none */
    unsigned char parts;        /* AR_W_* */
    const AR_Button *buttons;   /* 0: none */
    int min_width, min_height;  /* with AR_W_RESIZE */
    unsigned int v_total, v_view, v_pos;    /* the scroll bars, in rows */
    unsigned int h_total, h_view, h_pos;    /* or any other unit */
} AR_Window;

typedef struct {
    int x, y, width, height;
} AR_Rect;

/* The number of the window (1 to 8); 0: it could not be opened (AR_error) */
unsigned char AR_OpenWindow(const AR_Window *window) AR_API;
unsigned char AR_CloseWindow(unsigned char window) AR_API;
/* AR_EV_DRAW will come for this window (0: for everything) */
unsigned char AR_RedrawWindow(unsigned char window) AR_API;
unsigned char AR_SetTitle(unsigned char window, const char *title) AR_API;
/* The status line of the top window (0: empty). With AR_EV_DRAW, once more:
 * it is blank too. The system keeps the pointer: a static text */
unsigned char AR_SetStatus(const char *text) AR_API;
/* Other buttons (0: none) */
unsigned char AR_SetButtons(unsigned char window, const AR_Button *buttons) AR_API;
/* The scroll bars, when what there is or the position changes */
typedef struct {
    unsigned int v_total, v_view, v_pos;
    unsigned int h_total, h_view, h_pos;
} AR_Scroll;
unsigned char AR_SetScroll(unsigned char window, const AR_Scroll *scroll) AR_API;
/* The inside of the top window, where drawing starts: x and y, on the
 * screen; width and height, what there is to draw in */
unsigned char AR_GetInside(AR_Rect *rect) AR_API;

/* ---- Events ------------------------------------------------------------ */

#define AR_EV_NONE        0     /* (only AR_PollEvent) */
#define AR_EV_KEY         1     /* .code: the key */
#define AR_EV_CLICK       2     /* .x .y: from the inside of the window */
#define AR_EV_RIGHT_CLICK 3     /* the same, with the other button */
#define AR_EV_FRAME       4     /* 1/50 or 1/60 s have passed: to animate */
#define AR_EV_MENU        5     /* .value: the id of the option */
#define AR_EV_CLOSE       6     /* the close box of .window */
#define AR_EV_BUTTON      7     /* .value: the id of the button */
#define AR_EV_SCROLL      8     /* .code: 0 vertical, 1 horizontal;
                                   .value: the new position */
#define AR_EV_RESIZE      9     /* .window moved or resized: draw it again */
#define AR_EV_DRAW        10    /* draw the inside of .window (it is blank) */
#define AR_EV_MENU_NONE   11    /* a menu closed without choosing */
#define AR_EV_STATUS      12

typedef struct {
    unsigned char type;         /* AR_EV_* */
    unsigned char code;
    unsigned int value;
    unsigned char window;       /* the number of the window (0: none) */
    int x, y;                   /* a click, inside the window */
    int screen_x, screen_y;     /* and on the screen */
} AR_Event;

/* The keys that are not a letter (.code) */
#define AR_KEY_HOME     11
#define AR_KEY_BS       8
#define AR_KEY_TAB      9
#define AR_KEY_ENTER    13
#define AR_KEY_ESC      27
#define AR_KEY_RIGHT    28
#define AR_KEY_LEFT     29
#define AR_KEY_UP       30
#define AR_KEY_DOWN     31
#define AR_KEY_DEL      127
#define AR_CTRL(letter) ((letter) & 31)     /* AR_CTRL('S'): CTRL+S */

/* Both fill in the event and return its type */
unsigned char AR_NextEvent(AR_Event *event) AR_API;     /* it waits */
unsigned char AR_PollEvent(AR_Event *event) AR_API;     /* it does not */

/* The mouse, now. It returns the buttons */
typedef struct {
    unsigned char buttons;      /* 1 left, 2 right */
    int x, y;                   /* from the inside of the window */
} AR_Mouse;
unsigned char AR_GetMouse(AR_Mouse *mouse) AR_API;
/* What is held down: 1 SHIFT, 2 CTRL, 4 GRAPH, 16 CODE */
unsigned char AR_GetModifiers(void) AR_API;

/* ---- Menus -------------------------------------------------------------
 * The window needs AR_W_MENUS; one window with menus at a time. What is
 * chosen comes as AR_EV_MENU, with the id in .value.
 *     static const AR_MenuItem file_items[] = {
 *         { "Open...", "^O", ID_OPEN, 0 },
 *         { "Save", "^S", ID_SAVE, AR_SWITCH(0) },
 *         AR_MENU_LINE,
 *         { "Quit", 0, ID_QUIT, 0 },
 *         AR_MENU_END };
 *     static const AR_Menu menus[] = { { "File", file_items }, { 0, 0 } };
 *     AR_SetMenus(window, menus); */

typedef struct {
    const char *text;
    const char *key;            /* only the text at the right (0: none): the
                                   program gets the key as AR_EV_KEY */
    unsigned int id;            /* not 0xFFFE */
    const unsigned char *enabled; /* 0: always; or AR_SWITCH(n) */
} AR_MenuItem;

typedef struct {
    const char *title;          /* 0: the end */
    const AR_MenuItem *items;   /* 14 at most */
} AR_Menu;                      /* 8 at most */

#define AR_MENU_LINE    { (const char *)1, 0, 0, 0 }
#define AR_MENU_END     { 0, 0, 0, 0 }

/* The menus stay in the program's memory. menus: 0, none */
unsigned char AR_SetMenus(unsigned char window, const AR_Menu *menus) AR_API;
/* A menu next to the pointer, for AR_EV_RIGHT_CLICK */
unsigned char AR_ContextMenu(const AR_MenuItem *items) AR_API;

/* 16 switches (0 to 15), all of them AR_ON at the start, to turn options
 * off or to check them */
#define AR_OFF          0
#define AR_ON           1
#define AR_CHECKED      3
extern const unsigned char ar_switches[];
#define AR_SWITCH(n)    (ar_switches + 3 * (n))
void AR_SetSwitch(unsigned char n, unsigned char state) AR_API;

/* A part of a menu that changes while the program runs (documents...):
 *     static AR_MENU_ENTRIES(recent, 4) = { 0 };
 *     ... AR_MENU_LIST(recent, ID_RECENT), ...
 *     recent.entry[0].text = name; recent.entry[0].state = AR_ON;
 *     recent.entry[0].number = 0; recent.count = 1;
 * AR_EV_MENU gives the id in .value and the number in .code */
typedef struct {
    const char *text;
    unsigned char state;        /* AR_OFF, AR_ON, AR_CHECKED */
    unsigned char number;
} AR_MenuEntry;
#define AR_MENU_ENTRIES(name, n) \
    struct { unsigned char count; AR_MenuEntry entry[n]; } name
#define AR_MENU_LIST(entries, id) \
    { (const char *)5, (const char *)&(entries), (id), 0 }

/* ---- Controls: a form --------------------------------------------------
 * Up to 16 controls, in the top window. x and y start at the top left
 * corner of the inside; x goes 4 by 4. AR_screen.control_height is what
 * each one is high.
 *     static char name[21];
 *     static AR_Field name_field = { name, 20 };
 *     static unsigned char bold;
 *     static AR_FORM(form, 3) = { 3, AR_NONE, {
 *         AR_CTL_FIELD(8, 8, 120, &name_field),
 *         AR_CTL_CHECK(8, 24, "Bold", &bold),
 *         AR_CTL_BUTTON(8, 40, 0, "OK", AR_DEFAULT) } };
 *     AR_DrawForm(&form);                      (and with AR_EV_DRAW)
 *     AR_NextEvent(&ev);
 *     switch (AR_FormEvent(&form, &ev)) { case 2: ... }
 * On ARdesk HD the controls are for a gray window: fill it before with
 * AR_C_WINDOW (on the usual ARdesk that color is white) */

typedef struct {
    unsigned char type;         /* AR_T_* */
    int x, y, width;
    const char *text;           /* (not a void *: SDCC 3.6.0 gives a wrong
                                   address to a "text" there) */
    void *value;
    unsigned char arg;
    void *reserved;             /* (the library's) */
    unsigned char flags;        /* AR_F_* */
} AR_Control;

#define AR_FORM(name, n) \
    struct { unsigned char count, focus; AR_Control control[n]; } name

#define AR_T_LABEL      0
#define AR_T_BUTTON     1
#define AR_T_CHECK      2
#define AR_T_RADIO      3
#define AR_T_FIELD      4
#define AR_T_CHOICE     5
#define AR_T_SEGMENTS   6
#define AR_F_DISABLED   1
#define AR_F_HIDDEN     2
#define AR_DEFAULT      1       /* the button of ENTER */

/* A line to write in: its text, the letters that fit (63 at most: the text
 * has one more, for the 0) and what can be written (0: anything). The program
 * can change the text at any time (never longer than max): then,
 * AR_DrawControl */
typedef struct {
    char *text;
    unsigned int max;
    unsigned char reserved[12];
    void (*filter)(void);       /* 0, or AR_DigitsOnly */
} AR_Field;
void AR_DigitsOnly(void);       /* (only for .filter) */

/* value: an unsigned char of the program */
#define AR_CTL_LABEL(x, y, text) \
    { AR_T_LABEL, x, y, 0, text, 0, 0, 0, 0 }
/* width 0: that of its text */
#define AR_CTL_BUTTON(x, y, width, text, def) \
    { AR_T_BUTTON, x, y, width, text, 0, def, 0, 0 }
/* value: 0 or 1 */
#define AR_CTL_CHECK(x, y, text, value) \
    { AR_T_CHECK, x, y, 0, text, value, 0, 0, 0 }
/* one of a group: those with the same value; this one is number n */
#define AR_CTL_RADIO(x, y, text, value, n) \
    { AR_T_RADIO, x, y, 0, text, value, n, 0, 0 }
#define AR_CTL_FIELD(x, y, width, field) \
    { AR_T_FIELD, x, y, width, 0, field, 0, 0, 0 }
/* a list that drops down: texts, an array of n (16 at most) */
#define AR_CTL_CHOICE(x, y, width, texts, value, n) \
    { AR_T_CHOICE, x, y, width, (const char *)(texts), value, n, 0, 0 }
/* n buttons in a row, one of them selected: "One\0Two\0Three" (before a
 * digit, "1\0" "2\0" "3"); width: that of each one, 255 at most */
#define AR_CTL_SEGMENTS(x, y, width, texts, value, n) \
    { AR_T_SEGMENTS, x, y, width, texts, value, n, 0, 0 }

unsigned char AR_DrawForm(void *form) AR_API;
/* The control that has been pressed or changed (a field: with each key), or
 * AR_NONE. If the event was for the form, its type is now AR_EV_NONE. (With
 * several forms, call it for each one.) A field takes the letters, BS, DEL,
 * left and right; CTRL and a letter, ESC, up and down are for the program */
unsigned char AR_FormEvent(void *form, AR_Event *event) AR_API;
/* One control, after changing its value */
unsigned char AR_DrawControl(void *form, unsigned char n) AR_API;
unsigned char AR_SetFocus(void *form, unsigned char n) AR_API;  /* or AR_NONE */
unsigned char AR_DisableControl(void *form, unsigned char n, unsigned char off) AR_API;

/* ---- Lists with columns ------------------------------------------------
 *     static const char *cell(unsigned int row, unsigned char column) AR_API
 *     {
 *         return column ? sizes[row] : names[row];
 *     }
 *     static const AR_Column columns[] = {
 *         { 4, 100, 0, "Name" }, { 112, 48, AR_RIGHT, "Size" }, AR_COLUMNS_END };
 *     static AR_List list = { 8, 8, 200, 80, 25, 0, AR_NO_ROW, columns, cell,
 *                             AR_L_TITLES };
 * The rest is 0. (AR_List is not const: the system writes in it.) */

typedef struct {
    int x;                      /* from the list, 4 by 4 */
    unsigned int width;
    unsigned char align;        /* 0, or AR_RIGHT */
    const char *title;
} AR_Column;                    /* 8 at most */
#define AR_RIGHT        1
#define AR_COLUMNS_END  { -1, 0, 0, 0 }

/* The text of a cell (0: nothing), and the check box of a row: change it if
 * toggle is 1; it returns 0 or 1. They must not call the library */
typedef const char *(*AR_CellText)(unsigned int row, unsigned char column) AR_API;
typedef unsigned char (*AR_RowCheck)(unsigned int row, unsigned char toggle) AR_API;

typedef struct {
    int x, y, width, height;    /* x: 4 by 4 */
    unsigned int rows;          /* how many there are */
    unsigned int first;         /* the first one that is seen */
    unsigned int selected;      /* or AR_NO_ROW */
    const AR_Column *columns;
    AR_CellText text;
    unsigned char flags;        /* AR_L_* */
    AR_RowCheck check;          /* with AR_L_CHECKS */
    unsigned char reserved[9];
} AR_List;
#define AR_NO_ROW       0xFFFF
#define AR_L_TITLES     1
#define AR_L_CHECKS     2

unsigned char AR_DrawList(AR_List *list) AR_API;
/* Only the rows: after changing .rows or what they say. If there are fewer
 * rows, .first and .selected go back to those that there are */
unsigned char AR_RefreshList(AR_List *list) AR_API;
/* Another row selected (or AR_NO_ROW), and seen */
unsigned char AR_SelectRow(AR_List *list, unsigned int row) AR_API;
/* What has happened; if the event was for the list, its type is now
 * AR_EV_NONE. Call it also with AR_EV_FRAME (the scroll bar held down).
 * event.value is the row; with AR_LIST_TITLE, event.code is the column */
#define AR_LIST_NONE    0
#define AR_LIST_ROW     1       /* another row selected */
#define AR_LIST_DOUBLE  2       /* a double click */
#define AR_LIST_TITLE   3
#define AR_LIST_CHECK   4       /* a check box changed */
unsigned char AR_ListEvent(AR_List *list, AR_Event *event) AR_API;

/* ---- Tabs --------------------------------------------------------------
 * AR_screen.tab_height is what they are high. (AR_Tabs is not const) */
typedef struct {
    int x, y, width;
    unsigned char count;        /* 16 at most */
    unsigned char selected;
    const char * const *names;
    unsigned char flags;        /* AR_TABS_* */
    unsigned int marked;        /* a bit for each one */
    unsigned char first;
} AR_Tabs;
#define AR_TABS_CLOSE   1       /* with a close box */
#define AR_TABS_DISABLED 2

unsigned char AR_DrawTabs(AR_Tabs *tabs) AR_API;
unsigned char AR_SelectTab(AR_Tabs *tabs, unsigned char tab) AR_API;
#define AR_TAB_NONE     0
#define AR_TAB_SELECT   1       /* another one, already selected: event.value */
#define AR_TAB_CLOSE    2       /* the close box of event.value */
unsigned char AR_TabsEvent(AR_Tabs *tabs, AR_Event *event) AR_API;

/* ---- Alerts ------------------------------------------------------------ */

/* text: 160 letters at most. buttons: a list of 1 to 3 texts (20 letters at
 * most), with a 0 at the end. It returns the button, from 0 (ESC: the last
 * one); AR_FAILED: it could not be shown */
unsigned char AR_Alert(const char *text, const char * const buttons[]) AR_API;
/* With an "OK" button, in the user's language. It returns an error */
unsigned char AR_Message(const char *text) AR_API;

/* To write a line, with "OK" and "Cancel". text has what is offered, and max
 * letters (60 at most) and a 0 fit in it. It returns 1 (OK) or 0 */
unsigned char AR_AskText(const char *question, char *text, unsigned char max) AR_API;
/* A file name: "NAME.EXT", 13 bytes */
unsigned char AR_AskFileName(const char *question, char *name) AR_API;

/* The usual questions before saving, already in the user's language. name: 40
 * letters at most */
unsigned char AR_AskReplace(const char *name) AR_API;   /* 1: replace it */
#define AR_SAVE         0       /* AR_AskSave: "There are changes..." */
#define AR_DISCARD      1
#define AR_CANCEL       2
unsigned char AR_AskSave(const char *name) AR_API;

/* A dialog: a text, 1 to 6 fields and 1 to 3 buttons (ESC, the last one)
 *     static AR_DIALOG(dialog, 2) = { "New game", ok_cancel, 2, {
 *         AR_DLG_TEXT("Name", name, 10),
 *         AR_DLG_CHECK("Sound", &sound) } };
 *     if (AR_ShowDialog(&dialog) == 0) ... */
typedef struct {
    unsigned char type;
    const char *label;
    void *value;
    unsigned char max;
    const void *options;
} AR_DialogField;
#define AR_DIALOG(name, n) \
    struct { const char *text; const void *buttons; unsigned char count; \
             AR_DialogField field[n]; } name
/* max: 60 at most */
#define AR_DLG_TEXT(label, text, max)       { 0, label, text, max, 0 }
#define AR_DLG_FILE_NAME(label, name)       { 1, label, name, 12, 0 }
/* value: an unsigned char; texts: an array of n */
#define AR_DLG_OPTION(label, value, texts, n) { 2, label, value, n, texts }
#define AR_DLG_CHECK(label, value)          { 3, label, value, 0, 0 }
/* The button, or AR_FAILED */
unsigned char AR_ShowDialog(void *dialog) AR_API;

/* ARdesk's own "About", with the name of the program */
unsigned char AR_About(const char *name) AR_API;
/* The "please wait" mouse: 1, on; 0, off. It also goes away by itself with
 * the next AR_NextEvent */
void AR_Wait(unsigned char on) AR_API;
/* 0 Spanish, 1 English, 2 Galician, 3 Basque, 4 German, 5 Dutch, 6 Catalan,
 * 7 French, 8 Portuguese */
unsigned char AR_GetLanguage(void) AR_API;
/* The version of the system: 8, ARdesk 2.0; 9, ARdesk 2.1 */
unsigned char AR_GetVersion(void) AR_API;

/* ---- Drawing, in the top window ----------------------------------------
 * x and y start at the top left corner of the inside; what does not fit is
 * cut. They return an error. */

#define AR_LIGHT_GRAY   0
#define AR_BLACK        1
#define AR_WHITE        2
#define AR_DARK_GRAY    3
#define AR_YELLOW       4
#define AR_ORANGE       5
#define AR_RED          6
#define AR_MAGENTA      7
#define AR_PURPLE       8
#define AR_BLUE         9
#define AR_CYAN         10
#define AR_GREEN        11
#define AR_DARK_GREEN   12
#define AR_BROWN        13
#define AR_TAN          14
#define AR_MID_GRAY     15
/* The colors of the interface: the user's */
#define AR_C_WINDOW     16      /* the background of a window */
#define AR_C_FRAME      17
#define AR_C_BUTTON     18
#define AR_C_SELECTED   21      /* what is selected, and its letters */
#define AR_C_SELECTED_TEXT 22
#define AR_C_DISABLED   23
#define AR_C_ACCENT     24
#define AR_C_LINK       25
#define AR_C_WARNING    26
#define AR_C_HEADER     30

#define AR_BOLD         1       /* the style of a text */

unsigned char AR_FillRect(unsigned char color, int x, int y, int width, int height) AR_API;
unsigned char AR_DrawFrame(unsigned char color, int x, int y, int width, int height) AR_API;
unsigned char AR_DrawLine(unsigned char color, int x1, int y1, int x2, int y2) AR_API;
/* Black on the background of the window. 120 letters at most; 10 is a new
 * line. On ARdesk (not HD), x goes 4 by 4. With a negative x, nothing is
 * drawn */
unsigned char AR_DrawText(int x, int y, const char *text) AR_API;
unsigned char AR_DrawTextColor(int x, int y, const char *text,
                               unsigned char ink, unsigned char paper,
                               unsigned char style) AR_API;

#define AR_DrawPoint(color, x, y) AR_FillRect(color, x, y, 1, 1)

/* rx and ry: the radius across and down, 0 to 1023. On ARdesk (not HD) the points are
 * twice as high as wide: a circle has rx = 2 * ry */
unsigned char AR_DrawEllipse(unsigned char color, int x, int y, int rx, int ry) AR_API;
unsigned char AR_FillEllipse(unsigned char color, int x, int y, int rx, int ry) AR_API;
/* What a text is wide, in points (160 letters at most) */
unsigned int AR_TextWidth(const char *text) AR_API;

/* The font of 80 columns of the MSX, all of them as wide: count letters (80
 * at most) of any code, 0 to 255. Each one, AR_screen.fixed_width by
 * AR_screen.fixed_height. style: 0 or AR_UNDERLINE. On ARdesk (not HD), x
 * goes 2 by 2 */
#define AR_UNDERLINE    1
unsigned char AR_DrawFixed(int x, int y, const char *text, unsigned char count,
                           unsigned char ink, unsigned char paper,
                           unsigned char style) AR_API;
/* The same, with a color for each letter: colors has count bytes, made with
 * AR_INK_PAPER(ink, paper) (ink, from 0 to 15; paper, from 0 to 7: not the
 * AR_C_ ones), and + AR_LETTER_UNDERLINE */
#define AR_INK_PAPER(ink, paper) ((((paper) & 7) << 4) | ((ink) & 15))
#define AR_LETTER_UNDERLINE 128
unsigned char AR_DrawFixedColors(int x, int y, const char *text,
                                 const unsigned char *colors,
                                 unsigned char count) AR_API;

/* Moves what is drawn in the window (a scroll): from x, y to to_x, to_y */
unsigned char AR_MoveArea(int x, int y, int width, int height, int to_x, int to_y) AR_API;

/* Several orders at once, much faster:
 *     static const unsigned char orders[] = {
 *         AR_DO_RECT(AR_C_WINDOW, 0, 0, 640, 480),
 *         AR_DO_FRAME(AR_C_FRAME, 8, 6, 200, 30),
 *         AR_DO_END };
 *     AR_Draw(orders); */
#define AR_WORD(n)      (unsigned char)((unsigned int)(n) & 255), (unsigned char)((unsigned int)(n) >> 8)
#define AR_DO_END       0
#define AR_DO_RECT(color, x, y, w, h)   1, (color), AR_WORD(x), AR_WORD(y), AR_WORD(w), AR_WORD(h)
#define AR_DO_FRAME(color, x, y, w, h)  2, (color), AR_WORD(x), AR_WORD(y), AR_WORD(w), AR_WORD(h)
#define AR_DO_LINE(color, x1, y1, x2, y2) 3, (unsigned char)(color), AR_WORD(x1), AR_WORD(y1), AR_WORD(x2), AR_WORD(y2)
/* and, behind it, the letters one by one (120 at most) and a 0 */
#define AR_DO_TEXT(ink, paper, style, x, y) 4, (ink), (paper), (style), AR_WORD(x), AR_WORD(y)
/* (the number of a picture is not known until it is made: put it in the
 * second byte of the order, orders[n + 1] = picture) */
#define AR_DO_MOVE(x, y, w, h, to_x, to_y) 5, AR_WORD(x), AR_WORD(y), AR_WORD(w), AR_WORD(h), AR_WORD(to_x), AR_WORD(to_y)
#define AR_DO_PICTURE(picture, from_x, from_y, x, y, w, h) 8, (picture), AR_WORD(from_x), AR_WORD(from_y), AR_WORD(x), AR_WORD(y), AR_WORD(w), AR_WORD(h)
#define AR_DO_FIGURE(picture, from_x, from_y, x, y, w, h) 11, (picture), AR_WORD(from_x), AR_WORD(from_y), AR_WORD(x), AR_WORD(y), AR_WORD(w), AR_WORD(h)
unsigned char AR_Draw(const unsigned char *orders) AR_API;

/* ---- Pictures ----------------------------------------------------------
 * A picture is kept in the video memory and is not seen: draw in it, or load
 * it from a file, and then copy it, or a part of it, to the window.
 *     picture = AR_NewPicture(160, 80);
 *     if (picture == AR_FAILED) ...
 *     AR_LoadPicture(picture, "A:\\PHOTO.SC7");
 *     AR_DrawPicture(picture, 0, 0, 8, 8, 160, 80);    (with AR_EV_DRAW)
 * 8 at most. There is little room: on ARdesk, 80 lines among all of them (16
 * by 16, 512 wide at most), and 208 more with AR_FULLSCREEN; on ARdesk HD,
 * 1022 x 362 the biggest one. They go away when the program ends. */

/* The picture, or AR_FAILED: there is no room. It has anything in it: draw
 * all of it before using it */
unsigned char AR_NewPicture(unsigned int width, unsigned int height) AR_API;
unsigned char AR_FreePicture(unsigned char picture) AR_API;
/* Everything that draws, draws in that picture from now on, until
 * AR_DrawInto(AR_THE_WINDOW) */
#define AR_THE_WINDOW   255
unsigned char AR_DrawInto(unsigned char picture) AR_API;
/* A picture of the MSX (SC5 to SC8, SCC...) or a BMP (not compressed; 1, 4, 8
 * or 24 bits), made to fill it all. AR_ERR_FILE: it is not a picture */
unsigned char AR_LoadPicture(unsigned char picture, const char *path) AR_API;
/* What the picture of a file measures */
unsigned char AR_PictureSize(const char *path, unsigned int *width, unsigned int *height) AR_API;
/* A part of a picture, from from_x, from_y, to x, y. AR_DrawFigure does not
 * draw the points of color 0 (AR_LIGHT_GRAY): what is behind is seen */
unsigned char AR_DrawPicture(unsigned char picture, int from_x, int from_y,
                             int x, int y, int width, int height) AR_API;
unsigned char AR_DrawFigure(unsigned char picture, int from_x, int from_y,
                            int x, int y, int width, int height) AR_API;
/* The color of a point (with 4 colors, 0 to 3), or AR_FAILED: outside */
unsigned char AR_GetPoint(unsigned char picture, unsigned int x, unsigned int y) AR_API;
/* Fills from a point up to the border; AR_SAME: all that has the color of the
 * point. The colors, 0 to 15. AR_ERR_MEMORY: too complicated, half done */
#define AR_SAME         255
unsigned char AR_Paint(unsigned char picture, unsigned int x, unsigned int y,
                       unsigned char color, unsigned char border) AR_API;
/* A whole line: two points in each byte, the left one in the high bits;
 * (width + 1) / 2 bytes, the width in fours on ARdesk */
unsigned char AR_WritePoints(unsigned char picture, unsigned int line, const void *points) AR_API;
unsigned char AR_ReadPoints(unsigned char picture, unsigned int line, void *points) AR_API;

/* ---- Files -------------------------------------------------------------
 * Paths are those of MSX-DOS 2: "A:\\FOLDER\\NAME.EXT". Always give the
 * whole path. */

#define AR_READ_WRITE   0
#define AR_READ         1
/* The file, or AR_FAILED */
unsigned char AR_OpenFile(const char *path, unsigned char mode) AR_API;
unsigned char AR_CreateFile(const char *path) AR_API;   /* or empties it */
unsigned char AR_CloseFile(unsigned char file) AR_API;
/* The bytes read or written; 0 with an error. At the end of the file,
 * AR_error is AR_ERR_END */
unsigned int AR_ReadFile(unsigned char file, void *buffer, unsigned int size) AR_API;
unsigned int AR_WriteFile(unsigned char file, const void *buffer, unsigned int size) AR_API;
/* The new position (-1: an error). AR_SeekFile(f, 0, AR_FROM_END): the size */
#define AR_FROM_START   0
#define AR_FROM_HERE    1
#define AR_FROM_END     2
long AR_SeekFile(unsigned char file, long offset, unsigned char from) AR_API;

/* A whole file at once. AR_LoadFile returns the bytes read, up to max (0:
 * empty, or an error: look at AR_error): with one more than what fits, you
 * know whether there was more. AR_SaveFile returns an error: the file may be
 * half written */
unsigned int AR_LoadFile(const char *path, void *buffer, unsigned int max) AR_API;
unsigned char AR_SaveFile(const char *path, const void *buffer, unsigned int size) AR_API;

unsigned char AR_FileExists(const char *path) AR_API;   /* 1; 0: no, or AR_error */
unsigned char AR_DeleteFile(const char *path) AR_API;
/* name: without the folder */
unsigned char AR_RenameFile(const char *path, const char *name) AR_API;

/* The files of a folder:
 *     for (e = AR_FindFirst("A:\\*.TXT", 0, &info); !e; e = AR_FindNext(&info)) */
typedef struct {
    unsigned char mark;
    char name[13];
    unsigned char attributes;   /* AR_A_* */
    unsigned int time, date;
    unsigned int cluster;
    unsigned long size;
    unsigned char drive;
    unsigned char reserved[38];
} AR_FileInfo;
#define AR_A_READ_ONLY  1
#define AR_A_HIDDEN     2
#define AR_A_SYSTEM     4
#define AR_A_FOLDER     16
#define AR_YEAR(date)   (1980 + ((date) >> 9))
#define AR_MONTH(date)  (((date) >> 5) & 15)
#define AR_DAY(date)    ((date) & 31)
#define AR_HOUR(time)   ((time) >> 11)
#define AR_MINUTE(time) (((time) >> 5) & 63)
/* attributes: what to find besides the usual files (AR_A_FOLDER...). They
 * return AR_ERR_NOT_FOUND when there are no more */
unsigned char AR_FindFirst(const char *pattern, unsigned char attributes, AR_FileInfo *info) AR_API;
unsigned char AR_FindNext(AR_FileInfo *info) AR_API;

/* The user chooses a file. title: 40 letters at most. path: 64 bytes; on entry, where to start; at the
 * end, the whole path of the file. name: 13 bytes; to save, the one that is
 * offered. types: "TXTDOC", three letters each (16 at most): to open, a list where the
 * user can choose to see only those (it starts with all of them, *.*); 0: no
 * list. It returns 1, or 0: cancelled, or an error (AR_error; ARdesk 2.1 has
 * already told the user) */
#define AR_TO_OPEN      0
#define AR_TO_SAVE      1
unsigned char AR_ChooseFile(unsigned char mode, const char *title, char *path,
                            char *name, const char *types) AR_API;

/* ARdesk's folder, with the last bar: 64 bytes */
unsigned char AR_GetFolder(char *path) AR_API;
/* The MSX-DOS 2 number of the last error */
unsigned char AR_GetDosError(void) AR_API;

/* ---- Clipboard: a text, for all the programs --------------------------- */

unsigned int AR_ClipboardSize(void) AR_API;             /* 0: empty */
unsigned char AR_SetClipboard(const char *text, unsigned int size) AR_API;  /* 16381 at most */
/* Up to max letters and a 0: max + 1 bytes. It returns the letters */
unsigned int AR_GetClipboard(char *text, unsigned int max) AR_API;

/* ---- Printer -----------------------------------------------------------
 * AR_PrintOpen(name), the lines, and AR_PrintClose(): it is printed while
 * the user works, on the printer chosen in ARdesk. */

#define AR_PRINT_BOLD       1   /* the format of a line, added together */
#define AR_PRINT_ITALIC     2
#define AR_PRINT_UNDERLINE  4
#define AR_PRINT_CENTER     8
#define AR_PRINT_RIGHT      16
#define AR_PRINT_JUSTIFY    24
unsigned char AR_PrintOpen(const char *name) AR_API;    /* (0: no name) */
unsigned char AR_PrintLine(const char *text, unsigned char format) AR_API;  /* 200 letters */
unsigned char AR_PrintPage(void) AR_API;                /* a new page */
unsigned char AR_PrintClose(void) AR_API;
unsigned char AR_PrintCancel(void) AR_API;              /* nothing is printed */

/* ---- More memory -------------------------------------------------------
 * Segments of 16 KB. offset: 0 to 16383; offset + size: 16384 at most.
 * They are given back when the program ends. */

unsigned int AR_GetSegment(void) AR_API;                /* 0: there is none */
unsigned char AR_FreeSegment(unsigned int segment) AR_API;
unsigned char AR_SegmentsLeft(void) AR_API;             /* how many are left */
unsigned char AR_ReadSegment(unsigned int segment, unsigned int offset,
                             void *buffer, unsigned int size) AR_API;
unsigned char AR_WriteSegment(unsigned int segment, unsigned int offset,
                              const void *buffer, unsigned int size) AR_API;

/* ---- Big data ----------------------------------------------------------
 * A block is as big as you need and is used as one piece: the library shares
 * it out among segments.
 *     static AR_BLOCK(records, 100);                   (100 KB)
 *     if (AR_NewBlock(&records)) ...                   (no memory)
 *     AR_WriteRecord(&records, 350, &person, sizeof(person));
 *     AR_ReadRecord(&records, 350, &person, sizeof(person));
 * It is given back when the program ends. 4080 KB at most (if not, the array
 * of the block does not compile) */

#define AR_BLOCK(name, kilobytes) \
    struct { unsigned char size, count; \
             unsigned int segment[(kilobytes) > 4080 ? -1 : ((kilobytes) + 15) / 16]; } \
    name = { ((kilobytes) + 15) / 16, 0 }

/* All of it, or nothing. It has anything in it: AR_ClearBlock, all 0 */
unsigned char AR_NewBlock(void *block) AR_API;
unsigned char AR_FreeBlock(void *block) AR_API;
unsigned char AR_ClearBlock(void *block) AR_API;
/* AR_ERR_MEMORY: outside of the block (and nothing is copied) */
unsigned char AR_ReadBlock(void *block, unsigned long position, void *buffer, unsigned int size) AR_API;
unsigned char AR_WriteBlock(void *block, unsigned long position, const void *buffer, unsigned int size) AR_API;
/* The record number n (from 0), all of them of the same size */
unsigned char AR_ReadRecord(void *block, unsigned int n, void *record, unsigned int size) AR_API;
unsigned char AR_WriteRecord(void *block, unsigned int n, const void *record, unsigned int size) AR_API;
/* A file. AR_LoadBlock returns the bytes read, up to what fits (0: empty, or
 * an error: look at AR_error); AR_SaveBlock, an error */
unsigned long AR_LoadBlock(const char *path, void *block) AR_API;
unsigned char AR_SaveBlock(const char *path, void *block, unsigned long size) AR_API;

/* ---- Only on ARdesk HD -------------------------------------------------
 * On ARdesk (not HD) they do nothing and AR_error is AR_ERR_SERVICE (they
 * return it, but AR_DragBox and AR_FontWidth, that return 0): look at
 * AR_IsHD() first. */

/* Sprites: up to 16 pictures that move over a background, without flicker,
 * all of them with one call. The background is a picture; it is drawn
 * first, with AR_DrawPicture, at x, y in the window.
 *     AR_SPRITES(ships, 3);
 *     ships.work = AR_NewPicture(64, 64);    (its points are lost)
 *     ships.x = 8;  ships.y = 8;             (where the background is)
 * and each ships.sprite[n], from the one at the bottom to the one on top. */
typedef struct {
    unsigned char picture;      /* where it is drawn. Color 0 (AR_LIGHT_GRAY)
                                   is transparent. + AR_SPRITE_SAME: its
                                   drawing is the same as in the last call
                                   (it can be moved) */
    unsigned char width, height;    /* 1 to 32 */
    int from_x, from_y;         /* its place in the picture */
    int x, y;                   /* from the corner of the background */
    int old_x, old_y;           /* the library's */
} AR_Sprite;

#define AR_SPRITE_SAME  128
#define AR_SPRITE_OFF   (-32767 - 1)    /* in x: it is not shown */

#define AR_SPRITES(name, n) \
    struct { unsigned char count, work; int x, y; \
             AR_Sprite sprite[(n) > 16 ? -1 : (n)]; } name = { (n), AR_FAILED }

/* The first time, and each time the background is drawn again */
unsigned char AR_ShowSprites(unsigned char background, void *sprites) AR_API;
/* After changing x, y, or the drawing: before asking for another event */
unsigned char AR_DrawSprites(unsigned char background, void *sprites) AR_API;

/* The 16 colors (AR_LIGHT_GRAY to AR_MID_GRAY) while the window that is now on
 * top, already open, is on top: 48 bytes, red, green and blue of each one, 0 to 31. 0:
 * ARdesk's. They change for the whole screen */
unsigned char AR_SetPalette(const unsigned char *colors) AR_API;

/* More fonts. ARdesk's, and those of a .LHD file (its sets, 0 to 7). 8 sets
 * at most in a program; AR_FONT_TITLE takes 2 */
#define AR_FONT_TEXT       0    /* ARdesk's, proportional */
#define AR_FONT_PICA       1    /* 6 points each letter */
#define AR_FONT_ELITE      2    /* 5 */
#define AR_FONT_CONDENSED  3    /* 4 */
#define AR_FONT_WIDE       4    /* + one of those: twice as wide */
#define AR_FONT_TITLE      8    /* big, 28 points high (and 4 empty) */

typedef struct {
    unsigned char number, second;
    unsigned char height;       /* 18, or 32. 0: not loaded */
    unsigned char bold;         /* what a bold letter is wider */
    unsigned char widths[160];  /* of the letters 32 to 191 */
} AR_Font;

#define AR_ITALIC       2       /* the style of AR_DrawFont: + AR_BOLD */

unsigned char AR_LoadFont(AR_Font *font, unsigned char which) AR_API;
unsigned char AR_LoadFontFile(AR_Font *font, const char *path, unsigned char set) AR_API;
/* Without paper: draw it before. A letter that does not fit whole is not
 * drawn: it needs font->height, and 5 more points on its right (8, a title in
 * italics) */
unsigned char AR_DrawFont(const AR_Font *font, int x, int y, const char *text,
                          unsigned char ink, unsigned char style) AR_API;
unsigned int AR_FontWidth(const AR_Font *font, const char *text, unsigned char style) AR_API;

/* The width of the 256 letters of ARdesk's font: AR_TextWidth adds 1 to each */
unsigned char AR_GetWidths(unsigned char *widths) AR_API;

/* In AR_DrawTextColor, a style (+ AR_BOLD): a letter each 8 points, without
 * paper, only one line. (ARdesk, not HD, always does it, and with paper) */
#define AR_EACH_8       2

/* Added to the color in AR_DrawLine and AR_DO_LINE: 2 points high
 * (1, if a part of it does not fit) */
#define AR_DOUBLE       128

/* An icon of ARdesk, 32 x 32 */
#define AR_ICON_PROGRAM      0
#define AR_ICON_FOLDER       1
#define AR_ICON_TEXT         2
#define AR_ICON_HARD_DISK    3
#define AR_ICON_TRASH        4
#define AR_ICON_FLOPPY       5
#define AR_ICON_RAM_DISK     6
#define AR_ICON_BATCH        7
#define AR_ICON_PICTURE      8
#define AR_ICON_ARD          9
#define AR_ICON_DOCUMENT     10
#define AR_ICON_ROM          11
#define AR_ICON_BASIC        12
#define AR_ICON_DISK_IMAGE   13
#define AR_ICON_AREDIT       14
#define AR_ICON_PRINTER      15
#define AR_ICON_SHEET        16
#define AR_ICON_ARCALC       17
#define AR_ICON_APPLICATIONS 18
#define AR_ICON_INTERNET     19
#define AR_ICON_GAMES        20
#define AR_ICON_ARPAINT      21
#define AR_ICON_ARTERM       22
#define AR_ICON_MINES        23
#define AR_ICON_PACMAN       24
#define AR_ICON_INVADERS     25
#define AR_ICON_ARIRC        26
#define AR_ICON_MAIL         27
#define AR_ICON_FLEET        28
#define AR_ICON_WEB          29
#define AR_ICON_UTILITIES    30
unsigned char AR_DrawSystemIcon(unsigned char icon, int x, int y, unsigned char selected) AR_API;
#define AR_DO_ICON(icon, selected, x, y) 6, (icon), (selected), AR_WORD(x), AR_WORD(y)

/* Many rectangles at once, inside x, y, width, height: faster than one by
 * one */
typedef struct {
    unsigned char color;
    int x, y, width, height;
} AR_Box;

unsigned char AR_DrawBoxes(int x, int y, int width, int height,
                           const AR_Box *boxes, unsigned int count) AR_API;
/* and, behind it, count AR_DO_RECT (255 at most) */
#define AR_DO_BOXES(count, x, y, w, h) 9, (count), AR_WORD(x), AR_WORD(y), AR_WORD(w), AR_WORD(h)

/* To drag something, with AR_EV_CLICK: an outline as big as the rectangle (127
 * x 255 at most) follows the mouse until the button is up. button: 1, or 2
 * (the right one). 1: moved, and x, y are the new ones; 0: it was only a
 * click (or an error: AR_error) */
unsigned char AR_DragBox(AR_Rect *rect, unsigned char button) AR_API;

/* The whole screen for the program, for a while: the V9990 is off, and the
 * program sets its registers. No other function of the library that draws,
 * or that waits for events, until AR_ReturnScreen(): the windows are there
 * again. In the VRAM only lines 0 to 479, of 512 bytes, and the first 320 of
 * each one, can be used */
unsigned char AR_TakeScreen(void) AR_API;
unsigned char AR_ReturnScreen(void) AR_API;

/* ---- The end ----------------------------------------------------------- */

/* Back to ARdesk. It does not return */
void AR_Exit(void) AR_API;

#endif
