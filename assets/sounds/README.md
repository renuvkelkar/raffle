# Drum Roll Sound

To add a drum roll sound to your raffle app:

1. **Download a drum roll sound file:**
   - Visit a free sound effect website like:
     - https://freesound.org (search for "drum roll")
     - https://mixkit.co/free-sound-effects/drum/
     - https://www.zapsplat.com (requires free account)
   
2. **Save the file:**
   - Download the sound file (MP3 or WAV format)
   - Rename it to `drumroll.mp3`
   - Place it in this directory: `assets/sounds/drumroll.mp3`

3. **Update pubspec.yaml:**
   ```yaml
   flutter:
     assets:
       - sounds/drumroll.mp3
   ```

4. **Run:**
   ```bash
   flutter pub get
   ```

The app will automatically use this file when you spin the wheel!


