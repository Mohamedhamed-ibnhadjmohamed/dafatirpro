from PIL import Image, ImageDraw, ImageFont

WIDTH = HEIGHT = 1024
EMERALD = (16, 185, 129)
NAVY = (30, 58, 138)
WHITE = (255, 255, 255)
BG = (11, 22, 53)


def rounded_rect(draw, xy, radius, fill, outline=None, width=0):
    draw.rounded_rectangle(xy, radius=radius, fill=fill, outline=outline, width=width)


def draw_logo():
    img = Image.new("RGBA", (WIDTH, HEIGHT), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # outer rounded square
    m = 60
    rounded_rect(draw, [m, m, WIDTH - m, HEIGHT - m], radius=180, fill=NAVY)

    # top accent arc (emerald crescent)
    draw.chord([m + 160, m - 60, WIDTH - m - 160, m + 140],
               180, 360, fill=EMERALD)

    # ---- book/ledger ----
    cx, cy = WIDTH // 2, HEIGHT // 2
    bw, bh = 520, 400  # book width, height
    spine = 28
    half = (bw - spine) / 2

    # left page
    lx1 = cx - half - spine / 2
    lx2 = cx - spine / 2
    ly1 = cy - bh / 2
    ly2 = cy + bh / 2
    r = 20
    rounded_rect(draw, [lx1, ly1, lx2, ly2], radius=r, fill=WHITE)

    # right page
    rx1 = cx + spine / 2
    rx2 = cx + half + spine / 2
    rounded_rect(draw, [rx1, ly1, rx2, ly2], radius=r, fill=WHITE)

    # spine
    rounded_rect(draw, [cx - spine / 2, ly1, cx + spine / 2, ly2],
                 radius=8, fill=EMERALD)

    # ruler lines on left page
    lm = lx1 + 40
    for i in range(5):
        y = ly1 + 60 + i * 68
        draw.line([lm, y, lx2 - 30, y], fill=NAVY, width=5)

    # chart arrow on right page (rising line + arrowhead)
    chart_left = rx1 + 40
    chart_right = rx2 - 40
    chart_top = ly1 + 60
    chart_bottom = ly2 - 60
    arrow_color = EMERALD
    aw = 14

    # line going up-right
    points = [
        (chart_left + 30, chart_bottom - 20),
        (chart_left + 100, chart_bottom - 70),
        (chart_left + 170, chart_bottom - 50),
        (chart_right - 30, chart_top + 20),
    ]
    draw.line(points, fill=arrow_color, width=12, joint="curve")

    # arrow tip
    tip_x, tip_y = points[-1]
    draw.polygon([
        (tip_x, tip_y - 25),
        (tip_x + 40, tip_y + 5),
        (tip_x, tip_y + 5),
    ], fill=arrow_color)

    # ---- ring / coin accent above book ----
    ring_cx = cx
    ring_cy = ly1 - 45
    ring_r = 46
    draw.ellipse([ring_cx - ring_r, ring_cy - ring_r,
                  ring_cx + ring_r, ring_cy + ring_r],
                 outline=EMERALD, width=10)
    # coin center dot
    draw.ellipse([ring_cx - 8, ring_cy - 8, ring_cx + 8, ring_cy + 8],
                 fill=EMERALD)

    # ---- decorative dots ----
    dots = [(cx - 240, cy + 224), (cx, cy + 260), (cx + 240, cy + 224)]
    for dx, dy in dots:
        draw.ellipse([dx - 14, dy - 14, dx + 14, dy + 14], fill=EMERALD)

    # save
    img.save("assets/logo.png")
    print("Logo saved to assets/logo.png (1024x1024)")


if __name__ == "__main__":
    draw_logo()
