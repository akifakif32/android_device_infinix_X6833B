#!/system/bin/sh
# audio_fix.sh

# Only the last cut is kept
CUT_LOG=/data/media/0/audio_fix.txt
umask 002

sleep 120
logcat -c
LAST_HIT=0
LAST_PID=0

log -p i -t AudioFix "Audio Fixer (System_Ext) Started."

while true; do
    NOW=$(date +%s)
    HIT=$(logcat -d -t 500 | grep -m 1 -F "AudioALSAPlaybackHandlerNormal: write(), mPcm == NULL")

    if [ -n "$HIT" ]; then
        # The third column is the PID of the audio HAL, it changes with the restart
        set -- $HIT
        if [ $((NOW - LAST_HIT)) -gt 300 ] && [ "$3" != "$LAST_PID" ]; then
            log -p w -t AudioFix "mPcm == NULL detected triggering restart"

            {
                date
                echo "Open playback channels:"
                grep -E "state|owner" /proc/asound/card0/pcm*p/sub0/status
                echo "Audio HAL log:"
                logcat -d --pid=$3
            } > $CUT_LOG

            setprop sys.audio_fix.trigger 1

            LAST_HIT=$NOW
            LAST_PID=$3
            sleep 120
        fi
    fi
    sleep 30
done
