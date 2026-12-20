# Kiosk

Ek single-file kiosk app jo browser ko **ek hi website** pe lock kar deta hai, ya users ko unke
assigned apps ka desktop deta hai. Windows ke liye portable **Kiosk.exe** aur download website
bhi isi project se banti hai.

## Kya-kya hai

| Cheez | Kahan | Kaise banti hai |
| --- | --- | --- |
| Product website | `dist/index.html` (root) | `npm run build` |
| Web kiosk | `dist/app/index.html` aur `index.html#/app` | `npm run build` |
| Windows app | `dist/downloads/Kiosk.exe` (+ `.sha256`) | `npm run build:exe` |
| Sab kuch ek baar mein | teeno files | `npm run build:all` |

`Kiosk.exe` ek portable 64-bit Windows launcher hai. Uske andar poora kiosk (single HTML file)
embedded hota hai; chalte waqt woh khud ko `%LOCALAPPDATA%\Kiosk\index.html` pe nikal kar
Microsoft Edge ya Google Chrome me full-screen app window me kholta hai. Na installer chahiye,
na Node.js, na admin rights. `Kiosk.exe --self-test` sirf extract karke verify karta hai.

## Website

Root URL par product website hai — hero, features, dono kiosk types, screenshots, download,
GitHub setup aur FAQ. "Open web kiosk" `/app/` pe le jata hai. Local file (`file://`) se kholo
ya `?url=` / `?pin=` / `?mode=` wala deploy link kholo, to seedha kiosk hi khulta hai — isliye
purane deploy links aur `index.html` se chalne wala kiosk pehle jaise kaam karte hain.

## GitHub pe deploy (website + executable ek saath)

Push karo, phir **Settings → Pages → Source → GitHub Actions**. Workflow khud:

1. `npm ci` aur `npm run build` karta hai (website + web kiosk)
2. MinGW-w64 install karke `npm run build:exe` se **Kiosk.exe** banata hai
3. Phir se build karke website me fresh exe daalta hai
4. `dist/` ko GitHub Pages pe publish karta hai

Live hone ke baad:

```
https://<USERNAME>.github.io/<REPO>/                    website
https://<USERNAME>.github.io/<REPO>/app/                web kiosk
https://<USERNAME>.github.io/<REPO>/downloads/Kiosk.exe download
```

Deploy link (website aur apps dono):

```
https://<USERNAME>.github.io/<REPO>/?url=https%3A%2F%2Fexample.com&pin=4821
https://<USERNAME>.github.io/<REPO>/?mode=apps&pin=4821
```

`Kiosk.exe` unsigned hai, isliye download karne par Windows SmartScreen "More info → Run anyway"
maang sakta hai. Checksum `downloads/Kiosk.exe.sha256` me milta hai.

## Local build

```bash
npm install
npm run dev        # http://localhost:5173/  (site)  aur  /app  (kiosk)
npm run build      # dist/index.html + dist/app/index.html
npm run build:exe  # dist/downloads/Kiosk.exe (pehle build hona chahiye)
npm run build:all  # sab kuch
```

`npm run build:exe` ke liye MinGW-w64 cross-compiler chahiye (Linux/WSL/Git Bash):

```bash
sudo apt-get install gcc-mingw-w64-x86-64 binutils-mingw-w64-x86-64
```

Icon SVG se banaya gaya hai (`scripts/exe/kiosk-icon.svg` → `kiosk.ico`, ImageMagick se). EXE ka
C source `scripts/exe/main.c` me hai; wahan sirf Win32 API aur C runtime use hota hai, koi
extra DLL nahi.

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

## Windows pe auto install (GitHub link se)

Code GitHub pe push hone ke baad har kiosk PC pe sirf ek line chalani hai. PowerShell kholo
(Start menu → PowerShell) aur apne `USERNAME/REPO` ke saath ye paste karo:

```powershell
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'; & ([scriptblock]::Create((iwr -UseBasicParsing 'https://raw.githubusercontent.com/USERNAME/REPO/main/scripts/setup-windows.ps1').Content)) -Repo 'USERNAME/REPO'
```

Yeh script khud hi:

- GitHub se project download karti hai
- Node.js na ho ya purana ho to latest LTS install karti hai (winget se, warna nodejs.org ka MSI)
- `npm ci` (zaroorat ho to `npm install`) aur `npm run build` chalati hai
- bani hui single-file app `%LOCALAPPDATA%\Kiosk\index.html` pe rakhti hai
- Desktop pe **Kiosk** shortcut banati hai jo Edge me fullscreen app window kholta hai

Beech me website URL aur 4-digit PIN poochhegi. Pehle se dene ke liye:

```powershell
... -Repo 'USERNAME/REPO' -Site 'https://example.com' -Pin 4821
```

| Option | Kaam |
| --- | --- |
| `-Site 'https://example.com'` | website kiosk (Option A) |
| `-Site apps` | apps kiosk (sign-in + users + apps, Option B) |
| `-Pin 4821` | exit PIN pehle se set |
| `-Startup` | login pe kiosk khud khule |
| `-NoLaunch` | install ke baad kiosk na khule |
| `-Branch master` | default branch `main` se alag ho |
| `-InstallDir 'D:\Kiosk'` | app file ki jagah badlo |
| `-NonInteractive` | koi sawaal na poochho |

Ya repo clone/download karke **`SETUP-WINDOWS.cmd`** pe double-click karo — wahi script project
folder ke andar se chalti hai.

Zaroori baatein:

- **Repo public hona chahiye** — private repo ho to clone karke `SETUP-WINDOWS.cmd` chalao.
- Har PC pe Node.js ek baar install hota hai aur build hota hai. Uske baad kiosk ke liye Node ki
  zaroorat nahi; `index.html` akeli file kaafi hai.
- Script Windows ke Assigned Access settings nahi badalti; poori device lock ke liye woh alag se
  karni hogi (app ke andar **How it works → Windows kiosk setup**).
- GitHub Pages pe app kholne par **How it works → Windows kiosk setup** me yahee command aur repo
  ka link khud dikhta hai — Pages apna repo pehchaan leta hai.

## Kaise lock hota hai

Site ek nested iframe mein khulti hai jiska sandbox sirf forms, scripts aur same-origin allow
karta hai — pop-ups, downloads aur top navigation band. Upar wale frame ki CSP
`frame-src <site>` hai, to dusri site pe jaane wala koi bhi link browser level pe block ho jata
hai aur app ko pata chal jata hai.
