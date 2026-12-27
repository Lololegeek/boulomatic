// Musiques d'ambiance, composées avec le moteur écrit pour Coupe-Son. Boucles sans blanc au début ni à la fin.
import { renderSong } from '../coupe-son/src/music/renderer.js';
import { writeFileSync, mkdirSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
const out = process.argv[2];
mkdirSync(out, { recursive: true });
const bossa = (x) => ({ meter: 4, form: [['a', 8], ['b', 8]], room: 0.72, ...x });
const drums = [
  { inst: 'kick', vol: 0.5, opt: { tone: 60, len: 0.22 }, pat: { '*': 'x..x..x.x..x....' } },
  { inst: 'rim', vol: 0.4, rev: 0.1, pat: { '*': 'x..x..x...x..x..' } },
  { inst: 'shaker', vol: 0.3, pan: 0.2, pat: { '*': 'xoxoxoxoxoxoxoxo' } }];
const SONGS = {
  hall: bossa({ bpm: 116, root: 53, scale: 'major', chords: { a: [0, 5, 1, 4], b: [3, 4, 2, 5] }, tracks: [...drums,
    { inst: 'upright', vol: 0.8, mode: 'bass', oct: -1, pat: { '*': '0 - - 4 - - 0 - 0 - - 4 - - 2 -' } },
    { inst: 'nylon', vol: 0.4, mode: 'chord', voicing: [0, 2, 4, 6], gate: 0.5, pat: { '*': 'x . . x . . x . . x . . x . . .' } },
    { inst: 'flute', vol: 0.4, mode: 'mel', oct: 1, rev: 0.3, pat: { a: '4 - . 5 - . 4 . 2 - . . 1 . 2 .|4 - . 6 - . 7 - - . 4 . . . . .', b: '7 - . 6 - . 5 . 4 - - . . . 5 .|6 - . 5 - . 4 . 2 . 4 . . . . .' } }] }),
  boulot: bossa({ bpm: 126, root: 55, scale: 'major', chords: { a: [0, 3, 4, 0], b: [5, 3, 1, 4] }, tracks: [
    { inst: 'kick', vol: 0.6, opt: { len: 0.2 }, pat: { '*': 'x.......x.......' } }, { inst: 'clap', vol: 0.35, pat: { '*': '....x.......x...' } }, { inst: 'hat', vol: 0.18, pat: { '*': '..x...x...x...x.' } },
    { inst: 'upright', vol: 0.8, mode: 'bass', oct: -1, pat: { '*': '0 . . . 4 . . . 0 . . . 4 . 2 .' } },
    { inst: 'piano', vol: 0.35, mode: 'chord', gate: 0.4, pat: { '*': '. . x . . . x . . . x . . . x .' } },
    { inst: 'accordion', vol: 0.32, mode: 'mel', oct: 0, rev: 0.2, pat: { a: '4 . 4 5 . 4 . 2 . . 4 . 0 . . .|3 . 3 4 . 3 . 1 . . 2 . 1 . . .', b: '7 . 7 6 . 5 . 4 . . 5 . 7 . . .|6 . 5 . 4 . 3 . 2 . 1 . 0 . . .' } }] }),
  ascenseur: bossa({ bpm: 98, root: 50, scale: 'dorian', chords: { a: [0, 3, 0, 4], b: [5, 4, 3, 0] }, tracks: [...drums,
    { inst: 'upright', vol: 0.8, mode: 'bass', oct: -1, pat: { '*': '0 - - . 4 - . 0 - - . . 2 - 4 -' } },
    { inst: 'epiano', vol: 0.45, mode: 'chord', voicing: [0, 2, 4, 6], rev: 0.2, pat: { '*': 'x - - - - . x - - - . . x - . .' } },
    { inst: 'flute', vol: 0.32, mode: 'mel', oct: 1, rev: 0.4, pat: { a: '. . 4 - 6 - 7 - - - 6 . 4 . . .|. . 4 - 3 - 2 - - - 0 . . . . .', b: '7 - - . 8 - 7 . 6 - - . 4 . . .|. . 2 - 4 - 6 - 4 - - . . . . .' } }] }),
  atelier: bossa({ bpm: 112, root: 52, scale: 'dorian', chords: { a: [0, 0, 3, 0], b: [4, 3, 0, 0] }, tracks: [
    { inst: 'kick', vol: 0.7, pat: { '*': 'x...x...x...x...' } }, { inst: 'snare', vol: 0.4, pat: { '*': '....x.......x..o' } }, { inst: 'hat', vol: 0.2, pat: { '*': 'x.x.x.x.x.x.x.x.' } },
    { inst: 'synthbass', vol: 0.5, mode: 'bass', oct: -1, opt: { cut: 700 }, pat: { '*': '0 . 0 . 2 . 4 . 5 . 4 . 2 . 0 .' } },
    { inst: 'nylon', vol: 0.5, mode: 'mel', oct: 0, dly: 0.1, pat: { a: '0 . 2 3 . 4 . . 6 . 4 . 3 2 0 .|. . 4 . 6 . 7 . 6 . 4 . . . . .', b: '7 . 6 4 . 6 . . 4 . 3 . 2 0 . .|0 . 2 . 3 . 4 . 2 . 0 . . . . .' } },
    { inst: 'brass', vol: 0.22, mode: 'chord', gate: 0.4, pat: { b: 'x . . . . . x . . . . . . . . .' } }] }),
  labo: bossa({ bpm: 104, root: 50, scale: 'harmonic', chords: { a: [0, 0, 4, 0], b: [3, 0, 4, 0] }, tracks: [
    { inst: 'kick', vol: 0.5, pat: { '*': 'x.....x.x.......' } }, { inst: 'rim', vol: 0.35, rev: 0.3, pat: { '*': '....x.......x.x.' } },
    { inst: 'upright', vol: 0.8, mode: 'bass', oct: -1, pat: { '*': '0 . . . 4 . . . 0 . . . 4 . . .' } },
    { inst: 'bell', vol: 0.3, mode: 'mel', oct: 1, rev: 0.4, dly: 0.2, pat: { a: '0 . 2 . 4 . 2 . 5 . 4 . 2 . 1 .|0 . 2 . 4 . 7 . 6 . 4 . . . . .', b: '7 . 5 . 3 . 5 . 4 . 2 . 0 . 2 .|1 . 4 . 6 . 4 . 0 . . . . . . .' } },
    { inst: 'pluck', vol: 0.3, mode: 'chord', gate: 0.3, pat: { '*': '. . x . . . x . . . x . . . x .' } }] }),
  salon: bossa({ bpm: 118, root: 52, scale: 'dorian', pump: 0.4, chords: { a: [0, 3, 6, 4], b: [5, 6, 0, 0] }, tracks: [
    { inst: 'kick', vol: 0.7, pat: { '*': 'x...x...x...x...' } }, { inst: 'clap', vol: 0.35, pat: { '*': '....x.......x...' } }, { inst: 'openhat', vol: 0.16, pat: { '*': '..x...x...x...x.' } },
    { inst: 'synthbass', vol: 0.5, mode: 'bass', oct: -1, opt: { cut: 900 }, pat: { '*': '0 . 0 7 . 0 . 0 0 . 7 . 4 . 6 .' } },
    { inst: 'epiano', vol: 0.45, mode: 'chord', oct: 1, voicing: [0, 2, 4, 6], gate: 0.6, rev: 0.2, pat: { '*': 'x . . x . . x . . . x . x . . .' } }] }),
};
for (const [id, s] of Object.entries(SONGS)) {
  const r = renderSong({ id, swing: 0.12, ...s }, 44100);
  const bars = s.form.reduce((a, b) => a + b[1], 0), a = Math.round(r.offset * r.sr), n = Math.round(bars * 4 * r.beat * r.sr);
  // La queue (réverbe) est repliée au début : la boucle est invisible.
  const buf = Buffer.alloc(44 + n * 4);
  buf.write('RIFF', 0); buf.writeUInt32LE(36 + n * 4, 4); buf.write('WAVEfmt ', 8); buf.writeUInt32LE(16, 16); buf.writeUInt16LE(1, 20); buf.writeUInt16LE(2, 22);
  buf.writeUInt32LE(r.sr, 24); buf.writeUInt32LE(r.sr * 4, 28); buf.writeUInt16LE(4, 32); buf.writeUInt16LE(16, 34); buf.write('data', 36); buf.writeUInt32LE(n * 4, 40);
  for (let i = 0; i < n; i++) {
    const tail = a + n + i;
    for (const [k, ch] of [r.L, r.R].entries()) buf.writeInt16LE(Math.max(-32767, Math.min(32767, (ch[a + i] + (tail < ch.length ? ch[tail] : 0)) * 26000)), 44 + i * 4 + k * 2);
  }
  writeFileSync(`/tmp/${id}.wav`, buf);
  execFileSync('ffmpeg', ['-nostdin', '-y', '-loglevel', 'error', '-i', `/tmp/${id}.wav`, '-c:a', 'libvorbis', '-q:a', '3', `${out}/${id}.ogg`]);
  console.log(id, (n / r.sr).toFixed(1) + 's');
}
