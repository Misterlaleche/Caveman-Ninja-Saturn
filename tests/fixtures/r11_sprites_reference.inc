/* R11 complete sprite demand/draw traversal, immutable command oracle. */
static void r11_draw_sprites(bool mirror, bool demand_only)
{
    /* Priority bitmap rendering in MAME visits 255..0 and blocks later
       opaque sprite pixels. Painter-order VDP1 must therefore visit 0..255;
       each winning sprite's own priority then participates in VDP2 mixing. */
    for (unsigned int index = 0; index < 1024; index += 4) {
        unsigned int yw = board.display[index], code = board.display[index + 1];
        unsigned int xw = board.display[index + 2];
        if ((yw & 0x1000u) && (board.ticks & 1u))
            continue;
        unsigned int count = 1u << ((yw >> 9) & 3u);
        int multi = (int)count - 1;
        int x = xw & 511, y = yw & 511;
        if (x >= 256) x -= 512;
        if (y >= 256) y -= 512;
        x = 240 - x;
        y = 240 - y;
        unsigned int fx = (yw >> 13) & 1u, fy = (yw >> 14) & 1u;
        code &= ~(count - 1u);
        int increment = fy ? -1 : 1;
        if (!fy)
            code += (unsigned int)multi;
        int step = -16;
        if (mirror) {
            x = 240 - x;
            y = 240 - y;
            fx ^= 1u;
            fy ^= 1u;
            step = 16;
        }
        unsigned int priority = xw >> 14;
        if (priority > 2)
            priority = 2;
        unsigned int color = (priority << 14) | (0x300u + ((xw >> 9) & 31u) * 16u);
        for (; multi >= 0; --multi) {
            int py = y + step * multi - 8;
            for (unsigned int column = 0; column <= ((yw >> 11) & 1u); ++column) {
                int px = x + (mirror ? 16 : -16) * (int)column + 32;
                if (px >= 320 || px <= -16 || py >= 240 || py <= -16)
                    continue;
                unsigned int tile = (unsigned int)((int)code - multi * increment - (int)(column * count)) & 16383u;
                if (demand_only)
                    assets_require(CN_ASSET_SPRITES, tile);
                else
                    sprite_piece(px, py, 16, texture(CN_ASSET_SPRITES, tile), color,
                                 fx | (fy << 1), 1000 - (int)(index / 4));
            }
        }
    }
}
