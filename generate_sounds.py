import base64
import os
import subprocess

# A very short valid MP3 file (silent)
b64_mp3 = "SUQzBAAAAAAAI1RTU0UAAAAPAAADTGF2ZjU5LjI3LjEwMAAAAAAAAAAAAAAA//OEAAAAAAAAAAAAAAAAAAAAAAAASW5mbwAAAA8AAAAEAAABIwBRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX//////////////////////////////////////////////////////////////////wAAAExhdmMzMTAwAAAAAAAAAAAAAAAAJAAAAAAAAAAAASMAAAAAAAAAAAAAAAAAAACgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKC/84QAwAAAAAABwAAAAAA////8="
mp3_data = base64.b64decode(b64_mp3)

names = ["default", "gentle_bell", "soft_piano", "birds", "motivational_chime", 
         "deep_gong", "water_drop", "soft_pop", "wind_chime", "vibrate_only"]

os.makedirs("assets/sounds", exist_ok=True)

for name in names:
    # write mp3
    with open(f"assets/sounds/{name}.mp3", "wb") as f:
        f.write(mp3_data)
    # create aiff using say
    subprocess.run(["say", name, "-o", f"assets/sounds/{name}.aiff"])
