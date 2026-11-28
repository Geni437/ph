import { mkdirSync } from 'node:fs';
import { join } from 'node:path';

function required(name: string): string {
  const value = process.env[name];
  if (!value) throw new Error(`Missing required env var: ${name}`);
  return value;
}

export const config = {
  port: Number(process.env.PORT ?? 3000),
  databaseUrl: required('DATABASE_URL'),
  mediaStorageDir: process.env.MEDIA_STORAGE_DIR ?? join(process.cwd(), 'data', 'media'),
};

// tus (resumable uploads) and the final media store both live under the same
// root, in separate subfolders — tus owns `uploads/` for in-progress files,
// finished uploads get moved into `files/` once a media_items row exists.
export const uploadsDir = join(config.mediaStorageDir, 'uploads');
export const filesDir = join(config.mediaStorageDir, 'files');

mkdirSync(uploadsDir, { recursive: true });
mkdirSync(filesDir, { recursive: true });
