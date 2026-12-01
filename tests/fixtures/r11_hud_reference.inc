/* R11 exact HUD command oracle, source commit 613c142.
 * Deliberately retains the original full visible-cell traversal. */
static void r11_draw_hud(bool mirror, unsigned int *limits)
{
    if (!enabled(0))
        return;
    unsigned int flags = control(0, 6);
    if (!(flags & 0x80u)) {
        *limits |= CN_VIDEO_HUD_16X16;
        return;
    }
    unsigned int sy = board.ctrl[0][2] + 8u + column_offset(0, limits);
    bool variable = varying_rows(0, mirror);
    bool odd_rows = assets_streaming();
    bool strips = variable && (odd_rows || hud_rows_aligned(sy)) &&
                  !(mirror && (flags & 0x60u) == 0x60u);
    if (variable && !strips)
        *limits |= CN_VIDEO_HUD_ROW_SCROLL;
    for (unsigned int row = 0; row < 31; ++row) {
        int y = (int)(row * 8) - (int)(sy & 7u);
        unsigned int cy = ((sy >> 3) + row) & 31u;
        for (unsigned int top = 0; top < 8;) {
            unsigned int granularity = odd_rows ? 1u : 2u;
            unsigned int height = strips ? granularity : 8u;
            unsigned int offset = row_offset(0, strips ? (unsigned int)(y + (int)top) : 0, strips ? false : mirror);
            while (strips && top + height < 8 &&
                   row_offset(0, (unsigned int)(y + (int)(top + height)), false) == offset)
                height += granularity;
            unsigned int sx = board.ctrl[0][1] + offset - 32u;
            for (unsigned int column = 0; column < 41; ++column) {
                unsigned int cx = ((sx >> 3) + column) & 63u;
                unsigned int word = board.map[0][cy * 64 + cx];
                int x = (int)(column * 8) - (int)(sx & 7u);
                int py = y + (int)top;
                if (x >= 320 || x + 8 <= 0 || py >= 240 || py + (int)height <= 0)
                    continue;
                unsigned int flip = 0, palette = word >> 12;
                if ((word & 0x8000u) && (flags & 3u)) {
                    flip = flags & 3u;
                    palette &= 7u;
                }
                int source = texture(CN_ASSET_CHARS, word & 4095u);
                if (source >= 0) {
                    unsigned int first = flip & 2u ? 8u - top - height : top;
                    if (first & 1u)
                        source += CN_ASSETS_CHAR_BYTES / 8u;
                    source += (int)(first / 2u);
                }
                if (mirror) {
                    x = 320 - x - 8;
                    py = 240 - py - (int)height;
                    flip ^= 3u;
                }
                sprite_rectangle(x, py, 8, height, source, 0xc000u | palette * 16, flip, 0);
            }
            top += height;
        }
    }
}
