#!/usr/bin/env python3
"""
Generate FlappyCraft App Icons for iOS
Creates a Dark Fantasy dragon icon in all required sizes
"""

from PIL import Image, ImageDraw, ImageFilter
import os

# iOS icon sizes needed
IOS_ICON_SIZES = [
    (20, 1), (20, 2), (20, 3),
    (29, 1), (29, 2), (29, 3),
    (40, 1), (40, 2), (40, 3),
    (60, 2), (60, 3),
    (76, 1), (76, 2),
    (83.5, 2),
    (1024, 1),
]

def create_dragon_icon(size):
    """Create a dark fantasy dragon icon at the specified size"""
    img = Image.new('RGBA', (size, size), (0, 0, 0, 255))
    draw = ImageDraw.Draw(img)
    
    # Background gradient (dark to dark red)
    for y in range(size):
        ratio = y / size
        r = int(15 + 25 * ratio)
        g = int(5 + 10 * ratio)
        b = int(8 + 8 * ratio)
        draw.line([(0, y), (size, y)], fill=(r, g, b, 255))
    
    cx, cy = size // 2, int(size * 0.55)
    scale = size / 100
    
    # Lava glow at bottom
    lava_y = int(size * 0.85)
    for i in range(8):
        alpha = 60 - i * 7
        draw.rectangle([0, lava_y + i * int(2 * scale), size, size], 
                      fill=(255, 80, 0, max(alpha, 5)))
    
    # Volcanic glow behind dragon
    for i in range(4):
        glow_r = int((40 - i * 8) * scale)
        glow_alpha = 30 - i * 6
        draw.ellipse([
            cx - glow_r, cy - glow_r,
            cx + glow_r, cy + glow_r
        ], fill=(255, 60, 0, max(glow_alpha, 5)))
    
    # Dragon colors
    body_color = (139, 0, 0, 255)
    dark_color = (74, 0, 0, 255)
    outline = (30, 0, 0, 255)
    
    # Tail
    tail_pts = [
        (cx - int(30 * scale), cy),
        (cx - int(50 * scale), cy - int(8 * scale)),
        (cx - int(55 * scale), cy - int(3 * scale)),
        (cx - int(50 * scale), cy + int(5 * scale)),
        (cx - int(30 * scale), cy + int(5 * scale)),
    ]
    draw.polygon(tail_pts, fill=body_color, outline=outline)
    
    # Wing (behind body)
    wing_pts = [
        (cx - int(5 * scale), cy - int(15 * scale)),
        (cx - int(30 * scale), cy - int(45 * scale)),
        (cx - int(18 * scale), cy - int(30 * scale)),
        (cx - int(25 * scale), cy - int(50 * scale)),
        (cx - int(5 * scale), cy - int(35 * scale)),
        (cx + int(8 * scale), cy - int(48 * scale)),
        (cx + int(15 * scale), cy - int(20 * scale)),
    ]
    draw.polygon(wing_pts, fill=(100, 0, 0, 255), outline=outline)
    
    # Body
    body_w = int(32 * scale)
    body_h = int(22 * scale)
    draw.ellipse([cx - body_w, cy - body_h, cx + body_w, cy + body_h], 
                fill=body_color, outline=outline)
    
    # Belly scales hint
    for i in range(3):
        belly_y = cy + int((5 + i * 5) * scale)
        draw.arc([cx - int(15 * scale), belly_y - int(3 * scale),
                  cx + int(15 * scale), belly_y + int(3 * scale)],
                 0, 180, fill=(100, 0, 0, 255), width=max(int(scale), 1))
    
    # Legs
    # Back leg
    draw.polygon([
        (cx - int(12 * scale), cy + int(18 * scale)),
        (cx - int(16 * scale), cy + int(35 * scale)),
        (cx - int(8 * scale), cy + int(35 * scale)),
        (cx - int(6 * scale), cy + int(18 * scale)),
    ], fill=body_color, outline=outline)
    
    # Front leg
    draw.polygon([
        (cx + int(10 * scale), cy + int(16 * scale)),
        (cx + int(14 * scale), cy + int(32 * scale)),
        (cx + int(20 * scale), cy + int(32 * scale)),
        (cx + int(16 * scale), cy + int(16 * scale)),
    ], fill=body_color, outline=outline)
    
    # Neck
    neck_pts = [
        (cx + int(22 * scale), cy - int(8 * scale)),
        (cx + int(35 * scale), cy - int(25 * scale)),
        (cx + int(28 * scale), cy - int(28 * scale)),
        (cx + int(18 * scale), cy - int(12 * scale)),
    ]
    draw.polygon(neck_pts, fill=body_color, outline=outline)
    
    # Head
    head_cx = cx + int(35 * scale)
    head_cy = cy - int(30 * scale)
    head_w = int(14 * scale)
    head_h = int(10 * scale)
    draw.ellipse([head_cx - head_w, head_cy - head_h, 
                  head_cx + head_w, head_cy + head_h], 
                fill=body_color, outline=outline)
    
    # Snout
    snout_pts = [
        (head_cx + int(10 * scale), head_cy - int(2 * scale)),
        (head_cx + int(22 * scale), head_cy - int(5 * scale)),
        (head_cx + int(22 * scale), head_cy + int(3 * scale)),
        (head_cx + int(12 * scale), head_cy + int(4 * scale)),
    ]
    draw.polygon(snout_pts, fill=body_color, outline=outline)
    
    # Horns
    horn1_pts = [
        (head_cx - int(6 * scale), head_cy - int(8 * scale)),
        (head_cx - int(12 * scale), head_cy - int(25 * scale)),
        (head_cx - int(2 * scale), head_cy - int(10 * scale)),
    ]
    draw.polygon(horn1_pts, fill=dark_color, outline=outline)
    
    horn2_pts = [
        (head_cx + int(2 * scale), head_cy - int(9 * scale)),
        (head_cx, head_cy - int(28 * scale)),
        (head_cx + int(8 * scale), head_cy - int(11 * scale)),
    ]
    draw.polygon(horn2_pts, fill=dark_color, outline=outline)
    
    # Spikes on back
    for i in range(4):
        spike_x = cx - int(8 * scale) + i * int(10 * scale)
        spike_pts = [
            (spike_x - int(3 * scale), cy - int(18 * scale)),
            (spike_x, cy - int(32 * scale) - i * int(2 * scale)),
            (spike_x + int(3 * scale), cy - int(18 * scale)),
        ]
        draw.polygon(spike_pts, fill=dark_color, outline=outline)
    
    # Eye glow (subtle)
    eye_cx = head_cx + int(5 * scale)
    eye_cy = head_cy - int(1 * scale)
    eye_size = max(int(5 * scale), 3)
    
    # Outer glow
    draw.ellipse([eye_cx - eye_size - 2, eye_cy - eye_size - 2,
                  eye_cx + eye_size + 2, eye_cy + eye_size + 2],
                fill=(255, 100, 0, 100))
    
    # Eye socket (dark)
    draw.ellipse([eye_cx - eye_size, eye_cy - eye_size,
                  eye_cx + eye_size, eye_cy + eye_size],
                fill=(20, 0, 0, 255))
    
    # Iris
    iris_size = max(int(3 * scale), 2)
    draw.ellipse([eye_cx - iris_size, eye_cy - iris_size,
                  eye_cx + iris_size, eye_cy + iris_size],
                fill=(255, 102, 0, 255))
    
    # Pupil slit
    pupil_w = max(int(1 * scale), 1)
    pupil_h = max(int(2.5 * scale), 2)
    draw.ellipse([eye_cx - pupil_w, eye_cy - pupil_h,
                  eye_cx + pupil_w, eye_cy + pupil_h],
                fill=(20, 0, 0, 255))
    
    # Eye highlight
    hl_size = max(int(1.5 * scale), 1)
    draw.ellipse([eye_cx + int(1 * scale) - hl_size, eye_cy - int(1 * scale) - hl_size,
                  eye_cx + int(1 * scale) + hl_size, eye_cy - int(1 * scale) + hl_size],
                fill=(255, 255, 100, 255))
    
    # Nostril glow
    nostril_x = head_cx + int(19 * scale)
    nostril_y = head_cy - int(3 * scale)
    nostril_size = max(int(2.5 * scale), 2)
    draw.ellipse([nostril_x - nostril_size - 1, nostril_y - nostril_size - 1,
                  nostril_x + nostril_size + 1, nostril_y + nostril_size + 1],
                fill=(255, 80, 0, 150))
    draw.ellipse([nostril_x - nostril_size, nostril_y - nostril_size,
                  nostril_x + nostril_size, nostril_y + nostril_size],
                fill=(255, 50, 0, 255))
    
    # Small fire breath hint
    if scale > 3:
        fire_pts = [
            (head_cx + int(22 * scale), head_cy - int(2 * scale)),
            (head_cx + int(30 * scale), head_cy - int(8 * scale)),
            (head_cx + int(28 * scale), head_cy - int(3 * scale)),
            (head_cx + int(35 * scale), head_cy - int(5 * scale)),
            (head_cx + int(30 * scale), head_cy),
            (head_cx + int(32 * scale), head_cy + int(3 * scale)),
            (head_cx + int(25 * scale), head_cy + int(2 * scale)),
        ]
        draw.polygon(fire_pts, fill=(255, 120, 0, 180))
    
    return img


def main():
    output_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), 
                              'ios', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset')
    
    if not os.path.exists(output_dir):
        os.makedirs(output_dir)
    
    print(f"Generating icons in: {output_dir}")
    
    for base_size, scale in IOS_ICON_SIZES:
        actual_size = int(base_size * scale)
        
        if base_size == 1024:
            filename = "Icon-App-1024x1024@1x.png"
        elif base_size == 83.5:
            filename = f"Icon-App-83.5x83.5@{scale}x.png"
        else:
            filename = f"Icon-App-{int(base_size)}x{int(base_size)}@{scale}x.png"
        
        filepath = os.path.join(output_dir, filename)
        print(f"  Creating {filename} ({actual_size}x{actual_size})")
        
        icon = create_dragon_icon(actual_size)
        icon.save(filepath, 'PNG')
    
    # Generate Contents.json
    import json
    contents = {
        "images": [],
        "info": {"author": "xcode", "version": 1}
    }
    
    # iPhone icons
    for size in ["20x20", "29x29", "40x40", "60x60"]:
        scales = ["2x", "3x"] if size == "60x60" else ["1x", "2x", "3x"] if size != "60x60" else ["2x", "3x"]
        if size in ["20x20", "29x29", "40x40"]:
            scales = ["2x", "3x"]
        for sc in scales:
            contents["images"].append({
                "filename": f"Icon-App-{size}@{sc}.png",
                "idiom": "iphone", "scale": sc, "size": size
            })
    
    # iPad icons
    for size, scales in [("20x20", ["1x", "2x"]), ("29x29", ["1x", "2x"]), 
                         ("40x40", ["1x", "2x"]), ("76x76", ["1x", "2x"]), 
                         ("83.5x83.5", ["2x"])]:
        for sc in scales:
            contents["images"].append({
                "filename": f"Icon-App-{size}@{sc}.png",
                "idiom": "ipad", "scale": sc, "size": size
            })
    
    # App Store
    contents["images"].append({
        "filename": "Icon-App-1024x1024@1x.png",
        "idiom": "ios-marketing", "scale": "1x", "size": "1024x1024"
    })
    
    with open(os.path.join(output_dir, 'Contents.json'), 'w') as f:
        json.dump(contents, f, indent=2)
    
    print(f"\n✅ Generated {len(IOS_ICON_SIZES)} icons!")


if __name__ == '__main__':
    main()
