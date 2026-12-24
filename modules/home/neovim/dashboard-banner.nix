{ c, pkgs }:
pkgs.writeText "nvim-dashboard.svg" ''
  <svg xmlns="http://www.w3.org/2000/svg" width="520" height="440" viewBox="0 0 520 440">
    <defs>
      <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="${c.mantle}"/>
        <stop offset="52%" stop-color="${c.surface0}"/>
        <stop offset="82%" stop-color="${c.peach}" stop-opacity="0.45"/>
        <stop offset="100%" stop-color="${c.yellow}" stop-opacity="0.55"/>
      </linearGradient>
      <radialGradient id="sunGlow" cx="50%" cy="50%" r="50%">
        <stop offset="0%" stop-color="${c.yellow}" stop-opacity="0.95"/>
        <stop offset="42%" stop-color="${c.peach}" stop-opacity="0.5"/>
        <stop offset="100%" stop-color="${c.peach}" stop-opacity="0"/>
      </radialGradient>
      <linearGradient id="fujiBody" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="${c.surface2}"/>
        <stop offset="100%" stop-color="${c.surface0}"/>
      </linearGradient>
      <linearGradient id="fujiSnow" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="${c.rosewater}"/>
        <stop offset="100%" stop-color="${c.subtext1}"/>
      </linearGradient>
      <linearGradient id="water" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="${c.surface1}"/>
        <stop offset="48%" stop-color="${c.surface0}"/>
        <stop offset="100%" stop-color="${c.mantle}"/>
      </linearGradient>
      <clipPath id="frame">
        <rect x="8" y="8" width="504" height="424" rx="28" ry="28"/>
      </clipPath>
    </defs>
    <rect width="520" height="440" fill="${c.base}"/>
    <g clip-path="url(#frame)">
      <rect x="8" y="8" width="504" height="424" fill="url(#sky)"/>
      <circle cx="358" cy="112" r="112" fill="url(#sunGlow)"/>
      <circle cx="358" cy="112" r="34" fill="${c.yellow}"/>
      <path d="M 46 116 Q 68 92 104 98 Q 124 78 156 92 Q 180 94 186 116 Z" fill="${c.subtext0}" opacity="0.28"/>
      <path d="M 382 162 Q 402 144 432 148 Q 450 134 476 146 Q 492 150 496 164 Z" fill="${c.peach}" opacity="0.24"/>
      <path d="M 8 302 L 105 228 L 188 274 L 280 236 L 385 268 L 462 222 L 512 272 L 512 308 L 8 308 Z" fill="${c.surface1}" opacity="0.72"/>
      <path d="M 48 308 Q 168 238 228 144 L 264 144 Q 324 238 448 308 Z" fill="url(#fujiBody)"/>
      <path d="M 228 144 L 264 144 Q 282 174 298 194 L 278 183 L 262 201 L 246 185 L 230 201 L 214 183 L 194 194 Q 210 174 228 144 Z" fill="url(#fujiSnow)"/>
      <path d="M 8 308 L 8 282 L 96 294 L 160 308 Z" fill="${c.mantle}" opacity="0.88"/>
      <path d="M 392 308 L 456 286 L 512 276 L 512 308 Z" fill="${c.mantle}" opacity="0.88"/>
      <rect x="412" y="250" width="48" height="7" rx="2.5" fill="${c.red}"/>
      <rect x="418" y="263" width="36" height="4.5" fill="${c.red}"/>
      <rect x="423" y="257" width="5.5" height="38" fill="${c.red}"/>
      <rect x="444" y="257" width="5.5" height="38" fill="${c.red}"/>
      <rect x="8" y="306" width="504" height="126" fill="url(#water)"/>
      <path d="M 96 308 Q 186 356 228 408 L 264 408 Q 306 356 402 308 Z" fill="${c.mantle}" opacity="0.45"/>
      <rect x="326" y="318" width="64" height="5.5" rx="2.5" fill="${c.yellow}" opacity="0.82"/>
      <rect x="336" y="334" width="44" height="5" rx="2.5" fill="${c.peach}" opacity="0.68"/>
      <rect x="344" y="352" width="28" height="4.5" rx="2" fill="${c.peach}" opacity="0.48"/>
      <rect x="350" y="370" width="16" height="4" rx="2" fill="${c.yellow}" opacity="0.34"/>
      <rect x="416" y="318" width="40" height="5" rx="2" fill="${c.red}" opacity="0.58"/>
      <rect x="423" y="335" width="26" height="4" rx="2" fill="${c.red}" opacity="0.36"/>
      <rect x="224" y="388" width="44" height="4" rx="2" fill="${c.subtext0}" opacity="0.24"/>
      <rect x="132" y="325" width="46" height="4" rx="2" fill="${c.subtext0}" opacity="0.32"/>
      <rect x="10" y="10" width="500" height="420" rx="26" ry="26" fill="none" stroke="${c.overlay0}" stroke-width="3"/>
    </g>
  </svg>
''
