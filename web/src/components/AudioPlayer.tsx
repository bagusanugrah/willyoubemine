'use client';

import React, { useState, useRef, useEffect } from 'react';
import { Volume2, VolumeX, Music } from 'lucide-react';

interface AudioPlayerProps {
  url?: string;
  isReady?: boolean;
}

export default function AudioPlayer({ url, isReady = true }: AudioPlayerProps) {
  const [isMuted, setIsMuted] = useState(false);
  const [isPlaying, setIsPlaying] = useState(false);
  const audioRef = useRef<HTMLAudioElement | null>(null);
  const hasInteractedRef = useRef<boolean>(false);
  const userManuallyMutedRef = useRef<boolean>(false);

  const audioSrc = url || '/music.mp3';

  // Toggle Mute / Unmute (bukan dipause, lagu tetap berputar di background)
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

  useEffect(() => {
    const audio = audioRef.current;
    if (!audio || !isReady) return;

    // Putar otomatis segera setelah pesan berhasil dimuat
    const attemptPlay = () => {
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
          .catch((err) => {
            console.log('Autoplay unmuted blocked by browser policy:', err);
            // Jika browser membatasi unmuted autoplay tanpa gesture (misal di beberapa browser mobile),
            // putar sementara secara muted agar timeline lagu tetap berjalan,
            // dan langsung bunyikan (unmute) pada sentuhan pertama di layar!
            audio.muted = true;
            setIsMuted(true);
            audio
              .play()
              .then(() => setIsPlaying(true))
              .catch(() => {});
          });
      }
    };

    attemptPlay();

    // Fallback: Begitu user menyentuh/mengklik layar pertama kali,
    // langsung nyalakan suara jika tadi tertahan oleh browser
    const handleFirstGesture = () => {
      if (hasInteractedRef.current) return;
      hasInteractedRef.current = true;

      if (audioRef.current) {
        if (!userManuallyMutedRef.current) {
          audioRef.current.muted = false;
          setIsMuted(false);
        }
        if (audioRef.current.paused) {
          audioRef.current
            .play()
            .then(() => setIsPlaying(true))
            .catch(() => {});
        }
      }
      cleanup();
    };

    const cleanup = () => {
      const events = ['click', 'touchstart', 'touchend', 'pointerdown', 'scroll', 'keydown'];
      events.forEach((evt) => {
        window.removeEventListener(evt, handleFirstGesture);
      });
    };

    const events = ['click', 'touchstart', 'touchend', 'pointerdown', 'scroll', 'keydown'];
    events.forEach((evt) => {
      window.addEventListener(evt, handleFirstGesture, { passive: true });
    });

    return () => {
      cleanup();
    };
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
