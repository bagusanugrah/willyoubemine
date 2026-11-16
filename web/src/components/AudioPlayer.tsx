'use client';

import React, { useState, useRef, useEffect } from 'react';
import { Volume2, VolumeX, Music } from 'lucide-react';

interface AudioPlayerProps {
  url?: string;
}

export default function AudioPlayer({ url }: AudioPlayerProps) {
  const [isPlaying, setIsPlaying] = useState(false);
  const audioRef = useRef<HTMLAudioElement | null>(null);

  const audioSrc = url || 'https://cdn.pixabay.com/download/audio/2022/05/27/audio_1808fbf07a.mp3?filename=romantic-piano-112199.mp3';

  const togglePlay = () => {
    if (!audioRef.current) return;
    if (isPlaying) {
      audioRef.current.pause();
      setIsPlaying(false);
    } else {
      audioRef.current.play().then(() => {
        setIsPlaying(true);
      }).catch((e) => {
        console.warn('Audio autoplay prevented:', e);
      });
    }
  };

  useEffect(() => {
    // Attempt auto-play when user first touches screen
    const handleFirstInteraction = () => {
      if (audioRef.current && !isPlaying) {
        audioRef.current.play().then(() => {
          setIsPlaying(true);
        }).catch(() => {});
      }
      window.removeEventListener('click', handleFirstInteraction);
      window.removeEventListener('touchstart', handleFirstInteraction);
    };

    window.addEventListener('click', handleFirstInteraction);
    window.addEventListener('touchstart', handleFirstInteraction);

    return () => {
      window.removeEventListener('click', handleFirstInteraction);
      window.removeEventListener('touchstart', handleFirstInteraction);
    };
  }, [isPlaying]);

  return (
    <div className="fixed top-4 right-4 z-50">
      <audio ref={audioRef} src={audioSrc} loop preload="auto" />
      <button
        onClick={togglePlay}
        aria-label={isPlaying ? 'Matikan musik' : 'Putar musik'}
        className={`flex items-center gap-2 px-3 py-2 rounded-full glass-card text-xs md:text-sm font-medium transition-all duration-300 shadow-md hover:scale-105 active:scale-95 ${
          isPlaying ? 'text-rose-600 border-rose-300 bg-rose-50/90' : 'text-rose-400 border-rose-200'
        }`}
      >
        <Music className={`w-3.5 h-3.5 md:w-4 md:h-4 ${isPlaying ? 'animate-bounce text-rose-500' : ''}`} />
        <span className="hidden sm:inline">
          {isPlaying ? 'Putar Lagu Romantis' : 'Musik Mati'}
        </span>
        {isPlaying ? (
          <Volume2 className="w-4 h-4 text-rose-600" />
        ) : (
          <VolumeX className="w-4 h-4 text-rose-400" />
        )}
      </button>
    </div>
  );
}
