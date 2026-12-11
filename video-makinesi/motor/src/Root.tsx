import React from 'react';
import { Composition } from 'remotion';
import { FILMS } from './films';
import { Joins, joinsMetadata, Sheet } from './Sheet';
import { AnlatimFilm, anlatimMetadata, anlatimOrnek } from './films/anlatim/Film';

export const Root: React.FC = () => (
  <>
    {Object.entries(FILMS).map(([id, f]) => (
      <Composition key={id} id={id} component={f.component} durationInFrames={f.duration} fps={f.fps} width={f.width ?? 1920} height={f.height ?? 1080} />
    ))}
    {/* video-makinesi: senaryodan seslendirmeli, kelime kelime altyazili video (scripts/video-yap.sh) */}
    <Composition id="anlatim" component={AnlatimFilm} durationInFrames={90} fps={30} width={1080} height={1920} defaultProps={anlatimOrnek} calculateMetadata={anlatimMetadata} />
    <Composition id="Sheet" component={Sheet} durationInFrames={3600} fps={30} width={1920} height={1080} defaultProps={{}} />
    <Composition id="Joins" component={Joins} durationInFrames={1} fps={30} width={2880} height={1620} defaultProps={{}} calculateMetadata={joinsMetadata} />
  </>
);
