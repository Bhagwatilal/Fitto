import math
from PIL import Image, ImageDraw

def render_preview(output_path="preview.png", width=700, height=800):
    im = Image.new("RGBA", (width, height), (255, 255, 255, 255))
    draw = ImageDraw.Draw(im)

    camera_dist = 4.2
    scale = width * 0.86
    center_x = width * 0.50
    center_y = height * 0.50

    # Key light: upper-left front
    # Direction vector FROM surface TOWARDS light
    key_light = (-0.45, 0.65, -0.62)
    kl_len = math.sqrt(sum(c*c for c in key_light))
    key_light = tuple(c / kl_len for c in key_light)

    # Fill bounce light: lower-right front
    fill_light = (0.50, -0.40, -0.77)
    fl_len = math.sqrt(sum(c*c for c in fill_light))
    fill_light = tuple(c / fl_len for c in fill_light)

    half_vec = (-0.22, 0.45, -0.87)
    hl_len = math.sqrt(sum(c*c for c in half_vec))
    half_vec = tuple(c / hl_len for c in half_vec)

    polys = []

    def transform_point(p, rx, ry, rz, tx, ty, tz):
        x, y, z = p
        # Local Rotate Z (lean left/right)
        cz, sz = math.cos(rz), math.sin(rz)
        x, y = x * cz - y * sz, x * sz + y * cz
        # Local Rotate X (tilt forward towards camera when rx > 0: top Y goes towards -Z)
        cx, sx = math.cos(rx), math.sin(rx)
        # We want top (+Y) to come towards camera (-Z): y' = y*cx + z*sx, z' = -y*sx + z*cx
        y_rot = y * cx + z * sx
        z_rot = -y * sx + z * cx
        # Local Rotate Y (turn)
        cy, sy = math.cos(ry), math.sin(ry)
        x_rot = x * cy + z_rot * sy
        z_fin = -x * sy + z_rot * cy
        # World Translate
        return (x_rot + tx, y_rot + ty, z_fin + tz)

    def generate_dumbbell(base_rgb, shadow_rgb, highlight_rgb, tx, ty, tz, rx, ry, rz):
        segments = 48
        
        # Profile matching reference image exactly:
        # Total length = 1.0 (Y from -0.50 to +0.50)
        # Upper head: radius 0.160
        # Handle: radius 0.106 (~66% of head)
        # Lower head: radius 0.148
        profile = [
            # Top cap face outer rim around button (Y = 0.500)
            (0.500, 0.038),
            (0.500, 0.085),
            (0.495, 0.125),
            # Upper head rounded dome corner
            (0.482, 0.148),
            (0.455, 0.160),
            # Upper head cylinder body
            (0.380, 0.160),
            (0.300, 0.158),
            # Upper shoulder transition to handle
            (0.250, 0.142),
            (0.200, 0.120),
            (0.160, 0.106),
            # Ergonomic thick handle
            (0.080, 0.103),
            (0.000, 0.101),
            (-0.080, 0.103),
            (-0.160, 0.106),
            # Lower shoulder transition to lower head
            (-0.200, 0.120),
            (-0.240, 0.138),
            # Lower head cylinder body
            (-0.300, 0.148),
            (-0.400, 0.148),
            # Lower head rounded dome corner
            (-0.460, 0.140),
            (-0.490, 0.115),
            (-0.500, 0.050),
        ]

        # Generate 3D ring vertices
        rings = []
        for y, r in profile:
            ring = []
            for s in range(segments):
                th = 2.0 * math.pi * s / segments
                lx = r * math.cos(th)
                lz = r * math.sin(th)
                ring.append(transform_point((lx, y, lz), rx, ry, rz, tx, ty, tz))
            rings.append(ring)

        # 1. Top dark circular button (#242424)
        btn_r = 0.038
        btn_center = transform_point((0, 0.502, 0), rx, ry, rz, tx, ty, tz)
        btn_ring = []
        for s in range(segments):
            th = 2.0 * math.pi * s / segments
            btn_ring.append(transform_point((btn_r * math.cos(th), 0.501, btn_r * math.sin(th)), rx, ry, rz, tx, ty, tz))

        # Top Button disc
        for s in range(segments):
            next_s = (s + 1) % segments
            p0 = btn_center
            p1 = btn_ring[s]
            p2 = btn_ring[next_s]
            v1 = (p1[0]-p0[0], p1[1]-p0[1], p1[2]-p0[2])
            v2 = (p2[0]-p0[0], p2[1]-p0[1], p2[2]-p0[2])
            nx = v1[1]*v2[2] - v1[2]*v2[1]
            ny = v1[2]*v2[0] - v1[0]*v2[2]
            nz = v1[0]*v2[1] - v1[1]*v2[0]
            l = math.sqrt(nx*nx + ny*ny + nz*nz)
            norm = (nx/l, ny/l, nz/l) if l > 1e-6 else (0, 1, 0)
            depth = (p0[2] + p1[2] + p2[2]) / 3.0 - 0.005
            polys.append(([p0, p1, p2], norm, (36, 36, 38), depth, True, False))

        # Top face inner annular ring to button
        for s in range(segments):
            next_s = (s + 1) % segments
            p0 = btn_ring[s]
            p1 = btn_ring[next_s]
            p2 = rings[0][next_s]
            p3 = rings[0][s]
            v1 = (p1[0]-p0[0], p1[1]-p0[1], p1[2]-p0[2])
            v2 = (p3[0]-p0[0], p3[1]-p0[1], p3[2]-p0[2])
            nx = v1[1]*v2[2] - v1[2]*v2[1]
            ny = v1[2]*v2[0] - v1[0]*v2[2]
            nz = v1[0]*v2[1] - v1[1]*v2[0]
            l = math.sqrt(nx*nx + ny*ny + nz*nz)
            norm = (nx/l, ny/l, nz/l) if l > 1e-6 else (0, 1, 0)
            depth = (p0[2] + p1[2] + p2[2] + p3[2]) / 4.0 - 0.001
            polys.append(([p0, p1, p2, p3], norm, base_rgb, depth, False, False))

        # 2. Body quads between profile rings
        for r in range(len(profile) - 1):
            r1 = rings[r]
            r2 = rings[r + 1]
            for s in range(segments):
                next_s = (s + 1) % segments
                p0 = r1[s]
                p1 = r1[next_s]
                p2 = r2[next_s]
                p3 = r2[s]
                v1 = (p1[0]-p0[0], p1[1]-p0[1], p1[2]-p0[2])
                v2 = (p3[0]-p0[0], p3[1]-p0[1], p3[2]-p0[2])
                nx = v1[1]*v2[2] - v1[2]*v2[1]
                ny = v1[2]*v2[0] - v1[0]*v2[2]
                nz = v1[0]*v2[1] - v1[1]*v2[0]
                l = math.sqrt(nx*nx + ny*ny + nz*nz)
                norm = (nx/l, ny/l, nz/l) if l > 1e-6 else (0, 0, 1)
                depth = (p0[2] + p1[2] + p2[2] + p3[2]) / 4.0
                polys.append(([p0, p1, p2, p3], norm, base_rgb, depth, False, False))

        # 3. Bottom cap disc
        bot_center = transform_point((0, -0.500, 0), rx, ry, rz, tx, ty, tz)
        last_ring = rings[-1]
        for s in range(segments):
            next_s = (s + 1) % segments
            p0 = bot_center
            p1 = last_ring[next_s]
            p2 = last_ring[s]
            v1 = (p1[0]-p0[0], p1[1]-p0[1], p1[2]-p0[2])
            v2 = (p2[0]-p0[0], p2[1]-p0[1], p2[2]-p0[2])
            nx = v1[1]*v2[2] - v1[2]*v2[1]
            ny = v1[2]*v2[0] - v1[0]*v2[2]
            nz = v1[0]*v2[1] - v1[1]*v2[0]
            l = math.sqrt(nx*nx + ny*ny + nz*nz)
            norm = (nx/l, ny/l, nz/l) if l > 1e-6 else (0, -1, 0)
            depth = (p0[2] + p1[2] + p2[2]) / 3.0
            polys.append(([p0, p1, p2], norm, base_rgb, depth, False, False))

        # 4. Debossed 'F' Logo on FRONT of upper handle (facing -Z towards camera)
        r_h = 0.106
        y_logo = 0.090

        def add_logo_element(u1, v1, u2, v2, color, depth_bias=0.005):
            th1 = (u1 / r_h)
            th2 = (u2 / r_h)
            r_quad = r_h + 0.001
            p0 = transform_point((r_quad * math.sin(th1), y_logo + v1, -r_quad * math.cos(th1)), rx, ry, rz, tx, ty, tz)
            p1 = transform_point((r_quad * math.sin(th2), y_logo + v1, -r_quad * math.cos(th2)), rx, ry, rz, tx, ty, tz)
            p2 = transform_point((r_quad * math.sin(th2), y_logo + v2, -r_quad * math.cos(th2)), rx, ry, rz, tx, ty, tz)
            p3 = transform_point((r_quad * math.sin(th1), y_logo + v2, -r_quad * math.cos(th1)), rx, ry, rz, tx, ty, tz)

            v1_vec = (p1[0]-p0[0], p1[1]-p0[1], p1[2]-p0[2])
            v2_vec = (p3[0]-p0[0], p3[1]-p0[1], p3[2]-p0[2])
            nx = v1_vec[1]*v2_vec[2] - v1_vec[2]*v2_vec[1]
            ny = v1_vec[2]*v2_vec[0] - v1_vec[0]*v2_vec[2]
            nz = v1_vec[0]*v2_vec[1] - v1_vec[1]*v2_vec[0]
            l = math.sqrt(nx*nx + ny*ny + nz*nz)
            norm = (nx/l, ny/l, nz/l) if l > 1e-6 else (0, 0, -1)
            depth = (p0[2] + p1[2] + p2[2] + p3[2]) / 4.0 - depth_bias
            polys.append(([p0, p1, p2, p3], norm, color, depth, False, True))

        # Recessed cavity of 'F'
        # Stem
        add_logo_element(-0.024, -0.038, -0.008, 0.038, shadow_rgb, depth_bias=0.004)
        # Top arm
        add_logo_element(-0.008, 0.022, 0.028, 0.038, shadow_rgb, depth_bias=0.004)
        # Mid arm
        add_logo_element(-0.008, -0.006, 0.020, 0.010, shadow_rgb, depth_bias=0.004)

        # Highlight edge along bottom edges (tactile molded 3D bevel)
        add_logo_element(-0.024, -0.043, -0.008, -0.038, highlight_rgb, depth_bias=0.005)
        add_logo_element(-0.008, 0.016, 0.029, 0.022, highlight_rgb, depth_bias=0.005)
        add_logo_element(-0.008, -0.011, 0.021, -0.006, highlight_rgb, depth_bias=0.005)

    # ── MINT DUMBBELL (Background, standing tall, tilted right) ──
    generate_dumbbell(
        base_rgb=(145, 238, 192),     # Soft bright candy pastel mint
        shadow_rgb=(95, 195, 146),     # Molded deboss groove
        highlight_rgb=(220, 255, 240), # Soft highlight edge
        tx=-0.11, ty=0.06, tz=0.18,
        rx=math.radians(22),           # Tilt top head forward towards camera!
        ry=math.radians(8),
        rz=math.radians(-22)           # Lean top-right
    )

    # ── LAVENDER DUMBBELL (Foreground, crossing in front towards bottom-left) ──
    generate_dumbbell(
        base_rgb=(204, 168, 252),     # Soft bright candy pastel lavender
        shadow_rgb=(154, 115, 210),    # Molded deboss groove
        highlight_rgb=(246, 235, 255), # Soft highlight edge
        tx=0.09, ty=-0.04, tz=-0.18,
        rx=math.radians(34),           # Tilt top head prominently forward towards camera!
        ry=math.radians(-8),
        rz=math.radians(32)            # Lean across towards bottom-left
    )

    # Depth sorting: farthest polygons drawn first
    polys.sort(key=lambda p: p[3], reverse=True)

    # Render polygons
    for pts, norm, base_col, depth, is_btn, is_deboss in polys:
        # Camera looks towards +Z. Visible polygons have norm.z < 0 (pointing towards camera)
        if norm[2] > 0.30:
            continue

        screen_pts = []
        for p in pts:
            pz = camera_dist + p[2]
            factor = camera_dist / max(0.2, pz)
            sx = center_x + p[0] * factor * scale
            # STANDARD 3D TO SCREEN PROJECTION: sy = center_y - (y * factor * scale)
            sy = center_y - (p[1] * factor * scale)
            screen_pts.append((sx, sy))

        if is_btn:
            # Solid dark charcoal button (#242424)
            diff = max(0.0, -(norm[0]*key_light[0] + norm[1]*key_light[1] + norm[2]*key_light[2]))
            lit = 0.85 + 0.15 * diff
            r = int(base_col[0] * lit)
            g = int(base_col[1] * lit)
            b = int(base_col[2] * lit)
        elif is_deboss:
            diff = max(0.0, -(norm[0]*key_light[0] + norm[1]*key_light[1] + norm[2]*key_light[2]))
            lit = 0.90 + 0.10 * diff
            r = int(min(255, base_col[0] * lit))
            g = int(min(255, base_col[1] * lit))
            b = int(min(255, base_col[2] * lit))
        else:
            d_key = max(0.0, -(norm[0]*key_light[0] + norm[1]*key_light[1] + norm[2]*key_light[2]))
            d_fill = max(0.0, -(norm[0]*fill_light[0] + norm[1]*fill_light[1] + norm[2]*fill_light[2]))

            total_light = 0.74 + 0.20 * d_key + 0.06 * d_fill
            total_light = min(1.0, total_light)

            spec_dot = max(0.0, -(norm[0]*half_vec[0] + norm[1]*half_vec[1] + norm[2]*half_vec[2]))
            spec = math.pow(spec_dot, 12.0) * 0.10

            r = int(min(255, base_col[0] * total_light + 255 * spec))
            g = int(min(255, base_col[1] * total_light + 255 * spec))
            b = int(min(255, base_col[2] * total_light + 255 * spec))

        draw.polygon(screen_pts, fill=(r, g, b, 255))

    im.save(output_path, "PNG")
    print(f"Rendered preview saved to {output_path}")

if __name__ == '__main__':
    render_preview("preview.png")
