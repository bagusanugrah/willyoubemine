'use client';

import React, { useState, useRef, useEffect, useImperativeHandle, forwardRef } from 'react';
import { Volume2, VolumeX, Music } from 'lucide-react';

export interface AudioPlayerRef {
  playWithSound: () => void;
  toggleMute: () => void;
}

interface AudioPlayerProps {
  url?: string;
  isReady?: boolean;
}

const AudioPlayer = forwardRef<AudioPlayerRef, AudioPlayerProps>(
  ({ url, isReady = true }, ref) => {
    const [isMuted, setIsMuted] = useState(false);
    const [isPlaying, setIsPlaying] = useState(false);
    const audioRef = useRef<HTMLAudioElement | null>(null);
    const userManuallyMutedRef = useRef<boolean>(false);

    const audioSrc = url || '/music.mp3';

    // Memutar audio dengan suara penuh (dipicu langsung oleh klik 'Buka Surat')
    const playWithSound = () => {
      const audio = audioRef.current;
      if (!audio) return;

      audio.muted = false;
      setIsMuted(false);
      userManuallyMutedRef.current = false;

      const promise = audio.play();
      if (promise !== undefined) {
        promise
          .then(() => setIsPlaying(true))
          .catch((err) => console.log('Audio playback prevented:', err));
      }
    };

    // Toggle Mute / Unmute (bukan dipause, musik tetap berputar di latar belakang)
    const toggleMute = () => {
      const audio = audioRef.current;
      if (!audio) return;

      const nextMuted = !isMuted;
      userManuallyMutedRef.current = nextMuted;
      audio.muted = nextMuted;
      setIsMuted(nextMuted);

      // Pastikan audio tetap berjalan
      if (audio.paused) {
        audio
          .play()
          .then(() => setIsPlaying(true))
          .catch(() => {});
      }
    };

    useImperativeHandle(ref, () => ({
      playWithSound,
      toggleMute,
    }));

    useEffect(() => {
      const audio = audioRef.current;
      if (!audio || !isReady) return;

      // Coba autoplay jika browser mengizinkan
      if (!userManuallyMutedRef.current) {
        audio.muted = false;
      }
      const playPromise = audio.play();
      if (playPromise !== undefined) {
        playPromise
          .then(() => {
            setIsPlaying(true);
            if (!userManuallyMutedRef.current) {
              setIsMuted(false);
            }
          })
          .catch(() => {
            // Jika diblokir kebijakan browser tanpa interaksi,
            // playWithSound() akan dipanggil otomatis saat tombol 'Buka Surat' ditekan!
          });
      }
    }, [isReady, audioSrc]);

    return (
      <div className="fixed top-4 right-4 z-50">
        <audio ref={audioRef} src={audioSrc} loop preload="auto" />
        <button
          onClick={toggleMute}
          type="button"
          aria-label={isMuted ? 'Bunyikan musik' : 'Bisukan musik (Mute)'}
          title={isMuted ? 'Bunyikan musik' : 'Bisukan musik (Mute)'}
          className={`flex items-center gap-2 px-3 py-2 rounded-full glass-card text-xs md:text-sm font-medium transition-all duration-300 shadow-md hover:scale-105 active:scale-95 cursor-pointer ${
            !isMuted
              ? 'text-rose-600 border-rose-300 bg-rose-50/90 hover:bg-rose-100/90'
              : 'text-rose-400 border-rose-200 bg-white/80 hover:bg-white'
          }`}
        >
          <Music
            className={`w-3.5 h-3.5 md:w-4 md:h-4 transition-transform ${
              !isMuted && isPlaying ? 'animate-bounce text-rose-500' : 'text-rose-400'
            }`}
          />
          <span className="hidden sm:inline">
            {!isMuted ? 'Musik Menyala' : 'Musik Dibisukan'}
          </span>
          {!isMuted ? (
            <Volume2 className="w-4 h-4 text-rose-600 animate-pulse" />
          ) : (
            <VolumeX className="w-4 h-4 text-rose-400" />
          )}
        </button>
      </div>
    );
  }
);

AudioPlayer.displayName = 'AudioPlayer';

export default AudioPlayer;
