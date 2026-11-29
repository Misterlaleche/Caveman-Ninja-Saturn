static void snapshot_words(FILE *file, const unsigned short *words, unsigned int rows, unsigned int columns)
{
    fputc('[', file);
    for (unsigned int row = 0; row < rows; ++row) {
        if (row) fputc(',', file);
        if (rows > 1) fputc('[', file);
        for (unsigned int column = 0; column < columns; ++column)
            fprintf(file, "%s%u", column ? "," : "", words[row * columns + column]);
        if (rows > 1) fputc(']', file);
    }
    fputc(']', file);
}
static void save_snapshot(const char *report_name)
{
    char name[4096];
    if (snprintf(name, sizeof(name), "%s_board.json", report_name) >= (int)sizeof(name)) return;
    FILE *file = fopen(name, "w");
    if (!file) return;
    fprintf(file, "{\"ticks\":%u,\"ctrl\":", board.ticks);
    snapshot_words(file, &board.ctrl[0][0], 2, 8);
    fputs(",\"map\":", file); snapshot_words(file, &board.map[0][0], 4, 2048);
    fputs(",\"row\":", file); snapshot_words(file, &board.row[0][0], 4, 1024);
    fputs(",\"pal\":", file); snapshot_words(file, board.pal, 1, 4096);
    fputs(",\"display\":", file); snapshot_words(file, board.display, 1, 1024);
    fputs(",\"ram\":", file); snapshot_words(file, board.ram, 1, 8192);
    fputs("}\n", file); fclose(file);
}

