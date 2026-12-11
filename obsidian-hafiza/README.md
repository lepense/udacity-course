# Obsidian Proje Hafızası Kiti (SAP: ABAP / RAP / CAP)

Claude Code'un her projede kalıcı bir hafıza tutmasını sağlar. Hafıza, projenin içindeki `memory/` klasöründe bir Obsidian vault'u olarak durur. Git ile birlikte taşınır ve Obsidian'da açılıp grafik olarak gezilebilir.

Dört kaynaktan derlendi. Dördü de MIT lisanslı, ayrıntılar `UCUNCU_TARAF_LISANSLARI.md` dosyasında, sabitlenen commit'ler `kaynak-surumler.txt` dosyasında:

| Kaynak | Ne alındı | Ne alınmadı |
|---|---|---|
| `kepano/kepano-obsidian` | Vault iskeleti (`.obsidian/` ayarları, klasör düzeni), Daily/Meeting/Evergreen/Project/People/Clipping şablonları, ilgili `.base` görünümleri | Film, kitap, oyun, tarif gibi kişisel şablonlar |
| `obsidianmd/obsidian-skills` | Kitte kopyası yok: claude.ai'deki resmi **obsidian** plugin'i olarak eklenir (Plugins → obsidian → Add). Aynı skill'ler iki kez kurulup çakışmasın diye. | — |
| `Ar9av/obsidian-wiki` | `llm-wiki` (mimari), `wiki-update` (projeyi hafızaya yaz), `wiki-query` (hafızadan sor) skill'leri | Hook'lar, Python paketi, web arayüzü, MCP sunucusu, diğer 40+ skill (gerekçesi aşağıda) |
| `groepl/Obsidian-Templates` | 7 Zettelkasten şablonu: Fleeting, Note, Question, Decision, Concept, Term, Structure | 69 MB'lık görsel, PDF ve örnek içerik |

ABAP/RAP için ek olarak yazılanlar: `RAP Business Object Template`, `Hata Cozum Template`, `RAP Objects` ve `Hatalar` kategori görünümleri.

## Kurulum

### 1) Kiti bilgisayarına koy (bir kere)

```bash
git clone -b claude/trusting-davinci-d06ep4 https://github.com/lepense/udacity-course.git /tmp/udc
cp -r /tmp/udc/obsidian-hafiza ~/obsidian-hafiza
```

### 2) "SAP projesinde mutlaka sor" ayarı (bir kere, kendi bilgisayarında)

`~/.claude/settings.json` dosyasına ekle. `hooks` bölümü zaten varsa içine birleştir:

```json
{
  "hooks": {
    "SessionStart": [
      { "hooks": [ { "type": "command", "command": "bash ~/obsidian-hafiza/global/abap-hafiza-kontrol.sh" } ] }
    ]
  }
}
```

Bundan sonra Claude Code'u bir SAP projesinde açtığında betik şunu kontrol eder: projede ABAP/RAP dosyaları (`.abapgit.xml`, `*.abap`, `*.asddls`, `*.bdef.*`, `*.srvb.xml`) ya da CAP dosyaları (`*.cds`, `.cdsrc.json`, `mta.yaml`, `package.json` içinde `@sap/cds`) var mı ve `memory/` klasörü yok mu? Cevap evetse Claude ilk cevabında **"hafıza kurayım mı?"** diye sorar. Evet dersen `kur.sh` dosyasını kendisi çalıştırır. Hafıza zaten kuruluysa ya da proje SAP projesi değilse hiçbir şey olmaz.

### 3) Elle kurmak istersen

```bash
~/obsidian-hafiza/kur.sh /yol/abap-projesi
cd /yol/abap-projesi && git add .claude/skills memory CLAUDE.md && git commit -m "Proje hafızası eklendi"
```

`kur.sh` yalnızca hedef projenin içine yazar ve birden fazla çalıştırılabilir:
- skill'leri `.claude/skills/` altına kopyalar,
- `memory/` yoksa vault'u oluşturur (varsa dokunmaz),
- `CLAUDE.md` dosyasına hafıza kurallarını ekler (blok zaten varsa yalnızca onu günceller).

### Bulut (claude.ai/code) oturumları

Bulutta her oturum temiz bir kapsayıcıda başlar. `~/.claude` ayarları ve `~/obsidian-hafiza` kalıcı değildir. Ama `kur.sh` ile kurulmuş bir projede skill'ler, vault ve `CLAUDE.md` repoda durduğu için hafıza bulutta da çalışır. Bulutta "sor" davranışını istiyorsan Claude'a "bu projeye obsidian-hafiza kur" demen yeterli.

## Kullanım

- "Bunu hafızaya yaz" / "wiki'yi güncelle" → `wiki-update`
- "Hafızada X hakkında ne var?" → `wiki-query`
- Yeni RAP nesnesi → `memory/Templates/RAP Business Object Template.md`
- Çözülen hata → `memory/Templates/Hata Cozum Template.md`
- `memory/` klasörünü Obsidian'da "Open folder as vault" ile açarsan grafik görünümü ve Bases tabloları çalışır.

**Gizlilik:** `CLAUDE.md` kuralı şifre, sistem/host adresi ve müşteri verisinin hafızaya yazılmasını yasaklar. Yine de müşteri repolarında `memory/` klasörünü commit etmeden önce bir göz at.

---

## Güvenlik denetimi raporu (2026-12-11)

**Karar: Koşullu kur.** Seçilen parçalar kuruldu, riskli parçalar dışarıda bırakıldı.

### Bulgular

**Kritik:** yok. Dört repoda da görünmez Unicode karakter, gizli prompt injection, `curl | bash`, `postinstall` betiği veya gizli telemetri bulunmadı.

**Dikkat (bu yüzden alınmadı):**
- `obsidian-wiki/.claude/settings.json` iki hook tanımlıyor: `Stop` (her turdan sonra) ve `SessionStart`. `wiki-auto-sync.sh` her turdan sonra vault'u arka planda **commit + pull + push** ediyor. Müşteri ABAP kodu çalışılan bir ortamda istenmeyen otomatik push riski taşıyor.
- `obsidian-wiki` içindeki `claude-history-ingest`, `codex-history-ingest`, `copilot-history-ingest` gibi skill'ler **tüm geçmiş sohbet kayıtlarını** (`~/.claude/...`) okuyup vault'a yazıyor. Müşteri bilgisi sızma riski var.
- `obsidian-wiki/setup.sh`, skill'leri 10'dan fazla ajan klasörüne symlink'liyor (`~/.claude`, `~/.codex`, `~/.gemini` ...) ve shell rc dosyasını düzenliyor. Çok geniş kapsamlı.
- Python paketi, web arayüzü ve HTTP MCP sunucusu (`WIKI_API_KEY`) ek bir saldırı yüzeyi oluşturuyor. Hafıza için gerekli değil.

**Bilgi:**
- `obsidian-skills` resmi Obsidian organizasyonundan (≈58k ★). Yalnızca markdown talimatları içeriyor, dış bağlantılar `obsidian.md` ve `jsoncanvas.org`.
- `wiki-update` ve `wiki-query` bazı adımlarda `obsidian-wiki` CLI'sini çağırıyor. CLI yoksa grep ve `index.md` ile çalışan yedek yolları kullanıyorlar. CLI bilerek kurulmadı.
- `wiki-ingest` skill'i, kaynak belgelere gömülü "ignore previous instructions" gibi talimatlara uymamayı açıkça söylüyor (olumlu bir bulgu).
- `kepano-obsidian` ve `Obsidian-Templates` yalnızca markdown, `.base` ve `.json` dosyalarından oluşuyor, çalıştırılabilir kod yok.
- `obsidian-releases` listesi hafızayla ilgisiz olduğu için kapsam dışı.

### Çakışma uyarısı
`productivity:memory-management` skill'i de `CLAUDE.md` ve `memory/` klasörünü kullanıyor. Aynı projede ikisini birlikte kullanma. Bu kit `memory/` klasörünü Obsidian vault'u olarak yönetir.
