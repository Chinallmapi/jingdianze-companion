/** 经典泽 figure pack: a still frame for reactions and the 待机呼吸休闲 loop for idle. */
export async function createJingdianzeBody(base, { model, kit, loadImage, asset, host }) {
  const idle = Array.from({ length: model.idleFrames }, (_, i) => asset('art/idle/' + String(i).padStart(3, '0') + '.png'));
  const still = { happy: 'happy', wink: 'happy', love: 'happy', shy: 'shy', surprised: 'look', angry: 'angry', sad: 'shy', sleepy: 'sleep', thinking: 'thinking', smug: 'thinking', pout: 'angry', worried: 'shy', determined: 'working', flustered: 'angry', scared: 'look', excited: 'happy', cry: 'angry', confused: 'look', dragged: 'dragged', sleep: 'sleep', waking: '__idle', squeeze: '__idle', listening: 'look', content: 'sleep', run: 'walk', working: 'working', whisper: 'whisper' };
  const urls = new Set([...idle, ...Object.values(still).filter((v) => v !== '__idle').map((n) => asset('art/' + n + '.png'))]);
  await Promise.all([...urls].map((u) => loadImage(u)));
  let img = null, current = '';
  const figure = {
    draw(petG, face, frame) {
      if (!img) { petG.innerHTML = '<image x="' + model.x + '" y="' + model.y + '" width="' + model.w + '" height="' + model.h + '" preserveAspectRatio="xMidYMid meet"/>'; img = petG.querySelector('image'); }
      let art = frame.mode === 'drag' ? 'dragged' : (frame.mode === 'walk' || frame.mode === 'run') ? 'walk' : (frame.mode === 'sleep' || frame.face === 'sleep') ? 'sleep' : still[frame.status ?? ''] ?? still[frame.face] ?? '__idle';
      if (frame.mode === 'idle' && !frame.status && frame.face === 'neutral') art = '__idle';
      const url = art === '__idle' ? idle[Math.floor(frame.t * model.idleFps) % idle.length] : asset('art/' + art + '.png');
      if (url !== current) { img.setAttribute('href', url); current = url; }
    },
    extent: model.extent,
    hits: model.hits,
    colors: { z: '#5b7da3' },
    anchors: { gaze: [128, 120], bubble: [128, 10] },
  };
  return kit.createBody(host, { figure });
}
