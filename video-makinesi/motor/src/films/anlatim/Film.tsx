// ANLATIM: seslendirilmis bir senaryodan kelime kelime kinetik altyazili video.
// Veri scripts/video-yap.sh tarafindan uretilir (ses.wav + sahneler + kelime zamanlari) ve props olarak gelir.
// Kurallar (cinetic): ekranda bir seferde 2-4 kelime, kelime soylendigi an belirir, hicbir sey tam durmaz,
// tek vurgu rengi, zemin ve tipografi tum film boyunca ayni.
import React from 'react';
import { AbsoluteFill, Audio, staticFile, useCurrentFrame, useVideoConfig, type CalculateMetadataFunction } from 'remotion';
import { fonts } from '../../kit/fonts';
import { approach, clamp, ease } from '../../kit/motion';

export type Kelime = { k: string; bas: number; bit: number; sahne: number };
export type Sahne = { metin: string; baslangic: number; bitis: number };
export type AnlatimProps = {
  ad: string;
  baslik: string;
  renk: string;
  format: '9x16' | '16x9' | '1x1';
  sure: number;
  sahneler: Sahne[];
  kelimeler: Kelime[];
};

const FPS = 30;
const OLCU = { '9x16': [1080, 1920], '16x9': [1920, 1080], '1x1': [1080, 1080] } as const;

export const anlatimMetadata: CalculateMetadataFunction<AnlatimProps> = ({ props }) => {
  const [width, height] = OLCU[props.format] ?? OLCU['9x16'];
  return { durationInFrames: Math.max(30, Math.ceil((props.sure + 0.8) * FPS)), fps: FPS, width, height };
};

// Kelimeleri 2-4'luk okunabilir gruplara boler: sahne sinirinda ve noktalamada keser.
type Grup = { kelimeler: Kelime[]; bas: number; bit: number };
const grupla = (ks: Kelime[], enFazla: number): Grup[] => {
  const out: Grup[] = [];
  let cur: Kelime[] = [];
  const kapat = () => { if (cur.length) out.push({ kelimeler: cur, bas: cur[0].bas, bit: cur[cur.length - 1].bit }); cur = []; };
  ks.forEach((k, i) => {
    if (cur.length && cur[0].sahne !== k.sahne) kapat();
    cur.push(k);
    const sonraki = ks[i + 1];
    const noktalama = /[.,;:!?…]$/.test(k.k);
    if (cur.length >= enFazla || (noktalama && cur.length >= 2) || !sonraki || sonraki.sahne !== k.sahne) kapat();
  });
  return out;
};

export const AnlatimFilm: React.FC<AnlatimProps> = (p) => {
  const frame = useCurrentFrame();
  const { width, height, durationInFrames } = useVideoConfig();
  const t = frame / FPS;
  const dikey = height > width;
  const punto = dikey ? 108 : width > height ? 116 : 100;
  const gruplar = React.useMemo(() => grupla(p.kelimeler, dikey ? 3 : 4), [p.kelimeler, dikey]);

  // etkin grup: baslangicindan bir sonraki grubun baslangicina kadar
  const gi = Math.max(0, gruplar.findIndex((g, i) => t >= g.bas - 0.12 && (i === gruplar.length - 1 || t < gruplar[i + 1].bas - 0.12)));
  const grup = gruplar[gi];
  const sahneNo = grup ? grup.kelimeler[0].sahne : 0;
  const grupKare = grup ? Math.round((grup.bas - 0.12) * FPS) : 0;

  // zemin: koyu, yavasca kayan tek bir sicak isik; sahne degistikce isik yer degistirir
  const isikX = 50 + 18 * Math.sin(t * 0.21 + sahneNo * 1.7);
  const isikY = (dikey ? 38 : 46) + 10 * Math.cos(t * 0.17 + sahneNo * 0.9);
  const nefes = 1 + 0.035 * Math.sin(t * 0.5);
  const bitis = clamp((durationInFrames - frame) / 18); // son karede yumusak karartma

  return (
    <AbsoluteFill style={{ background: '#0f1013', fontFamily: fonts.inter, opacity: ease.out(bitis) }}>
      <AbsoluteFill style={{ background: `radial-gradient(${Math.round(width * 0.9 * nefes)}px ${Math.round(width * 0.9 * nefes)}px at ${isikX}% ${isikY}%, ${p.renk}33, transparent 70%)` }} />
      <AbsoluteFill style={{ background: 'radial-gradient(ellipse at 50% 50%, transparent 55%, rgba(0,0,0,.55) 100%)' }} />

      {/* baslik ve sahne sayaci: kucuk, sabit, okunur */}
      <div style={{ position: 'absolute', left: width * 0.08, top: height * 0.06, color: '#f3efe7', opacity: 0.62, fontSize: dikey ? 34 : 30, fontWeight: 480, letterSpacing: '-0.01em' }}>
        {p.baslik} <span style={{ color: p.renk, marginLeft: 14 }}>{sahneNo + 1}/{p.sahneler.length}</span>
      </div>

      {/* kinetik altyazi */}
      {grup && (
        <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center', padding: `0 ${width * 0.08}px` }}>
          <div style={{ display: 'flex', flexWrap: 'wrap', justifyContent: 'center', columnGap: punto * 0.26, rowGap: punto * 0.08, transform: `translateY(${(1 - approach(frame, grupKare, 5)) * 26}px)`, maxWidth: width * 0.84 }}>
            {grup.kelimeler.map((k, i) => {
              const kKare = Math.round(k.bas * FPS) - 2;
              const geldi = approach(frame, kKare, 3.5);           // soylendigi an hizla gelir, uzun oturur
              const soyleniyor = t >= k.bas && t <= k.bit + 0.05;
              return (
                <span key={i} style={{
                  fontSize: punto, fontWeight: 520, lineHeight: 1.08, letterSpacing: '-0.025em',
                  color: soyleniyor ? '#ffffff' : '#f3efe7',
                  opacity: 0.2 + 0.8 * geldi,
                  transform: `translateY(${(1 - geldi) * 18}px)`,
                  textShadow: soyleniyor ? `0 0 ${punto * 0.35}px ${p.renk}55` : 'none',
                  display: 'inline-block',
                }}>{k.k}</span>
              );
            })}
          </div>
        </AbsoluteFill>
      )}

      {/* ilerleme cizgisi */}
      <div style={{ position: 'absolute', left: width * 0.08, right: width * 0.08, bottom: height * 0.06, height: 4, borderRadius: 2, background: 'rgba(243,239,231,.12)' }}>
        <div style={{ width: `${clamp(t / p.sure) * 100}%`, height: '100%', borderRadius: 2, background: p.renk }} />
      </div>

      <Audio src={staticFile(`isler/${p.ad}/ses.wav`)} />
    </AbsoluteFill>
  );
};

export const anlatimOrnek: AnlatimProps = {
  ad: 'ornek', baslik: 'Örnek', renk: '#e8a33d', format: '9x16', sure: 3,
  sahneler: [{ metin: 'Merhaba dünya, bu bir deneme.', baslangic: 0, bitis: 3 }],
  kelimeler: 'Merhaba dünya, bu bir deneme.'.split(' ').map((k, i) => ({ k, bas: 0.2 + i * 0.45, bit: 0.55 + i * 0.45, sahne: 0 })),
};
