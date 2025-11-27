from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import yt_dlp
import uvicorn

app = FastAPI()

# Allow CORS for Flutter Web
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class VideoRequest(BaseModel):
    url: str

@app.get("/")
def read_root():
    return {"status": "Velox Backend Running"}

@app.get("/info")
def get_video_info(url: str):
    try:
        ydl_opts = {
            'quiet': True,
            'no_warnings': True,
            'skip_download': True,
        }
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(url, download=False)
            
            # Extract relevant data
            return {
                "title": info.get('title'),
                "channel": info.get('uploader'),
                "duration": _format_duration(info.get('duration')),
                "thumbnail": info.get('thumbnail'),
                "formats": _extract_formats(info),
            }
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))

@app.get("/download")
def get_download_link(url: str, format_id: str = None):
    try:
        ydl_opts = {
            'quiet': True,
            'no_warnings': True,
            'format': format_id if format_id else 'best',
            'get_url': True,
        }
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(url, download=False)
            return {"url": info.get('url')}
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))

def _format_duration(seconds):
    if not seconds:
        return "00:00"
    m, s = divmod(seconds, 60)
    h, m = divmod(m, 60)
    if h > 0:
        return f"{h}:{m:02d}:{s:02d}"
    return f"{m}:{s:02d}"

def _extract_formats(info):
    formats = []
    for f in info.get('formats', []):
        # Filter for mp4 video and m4a/mp3 audio for simplicity
        if f.get('ext') == 'mp4' and f.get('vcodec') != 'none':
            formats.append({
                "id": f.get('format_id'),
                "type": "video",
                "quality": f.get('resolution') or f.get('height'),
                "ext": "mp4"
            })
        elif f.get('acodec') != 'none' and f.get('vcodec') == 'none':
             formats.append({
                "id": f.get('format_id'),
                "type": "audio",
                "quality": f"{int(f.get('abr', 0))}kbps",
                "ext": f.get('ext')
            })
    return formats

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
