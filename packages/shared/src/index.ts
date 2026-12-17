export type VideoQuality = "240p" | "480p" | "720p";
export type VideoAccount = "quality_240_account" | "quality_480_720_account";
export type ContentStatus = "draft" | "published" | "unpublished";
export type UserRole = "owner" | "moderator";
export type DevicePlatform = "web" | "ios_pwa" | "android_phone" | "android_tablet" | "android_tv";

export interface CatalogueItem {
  id: string;
  title: string;
  synopsis: string | null;
  release_year: number | null;
  genres: string[];
  poster_path: string;
  is_featured: boolean;
}

export interface AvailableVideoQuality {
  id: string;
  quality: VideoQuality;
}

export interface WatchProgress {
  progress_seconds: number;
  duration_seconds: number | null;
  last_watched_at: string;
}

export const QUALITY_LABELS: Record<VideoQuality, string> = {
  "240p": "LOW",
  "480p": "SD",
  "720p": "HD",
};

export const MAX_REGISTERED_DEVICES = 10;
export const OFFLINE_VALIDITY_DAYS = 50;
