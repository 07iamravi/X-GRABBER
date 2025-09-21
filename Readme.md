# 🕵️‍♂️ X-GRABBER

X-GRABBER is a **bash-based URL scraper** that pulls domain-related data from **AlienVault OTX**.  
It works in **API mode** (with your API key) and **no-API mode** (public data).  

> 💡 Developed by **MAXX** — [07iamravi](https://github.com/07iamravi)

---

## ✨ Features
- 🔑 Scrape URLs from AlienVault OTX (API & no-API modes).
- 💾 Save & reuse your OTX API key (`~/.xgrabber/config`).
- 📂 Process a **single domain** or **bulk domains** from file.
- 🖊️ Custom output path with `-o` flag.
- 🎨 Clean terminal UI with colors.
- 🧹 Deduplicates results automatically.

---

## ⚙️ Dependencies
Make sure you have:
- `curl`
- `jq`

Install on Debian/Ubuntu:
```bash
sudo apt update && sudo apt install -y curl jq
```

---

## 📥 Installation
```bash
git clone https://github.com/07iamravi/x-grabber.git
cd x-grabber
chmod +x x-grabber.sh
```

---

## 🚀 Usage

### Interactive Mode
Run without arguments:
```bash
./x-grabber.sh
```
You’ll get a menu to:
- Process single domain
- Process multiple domains from file
- Show / set API key
- Quit

---

### CLI Options
```bash
./x-grabber.sh [options]

Options:
  -d <domain>       Process single domain (e.g., example.com)
  -f <file>         Process domains from file (one domain per line)
  -o <outfile>      Write all results to the specified file
  -k <apikey>       Use / store this OTX API key
  -h                Show help
```

---

### Examples
Single domain (default output):
```bash
./x-grabber.sh -d example.com
```

Single domain with custom output file:
```bash
./x-grabber.sh -d example.com -o /tmp/example_urls.txt
```

Multiple domains from file:
```bash
./x-grabber.sh -f domains.txt -o all_urls.txt
```

Provide and store API key:
```bash
./x-grabber.sh -k YOUR_API_KEY
```

---

## 📂 Output
- Default directory: `logs_xgrabber/`
- Default file: `logs_xgrabber/output.txt`
- With `-o`, results are saved at the given path.

---

## 🔑 API Key
- Using an OTX API key gives **more complete results**.
- Get a free API key from: [AlienVault OTX](https://otx.alienvault.com/).
- Stored at: `~/.xgrabber/config` (with `600` permissions).

---

## 👨‍💻 Author
- **Developer:** MAXX  
- **GitHub:** [07iamravi](https://github.com/07iamravi)

---

## ⚠️ Disclaimer
X-GRABBER is for **educational and security research purposes only**.  
Do **not** use it on domains you don’t own or lack explicit permission to test.  
The author and contributors are not responsible for misuse.

---

