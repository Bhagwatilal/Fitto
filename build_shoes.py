import os, sys, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from collections import deque
import numpy as np

font_path = 'Outfit-Variable.ttf'
def get_font(size):
    return ImageFont.truetype(font_path, size)

CANVAS_SIZE = 800
FITTO_MINT = (0, 208, 156)      # #00D09C
FITTO_DARK = (15, 23, 42)       # #0F172A
FITTO_WHITE = (255, 255, 255)
FITTO_LILAC = (167, 139, 250)   # #A78BFA

# ==============================================================================
# 1. LIFESTYLE SNEAKER
# ==============================================================================
def build_lifestyle_sneaker():
    print("Building Lifestyle Sneaker...")
    im = Image.open('air_max_top.png').convert('RGB')
    w, h = im.size
    arr = np.array(im)
    is_dark = (np.max(arr, axis=2) < 85).astype(np.uint8)

    bg_mask = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        if is_dark[0, x]: q.append((0, x))
        if is_dark[h-1, x]: q.append((h-1, x))
    for y in range(h):
        if is_dark[y, 0]: q.append((y, 0))
        if is_dark[y, w-1]: q.append((y, w-1))

    for y, x in q: bg_mask[y, x] = True
    while q:
        y, x = q.popleft()
        for dy, dx in [(-1,0), (1,0), (0,-1), (0,1)]:
            ny, nx = y + dy, x + dx
            if 0 <= ny < h and 0 <= nx < w:
                if not bg_mask[ny, nx] and is_dark[ny, nx]:
                    bg_mask[ny, nx] = True
                    q.append((ny, nx))

    alpha = (~bg_mask).astype(np.uint8) * 255
    alpha_img = Image.fromarray(alpha).filter(ImageFilter.GaussianBlur(radius=0.7))
    alpha = np.array(alpha_img)
    alpha = np.where(alpha > 40, alpha, 0)

    rgba = np.dstack([arr, alpha])
    shoe = Image.fromarray(rgba, 'RGBA')
    bbox = shoe.getbbox()
    shoe = shoe.crop(bbox)
    sw, sh = shoe.size

    # Fitto Brand Badge replacing AIR MAX
    bx0, by0 = int(0.690 * sw), int(0.525 * sh)
    bx1, by1 = int(0.845 * sw), int(0.628 * sh)
    bw, bh = bx1 - bx0, by1 - by0

    badge = Image.new('RGBA', (bw, bh), (0, 0, 0, 0))
    bdraw = ImageDraw.Draw(badge)
    bdraw.rounded_rectangle([1, 1, bw-1, bh-1], radius=int(bh*0.48), fill=(240, 243, 246, 255), outline=FITTO_MINT + (255,), width=int(bh*0.13))
    bdraw.rounded_rectangle([int(bw*0.06), int(bh*0.11), int(bw*0.94), int(bh*0.89)], radius=int(bh*0.40), fill=FITTO_DARK + (255,))
    
    bfont = get_font(int(bh * 0.54))
    bdraw.text((bw // 2, bh // 2 - 1), "FITTO", fill=FITTO_WHITE + (255,), font=bfont, anchor='mm')
    shoe.paste(badge, (bx0, by0), badge)

    # Air unit mint glow accent
    air_x0, air_y0 = int(0.69 * sw), int(0.81 * sh)
    air_x1, air_y1 = int(0.83 * sw), int(0.90 * sh)
    air_w, air_h = air_x1 - air_x0, air_y1 - air_y0
    air_pill = Image.new('RGBA', (air_w, air_h), (0, 0, 0, 0))
    ap_draw = ImageDraw.Draw(air_pill)
    ap_draw.rounded_rectangle([1, 1, air_w-1, air_h-1], radius=int(air_h*0.45), outline=FITTO_MINT + (240,), width=int(air_h*0.18))
    shoe.paste(air_pill, (air_x0, air_y0), air_pill)

    target_w = 680
    scale = target_w / sw
    target_h = int(sh * scale)
    shoe_scaled = shoe.resize((target_w, target_h), Image.Resampling.LANCZOS)

    canvas = Image.new('RGBA', (CANVAS_SIZE, CANVAS_SIZE), (0, 0, 0, 0))
    pos_x = (CANVAS_SIZE - target_w) // 2
    pos_y = (CANVAS_SIZE - target_h) // 2 + 10

    shadow_w = int(target_w * 0.90)
    shadow_h = 36
    shadow = Image.new('RGBA', (shadow_w, shadow_h), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(shadow)
    sdraw.ellipse([4, 4, shadow_w-4, shadow_h-4], fill=(15, 23, 42, 100))
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=10))
    canvas.paste(shadow, (pos_x + (target_w - shadow_w) // 2, pos_y + target_h - 22), shadow)

    canvas.paste(shoe_scaled, (pos_x, pos_y), shoe_scaled)
    return canvas

# ==============================================================================
# 2. TRAINING PRO
# ==============================================================================
def build_training_pro():
    print("Building Training Pro...")
    im = Image.open('dl_trainer.jpg').convert('RGB')
    w, h = im.size
    crop_box = (int(w * 0.08), int(h * 0.10), int(w * 0.94), int(h * 0.90))
    shoe_crop = im.crop(crop_box)
    cw, ch = shoe_crop.size

    arr = np.array(shoe_crop)
    is_light_bg = (np.min(arr, axis=2) > 210).astype(np.uint8)

    bg_mask = np.zeros((ch, cw), dtype=bool)
    q = deque()
    for x in range(cw):
        if is_light_bg[0, x]: q.append((0, x))
        if is_light_bg[ch-1, x]: q.append((ch-1, x))
    for y in range(ch):
        if is_light_bg[y, 0]: q.append((y, 0))
        if is_light_bg[y, cw-1]: q.append((y, cw-1))

    for y, x in q: bg_mask[y, x] = True
    while q:
        y, x = q.popleft()
        for dy, dx in [(-1,0), (1,0), (0,-1), (0,1)]:
            ny, nx = y + dy, x + dx
            if 0 <= ny < ch and 0 <= nx < cw:
                if not bg_mask[ny, nx] and is_light_bg[ny, nx]:
                    bg_mask[ny, nx] = True
                    q.append((ny, nx))

    alpha = (~bg_mask).astype(np.uint8) * 255
    alpha_img = Image.fromarray(alpha).filter(ImageFilter.GaussianBlur(radius=0.7))
    alpha = np.array(alpha_img)
    alpha = np.where(alpha > 40, alpha, 0)

    rgba = np.dstack([arr, alpha])
    shoe = Image.fromarray(rgba, 'RGBA')
    bbox = shoe.getbbox()
    shoe = shoe.crop(bbox)
    sw, sh = shoe.size

    # Bold FITTO PRO brand lettering
    tw = int(sw * 0.38)
    th = int(sh * 0.16)
    text_img = Image.new('RGBA', (tw, th), (0, 0, 0, 0))
    tdraw = ImageDraw.Draw(text_img)
    tfont = get_font(int(sh * 0.082))
    
    tdraw.text((tw // 2, th // 2), "FITTO PRO", fill=(0, 208, 156, 150), font=tfont, anchor='mm', stroke_width=4, stroke_fill=(0, 208, 156, 110))
    tdraw.text((tw // 2, th // 2), "FITTO PRO", fill=(255, 255, 255, 255), font=tfont, anchor='mm')
    
    text_rotated = text_img.rotate(4, resample=Image.Resampling.BICUBIC, expand=True)
    paste_x = int(0.44 * sw)
    paste_y = int(0.53 * sh)
    shoe.paste(text_rotated, (paste_x, paste_y), text_rotated)

    # Mint heel tab badge
    tab_accent = Image.new('RGBA', (int(sw * 0.055), int(sh * 0.085)), (0, 0, 0, 0))
    tadraw = ImageDraw.Draw(tab_accent)
    tadraw.rounded_rectangle([2, 2, tab_accent.width-2, tab_accent.height-2], radius=8, fill=FITTO_MINT + (230,))
    shoe.paste(tab_accent, (int(0.835 * sw), int(0.495 * sh)), tab_accent)

    target_w = 690
    scale = target_w / sw
    target_h = int(sh * scale)
    shoe_scaled = shoe.resize((target_w, target_h), Image.Resampling.LANCZOS)

    canvas = Image.new('RGBA', (CANVAS_SIZE, CANVAS_SIZE), (0, 0, 0, 0))
    pos_x = (CANVAS_SIZE - target_w) // 2
    pos_y = (CANVAS_SIZE - target_h) // 2 + 10

    shadow_w = int(target_w * 0.90)
    shadow_h = 38
    shadow = Image.new('RGBA', (shadow_w, shadow_h), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(shadow)
    sdraw.ellipse([4, 4, shadow_w-4, shadow_h-4], fill=(15, 23, 42, 110))
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=11))
    canvas.paste(shadow, (pos_x + (target_w - shadow_w) // 2, pos_y + target_h - 22), shadow)

    canvas.paste(shoe_scaled, (pos_x, pos_y), shoe_scaled)
    return canvas

# ==============================================================================
# 3. HIGH TOP
# ==============================================================================
def build_high_top():
    print("Building High Top...")
    im = Image.open('test_objsark_trans.png').convert('RGBA')
    arr = np.array(im)
    r, g, b, a = arr[:,:,0], arr[:,:,1], arr[:,:,2], arr[:,:,3]

    # Recolor red foxing to Fitto Mint
    is_red = (r > 130) & (g < 70) & (b < 70) & (a > 50)
    arr_recolored = arr.copy()
    factor = r[is_red].astype(float) / 255.0
    arr_recolored[is_red, 0] = (factor * 0).astype(np.uint8)
    arr_recolored[is_red, 1] = np.clip(factor * 208, 0, 255).astype(np.uint8)
    arr_recolored[is_red, 2] = np.clip(factor * 156, 0, 255).astype(np.uint8)

    shoe = Image.fromarray(arr_recolored, 'RGBA')

    # 1. Clean lower cursive red text at x in [32, 144], y in [290, 365]
    lp_w, lp_h = 112, 75
    lower_patch = Image.new('RGBA', (lp_w, lp_h), (242, 243, 245, 255))
    lp_mask = Image.new('L', (lp_w, lp_h), 0)
    ImageDraw.Draw(lp_mask).ellipse([2, 2, lp_w-2, lp_h-2], fill=255)
    lp_mask = lp_mask.filter(ImageFilter.GaussianBlur(radius=3))
    shoe.paste(lower_patch, (32, 290), lp_mask)

    # 2. Clean tongue cursive text centered at (205, 142)
    tp_w, tp_h = 110, 56
    tongue_patch = Image.new('RGBA', (tp_w, tp_h), (26, 26, 26, 255))
    tp_mask = Image.new('L', (tp_w, tp_h), 0)
    ImageDraw.Draw(tp_mask).ellipse([2, 2, tp_w-2, tp_h-2], fill=255)
    tp_mask = tp_mask.filter(ImageFilter.GaussianBlur(radius=3))
    shoe.paste(tongue_patch, (205 - tp_w//2, 142 - tp_h//2), tp_mask)

    # Tongue badge: "FITTO"
    tb_w, tb_h = 96, 36
    tongue_badge = Image.new('RGBA', (tb_w, tb_h), (0, 0, 0, 0))
    tbdraw = ImageDraw.Draw(tongue_badge)
    tbdraw.rounded_rectangle([1, 1, tb_w-1, tb_h-1], radius=7, fill=FITTO_DARK + (250,), outline=FITTO_MINT + (255,), width=2)
    tbdraw.text((tb_w // 2, tb_h // 2 - 1), "FITTO", fill=FITTO_MINT + (255,), font=get_font(19), anchor='mm')
    tb_rot = tongue_badge.rotate(14, resample=Image.Resampling.BICUBIC, expand=True)
    shoe.paste(tb_rot, (205 - tb_rot.width//2, 142 - tb_rot.height//2), tb_rot)

    # 3. Circular Ankle Crest: EXACTLY centered at (100, 255), diameter 126
    badge_diam = 126
    crest = Image.new('RGBA', (badge_diam, badge_diam), (0, 0, 0, 0))
    cdraw = ImageDraw.Draw(crest)
    cdraw.ellipse([1, 1, badge_diam-1, badge_diam-1], fill=(248, 249, 251, 255), outline=(210, 215, 225, 255), width=2)
    cdraw.ellipse([5, 5, badge_diam-5, badge_diam-5], outline=FITTO_MINT + (255,), width=4)
    cdraw.ellipse([12, 12, badge_diam-12, badge_diam-12], outline=FITTO_DARK + (190,), width=1)
    
    cfont = get_font(26)
    cdraw.text((badge_diam // 2, badge_diam // 2 - 5), "FITTO", fill=FITTO_DARK + (255,), font=cfont, anchor='mm')
    sfont = get_font(10)
    cdraw.text((badge_diam // 2, badge_diam // 2 + 17), "ATHLETICS", fill=FITTO_MINT + (255,), font=sfont, anchor='mm')
    cdraw.text((badge_diam // 2, badge_diam // 2 - 32), "★", fill=FITTO_MINT + (255,), font=get_font(14), anchor='mm')

    crest_x = int(100 - badge_diam / 2)
    crest_y = int(255 - badge_diam / 2)
    shoe.paste(crest, (crest_x, crest_y), crest)

    bbox = shoe.getbbox()
    shoe = shoe.crop(bbox)
    sw, sh = shoe.size

    target_w = 640
    scale = target_w / sw
    target_h = int(sh * scale)
    shoe_scaled = shoe.resize((target_w, target_h), Image.Resampling.LANCZOS)

    canvas = Image.new('RGBA', (CANVAS_SIZE, CANVAS_SIZE), (0, 0, 0, 0))
    pos_x = (CANVAS_SIZE - target_w) // 2
    pos_y = (CANVAS_SIZE - target_h) // 2 + 5

    shadow_w = int(target_w * 0.82)
    shadow_h = 36
    shadow = Image.new('RGBA', (shadow_w, shadow_h), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(shadow)
    sdraw.ellipse([4, 4, shadow_w-4, shadow_h-4], fill=(15, 23, 42, 100))
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=10))
    canvas.paste(shadow, (pos_x + (target_w - shadow_w) // 2, pos_y + target_h - 22), shadow)

    canvas.paste(shoe_scaled, (pos_x, pos_y), shoe_scaled)
    return canvas

# ==============================================================================
# 4. FITTO RUNNER
# ==============================================================================
def build_fitto_runner():
    print("Building Fitto Runner...")
    im = Image.open('test_asics_perfect_sole.png').convert('RGBA')
    w, h = im.size
    shoe = im

    # Prominent tongue brand badge: centered directly over yellow logo at (300, 153)
    tb_w, tb_h = 86, 46
    tbadge = Image.new('RGBA', (tb_w, tb_h), (0, 0, 0, 0))
    tbdraw = ImageDraw.Draw(tbadge)
    tbdraw.rounded_rectangle([1, 1, tb_w-1, tb_h-1], radius=11, fill=(18, 24, 48, 255), outline=FITTO_MINT + (255,), width=2)
    tbdraw.text((tb_w // 2, tb_h // 2 - 1), "FITTO", fill=FITTO_MINT + (255,), font=get_font(23), anchor='mm')
    tbadge_rot = tbadge.rotate(18, resample=Image.Resampling.BICUBIC, expand=True)
    paste_tx = int(300 - tbadge_rot.width / 2)
    paste_ty = int(153 - tbadge_rot.height / 2)
    shoe.paste(tbadge_rot, (paste_tx, paste_ty), tbadge_rot)

    bbox = shoe.getbbox()
    shoe = shoe.crop(bbox)
    sw, sh = shoe.size

    target_w = 640
    scale = target_w / sw
    target_h = int(sh * scale)
    shoe_scaled = shoe.resize((target_w, target_h), Image.Resampling.LANCZOS)

    canvas = Image.new('RGBA', (CANVAS_SIZE, CANVAS_SIZE), (0, 0, 0, 0))
    pos_x = (CANVAS_SIZE - target_w) // 2
    pos_y = (CANVAS_SIZE - target_h) // 2

    shadow_w = int(target_w * 0.76)
    shadow_h = 32
    shadow = Image.new('RGBA', (shadow_w, shadow_h), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(shadow)
    sdraw.ellipse([4, 4, shadow_w-4, shadow_h-4], fill=(15, 23, 42, 85))
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=11))
    canvas.paste(shadow, (pos_x + (target_w - shadow_w) // 2, pos_y + target_h - 10), shadow)

    canvas.paste(shoe_scaled, (pos_x, pos_y), shoe_scaled)
    return canvas

# ==============================================================================
# MAIN EXECUTION & ASSET OUTPUT
# ==============================================================================
def main():
    dest_dir = os.path.join('assets', 'images', 'avatar')
    os.makedirs(dest_dir, exist_ok=True)

    shoes = [
        ('shoes_lifestyle_sneaker.png', 'layer_shoes_lifestyle_sneaker.png', build_lifestyle_sneaker()),
        ('shoes_training_pro.png', 'layer_shoes_training_pro.png', build_training_pro()),
        ('shoes_high_top.png', 'layer_shoes_high_top.png', build_high_top()),
        ('shoes_fitto_runner.png', 'layer_shoes_fitto_runner.png', build_fitto_runner()),
    ]

    for shoe_file, layer_file, img in shoes:
        img.save('final_' + shoe_file)
        
        shoe_path = os.path.join(dest_dir, shoe_file)
        layer_path = os.path.join(dest_dir, layer_file)
        img.save(shoe_path, 'PNG')
        img.save(layer_path, 'PNG')
        print(f"Exported: {shoe_path} and {layer_path} ({img.size})")

    print("\nSUCCESS! All 4 shoe assets and matching layer files generated perfectly.")

if __name__ == '__main__':
    main()
