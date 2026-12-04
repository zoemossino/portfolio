/* Zoé Mossino — Portfolio */
(() => {
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* ---- apparition des visuels au scroll */
  const items = $$('.tile, .box');

  /* ---- accueil : affichage en grille ou en liste (choix mémorisé) */
  const stage = document.querySelector('.stage[data-view]');
  if (stage) {
    const sync = () => $$('[data-set-view]').forEach((x) => x.setAttribute('aria-pressed', String(stage.dataset.view === x.dataset.setView)));
    sync();
    $$('[data-set-view]').forEach((b) => b.addEventListener('click', () => {
      stage.dataset.view = b.dataset.setView;
      try { localStorage.setItem('home-view', b.dataset.setView); } catch (_) {}
      sync();
    }));
  }
  if ('IntersectionObserver' in window && !reduce) {
    const io = new IntersectionObserver((entries) => {
      let n = 0;
      entries.forEach((e) => {
        if (!e.isIntersecting) return;
        e.target.style.transitionDelay = `${Math.min(n++ * 70, 280)}ms`;
        e.target.classList.add('in');
        io.unobserve(e.target);
      });
    }, { rootMargin: '0px 0px -6% 0px', threshold: 0.05 });
    items.forEach((el) => io.observe(el));
  } else {
    items.forEach((el) => el.classList.add('in'));
  }

  /* ---- projet actif dans la barre latérale */
  const spies = $$('[data-spy]');
  if (spies.length) {
    const byId = Object.fromEntries(spies.map((a) => [a.dataset.spy, a]));
    const setOn = (id) => spies.forEach((a) => a.classList.toggle('on', a.dataset.spy === id));
    setOn(spies[0].dataset.spy);
    const so = new IntersectionObserver((entries) => {
      entries.forEach((e) => { if (e.isIntersecting && byId[e.target.id]) setOn(e.target.id); });
    }, { rootMargin: '-35% 0px -60% 0px' });
    $$('.project').forEach((s) => so.observe(s));
  }

  /* ---- vidéos : lecture automatique quand le fichier existe dans assets/video/ */
  const vids = $$('video[data-src]');
  // Lecture refusée par le téléphone (iPhone en mode économie d'énergie) : on remplace la vidéo par son GIF
  // (assets/video/<nom>.gif), une image animée qui, elle, tourne toujours. En attendant, l'image d'aperçu reste.
  const asImage = (v) => {
    if (v.dataset.swap || !v.dataset.gif || !v.isConnected) return;
    v.dataset.swap = '1';
    const img = new Image();
    img.alt = '';
    img.decoding = 'async';
    img.onload = () => { vo && vo.unobserve(v); v.pause(); v.replaceWith(img); };
    img.src = v.dataset.gif;
  };
  const onScreen = (el) => { const r = el.getBoundingClientRect(); return r.bottom > 0 && r.top < innerHeight; };
  const tryPlay = (v) => {
    v.play().catch((err) => { if (err && err.name === 'NotAllowedError') asImage(v); });
    // filet de sécurité : si la vidéo visible ne tourne toujours pas au bout de 3 s, on passe aussi au GIF
    setTimeout(() => { if (v.isConnected && v.paused && onScreen(v)) asImage(v); }, 3000);
  };
  let vo;
  if (vids.length && 'IntersectionObserver' in window) {
    vo = new IntersectionObserver((entries) => {
      entries.forEach((e) => {
        const v = e.target;
        if (e.isIntersecting) {
          if (!v.src && !v.dataset.failed) {
            // iPhone : la lecture automatique n'est permise que si la vidéo est muette et lue dans la page
            v.muted = true; v.defaultMuted = true; v.playsInline = true;
            v.setAttribute('playsinline', ''); v.setAttribute('webkit-playsinline', '');
            v.addEventListener('error', () => {
              if (!v.dataset.retried) { // une seconde tentative avant d'abandonner
                v.dataset.retried = '1';
                setTimeout(() => { v.src = v.dataset.src; v.play().catch(() => {}); }, 1500);
              } else {
                v.dataset.failed = '1'; v.removeAttribute('src'); v.load(); asImage(v);
              }
            });
            v.src = v.dataset.src;
          }
          if (!v.dataset.failed && !reduce) tryPlay(v);
        } else if (v.src) {
          v.pause();
        }
      });
    }, { rootMargin: '200px 0px' });
    vids.forEach((v) => vo.observe(v));
    // Si le téléphone a bloqué la lecture automatique (mode économie d'énergie…), on relance au premier toucher
    const kick = () => vids.forEach((v) => {
      if (v.isConnected && v.src && v.paused && !v.dataset.failed && !v.dataset.swap && !reduce && onScreen(v)) tryPlay(v);
    });
    addEventListener('touchstart', kick, { passive: true });
  }

  /* ---- YouTube : lecture automatique, muette et en boucle dès que la vidéo est visible (jamais de nouvel onglet) */
  const yts = $$('[data-yt]');
  const ytLoad = (b) => {
    // Hors serveur (fichier ouvert en double-clic), YouTube refuse l'intégration : on garde simplement l'image
    if (b.querySelector('iframe') || location.protocol === 'file:') return;
    const id = b.dataset.yt;
    const f = document.createElement('iframe');
    f.referrerPolicy = 'strict-origin-when-cross-origin';
    f.src = `https://www.youtube-nocookie.com/embed/${id}?autoplay=1&mute=1&loop=1&playlist=${id}&controls=0&rel=0&playsinline=1&modestbranding=1&iv_load_policy=3&disablekb=1&enablejsapi=1&origin=${encodeURIComponent(location.origin)}`;
    f.allow = 'autoplay; encrypted-media; picture-in-picture';
    f.title = b.getAttribute('aria-label') || 'Video';
    f.tabIndex = -1;
    // on demande au lecteur YouTube de nous prévenir quand la vidéo démarre vraiment
    const hello = () => f.contentWindow && f.contentWindow.postMessage(JSON.stringify({ event: 'listening', id, channel: 'widget' }), '*');
    f.addEventListener('load', () => { hello(); setTimeout(hello, 1200); });
    b.append(f);
  };
  // La miniature reste affichée tant que la vidéo ne tourne pas (iPhone en mode économie d'énergie : elle ne démarre jamais)
  addEventListener('message', (e) => {
    if (!/youtube/.test(e.origin)) return;
    let d; try { d = typeof e.data === 'string' ? JSON.parse(e.data) : e.data; } catch (_) { return; }
    if (!d || !d.info || d.info.playerState !== 1) return;
    const b = yts.find((x) => { const f = x.querySelector('iframe'); return f && f.contentWindow === e.source; });
    if (b) b.classList.add('on');
  });
  // Toucher la miniature d'une vidéo bloquée : on montre le lecteur YouTube pour la lancer à la main
  yts.forEach((b) => b.addEventListener('click', () => {
    if (b.classList.contains('on') || location.protocol === 'file:') return;
    ytLoad(b);
    b.classList.add('on', 'tap');
  }));
  if (yts.length && !reduce) {
    if ('IntersectionObserver' in window) {
      const yo = new IntersectionObserver((entries) => entries.forEach((e) => {
        if (e.isIntersecting) { ytLoad(e.target); yo.unobserve(e.target); }
      }), { rootMargin: '200px 0px' });
      yts.forEach((b) => yo.observe(b));
    } else yts.forEach(ytLoad);
  }

  /* ---- visionneuse d'images */
  const dlg = document.querySelector('.zoom');
  if (dlg && dlg.showModal) {
    const big = dlg.querySelector('img');
    let set = [], at = 0;
    const show = (i) => {
      at = (i + set.length) % set.length;
      big.src = set[at].href;
      big.alt = set[at].querySelector('img')?.alt || '';
    };
    $$('[data-zoom]').forEach((a) => a.addEventListener('click', (e) => {
      if (e.metaKey || e.ctrlKey || e.shiftKey) return;
      e.preventDefault();
      set = $$('[data-zoom]', a.closest('.project') || document);
      show(set.indexOf(a));
      dlg.showModal();
    }));
    dlg.querySelector('.zoom-prev').addEventListener('click', (e) => { e.stopPropagation(); show(at - 1); });
    dlg.querySelector('.zoom-next').addEventListener('click', (e) => { e.stopPropagation(); show(at + 1); });
    dlg.addEventListener('click', () => dlg.close());
    dlg.addEventListener('keydown', (e) => {
      if (e.key === 'ArrowLeft') show(at - 1);
      if (e.key === 'ArrowRight') show(at + 1);
    });
  }

  /* ---- accueil : aperçu qui suit le curseur */
  const pv = document.querySelector('.preview');
  const rows = $$('.index a[data-cover]');
  if (pv && rows.length && matchMedia('(hover: hover) and (pointer: fine)').matches) {
    const imgs = rows.map((r) => {
      const i = new Image();
      i.decoding = 'async';
      i.alt = '';
      i.dataset.src = r.dataset.cover;
      pv.append(i);
      return i;
    });
    let x = innerWidth / 2, y = innerHeight / 2, tx = x, ty = y, raf = 0;
    const tick = () => {
      x += (tx - x) * 0.16; y += (ty - y) * 0.16;
      pv.style.translate = `${x}px ${y}px`;
      raf = Math.abs(tx - x) + Math.abs(ty - y) > 0.3 ? requestAnimationFrame(tick) : 0;
    };
    const aim = (e) => {
      const w = pv.offsetWidth, h = pv.offsetHeight;
      tx = Math.min(e.clientX + 28, innerWidth - w - 16);
      ty = Math.max(16, Math.min(e.clientY - h / 2, innerHeight - h - 16));
      if (reduce) { x = tx; y = ty; pv.style.translate = `${x}px ${y}px`; } else if (!raf) raf = requestAnimationFrame(tick);
    };
    rows.forEach((r, n) => {
      r.addEventListener('pointerenter', (e) => {
        imgs.forEach((i, k) => {
          if (k === n && !i.src) i.src = i.dataset.src;
          i.classList.toggle('on', k === n);
        });
        pv.style.setProperty('--ar', r.dataset.ar || 1.5);
        pv.classList.toggle('tall', +r.dataset.ar < 1);
        if (!pv.classList.contains('on')) { aim(e); x = tx; y = ty; pv.style.translate = `${x}px ${y}px`; }
        pv.classList.add('on');
      });
      r.addEventListener('pointermove', aim);
      r.addEventListener('pointerleave', () => pv.classList.remove('on'));
    });
  }
})();
