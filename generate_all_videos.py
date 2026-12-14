import urllib.request
import math
from PIL import Image
import numpy as np
import imageio_ffmpeg
import os

base = 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/'

exercises = [
    ('Pushups', 'pushups'),
    ('Dumbbell_Shoulder_Press', 'shoulder_press'),
    ('Plank', 'plank'),
    ('Bodyweight_Walking_Lunge', 'lunges'),
    ('Bent_Over_Two-Dumbbell_Row', 'rows'),
]

os.makedirs('assets/videos', exist_ok=True)
os.makedirs('assets/animations', exist_ok=True)

def generate_video_and_gif(ex_id, out_name, fps=30, rep_duration=3.0):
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
    frames_pil = []
    
    for i in range(total_frames):
        phase = (i / total_frames) * 2 * math.pi
        alpha = 0.5 * (1.0 - math.cos(phase))
        
        blended = (1.0 - alpha) * arr0 + alpha * arr1
        frame_uint8 = np.clip(blended, 0, 255).astype(np.uint8)
        frames_np.append(frame_uint8)
        
        # sample gif frames at 15 fps
        if i % 2 == 0:
            frames_pil.append(Image.fromarray(frame_uint8))
            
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
    
    gif_path = f'assets/animations/{out_name}_anim.gif'
    frames_pil[0].save(
        gif_path,
        save_all=True,
        append_images=frames_pil[1:],
        duration=int(1000 / (fps / 2)),
        loop=0,
        optimize=True
    )
    print(f'Successfully generated {mp4_path} and {gif_path}')
    
    for p in [tmp0, tmp1]:
        if os.path.exists(p):
            os.remove(p)

for ex_id, out_name in exercises:
    print(f'Processing {ex_id} -> {out_name}...')
    generate_video_and_gif(ex_id, out_name)

print('All exercise videos and animations created successfully!')
