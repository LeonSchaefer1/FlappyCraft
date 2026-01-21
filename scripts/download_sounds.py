#!/usr/bin/env python3
"""
Download sound effects from Freesound API for FlappyCraft game.
Searches for short sounds (under 2 seconds) and downloads preview MP3s.
"""

import os
import requests
import sys

# Freesound API configuration
API_KEY = "KL2iKcW68nWnDx7MLwRRboLWMnEwW0nygJ1MSRVG"
BASE_URL = "https://freesound.org/apiv2"

# Output directory
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_DIR = os.path.dirname(SCRIPT_DIR)
OUTPUT_DIR = os.path.join(PROJECT_DIR, "assets", "sounds")

# Sound searches configuration
SOUNDS_TO_DOWNLOAD = [
    {
        "query": "wing flap bird",
        "filename": "flap.mp3",
        "description": "Wing flap sound for jumping"
    },
    {
        "query": "coin collect ding",
        "filename": "point.mp3",
        "description": "Point scoring sound"
    },
    {
        "query": "explosion crash impact",
        "filename": "gameover.mp3",
        "description": "Game over collision sound"
    }
]


def search_sounds(query: str, max_duration: float = 2.0) -> dict | None:
    """
    Search Freesound for sounds matching the query.
    Returns the first sound under max_duration seconds.
    """
    params = {
        "query": query,
        "token": API_KEY,
        "fields": "id,name,duration,previews",
        "filter": f"duration:[0 TO {max_duration}]",
        "sort": "rating_desc",
        "page_size": 10
    }
    
    try:
        response = requests.get(f"{BASE_URL}/search/text/", params=params)
        response.raise_for_status()
        data = response.json()
        
        if data.get("results"):
            # Return the first suitable result
            for result in data["results"]:
                if result.get("previews"):
                    return result
        
        print(f"  No suitable sounds found for: {query}")
        return None
        
    except requests.exceptions.RequestException as e:
        print(f"  Error searching for '{query}': {e}")
        return None


def download_sound(sound: dict, output_path: str) -> bool:
    """
    Download the preview MP3 of a sound.
    """
    previews = sound.get("previews", {})
    
    # Prefer high-quality preview, fall back to low-quality
    preview_url = previews.get("preview-hq-mp3") or previews.get("preview-lq-mp3")
    
    if not preview_url:
        print(f"  No preview URL available for sound: {sound.get('name')}")
        return False
    
    try:
        response = requests.get(preview_url)
        response.raise_for_status()
        
        with open(output_path, "wb") as f:
            f.write(response.content)
        
        return True
        
    except requests.exceptions.RequestException as e:
        print(f"  Error downloading sound: {e}")
        return False


def main():
    print("=" * 50)
    print("FlappyCraft Sound Downloader")
    print("=" * 50)
    print(f"\nOutput directory: {OUTPUT_DIR}")
    
    # Ensure output directory exists
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    
    success_count = 0
    
    for sound_config in SOUNDS_TO_DOWNLOAD:
        query = sound_config["query"]
        filename = sound_config["filename"]
        description = sound_config["description"]
        output_path = os.path.join(OUTPUT_DIR, filename)
        
        print(f"\n[{filename}] {description}")
        print(f"  Searching for: '{query}'")
        
        # Search for sounds
        sound = search_sounds(query)
        
        if sound:
            print(f"  Found: '{sound.get('name')}' ({sound.get('duration', 0):.2f}s)")
            
            # Download the sound
            if download_sound(sound, output_path):
                print(f"  Downloaded to: {output_path}")
                success_count += 1
            else:
                print(f"  Failed to download!")
        else:
            print(f"  Skipping - no suitable sound found")
    
    print("\n" + "=" * 50)
    print(f"Downloaded {success_count}/{len(SOUNDS_TO_DOWNLOAD)} sounds")
    print("=" * 50)
    
    return 0 if success_count == len(SOUNDS_TO_DOWNLOAD) else 1


if __name__ == "__main__":
    sys.exit(main())
