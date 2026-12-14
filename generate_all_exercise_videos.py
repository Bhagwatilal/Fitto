import urllib.request
import math
from PIL import Image
import numpy as np
import imageio_ffmpeg
import os

base = 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/'

os.makedirs('assets/videos', exist_ok=True)

# Standard exercises with 2-frame rep cycle (start -> peak -> return to start)
standard_exercises = [
    ('Bodyweight_Squat', 'squats', 30, 2.6),
    ('Pushups', 'pushups', 30, 2.6),
    ('Bent_Over_Two-Dumbbell_Row', 'rows', 30, 2.6),
    ('Dumbbell_Shoulder_Press', 'shoulder_press', 30, 2.6),
    ('Plank', 'plank', 30, 3.0),
    ('Bodyweight_Walking_Lunge', 'lunges', 30, 2.8),
    ('Rope_Jumping', 'jump_rope', 30, 1.4), # faster cadence for jump rope
    ('Mountain_Climbers', 'mountain_climbers', 30, 1.4), # fast cycling for climbers
    ('Cross-Body_Crunch', 'crunches', 30, 2.6),
    ('Superman', 'cobra_stretch', 30, 3.0),
    ('Plyo_Push-up', 'explosive_pushups', 30, 2.4),
]

def generate_standard_video(ex_id, out_name, fps=30, rep_duration=2.6):
    url0 = f'{base}{ex_id}/0.jpg'
    url1 = f'{base}{ex_id}/1.jpg'
    
    tmp0 = f'temp_{out_name}_0.jpg'
    tmp1 = f'temp_{out_name}_1.jpg'
    
    urllib.request.urlretrieve(url0, tmp0)
    urllib.request.urlretrieve(url1, tmp1)
    
    img0 = Image.open(tmp0).convert('RGB')
    img1 = Image.open(tmp1).convert('RGB')
    
    target_w = 720
    target_h = int(img0.height * (target_w / img0.width))
    target_w = target_w if target_w % 2 == 0 else target_w - 1
    target_h = target_h if target_h % 2 == 0 else target_h - 1
    
    im0 = img0.resize((target_w, target_h), Image.Resampling.LANCZOS)
    im1 = img1.resize((target_w, target_h), Image.Resampling.LANCZOS)
    
    arr0 = np.array(im0, dtype=np.float32)
    arr1 = np.array(im1, dtype=np.float32)
    
    total_frames = int(fps * rep_duration)
    frames_np = []
    
    for i in range(total_frames):
        phase = (i / total_frames) * 2 * math.pi
        alpha = 0.5 * (1.0 - math.cos(phase))
        
        blended = (1.0 - alpha) * arr0 + alpha * arr1
        frame_uint8 = np.clip(blended, 0, 255).astype(np.uint8)
        frames_np.append(frame_uint8)
            
    mp4_path = f'assets/videos/{out_name}.mp4'
    writer = imageio_ffmpeg.write_frames(
        mp4_path, 
        (target_w, target_h), 
        fps=fps, 
        codec='libx264', 
        pix_fmt_in='rgb24',
        output_params=['-pix_fmt', 'yuv420p', '-crf', '20']
    )
    writer.send(None)
    for f in frames_np:
        writer.send(f.tobytes())
    writer.close()
    
    for p in [tmp0, tmp1]:
        if os.path.exists(p):
            os.remove(p)
            
    print(f'Successfully generated {mp4_path} ({target_w}x{target_h}, {len(frames_np)} frames)')

def generate_burpees_video():
    urls = [
        f'{base}Freehand_Jump_Squat/0.jpg',
        f'{base}Pushups/0.jpg',
        f'{base}Pushups/1.jpg',
        f'{base}Pushups/0.jpg',
        f'{base}Freehand_Jump_Squat/1.jpg',
        f'{base}Freehand_Jump_Squat/0.jpg',
    ]

    imgs = []
    for i, u in enumerate(urls):
        p = f'tmp_burpee_{i}.jpg'
        urllib.request.urlretrieve(u, p)
        im = Image.open(p).convert('RGB').resize((720, 480), Image.Resampling.LANCZOS)
        imgs.append(np.array(im, dtype=np.float32))
        if os.path.exists(p):
            os.remove(p)

    fps = 30
    frames_per_step = 18
    frames_np = []

    for step in range(len(imgs) - 1):
        a0 = imgs[step]
        a1 = imgs[step + 1]
        for f in range(frames_per_step):
            phase = (f / frames_per_step) * math.pi
            alpha = 0.5 * (1.0 - math.cos(phase))
            blended = (1.0 - alpha) * a0 + alpha * a1
            frames_np.append(np.clip(blended, 0, 255).astype(np.uint8))

    mp4_path = 'assets/videos/burpees.mp4'
    writer = imageio_ffmpeg.write_frames(
        mp4_path, 
        (720, 480), 
        fps=fps, 
        codec='libx264', 
        pix_fmt_in='rgb24', 
        output_params=['-pix_fmt', 'yuv420p', '-crf', '20']
    )
    writer.send(None)
    for f in frames_np:
        writer.send(f.tobytes())
    writer.close()
    print(f'Successfully generated {mp4_path} (720x480, {len(frames_np)} frames)')

if __name__ == '__main__':
    for ex_id, out_name, fps, dur in standard_exercises:
        print(f'Processing {ex_id} -> {out_name}...')
        generate_standard_video(ex_id, out_name, fps=fps, rep_duration=dur)
    
    print('Generating multi-phase burpees...')
    generate_burpees_video()
    
    print('ALL EXERCISE VIDEOS GENERATED SUCCESSFULLY!')
