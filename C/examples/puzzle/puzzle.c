/* ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
 * MIT License: see the file LICENSE-PROG.
 *
 * puzzle.c - The third example: a sliding puzzle. The picture is kept out of
 * sight (AR_NewPicture) and each piece is a part of it (AR_DrawPicture). It
 * is one that the program draws, or a file that the user chooses. */
#include "ardesk.h"
#include "ardesk_icon.h"

AR_PROGRAM("Puzzle", AR_CLASSIC + AR_HD);

AR_ICON = {
    AR_ROW(____,____,____,____,____,____,____,____),
    AR_ROW(____,XXXX,XXXX,XXXX,XXXX,XXXX,X___,____),
    AR_ROW(____,XOOO,OOXO,OOOO,XOOO,OOOO,XG__,____),
    AR_ROW(____,XOOX,OOXO,XXXO,XOXX,XXOO,XG__,____),
    AR_ROW(____,XOXX,OOXO,OOXO,XOOO,XXOO,XG__,____),
    AR_ROW(____,XOOX,OOXO,XXOO,XOOX,XOOO,XG__,____),
    AR_ROW(____,XOOX,OOXO,XOOO,XOOO,XXOO,XG__,____),
    AR_ROW(____,XOXX,XOXO,XXXO,XOXX,XXOO,XG__,____),
    AR_ROW(____,XOOO,OOXO,OOOO,XOOO,OOOO,XG__,____),
    AR_ROW(____,XXXX,XXXX,XXXX,XXXX,XXXX,XG__,____),
    AR_ROW(____,XOOO,OOXO,OOOO,XGGG,GGGG,XG__,____),
    AR_ROW(____,XOXO,XOXO,XXXO,XGGG,GGGG,XG__,____),
    AR_ROW(____,XOXO,XOXO,XOOO,XGGG,GGGG,XG__,____),
    AR_ROW(____,XOXX,XOXO,XXXO,XGGG,GGGG,XG__,____),
    AR_ROW(____,XOOO,XOXO,OOXO,XGGG,GGGG,XG__,____),
    AR_ROW(____,XOOO,XOXO,XXXO,XGGG,GGGG,XG__,____),
    AR_ROW(____,XOOO,OOXO,OOOO,XGGG,GGGG,XG__,____),
    AR_ROW(____,XXXX,XXXX,XXXX,XXXX,XXXX,XG__,____),
    AR_ROW(____,_GGG,GGGG,GGGG,GGGG,GGGG,GG__,____),
    AR_ROW(____,____,____,____,____,____,____,____)
};

/* ---- The board --------------------------------------------------------- */

#define SIDE    4U                      /* 4 x 4 pieces */
#define PIECES  (SIDE * SIDE)
#define HOLE    (PIECES - 1)            /* the last piece is not there */

unsigned char board[PIECES];            /* the piece in each place */
unsigned char hole;                     /* the place without a piece */
unsigned int moves;
unsigned char playing;                  /* 0: it is solved */

unsigned char picture;                  /* the whole picture */
unsigned int piece_w = 48, piece_h = 18;    /* 192 x 72: a photo, on ARdesk */
int left, top;                          /* where the board is */

/* ---- The window -------------------------------------------------------- */

#define ID_NEW      1
#define ID_PICTURE  2
#define ID_NUMBERS  3
#define ID_ABOUT    4
#define ID_QUIT     5

#define SW_NUMBERS  AR_SWITCH(0)
unsigned char numbers = 1;              /* the number of each piece is seen */

static const AR_MenuItem game_items[] = {
    { "New game", "^N", ID_NEW, 0 },
    { "Picture...", "^O", ID_PICTURE, 0 },
    { "Numbers", "^U", ID_NUMBERS, SW_NUMBERS },
    AR_MENU_LINE,
    { "About...", 0, ID_ABOUT, 0 },
    { "Quit", 0, ID_QUIT, 0 },
    AR_MENU_END
};
static const AR_Menu menus[] = {
    { "Game", game_items },
    { 0, 0 }
};
static AR_Window window = {
    AR_CENTER, AR_CENTER, 232, 124, "Puzzle",
    AR_W_MENUS + AR_W_STATUS + AR_W_MOVE, 0
};

/* n in decimal, in p; it returns where it ends */
static char *number(char *p, unsigned int n)
{
    if (n > 9)
        p = number(p, n / 10);
    *p++ = '0' + n % 10;
    *p = 0;
    return p;
}

static void show_status(void)
{
    static char text[14] = "Moves: ";

    number(text + 7, moves);
    AR_SetStatus(text);
}

static void draw_piece(unsigned char place)
{
    static char text[3];
    unsigned char piece = board[place];
    int x = left + place % SIDE * piece_w;
    int y = top + place / SIDE * piece_h;

    if (piece == HOLE && playing) {
        AR_FillRect(AR_DARK_GRAY, x, y, piece_w, piece_h);
        return;
    }
    AR_DrawPicture(picture, piece % SIDE * piece_w, piece / SIDE * piece_h,
                   x, y, piece_w, piece_h);
    if (!playing)
        return;                         /* (solved: the picture alone) */
    AR_DrawFrame(AR_BLACK, x, y, piece_w, piece_h);
    if (numbers) {
        number(text, piece + 1);
        AR_DrawTextColor(x + 4, y + 2, text, AR_BLACK, AR_WHITE, 0);
    }
}

static void draw_board(void)
{
    unsigned char i;

    for (i = 0; i != PIECES; i++)
        draw_piece(i);
}

static void draw(void)
{
    AR_Rect r;

    AR_GetInside(&r);
    AR_FillRect(AR_C_WINDOW, 0, 0, r.width, r.height);
    left = (r.width - SIDE * piece_w) / 2 & ~3;     /* (the texts, 4 by 4) */
    top = (r.height - SIDE * piece_h) / 2;
    AR_DrawFrame(AR_C_FRAME, left - 1, top - 1, SIDE * piece_w + 2, SIDE * piece_h + 2);
    draw_board();
    show_status();
}

/* ---- The picture ------------------------------------------------------- */

/* The one of the program: the sea, the sun and a boat */
static void draw_picture(void)
{
    int w = SIDE * piece_w, h = SIDE * piece_h;
    int u = piece_w / 4, v = piece_h / 4;       /* the measure of it all */
    unsigned char i;

    AR_DrawInto(picture);
    AR_FillRect(AR_CYAN, 0, 0, w, h);
    AR_FillEllipse(AR_YELLOW, 13 * u, 3 * v, 2 * u, 2 * v);
    AR_DrawEllipse(AR_BLACK, 13 * u, 3 * v, 2 * u, 2 * v);
    AR_FillEllipse(AR_WHITE, 3 * u, 3 * v, 2 * u, v);
    AR_FillEllipse(AR_WHITE, 5 * u, 2 * v, 2 * u, v);
    AR_FillRect(AR_BLUE, 0, 11 * v, w, h - 11 * v);
    for (i = 0; i != 8; i++)                    /* the waves */
        AR_DrawLine(AR_WHITE, (i * 5 % 13) * u, (12 * 2 + i) * v / 2,
                    (i * 5 % 13 + 3) * u, (12 * 2 + i) * v / 2);
    AR_FillRect(AR_BROWN, 5 * u, 10 * v, 6 * u, 2 * v);     /* the boat */
    AR_DrawFrame(AR_BLACK, 5 * u, 10 * v, 6 * u, 2 * v);
    AR_DrawLine(AR_BLACK, 8 * u, 4 * v, 8 * u, 10 * v);     /* and its sail */
    AR_DrawLine(AR_BLACK, 8 * u, 4 * v, 11 * u, 9 * v);
    AR_DrawLine(AR_BLACK, 8 * u, 9 * v, 11 * u, 9 * v);
    AR_DrawInto(AR_THE_WINDOW);
    AR_Paint(picture, 8 * u + 3, 9 * v - 1, AR_RED, AR_BLACK);
}

char path[64];                          /* "": where the user is */
char name[13];

static void choose_picture(void)
{
    if (!AR_ChooseFile(AR_TO_OPEN, "Choose a picture", path, name, "SC5SC7SC8BMP")) {
        if (AR_error && AR_GetVersion() < 9)    /* (ARdesk 2.1 tells it) */
            AR_Message("The files cannot be seen.");
        return;
    }
    AR_Wait(1);
    if (AR_LoadPicture(picture, path)) {
        AR_Message("This picture cannot be used.");
        draw_picture();                 /* (it may be half loaded) */
    }
    draw_board();
}

/* ---- The game ---------------------------------------------------------- */

/* A random number, from 0 to n - 1. It starts with the clock of the MSX
 * (JIFFY), that can be read but not written */
static unsigned char any(unsigned char n)
{
    static unsigned int seed;

    if (!seed)
        seed = *(volatile unsigned int *)0xFC9E | 1;
    seed ^= seed << 7;
    seed ^= seed >> 9;
    seed ^= seed << 8;
    return (seed >> 4) % n;
}

/* The piece next to the hole goes into it. to: 0, the one at its left; 1,
 * at its right; 2, above; 3, below. 0: there is none */
static unsigned char slide(unsigned char to)
{
    unsigned char from = hole;

    switch (to) {
    case 0:
        if (hole % SIDE == 0)
            return 0;
        from--;
        break;
    case 1:
        if (hole % SIDE == SIDE - 1)
            return 0;
        from++;
        break;
    case 2:
        if (hole < SIDE)
            return 0;
        from -= SIDE;
        break;
    default:
        if (hole >= PIECES - SIDE)
            return 0;
        from += SIDE;
    }
    board[hole] = board[from];
    board[from] = HOLE;
    hole = from;
    return 1;
}

static void new_game(void)
{
    unsigned char i;

    for (i = 0; i != PIECES; i++)
        board[i] = i;
    hole = HOLE;
    for (i = 0; i != 200; i++)          /* (moving it, it can be solved) */
        slide(any(4));
    moves = 0;
    playing = 1;
}

/* The user moves a piece */
static void move(unsigned char to)
{
    unsigned char i = hole;

    if (!playing || !slide(to))
        return;
    moves++;
    draw_piece(i);
    draw_piece(hole);
    show_status();
    for (i = 0; i != PIECES; i++)
        if (board[i] != i)
            return;
    playing = 0;
    draw_board();
    AR_Message("You have done it!");
}

static void click(int x, int y)
{
    unsigned char column, row, c, r;

    if (x < left || y < top || x >= left + SIDE * piece_w || y >= top + SIDE * piece_h)
        return;
    column = (x - left) / piece_w;
    row = (y - top) / piece_h;
    c = hole % SIDE;
    r = hole / SIDE;
    if (row == r && column + 1 == c)
        move(0);
    else if (row == r && column == c + 1)
        move(1);
    else if (column == c && row + 1 == r)
        move(2);
    else if (column == c && row == r + 1)
        move(3);
}

/* 1: the program ends */
static unsigned char choose(unsigned int id)
{
    switch (id) {
    case ID_NEW:
        new_game();
        draw_board();
        show_status();
        break;
    case ID_PICTURE:
        choose_picture();
        break;
    case ID_NUMBERS:
        numbers = !numbers;
        AR_SetSwitch(0, numbers ? AR_CHECKED : AR_ON);
        draw_board();
        break;
    case ID_ABOUT:
        AR_About("Puzzle");
        break;
    case ID_QUIT:
        return 1;
    }
    return 0;
}

/* The keys: an arrow moves the piece that can go that way */
static unsigned char key(unsigned char code)
{
    switch (code) {
    case AR_KEY_RIGHT:  move(0); break;
    case AR_KEY_LEFT:   move(1); break;
    case AR_KEY_DOWN:   move(2); break;
    case AR_KEY_UP:     move(3); break;
    case AR_CTRL('N'):  return choose(ID_NEW);
    case AR_CTRL('O'):  return choose(ID_PICTURE);
    case AR_CTRL('U'):  return choose(ID_NUMBERS);
    case AR_KEY_ESC:    return 1;
    }
    return 0;
}

void main(void)
{
    static AR_Event event;
    unsigned char end = 0;
    unsigned char win;

    if (AR_IsHD()) {
        piece_w = 80;                   /* 320 x 240 */
        piece_h = 60;
        window.width = 360;
        window.height = 336;
    }
    /* (before the window: on ARdesk HD there is more room) */
    picture = AR_NewPicture(SIDE * piece_w, SIDE * piece_h);
    win = AR_OpenWindow(&window);
    if (picture == AR_FAILED || !win) {
        AR_Message("There is not enough memory.");
        return;
    }
    AR_SetMenus(win, menus);
    AR_SetSwitch(0, AR_CHECKED);
    draw_picture();
    new_game();
    draw();
    while (!end)
        switch (AR_NextEvent(&event)) {
        case AR_EV_DRAW:
        case AR_EV_RESIZE:
            draw();
            break;
        case AR_EV_CLICK:
            click(event.x, event.y);
            break;
        case AR_EV_KEY:
            end = key(event.code);
            break;
        case AR_EV_MENU:
            end = choose(event.value);
            break;
        case AR_EV_CLOSE:
            end = 1;
            break;
        }
}
