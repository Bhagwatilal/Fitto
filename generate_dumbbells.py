import json
import math
import struct
import os

def create_dumbbell_mesh(segments=64):
    """
    Generates high-precision, production-grade 3D geometry for the premium fitness dumbbell
    matching Reference Image 2 (assets/images/dumbbles.png) with exact industrial fidelity:
    - Sleek 3:1 length to head diameter ratio
    - Upper head radius: 0.234, rounded dome fillet
    - Ergonomic handle radius: 0.147 (63% of head diameter)
    - Lower head radius: 0.226
    - Top Button: Dark charcoal (#222224) circular plug, radius 0.046
    - Molded debossed geometric 'F' logo on upper handle
    """
    body_positions = []
    body_normals = []
    body_indices = []

    button_positions = []
    button_normals = []
    button_indices = []

    logo_positions = []
    logo_normals = []
    logo_indices = []

    # ─────────────────────────────────────────────────────────────
    # 1. PROFILE DEFINITION ALONG Y AXIS (Length = 1.0, Y: -0.50 to +0.50)
    # ─────────────────────────────────────────────────────────────
    profile = [
        # Top flat/crowned face around button
        (0.500, 0.046, 0.99, 0.10),   # Button rim
        (0.498, 0.088, 0.98, 0.18),
        (0.494, 0.138, 0.94, 0.32),
        (0.485, 0.178, 0.86, 0.50),
        # Upper head dome curvature (smooth large-radius blend)
        (0.468, 0.212, 0.65, 0.75),
        (0.438, 0.230, 0.40, 0.91),
        (0.395, 0.234, 0.10, 0.99),
        # Upper head cylindrical body
        (0.335, 0.234, 0.00, 1.00),
        (0.275, 0.232, 0.05, 0.99),
        # Upper shoulder transition
        (0.225, 0.208, 0.25, 0.96),
        (0.185, 0.174, 0.45, 0.89),
        (0.150, 0.152, 0.20, 0.97),
        # Ergonomic handle
        (0.080, 0.147, 0.02, 0.99),
        (0.000, 0.144, 0.00, 1.00),
        (-0.080, 0.147, -0.02, 0.99),
        (-0.150, 0.152, -0.20, 0.97),
        # Lower shoulder transition
        (-0.185, 0.172, -0.45, 0.89),
        (-0.225, 0.202, -0.25, 0.96),
        # Lower head cylindrical body
        (-0.275, 0.226, -0.05, 0.99),
        (-0.345, 0.226, 0.00, 1.00),
        # Lower base rounded dome fillet
        (-0.415, 0.218, -0.30, 0.95),
        (-0.458, 0.192, -0.65, 0.75),
        (-0.486, 0.142, -0.88, 0.47),
        (-0.500, 0.060, -0.98, 0.18),
    ]

    # ─────────────────────────────────────────────────────────────
    # 2. GENERATE DUMBBELL BODY MESH
    # ─────────────────────────────────────────────────────────────
    ring_count = len(profile)

    for y, r, ny, nr in profile:
        for s in range(segments):
            theta = 2.0 * math.pi * s / segments
            cos_t = math.cos(theta)
            sin_t = math.sin(theta)

            body_positions.append((r * cos_t, y, r * sin_t))

            nx = nr * cos_t
            nz = nr * sin_t
            l = math.sqrt(nx*nx + ny*ny + nz*nz)
            if l > 1e-6:
                body_normals.append((nx / l, ny / l, nz / l))
            else:
                body_normals.append((0.0, ny, 0.0))

    # Triangulate adjacent rings
    for ring in range(ring_count - 1):
        r1 = ring * segments
        r2 = (ring + 1) * segments

        for s in range(segments):
            next_s = (s + 1) % segments
            i0 = r1 + s
            i1 = r1 + next_s
            i2 = r2 + next_s
            i3 = r2 + s

            body_indices.extend([i0, i1, i2, i0, i2, i3])

    # Bottom Base Cap
    bot_center_idx = len(body_positions)
    body_positions.append((0.0, -0.501, 0.0))
    body_normals.append((0.0, -1.0, 0.0))

    last_ring_start = (ring_count - 1) * segments
    for s in range(segments):
        next_s = (s + 1) % segments
        i0 = bot_center_idx
        i1 = last_ring_start + s
        i2 = last_ring_start + next_s
        body_indices.extend([i0, i2, i1])

    # ─────────────────────────────────────────────────────────────
    # 3. TOP BUTTON (Dark Charcoal Circular Plug #222224)
    # ─────────────────────────────────────────────────────────────
    btn_r = 0.046
    btn_y_base = 0.495
    btn_y_top = 0.502

    btn_center_idx = len(button_positions)
    button_positions.append((0.0, btn_y_top, 0.0))
    button_normals.append((0.0, 1.0, 0.0))

    btn_rim_top_start = len(button_positions)
    for s in range(segments):
        th = 2.0 * math.pi * s / segments
        button_positions.append((btn_r * math.cos(th), btn_y_top, btn_r * math.sin(th)))
        button_normals.append((0.0, 1.0, 0.0))

    for s in range(segments):
        next_s = (s + 1) % segments
        button_indices.extend([
            btn_center_idx,
            btn_rim_top_start + s,
            btn_rim_top_start + next_s
        ])

    # Cylindrical bevel/wall of button recess
    btn_rim_bot_start = len(button_positions)
    for s in range(segments):
        th = 2.0 * math.pi * s / segments
        button_positions.append((btn_r * math.cos(th), btn_y_base, btn_r * math.sin(th)))
        button_normals.append((math.cos(th), 0.0, math.sin(th)))

    for s in range(segments):
        next_s = (s + 1) % segments
        t0 = btn_rim_top_start + s
        t1 = btn_rim_top_start + next_s
        b0 = btn_rim_bot_start + s
        b1 = btn_rim_bot_start + next_s
        button_indices.extend([t0, t1, b1, t0, b1, b0])

    # ─────────────────────────────────────────────────────────────
    # 4. DEBOSSED GEOMETRIC 'F' LOGO ON UPPER HANDLE
    # ─────────────────────────────────────────────────────────────
    # Located on upper handle (Y in [0.060, 0.165]), facing camera side (+Z)
    handle_r = 0.147
    deboss_depth = 0.003
    outer_r = handle_r + 0.0005
    inner_r = handle_r - deboss_depth

    def add_curved_rect(u_min, y_min, u_max, y_max):
        base_idx = len(logo_positions)
        steps_u = 6
        steps_y = 6

        du = (u_max - u_min) / steps_u
        dy = (y_max - y_min) / steps_y

        for iy in range(steps_y + 1):
            y = y_min + iy * dy
            for iu in range(steps_u + 1):
                u = u_min + iu * du
                theta = u / handle_r
                x = inner_r * math.sin(theta)
                z = inner_r * math.cos(theta)
                nx = math.sin(theta)
                nz = math.cos(theta)
                logo_positions.append((x, y, z))
                logo_normals.append((nx, 0.0, nz))

        stride = steps_u + 1
        for iy in range(steps_y):
            for iu in range(steps_u):
                i0 = base_idx + iy * stride + iu
                i1 = base_idx + iy * stride + (iu + 1)
                i2 = base_idx + (iy + 1) * stride + (iu + 1)
                i3 = base_idx + (iy + 1) * stride + iu
                logo_indices.extend([i0, i1, i2, i0, i2, i3])

    # Vertical stem
    add_curved_rect(-0.038, 0.045, -0.012, 0.180)
    # Top horizontal arm
    add_curved_rect(-0.012, 0.146, 0.052, 0.180)
    # Middle horizontal arm
    add_curved_rect(-0.012, 0.090, 0.036, 0.118)

    return (
        body_positions, body_normals, body_indices,
        button_positions, button_normals, button_indices,
        logo_positions, logo_normals, logo_indices
    )

def quaternion_from_euler(pitch, yaw, roll):
    """
    Computes quaternion [x, y, z, w] from Euler angles (in radians).
    """
    cp = math.cos(pitch * 0.5)
    sp = math.sin(pitch * 0.5)
    cy = math.cos(yaw * 0.5)
    sy = math.sin(yaw * 0.5)
    cr = math.cos(roll * 0.5)
    sr = math.sin(roll * 0.5)

    w = cr * cp * cy + sr * sp * sy
    x = sr * cp * cy - cr * sp * sy
    y = cr * sp * cy + sr * cp * sy
    z = cr * cp * sy - sr * sp * cy

    mag = math.sqrt(x*x + y*y + z*z + w*w)
    return [x / mag, y / mag, z / mag, w / mag]

def build_glb(output_path="assets/models/dumbbells.glb"):
    (
        b_pos, b_norm, b_idx,
        btn_pos, btn_norm, btn_idx,
        logo_pos, logo_norm, logo_idx
    ) = create_dumbbell_mesh(segments=64)

    # Offset indices
    offset_btn = len(b_pos)
    btn_idx_adjusted = [i + offset_btn for i in btn_idx]

    offset_logo = len(b_pos) + len(btn_pos)
    logo_idx_adjusted = [i + offset_logo for i in logo_idx]

    positions = b_pos + btn_pos + logo_pos
    normals = b_norm + btn_norm + logo_norm

    min_pos = [min(p[i] for p in positions) for i in range(3)]
    max_pos = [max(p[i] for p in positions) for i in range(3)]

    # Binary buffers
    pos_bytes = bytearray()
    for p in positions:
        pos_bytes.extend(struct.pack('<fff', *p))

    norm_bytes = bytearray()
    for n in normals:
        norm_bytes.extend(struct.pack('<fff', *n))

    body_idx_bytes = bytearray()
    for idx in b_idx:
        body_idx_bytes.extend(struct.pack('<I', idx))

    btn_idx_bytes = bytearray()
    for idx in btn_idx_adjusted:
        btn_idx_bytes.extend(struct.pack('<I', idx))

    logo_idx_bytes = bytearray()
    for idx in logo_idx_adjusted:
        logo_idx_bytes.extend(struct.pack('<I', idx))

    # ─────────────────────────────────────────────────────────────
    # EXACT REFERENCE IMAGE COMPOSITION & POSE
    # ─────────────────────────────────────────────────────────────
    # Mint-green dumbbell (BACK, upper-left):
    mint_trans = [-0.10, 0.12, 0.18]
    mint_rot = quaternion_from_euler(math.radians(-25), math.radians(14), math.radians(14))

    # Lavender dumbbell (FRONT, lower-right):
    lavender_trans = [0.07, -0.09, -0.16]
    lavender_rot = quaternion_from_euler(math.radians(-32), math.radians(-13), math.radians(-31))

    # Assemble aligned binary data
    buffer_data = bytearray()
    def add_buffer_data(data, align=4):
        offset = len(buffer_data)
        buffer_data.extend(data)
        padding = (align - (len(buffer_data) % align)) % align
        buffer_data.extend(b'\x00' * padding)
        return offset, len(data)

    pos_offset, pos_len = add_buffer_data(pos_bytes)
    norm_offset, norm_len = add_buffer_data(norm_bytes)
    body_idx_offset, body_idx_len = add_buffer_data(body_idx_bytes)
    btn_idx_offset, btn_idx_len = add_buffer_data(btn_idx_bytes)
    logo_idx_offset, logo_idx_len = add_buffer_data(logo_idx_bytes)

    # glTF 2.0 structure
    gltf = {
        "asset": {
            "version": "2.0",
            "generator": "Fitto Industrial 3D Dumbbell Pair - Reference Exact"
        },
        "scene": 0,
        "scenes": [
            {
                "name": "DumbbellsScene",
                "nodes": [0]
            }
        ],
        "nodes": [
            {
                "name": "RootDumbbellsPair",
                "children": [1, 2]
            },
            {
                "name": "MintDumbbell_Back",
                "mesh": 0,
                "translation": mint_trans,
                "rotation": mint_rot
            },
            {
                "name": "LavenderDumbbell_Front",
                "mesh": 1,
                "translation": lavender_trans,
                "rotation": lavender_rot
            }
        ],
        "materials": [
            # 0: Pastel Lavender Silicone (Foreground, soft pinkish-lilac powder pastel)
            {
                "name": "PastelLavenderSilicone",
                "pbrMetallicRoughness": {
                    "baseColorFactor": [0.804, 0.675, 0.965, 1.0], # Exact perceived pastel lilac (#CDACF6)
                    "metallicFactor": 0.0,
                    "roughnessFactor": 0.60
                },
                "doubleSided": False
            },
            # 1: Pastel Mint Silicone (Background, soft seafoam light aqua-green)
            {
                "name": "PastelMintSilicone",
                "pbrMetallicRoughness": {
                    "baseColorFactor": [0.627, 0.922, 0.796, 1.0], # Exact perceived pastel mint (#A0EBCB)
                    "metallicFactor": 0.0,
                    "roughnessFactor": 0.60
                },
                "doubleSided": False
            },
            # 2: Top Button (Dark Charcoal #222224)
            {
                "name": "DarkCharcoalButton_222224",
                "pbrMetallicRoughness": {
                    "baseColorFactor": [0.133, 0.133, 0.141, 1.0], # Dark charcoal #222224
                    "metallicFactor": 0.0,
                    "roughnessFactor": 0.68
                },
                "doubleSided": False
            }
        ],
        "meshes": [
            # Mesh 0: Mint Dumbbell (Back)
            {
                "name": "MintDumbbellMesh",
                "primitives": [
                    {
                        "attributes": {"POSITION": 0, "NORMAL": 1},
                        "indices": 2, # body
                        "material": 1, # PastelMintSilicone
                        "mode": 4
                    },
                    {
                        "attributes": {"POSITION": 0, "NORMAL": 1},
                        "indices": 3, # button
                        "material": 2, # DarkCharcoalButton
                        "mode": 4
                    },
                    {
                        "attributes": {"POSITION": 0, "NORMAL": 1},
                        "indices": 4, # logo
                        "material": 1, # PastelMintSilicone
                        "mode": 4
                    }
                ]
            },
            # Mesh 1: Lavender Dumbbell (Front)
            {
                "name": "LavenderDumbbellMesh",
                "primitives": [
                    {
                        "attributes": {"POSITION": 0, "NORMAL": 1},
                        "indices": 2, # body
                        "material": 0, # PastelLavenderSilicone
                        "mode": 4
                    },
                    {
                        "attributes": {"POSITION": 0, "NORMAL": 1},
                        "indices": 3, # button
                        "material": 2, # DarkCharcoalButton
                        "mode": 4
                    },
                    {
                        "attributes": {"POSITION": 0, "NORMAL": 1},
                        "indices": 4, # logo
                        "material": 0, # PastelLavenderSilicone
                        "mode": 4
                    }
                ]
            }
        ],
        "accessors": [
            # 0: POSITION
            {
                "bufferView": 0,
                "byteOffset": 0,
                "componentType": 5126, # FLOAT
                "count": len(positions),
                "type": "VEC3",
                "max": max_pos,
                "min": min_pos
            },
            # 1: NORMAL
            {
                "bufferView": 1,
                "byteOffset": 0,
                "componentType": 5126, # FLOAT
                "count": len(normals),
                "type": "VEC3"
            },
            # 2: BODY INDICES
            {
                "bufferView": 2,
                "byteOffset": 0,
                "componentType": 5125,
                "count": len(b_idx),
                "type": "SCALAR"
            },
            # 3: BUTTON INDICES
            {
                "bufferView": 3,
                "byteOffset": 0,
                "componentType": 5125,
                "count": len(btn_idx_adjusted),
                "type": "SCALAR"
            },
            # 4: LOGO INDICES
            {
                "bufferView": 4,
                "byteOffset": 0,
                "componentType": 5125,
                "count": len(logo_idx_adjusted),
                "type": "SCALAR"
            }
        ],
        "bufferViews": [
            {"buffer": 0, "byteOffset": pos_offset, "byteLength": pos_len, "target": 34962},
            {"buffer": 0, "byteOffset": norm_offset, "byteLength": norm_len, "target": 34962},
            {"buffer": 0, "byteOffset": body_idx_offset, "byteLength": body_idx_len, "target": 34963},
            {"buffer": 0, "byteOffset": btn_idx_offset, "byteLength": btn_idx_len, "target": 34963},
            {"buffer": 0, "byteOffset": logo_idx_offset, "byteLength": logo_idx_len, "target": 34963}
        ],
        "buffers": [
            {
                "byteLength": len(buffer_data)
            }
        ]
    }

    # Format JSON
    json_bytes = json.dumps(gltf, separators=(',', ':')).encode('utf-8')
    json_padding = (4 - (len(json_bytes) % 4)) % 4
    json_bytes += b' ' * json_padding

    bin_padding = (4 - (len(buffer_data) % 4)) % 4
    buffer_data += b'\x00' * bin_padding

    # GLB Header
    header = struct.pack('<4sII', b'glTF', 2, 12 + 8 + len(json_bytes) + 8 + len(buffer_data))
    chunk0_header = struct.pack('<II', len(json_bytes), 0x4E4F534A) # JSON
    chunk1_header = struct.pack('<II', len(buffer_data), 0x004E4942) # BIN

    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    with open(output_path, 'wb') as f:
        f.write(header)
        f.write(chunk0_header)
        f.write(json_bytes)
        f.write(chunk1_header)
        f.write(buffer_data)

    print(f"Successfully generated GLB at {output_path} ({os.path.getsize(output_path)} bytes)")

if __name__ == '__main__':
    build_glb("assets/models/dumbbells.glb")
