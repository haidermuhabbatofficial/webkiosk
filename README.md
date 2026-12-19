# Kiosk

Ek single-file kiosk app jo browser ko **ek hi website** pe lock kar deta hai. Har device pe khud
start hota hai, aur exit karne ke liye 4-digit PIN maangta hai. Output sirf ek `index.html` hai —
fonts, icons aur images sab usi mein inline hain, isliye kahin bhi chal jata hai.

## Features

- **Ek website lock** — links, redirects aur pop-ups dusri sites pe jaane se block ho jate hain.
- **4-digit exit PIN** — PBKDF2 (600k iterations) se hash hota hai, PIN kabhi save nahi hota.
- **Reload-proof** — tab refresh karo to kiosk band nahi hota.
- **5 galat PIN = 30s cooldown** — cooldown reload ke baad bhi rehta hai.
- **Fullscreen start, wallpaper options, 12/24-hour clock.**
- **Deploy link** — website aur PIN ek URL mein set, phir har system pe ek click.
- **Windows guide** — device-level lock ke liye Assigned Access ke steps app ke andar.

## GitHub pe chalana

### 1. Repo banao aur push karo

```bash
git init
git add .
git commit -m "Kiosk app"
git branch -M main
git remote add origin https://github.com/<USERNAME>/<REPO>.git
git push -u origin main
```

`.gitignore` already `node_modules` aur `dist` ko bahar rakhta hai.

### 2. Pages enable karo

Repo mein jao: **Settings → Pages → Build and deployment → Source → GitHub Actions**.

Workflow `.github/workflows/deploy.yml` already hai. `main` pe push karte hi build hoke deploy ho
jayega. **Actions** tab mein run ka status dikhega.

### 3. Link lo

Deploy hone ke baad site yahan hogi:

```
https://<USERNAME>.github.io/<REPO>/
```

App **relative paths** use karta hai aur sab kuch ek file mein hai, isliye repo name subpath pe
bhi sab theek chalta hai.

## Deploy link — multiple systems

Ek baar link banao, phir har kiosk pe wahi kholo:

1. App kholo → neeche **Deploy** button.
2. Website aur 4-digit PIN daalo → **Copy deploy link**.
3. Har system ke browser mein woh link kholo. Website aur PIN pehle se bharre honge —
   operator ko sirf **Start kiosk** dabana hai.

Link aisa banta hai:

```
https://<USERNAME>.github.io/<REPO>/?url=https%3A%2F%2Fexample.com&pin=8080
```

Do special cases:

| URL parameter | Kya hota hai |
| --- | --- |
| `?url=clock&pin=1234` | Clock sign khud start — signage/display ke liye, koi click nahi |
| `?pin=1234` (url nahi) | PIN sab pe same, website har system pe alag |

## Local chalana

```bash
npm install
npm run dev
```

Build karne ke liye:

```bash
npm run build
```

`dist/index.html` ek hi file hai. Usse USB pe copy karke, email se ya kahin se bhi kholo —
server ki zaroorat nahi.

## Do baatein samajh lo

**PIN device-lock nahi hai.** Browser ka PIN sirf is tab ko protect karta hai. User fullscreen
chod sakta hai, tab band kar sakta hai, ya dusri app pe ja sakta hai. Poora device lock karne ke
liye app ke andar **How it works → Windows kiosk setup** dekho (Windows Assigned Access).

**Website embeddable honi chahiye.** Bahut se sites (`X-Frame-Options: DENY` ya
`frame-ancestors` set karti hain) iframe mein nahi khulti. Aisi site ke liye Windows kiosk mode
use karo. Site khud bhi `frame-ancestors` mein GitHub Pages ka origin allow karna hoga.

## Do kiosk type

**Option A — Website** (`?url=...`): ek hi site, poori screen pe. Single-app kiosk jaisa.

**Option B — Apps** (`?mode=apps`): users sign in karte hain aur unhe sirf unke assigned apps milte
hain — Clock, Calculator, Notes aur aapki websites. Launcher mein **Apps** tab → **Set up** se users
aur apps assign karo. Multi-app kiosk jaisa, par browser ke andar.

Windows ka asli multi-app kiosk Windows Enterprise/Education aur Assigned Access XML maangta hai —
app ke andar **How it works → Windows kiosk setup** mein steps hain.

## Kaise lock hota hai

Site ek nested iframe mein khulti hai jiska sandbox sirf forms, scripts aur same-origin allow
karta hai — pop-ups, downloads aur top navigation band. Upar wale frame ki CSP
`frame-src <site>` hai, to dusri site pe jaane wala koi bhi link browser level pe block ho jata
hai aur app ko pata chal jata hai.
