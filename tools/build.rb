# encoding: utf-8
# Générateur du site — lit content/manifest.json et écrit les pages HTML à la racine.
# Usage :  ruby tools/build.rb
require 'json'
require 'cgi'

ROOT = File.expand_path('..', __dir__)
IMG  = File.join(ROOT, 'assets', 'img')
M    = JSON.parse(File.read(File.join(ROOT, 'content', 'manifest.json'), encoding: 'utf-8'))

NAME  = 'Zoé Mossino'
EMAIL = 'zoemossino@gmail.com'
CV    = 'assets/2026-EN.pdf'
YEAR  = 2026
VER   = Time.now.strftime('%m%d%H%M') # évite que le navigateur garde une ancienne version du style

X0 = 240.0   # origine horizontale de la colonne noire dans la maquette d'origine
CW = 784.0   # largeur de la colonne noire

# ---------------------------------------------------------------- contenu
PAGES = [
  { file: 'branding.html', key: 'branding', nav: 'Branding', title: 'Branding',
    intro: 'Visual identities, from logo to launch.',
    projects: [
      { slug: 'galamoon', name: 'Galamoon', meta: 'Branding', range: [-1e9, 2000], cover: 'daaae6b1-fa12',
        desc: ['Visual identity for GalaMoon, a retro gaming YouTube channel.'] },
      { slug: 'spottid', name: 'Spottid', meta: 'Branding', range: [2000, 4840], cover: 'c4a3d037-54cd',
        desc: ['SPOTTID is a marketplace specialising in arts and crafts, offering a cutting-edge selection of handmade creations by French artisans.'] },
      { slug: 'olivas', name: 'Olivas', meta: 'Branding — fictional project', range: [4840, 1e9], cover: 'ee8deaed-2673',
        desc: ['Olive oil made with fresh, handpicked olives. With character, Olivas brings out the best in your dishes — perfect for meat, fish and Mediterranean cuisine.',
               'Opting for eco-responsible packaging, its stainless steel bottle is refillable.'] }
    ] },
  { file: 'art-direction.html', key: 'artdir', nav: 'Art. Dir.', title: 'Art direction',
    intro: 'Concepts and campaigns, built end to end.',
    projects: [
      { slug: 'meme-pas-sourd', name: 'Même pas sourd', meta: 'Activation — Petits Frères des Pauvres (school project)', range: [-1e9, 2900], cover: '1c04042c-c32d',
        desc: ['Même pas Sourd is a live intergenerational speed dating on Twitch, touring the concept all over France. Hang on and open your ears: the elders do not have their tongue in their pockets…',
               'The brief was to develop the notoriety of Petits Frères des Pauvres and (re)put the fight against the isolation of elderly people at the heart of concerns — by raising awareness and mobilising French citizens.'] },
      { slug: 'la-patate-groove', name: 'La Patate Groove', meta: 'La Patate Douce Radio — fictional group project', range: [2900, 1e9], cover: '936c457f-54ec',
        desc: ['La Patate Douce Radio is a webradio born in Lyon (France) which broadcasts Disco-Funk Groovy, Afro-Soul & House 24/7.',
               'The project was to transform this application into a physical object or device. The Patate Groove is a mixing deck 100% connected to your La Patate Douce playlist — no need for USB!'] }
    ] },
  { file: 'layout.html', key: 'edition', nav: 'Layout', title: 'Layout',
    intro: 'Layout and editorial design.',
    projects: [
      { slug: 'cbre', name: 'CBRE', meta: 'Layout design — current job', range: [-1e9, 1e9], cover: 'e25dcf7c-61e5',
        desc: ['Investor presentation packages for commercial real estate, designed with a distinct visual identity for each project.'] }
    ] },
  { file: 'corporate.html', key: 'job', nav: 'Corporate', title: 'Corporate',
    intro: 'Motion design and brand content.',
    projects: [
      { slug: 'myreport', name: 'MyReport', meta: 'Motion design — Branding', range: [-1e9, 1e9], cover: '5351adba-eef6',
        desc: ['MyReport is the most comprehensive and easy-to-use French data analysis solution. Their new branding was created by graphic designer Claudia Allegre in 2023.',
               'My two years of experience within the company allowed me to develop their new identity across multiple projects.'] }
    ] }
]

# Visuels de la page d'accueil (assets/img/home-<projet>.webp) : largeur / hauteur
HOME_AR = { 'spottid' => 869.0 / 1053, 'cbre' => 695.0 / 767, 'olivas' => 1183.0 / 755, 'myreport' => 484.0 / 510,
            'meme-pas-sourd' => 818.0 / 989, 'galamoon' => 785.0 / 559, 'la-patate-groove' => 1080.0 / 645 }

# Format des images de la liste sur téléphone, quand il doit différer (largeur / hauteur)
HOME_MOBILE_AR = { 'olivas' => 1.1 }

# Ordre des projets sur la page d'accueil
HOME_ORDER = %w[cbre spottid olivas myreport meme-pas-sourd galamoon la-patate-groove]

# Accueil en grille (« bento ») : place de chaque projet dans une grille de 12 colonnes,
# [colonnes, rangées, grand bloc ?] — les grands blocs prennent toute la largeur sur téléphone
BENTO = {
  'cbre'             => ['1 / 8',  '1 / 5', true],
  'spottid'          => ['8 / 13', '1 / 5', true],
  'olivas'           => ['1 / 5',  '5 / 7'],
  'myreport'         => ['1 / 5',  '7 / 9'],
  'meme-pas-sourd'   => ['5 / 9',  '5 / 9', true],
  'galamoon'         => ['9 / 13', '5 / 7'],
  'la-patate-groove' => ['9 / 13', '7 / 9']
}

# Couleur du bouton de chaque catégorie quand on est dedans (nil = noir)
CAT_COLOR = {
  'branding.html' => '#ff4800',      # orange (couleur d'origine Readymag)
  'art-direction.html' => '#1100ff', # bleu (couleur d'origine Readymag)
  'layout.html' => '#ff00d9',        # rose (couleur d'origine Readymag)
  'corporate.html' => '#00dc00'      # vert (repris du CV)
}

# Texte de présentation de la page d'accueil (HTML autorisé)
INTRO = [
  'Bonjour ! My name is <span class="nm">Zoé Mossino</span>, <br>but everybody calls me Zazou.',
  'I am a <strong>graphic designer</strong> and <strong>artistic director</strong>. <br>Inspired by <a href="https://letterboxd.com/zo_moss/" target="_blank" rel="noopener">movies</a>, furniture, <a href="https://open.spotify.com/playlist/0AR71CUG0xulv4rX8KRE00" target="_blank" rel="noopener">disco</a> and my friends.',
  'Currently graphic designer at <a class="it-link" href="layout.html#cbre"><em>CBRE</em></a>, I make designs <br>and layouts remarkable and enjoyable.'
]

# ---------------------------------------------------------------- page About (repris du CV 2026)
ABOUT = {
  linkedin: 'https://www.linkedin.com/in/zo%C3%A9-mossino/',
  # mots-clés tirés des projets du portfolio, affichés comme une liste dans un bloc
  keywords: ['Branding', 'Visual identity', 'Logo design', 'Art direction', 'Campaigns', 'Packaging',
             'Editorial design', 'Layout', 'Typography', 'Motion design', 'Video editing', 'Social media',
             'Print', 'Web design', 'Shooting', 'Merch'],
  # une carte par catégorie du site : texte et compétences
  expertise: [
    { file: 'branding.html', title: 'Branding', text: 'Identities built to live everywhere, from the logo to the last sticker.',
      tags: ['Visual identity', 'Logo design', 'Packaging', 'Merch', 'Social media kit'] },
    { file: 'art-direction.html', title: 'Art direction', text: 'Concepts and campaigns, from the first idea to the activation.',
      tags: ['Concept', 'Campaign', 'Activation', 'Visual design', 'Product design'] },
    { file: 'layout.html', title: 'Layout', text: 'Editorial design that makes complex content clear and enjoyable.',
      tags: ['Editorial design', 'Brochures', 'Investment memorandum', 'Print and digital', 'Typography'] },
    { file: 'corporate.html', title: 'Motion & content', text: 'Bringing a brand’s universe to life and keeping its identity in motion.',
      tags: ['Motion design', 'Logo animation', 'Video editing', 'Ads', 'Product launch'] }
  ],
  work: [
    { years: '2026 — now', org: 'CBRE Belgium', sector: 'Commercial real estate', role: 'Graphic designer',
      desc: 'Design and layout of print and interactive books and brochures, online and offline media visuals, photo and video shooting and editing.',
      link: ['layout.html#cbre', 'See the CBRE project'] },
    { years: '2023 — 2025', org: 'MyReport', sector: 'BI software editor', role: 'Graphic designer',
      desc: 'Visuals for marketing and communication, digital and print, project management, video editing and motion design.',
      link: ['corporate.html#myreport', 'See the MyReport project'] }
  ],
  school: [
    { years: '2023 — 2025', org: 'Sup de Pub', place: 'Paris', title: 'Artistic and Creative Director', level: 'Master' },
    { years: '2020 — 2023', org: 'ICART', place: 'Paris', title: 'Artistic and Cultural Project Production and Distribution Manager', level: 'Bachelor' }
  ],
  tools: [['Ps', 'Photoshop'], ['Ai', 'Illustrator'], ['Id', 'InDesign'], ['Ae', 'After Effects'],
          ['Pr', 'Premiere Pro'], ['Lr', 'Lightroom'], ['F', 'Figma'], ['✦', 'Claude Code & Gemini', 'AI']],
  interests: ['music', 'cinema', 'interior design', 'food', 'quirky socks']
}

# Corrections manuelles de position (repère de la maquette d'origine), par début de nom de fichier
OVERRIDES = {}

# Visuels retirés du site, par début de nom de fichier
REMOVED = %w[d24674d9]

# Logo de chaque projet : centré et seul sur sa ligne (plusieurs fichiers = un même logo en plusieurs morceaux)
LOGOS = [%w[22af731b 756eaaf7], %w[e6693a5e], %w[8d909bb9], %w[svg-386ffd7a], %w[62d59759]]

SHAPE_FILL = {
  'shape-363caa7e.svg' => ['#161616', 0], 'shape-4f475695.svg' => ['#ec4b03', 0],
  'shape-3644b213.svg' => ['#88d18a', 4], 'shape-e6bd0052.svg' => ['#ec4b03', 8]
}

# ---------------------------------------------------------------- helpers
def h(s) CGI.escapeHTML(s.to_s) end
def pct(v) format('%.3f%%', v) end

def img(base)
  return "assets/img/#{base}" if base =~ /\.\w+$/ && File.exist?(File.join(IMG, base))
  stem = base.sub(/\.\w+$/, '')
  %w[jpg png jpeg svg webp].each { |e| return "assets/img/#{stem}.#{e}" if File.exist?(File.join(IMG, "#{stem}.#{e}")) }
  warn "image manquante: #{base}"
  "assets/img/#{base}"
end

def inside?(a, b)
  a['x'] >= b['x'] - 2 && a['y'] >= b['y'] - 2 && a['x'] + a['w'] <= b['x'] + b['w'] + 2 && a['y'] + a['h'] <= b['y'] + b['h'] + 2
end

require_relative 'grid'

def nav(current)
  a = PAGES.map do |p|
    col = CAT_COLOR[p[:file]]
    %(<a class="pill" href="#{p[:file]}"#{col ? %( style="--cat:#{col}") : ''}#{p[:file] == current ? ' aria-current="page"' : ''}>#{p[:nav]}</a>)
  end
  %(<nav class="pills" aria-label="Categories">#{a.join}</nav>)
end

def brand(current)
  cur = ->(f) { current == f ? ' aria-current="page"' : '' }
  %(<div class="top"><a class="brand" href="index.html">#{NAME}</a><nav class="links" aria-label="Main"><a href="index.html"#{cur.call('index.html')}>Home</a><a class="m-only" href="about.html"#{cur.call('about.html')}>About</a><a href="mailto:#{EMAIL}">Contact</a></nav></div>)
end

def head(title, desc, cover)
  <<~HTML
    <!doctype html>
    <html lang="en">
    <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>#{h(title)}</title>
    <meta name="description" content="#{h(desc)}">
    <meta property="og:type" content="website">
    <meta property="og:title" content="#{h(title)}">
    <meta property="og:description" content="#{h(desc)}">
    <meta property="og:image" content="#{cover}">
    <meta name="twitter:card" content="summary_large_image">
    <meta name="theme-color" content="#fffdf4">
    <link rel="icon" href="assets/favicon.svg" type="image/svg+xml">
    <link rel="preload" href="assets/fonts/ReadexPro-latin.woff2" as="font" type="font/woff2" crossorigin>
    <link rel="stylesheet" href="assets/site.css?v=#{VER}">
    <script>document.documentElement.classList.add('js')</script>
    <script src="assets/site.js?v=#{VER}" defer></script>
    </head>
  HTML
end

def side_foot
  %(<div class="side-foot"><a href="#{CV}" target="_blank" rel="noopener">CV <span aria-hidden="true">↗</span></a><a href="mailto:#{EMAIL}">#{EMAIL}</a></div>)
end

def stage_end(nxt)
  <<~HTML
    <footer class="end">
          <a class="next" href="#{nxt[0]}"><span>Next</span><strong>#{h(nxt[1])}</strong><i aria-hidden="true">→</i></a>
          <div class="contact">
            <p>Let’s work together</p>
            <a href="mailto:#{EMAIL}">#{EMAIL}</a>
          </div>
          <p class="copy">© #{YEAR} #{NAME}<a href="#top">Back to top ↑</a></p>
        </footer>
  HTML
end

# ---------------------------------------------------------------- pages projets
PAGES.each_with_index do |pg, pi|
  items = M[pg[:key]]
  nxt = PAGES[(pi + 1) % PAGES.size]
  nxt = pi == PAGES.size - 1 ? ['index.html', 'All projects'] : [nxt[:file], nxt[:title]]
  plist = pg[:projects].each_with_index.map do |p, n|
    <<~HTML
      <li>
              <a href="##{p[:slug]}" data-spy="#{p[:slug]}"><span class="n">#{format('%02d', n + 1)}</span><span class="t">#{h(p[:name])}</span></a>
              <div class="d"><div><p class="meta">#{h(p[:meta])}</p>#{p[:desc].map { |d| "<p>#{h(d)}</p>" }.join}</div></div>
            </li>
    HTML
  end.join('      ')
  sections = pg[:projects].each_with_index.map do |p, n|
    <<~HTML
      <section class="project" id="#{p[:slug]}" aria-labelledby="t-#{p[:slug]}">
            <header class="project-head">
              <p class="idx">#{format('%02d', n + 1)} / #{format('%02d', pg[:projects].size)}</p>
              <h2 id="t-#{p[:slug]}">#{h(p[:name])}</h2>
              <p class="meta">#{h(p[:meta])}</p>
              #{p[:desc].map { |d| "<p>#{h(d)}</p>" }.join("\n          ")}
            </header>
            #{grid(p)}
          </section>
    HTML
  end.join("\n      ")
  desc = "#{pg[:title]} — #{pg[:projects].map { |p| p[:name] }.join(', ')}. Portfolio of #{NAME}."
  html = head("#{pg[:title]} — #{NAME}", desc, img(pg[:projects][0][:cover])) + <<~HTML
    <body class="work" id="top">
    <a class="skip" href="#main">Skip to content</a>
    <div class="shell">
      <aside class="side">
        #{brand(pg[:file])}
        #{nav(pg[:file])}
        <div class="side-body">
          <h1>#{h(pg[:title])}</h1>
          <ol class="plist">
            #{plist}</ol>
        </div>
        #{side_foot}
      </aside>
      <main class="stage" id="main">
        #{sections}
        #{stage_end(nxt)}
      </main>
    </div>
    <dialog class="zoom" aria-label="Image viewer"><button class="zoom-close" type="button" aria-label="Close">Close ✕</button><button class="zoom-prev" type="button" aria-label="Previous image">←</button><img alt=""><button class="zoom-next" type="button" aria-label="Next image">→</button></dialog>
    </body>
    </html>
  HTML
  File.write(File.join(ROOT, pg[:file]), html)
  puts "✓ #{pg[:file]}"
end

# ---------------------------------------------------------------- accueil
n = 0
all = PAGES.flat_map { |pg| pg[:projects].map { |p| [pg, p] } }
rows = all.sort_by { |_, p| HOME_ORDER.index(p[:slug]) || 99 }.map do |pg, p|
  n += 1
  c = "assets/img/home-#{p[:slug]}.webp"
  ar = format('%.4f', HOME_AR[p[:slug]] || 1.5)
  <<~HTML
    <li><a href="#{pg[:file]}##{p[:slug]}" data-cover="#{c}" data-ar="#{ar}">
            <img class="thumb" src="#{c}" alt="" style="aspect-ratio:#{ar}#{HOME_MOBILE_AR[p[:slug]] ? ";--mar:#{HOME_MOBILE_AR[p[:slug]]}" : ""}" loading="#{n < 3 ? 'eager' : 'lazy'}" decoding="async">
            <span class="n">#{format('%02d', n)}</span><span class="name">#{h(p[:name])}</span><span class="cat">#{h(pg[:title])}</span>
          </a></li>
  HTML
end.join('      ')

# grille « bento » : mêmes projets, même ordre, un bloc image par projet
k = 0
boxes = all.sort_by { |_, p| HOME_ORDER.index(p[:slug]) || 99 }.map do |pg, p|
  k += 1
  col, row, big = BENTO[p[:slug]] || ['auto', 'auto', false]
  # visuel propre à la grille s'il existe (assets/img/bento-<projet>.jpg), sinon celui de l'aperçu de la liste
  pic = Dir[File.join(ROOT, 'assets', 'img', "bento-#{p[:slug]}.*")].first
  pic = pic ? "assets/img/#{File.basename(pic)}?v=#{File.mtime(pic).to_i.to_s(36)}" : "assets/img/home-#{p[:slug]}.webp"
  <<~HTML
    <a class="box#{big ? ' big' : ''}" href="#{pg[:file]}##{p[:slug]}" style="--c:#{col};--r:#{row}">
            <img src="#{pic}" alt="" loading="#{k < 3 ? 'eager' : 'lazy'}" decoding="async">
            <span class="cap"><span class="n">#{format('%02d', k)}</span><span class="name">#{h(p[:name])}</span><span class="cat">#{h(pg[:title])}</span></span>
          </a>
  HTML
end.join('      ')

home = head("#{NAME} — Portfolio", "Portfolio of #{NAME} — branding, art direction, editorial and motion design.", img('1c04042c-c32d')) + <<~HTML
  <body class="home" id="top">
  <a class="skip" href="#main">Skip to content</a>
  <div class="shell">
    <aside class="side">
      #{brand('index.html')}
      #{nav('index.html')}
      <div class="side-body hello">
        <h1>Zoé<br>Mossino</h1>
        <div class="bio">#{INTRO.each_with_index.map { |t, i| "<p>#{i.zero? ? t.sub('Bonjour ! ', 'Bonjour ! <a class="about-btn about-in" href="about.html">About me <span aria-hidden="true">→</span></a><br class="m-br">').sub('Zazou', '<a class="zz" href="about.html"><i>Zazou</i></a>') : t}</p>" }.join}<a class="about-btn" href="about.html">About me <span aria-hidden="true">→</span></a></div>
      </div>
      #{side_foot}
    </aside>
    <main class="stage" id="main" data-view="grid">
      <script>try{var v=localStorage.getItem('home-view');if(v==='list'||v==='grid')document.getElementById('main').dataset.view=v}catch(e){}</script>
      <div class="kicker"><span>Selected work<span class="cnt"> <i>·</i> #{format('%02d', n)} projects</span></span>
        <div class="views" role="group" aria-label="Display mode">
          <button type="button" data-set-view="grid" aria-label="Grid view"><svg viewBox="0 0 16 16" aria-hidden="true"><rect x="1.5" y="1.5" width="5.5" height="5.5" rx="1"/><rect x="9" y="1.5" width="5.5" height="5.5" rx="1"/><rect x="1.5" y="9" width="5.5" height="5.5" rx="1"/><rect x="9" y="9" width="5.5" height="5.5" rx="1"/></svg>Grid</button>
          <button type="button" data-set-view="list" aria-label="List view"><svg viewBox="0 0 16 16" aria-hidden="true"><path d="M1.5 3.5h13M1.5 8h13M1.5 12.5h13"/></svg>List</button>
        </div>
      </div>
      <div class="bento">
        #{boxes}</div>
      <ol class="index">
        #{rows}</ol>
      <footer class="end">
        <div class="contact">
          <p>Let’s work together</p>
          <a href="mailto:#{EMAIL}">#{EMAIL}</a>
        </div>
        <p class="copy">© #{YEAR} #{NAME}<a href="#{CV}" target="_blank" rel="noopener">CV ↗</a></p>
      </footer>
    </main>
  </div>
  <div class="preview" aria-hidden="true"></div>
  </body>
  </html>
HTML
File.write(File.join(ROOT, 'index.html'), home)
puts '✓ index.html'

# ---------------------------------------------------------------- about
# Page en blocs (« bento ») comme les pages projets : mêmes tuiles, mêmes espacements de 6 px.
A = ABOUT
label = ->(text, color, dark = false) { %(<span class="lbl" style="--lc:#{color}#{dark ? ';--lt:var(--ink)' : ''}">#{h(text)}</span>) }
head_tile = ->(lbl, title, id = nil) { %(<header class="ab-head"#{id ? %( id="#{id}") : ''}>#{lbl}<h2 class="split">#{title}</h2></header>) }
sec_index = [['hello', 'Hello', 'Who I am, in a few words.'], ['expertise', 'What I do', 'Four fields, one eye.'],
             ['path', 'Path', 'Where I work, where I studied.'], ['tools', 'Tools', 'Software I use every day.'],
             ['offscreen', 'Off screen', 'A common point? Let’s talk.']]
about_plist = sec_index.each_with_index.map do |(id, t, d), i|
  %(<li><a href="##{id}" data-spy="#{id}"><span class="n">#{format('%02d', i + 1)}</span><span class="t">#{t}</span></a><div class="d"><div><p>#{h(d)}</p></div></div></li>)
end.join("\n          ")
keywords = A[:keywords].map { |k| "<li>#{h(k)}</li>" }.join
# présentation sans retours à la ligne, liens soulignés de couleur (une couleur de catégorie par lien)
link_n = -1
bio_html = INTRO[1..].map { |t| "<p>#{t.gsub(' <br>', ' ').gsub('<br>', '')}</p>" }.join
# couleur au survol de chaque lien de la présentation : movies orange, disco vert (plus lisible que le bleu sur fond sombre), CBRE rose
LINK_COLORS = ['#ff4800', '#00dc00', '#ff00d9']
bio_html = bio_html.gsub('<a ') { link_n += 1; %(<a style="--uc:#{LINK_COLORS[link_n % LINK_COLORS.size]}" ) }
expertise = A[:expertise].map do |e|
  dark = e[:file] == 'corporate.html' ? ';--ct:var(--ink)' : ''
  tags = e[:tags].each_with_index.map { |t, i| %(<li style="--i:#{i}">#{h(t)}</li>) }.join
  %(<li class="tile xcard" style="--cc:#{CAT_COLOR[e[:file]]}#{dark}">
            <h3><a href="#{e[:file]}">#{h(e[:title])}<i aria-hidden="true">→</i></a></h3>
            <p class="xt">#{h(e[:text])}</p>
            <ul class="tags">#{tags}</ul>
          </li>)
end.join("\n        ")
entry = ->(cls, years, org, sub, body) {
  %(<article class="xp #{cls}"><p class="yr">#{h(years)}</p><h3>#{h(org)}</h3><p class="sub">#{h(sub)}</p><div class="body">#{body}</div></article>)
}
work = A[:work].map do |w|
  more = w[:link] ? %(<a class="see" href="#{w[:link][0]}">#{h(w[:link][1])} <span aria-hidden="true">→</span></a>) : ''
  entry.call('w', w[:years], w[:org], w[:sector], %(<p class="role">#{h(w[:role])}</p><p>#{h(w[:desc])}</p>#{more}))
end
school = A[:school].map do |s|
  entry.call('s', s[:years], s[:org], s[:place], %(<p class="role">#{h(s[:title])}</p><p>#{h(s[:level])}</p>))
end
# rangées alignées deux à deux : expérience à gauche, formation à droite
path_w = %(<div class="tile xcol w">#{work.join}</div>)
path_s = %(<div class="tile xcol s">#{school.join}</div>)
tool_colors = CAT_COLOR.values
tools = A[:tools].each_with_index.map do |(ab, name, tag), i|
  dark = tool_colors[i % tool_colors.size] == CAT_COLOR['corporate.html'] ? ';--bt:var(--ink)' : ''
  %(<li class="tile tool" style="--tc:#{tool_colors[i % tool_colors.size]}#{dark}"><span class="badge">#{h(ab)}</span><span class="tn">#{tag ? "<em>#{h(tag)}</em>" : ''}#{h(name)}</span></li>)
end.join
interests = A[:interests]
photo_v = File.mtime(File.join(IMG, 'about-photo.jpg')).to_i.to_s(36)

about = head("About — #{NAME}", "About #{NAME} — graphic designer and art director based in Brussels: experience, education and tools.", 'assets/img/about-photo.jpg') + <<~HTML
  <body class="work about" id="top">
  <a class="skip" href="#main">Skip to content</a>
  <div class="shell">
    <aside class="side">
      #{brand('about.html')}
      #{nav('about.html')}
      <div class="side-body ab-side"><div class="side-reach"><p>Let’s work together</p><a class="mail" href="mailto:#{EMAIL}">#{EMAIL}</a><a class="in-link" href="#{A[:linkedin]}" target="_blank" rel="noopener">LinkedIn <span aria-hidden="true">↗</span></a></div></div>
      #{side_foot}
    </aside>
    <main class="stage" id="main">
      <section class="project ab-top" id="hello" aria-label="Hello">
        <div class="tile ab-intro">
          <h2 class="split">#{INTRO[0].sub('Zazou', '<em>Zazou</em>').sub('Bonjour ! My', 'Bonjour ! <br>My')}</h2>
          <div class="hero-bio">#{bio_html}</div>
        </div>
        <figure class="tile ab-photo"><img src="assets/img/about-photo.jpg?v=#{photo_v}" alt="Portrait of #{NAME}, laughing" decoding="async"></figure>
        <div class="tile ab-kw"><div class="kw-reel" aria-hidden="true"><svg class="kw-arrow" viewBox="0 0 16 16"><path d="M1.5 8h12.5M9.5 3.5 14 8l-4.5 4.5"/></svg><ul class="kw-list">#{(A[:keywords] * 3).map { |k| "<li>#{h(k)}</li>" }.join}</ul></div><ul class="kw" aria-label="Keywords">#{keywords}</ul></div>
      </section>

      <section class="project ab-sec" id="expertise" aria-label="What I do">
        #{head_tile.call(label.call('What I do', '#fffdf4', true), 'Four fields, one eye.')}
        <ul class="xgrid">
        #{expertise}</ul>
      </section>

      <section class="project ab-sec" id="path" aria-label="Experience and education">
        <div class="path">
        #{head_tile.call(label.call('Work experience', CAT_COLOR['branding.html']), 'Past &amp; present adventures, future ones loading<span class="dots" aria-hidden="true"><b>.</b><b>.</b><b>.</b></span>', 'experience').sub('class="ab-head"', 'class="ab-head hw"')}
        #{head_tile.call(label.call('Education', CAT_COLOR['art-direction.html']), 'Culture first, then creative direction.', 'education').sub('class="ab-head"', 'class="ab-head hs"')}
        #{path_w}
        #{path_s}
        </div>
      </section>

      <section class="project ab-sec" id="tools" aria-label="Tools">
        #{head_tile.call(label.call('Software skills', CAT_COLOR['corporate.html'], true), 'My everyday toolbox.')}
        <ul class="tools">#{tools}</ul>
      </section>

      <section class="project ab-sec" id="offscreen" aria-label="Off screen">
        <div class="ab-end">
          #{label.call('A common point?', CAT_COLOR['layout.html'])}
          <h2 class="rot-line">Let’s talk about <span class="rot" data-words="#{h(interests.join('|'))}"><span>#{h(interests.first)}</span></span></h2>
          <div class="reach">
            <p>Let’s work together</p>
            <a class="mail" href="mailto:#{EMAIL}">#{EMAIL}</a>
            <a class="in-link" href="#{A[:linkedin]}" target="_blank" rel="noopener">LinkedIn <span aria-hidden="true">↗</span></a>
          </div>
        </div>
      </section>

      <footer class="end ab-foot">
        <p class="copy">© #{YEAR} #{NAME}<a href="#{CV}" target="_blank" rel="noopener">Download my CV ↗</a></p>
      </footer>
    </main>
  </div>
  </body>
  </html>
HTML
File.write(File.join(ROOT, 'about.html'), about)
puts '✓ about.html'

nf = head("Page not found — #{NAME}", 'Page not found.', img('1c04042c-c32d')) + <<~HTML
  <body class="home nf" id="top">
  <div class="shell">
    <aside class="side">
      #{brand('')}
      #{nav('')}
      <div class="side-body hello"><h1>404</h1><p>This page doesn’t exist (anymore).</p></div>
      #{side_foot}
    </aside>
    <main class="stage" id="main"><ol class="index"><li><a href="index.html"><span class="n">←</span><span class="name">Back home</span><span class="cat">All projects</span></a></li></ol></main>
  </div>
  </body>
  </html>
HTML
File.write(File.join(ROOT, '404.html'), nf)
puts '✓ 404.html'

