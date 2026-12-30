/* ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
 * MIT License: see the file LICENSE-PROG.
 *
 * tasks.c - The second example: a list of things to do. Menus, a form (a
 * field and a button), a list with check boxes, files, the clipboard and the
 * printer. The file is a text, a task in each line: "[x] Buy bread". */
#include <string.h>
#include "ardesk.h"
#include "ardesk_icon.h"

AR_PROGRAM("Tasks", AR_CLASSIC + AR_HD);

AR_ICON = {
    AR_ROW(____,____,____,____,____,____,____,____),
    AR_ROW(____,XXXX,XXXX,XXXX,XXXX,XXXX,X___,____),
    AR_ROW(____,XOOO,OOOO,OOOO,OOOO,OOOO,XX__,____),
    AR_ROW(____,XOXX,XXOO,OOOO,OOOO,OOOO,XX__,____),
    AR_ROW(____,XOXO,OXOX,XXXX,XXXX,XXOO,XX__,____),
    AR_ROW(____,XOXO,OXOO,OOOO,OOOO,OOOO,XX__,____),
    AR_ROW(____,XOXX,XXOO,OOOO,OOOO,OOOO,XX__,____),
    AR_ROW(____,XOOO,OOOO,OOOO,OOOO,OOOO,XX__,____),
    AR_ROW(____,XOXX,XXOO,OOOO,OOOO,OOOO,XX__,____),
    AR_ROW(____,XOXX,XXOX,XXXX,XXXX,OOOO,XX__,____),
    AR_ROW(____,XOXX,XXOO,OOOO,OOOO,OOOO,XX__,____),
    AR_ROW(____,XOXX,XXOO,OOOO,OOOO,OOOO,XX__,____),
    AR_ROW(____,XOOO,OOOO,OOOO,OOOO,OOOO,XX__,____),
    AR_ROW(____,XOXX,XXOO,OOOO,OOOO,OOOO,XX__,____),
    AR_ROW(____,XOXO,OXOX,XXXX,XXXX,XOOO,XX__,____),
    AR_ROW(____,XOXO,OXOO,OOOO,OOOO,OOOO,XX__,____),
    AR_ROW(____,XOXX,XXOO,OOOO,OOOO,OOOO,XX__,____),
    AR_ROW(____,XOOO,OOOO,OOOO,OOOO,OOOO,XX__,____),
    AR_ROW(____,XXXX,XXXX,XXXX,XXXX,XXXX,XX__,____),
    AR_ROW(____,_GGG,GGGG,GGGG,GGGG,GGGG,GG__,____)
};

/* ---- The tasks --------------------------------------------------------- */

#define TASKS       50
#define LETTERS     36

char text[TASKS][LETTERS + 1];
unsigned char done[TASKS];
unsigned char count;
unsigned char changed;               /* not saved yet */

char path[64];                       /* the file ("": a new one) */
char name[13] = "TASKS.TXT";
#define ALL         (TASKS * (LETTERS + 6))     /* what a whole file takes */
static char buffer[ALL + 2];

/* ---- The window -------------------------------------------------------- */

#define ID_NEW      1
#define ID_OPEN     2
#define ID_SAVE     3
#define ID_PRINT    4
#define ID_ABOUT    5
#define ID_QUIT     6
#define ID_COPY     7
#define ID_DELETE   8

#define SW_TASKS    AR_SWITCH(0)            /* on when there are tasks */
#define SW_SELECTED AR_SWITCH(1)            /* on when there is one selected */

static const AR_MenuItem file_items[] = {
    { "New", "^N", ID_NEW, 0 },
    { "Open...", "^O", ID_OPEN, 0 },
    { "Save...", "^S", ID_SAVE, SW_TASKS },
    { "Print", "^P", ID_PRINT, SW_TASKS },
    AR_MENU_LINE,
    { "About...", 0, ID_ABOUT, 0 },
    { "Quit", 0, ID_QUIT, 0 },
    AR_MENU_END
};
static const AR_MenuItem task_items[] = {   /* (also with the right button) */
    { "Copy", "^C", ID_COPY, SW_SELECTED },
    { "Delete", "^D", ID_DELETE, SW_SELECTED },
    AR_MENU_END
};
static const AR_Menu menus[] = {
    { "File", file_items },
    { "Task", task_items },
    { 0, 0 }
};

static AR_Window window = {
    AR_CENTER, AR_CENTER, 360, 176, "Tasks",
    AR_W_MENUS + AR_W_STATUS + AR_W_MOVE, 0
};
static unsigned char win;

/* The form: what to add. Its place is set in draw() */
#define C_FIELD     0
#define C_ADD       1

static char new_text[LETTERS + 1];
static AR_Field field = { new_text, LETTERS };
static AR_FORM(form, 2) = { 2, C_FIELD, {
    AR_CTL_FIELD(8, 0, 256, &field),
    AR_CTL_BUTTON(276, 0, 64, "Add", AR_DEFAULT)
} };

static const char *cell(unsigned int row, unsigned char column) AR_API
{
    column;                                 /* (there is only one) */
    return text[row];
}
static unsigned char check(unsigned int row, unsigned char toggle) AR_API
{
    if (toggle) {
        done[row] ^= 1;
        changed = 1;
    }
    return done[row];
}
static const AR_Column columns[] = {
    { 20, LETTERS * 8, 0, "What to do" },
    AR_COLUMNS_END
};
AR_List list = {
    8, 6, 332, 80, 0, 0, AR_NO_ROW, columns, cell,
    AR_L_TITLES + AR_L_CHECKS, check
};

static char status[] = "00 tasks, 00 done";

static void number(char *p, unsigned char n)
{
    p[0] = n > 9 ? '0' + n / 10 : ' ';
    p[1] = '0' + n % 10;
}

/* The status line and the menu options that can be used */
static void show_status(void)
{
    unsigned char i, n = 0;

    for (i = 0; i != count; i++)
        n += done[i];
    number(status, count);
    number(status + 10, n);
    AR_SetStatus(status);
    AR_SetSwitch(0, count ? AR_ON : AR_OFF);
    AR_SetSwitch(1, list.selected == AR_NO_ROW ? AR_OFF : AR_ON);
}

static void draw(void)
{
    AR_Rect r;
    int y;

    AR_GetInside(&r);
    AR_FillRect(AR_C_WINDOW, 0, 0, r.width, r.height);  /* (gray on the HD) */
    y = r.height - AR_screen.control_height - 7;
    form.control[C_FIELD].y = y;
    form.control[C_ADD].y = y;
    list.height = y - 12;
    AR_DrawList(&list);
    AR_DrawForm(&form);
    show_status();
}

/* The tasks have changed */
static void show(unsigned int selected)
{
    list.rows = count;
    list.first = 0;
    AR_SelectRow(&list, selected);
    show_status();
}

/* ---- What it does ------------------------------------------------------ */

static void error(void)
{
    if (AR_error == AR_ERR_DISK_FULL)
        AR_Message("The disk is full.");
    else if (AR_error)
        AR_Message("The file could not be read or written.");
}

/* AR_ChooseFile has given 0: cancelled, or an error (that ARdesk 2.1 has
 * already told) */
static void not_chosen(void)
{
    if (AR_GetVersion() < 9)
        error();
}

static void add(void)
{
    char *p = text[count];
    unsigned char i;

    if (!new_text[0])
        return;
    if (count == TASKS) {
        AR_Message("There is no room for more tasks.");
        return;
    }
    for (i = 0; i <= LETTERS; i++)
        p[i] = new_text[i];
    done[count++] = 0;
    changed = 1;
    new_text[0] = 0;
    AR_DrawControl(&form, C_FIELD);
    show(count - 1);
}

static void delete_task(void)
{
    unsigned char i, j;

    if (list.selected == AR_NO_ROW)
        return;
    count--;
    for (i = list.selected; i != count; i++) {
        for (j = 0; j <= LETTERS; j++)
            text[i][j] = text[i + 1][j];
        done[i] = done[i + 1];
    }
    changed = 1;
    show(AR_NO_ROW);
}

static void copy(void)
{
    unsigned char n;

    if (list.selected == AR_NO_ROW)
        return;
    for (n = 0; text[list.selected][n]; n++)
        ;
    AR_SetClipboard(text[list.selected], n);
}

/* 1: saved */
static unsigned char save(void)
{
    char *p = buffer;
    unsigned char i, j;

    if (!AR_ChooseFile(AR_TO_SAVE, "Save the tasks", path, name, 0)) {
        not_chosen();
        return 0;
    }
    if (AR_FileExists(path) && !AR_AskReplace(name))
        return 0;
    for (i = 0; i != count; i++) {
        *p++ = '[';
        *p++ = done[i] ? 'x' : ' ';
        *p++ = ']';
        *p++ = ' ';
        for (j = 0; text[i][j]; j++)
            *p++ = text[i][j];
        *p++ = 13;
        *p++ = 10;
    }
    if (AR_SaveFile(path, buffer, p - buffer)) {
        error();
        return 0;
    }
    changed = 0;
    AR_SetTitle(win, name);
    return 1;
}

/* 0: the user does not want to go on */
static unsigned char can_leave(void)
{
    if (!changed)
        return 1;
    switch (AR_AskSave(name)) {
    case AR_SAVE:
        return save();
    case AR_DISCARD:
        return 1;
    }
    return 0;
}

/* It is another file now ("": a new one) */
static void set_file(const char *new_path, const char *new_name)
{
    strcpy(path, new_path);
    if (new_path[0]) {
        strcpy(name, new_name);
        AR_SetTitle(win, name);
    } else {
        strcpy(name, "TASKS.TXT");
        AR_SetTitle(win, "Tasks");
    }
    changed = 0;
}

static void open(void)
{
    static char new_path[64], new_name[13];
    char *p = buffer;
    unsigned int size;
    unsigned char n, cut;

    if (!can_leave())
        return;
    strcpy(new_path, path);
    if (!AR_ChooseFile(AR_TO_OPEN, "Open some tasks", new_path, new_name, "TXT")) {
        not_chosen();
        return;
    }
    size = AR_LoadFile(new_path, buffer, ALL + 1);
    if (AR_error) {                         /* (the tasks, as they were) */
        error();
        return;
    }
    buffer[size] = 0;
    cut = size > ALL;                       /* does all of it fit? */
    count = 0;
    while (*p && *p != 26 && count != TASKS) {
        done[count] = 0;
        if (p[0] == '[' && (p[1] == ' ' || p[1] == 'x' || p[1] == 'X') && p[2] == ']') {
            done[count] = p[1] != ' ';
            p += 3;
            if (*p == ' ')
                p++;
        }
        for (n = 0; *p && *p != 13 && *p != 10 && *p != 26; p++)
            if (n != LETTERS)               /* (a tab or the like: a space) */
                text[count][n++] = (unsigned char)*p < ' ' ? ' ' : *p;
            else
                cut = 1;
        text[count][n] = 0;
        if (n)
            count++;
        while (*p == 13 || *p == 10)
            p++;
    }
    if (*p && *p != 26)
        cut = 1;
    show(AR_NO_ROW);
    if (cut) {              /* (a new one: that the user does not save it on
                               top of the whole file without knowing) */
        set_file("", "");
        AR_Message("Not all the file fits: a part of it is missing here.");
    } else
        set_file(new_path, new_name);
}

static void new_list(void)
{
    if (!can_leave())
        return;
    count = 0;
    set_file("", "");
    show(AR_NO_ROW);
}

static void print(void)
{
    unsigned char i;

    if (!AR_PrintOpen(name)) {
        AR_PrintLine("Things to do", AR_PRINT_BOLD + AR_PRINT_CENTER);
        AR_PrintLine("", 0);
        for (i = 0; i != count; i++)
            AR_PrintLine(text[i], done[i] ? AR_PRINT_ITALIC : 0);
        AR_PrintClose();
    }
    if (AR_error)
        AR_Message("It could not be printed.");
}

/* 0: the program ends */
static unsigned char command(unsigned int id)
{
    switch (id) {
    case ID_NEW:    new_list();     break;
    case ID_OPEN:   open();         break;
    case ID_SAVE:   save();         break;
    case ID_PRINT:  print();        break;
    case ID_ABOUT:  AR_About("Tasks"); break;
    case ID_COPY:   copy();         break;
    case ID_DELETE: delete_task();  break;
    case ID_QUIT:   return !can_leave();
    }
    return 1;
}

static unsigned char key(unsigned char k)
{
    switch (k) {
    case AR_CTRL('N'): return command(ID_NEW);
    case AR_CTRL('O'): return command(ID_OPEN);
    case AR_CTRL('S'): return count ? command(ID_SAVE) : 1;
    case AR_CTRL('P'): return count ? command(ID_PRINT) : 1;
    case AR_CTRL('C'): return command(ID_COPY);
    case AR_CTRL('D'): return command(ID_DELETE);
    case AR_KEY_ESC:   return command(ID_QUIT);
    }
    return 1;
}

void main(void)
{
    AR_Event ev;
    unsigned char going = 1;

    if (AR_IsHD())                          /* (there is more room) */
        window.height = 280;
    win = AR_OpenWindow(&window);
    if (!win)
        return;
    AR_SetMenus(win, menus);
    draw();
    while (going) {
        AR_NextEvent(&ev);
        /* First, the form and the list: what is theirs becomes AR_EV_NONE.
         * (The form before: the left and right keys are for the field) */
        if (AR_FormEvent(&form, &ev) == C_ADD)
            add();
        if (AR_ListEvent(&list, &ev))
            show_status();
        switch (ev.type) {
        case AR_EV_DRAW:
        case AR_EV_RESIZE:
            draw();
            break;
        case AR_EV_RIGHT_CLICK:
            AR_ContextMenu(task_items);
            break;
        case AR_EV_MENU:
            going = command(ev.value);
            break;
        case AR_EV_KEY:
            going = key(ev.code);
            break;
        case AR_EV_CLOSE:
            going = command(ID_QUIT);
            break;
        }
    }
}
