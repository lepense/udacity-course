<!-- obsidian-hafiza:baslangic -->
## Proje hafızası (Obsidian vault)

Bu projenin uzun süreli hafızası `./memory/` klasöründeki Obsidian vault'udur.

- **Vault yolu:** `OBSIDIAN_VAULT_PATH=./memory`. wiki-* skill'lerindeki "Config Resolution Protocol" yerine bu yolu kullan. `.env` ya da `~/.config/obsidian-wiki` arama, kurulum isteme.
- **Oturum başında:** `memory/index.md` ve `memory/log.md` dosyalarının son 20 satırını oku. Konuyla ilgili notlar varsa açmadan önce bunlara bak.
- **Ne yazılır:** Kalıcı bilgiler. Örneğin RAP business object yapısı (CDS view'lar, behavior definition, service binding), mimari kararlar, çözülmüş hatalar ve kök nedenleri, müşteri ya da sistem kısıtları, adlandırma kuralları.
- **Ne yazılmaz:** Şifreler, kullanıcı adları, sistem/host adresleri, müşteriye ait kişisel ya da ticari veriler. Gerekirse `<SİSTEM-DEV>` gibi yer tutucular kullan.
- **Nasıl yazılır:** Obsidian Flavored Markdown (`obsidian-markdown` skill'i). Not başına tek konu, `[[wikilink]]` ile bağlantı. Şablonlar `memory/Templates/` altında. Her değişikliği `memory/log.md` dosyasına tek satırla ekle.
- **Ne zaman yazılır:** Önemli bir karar, çözülen bir hata ya da yeni öğrenilen bir sistem davranışından sonra. Kullanıcı "hafızaya yaz" ya da "wiki'yi güncelle" dediğinde `wiki-update`, "hafızada ne var" diye sorduğunda `wiki-query` skill'ini kullan.
- `obsidian-wiki` CLI kurulu değilse skill'lerin "fallback" yolunu kullan (grep + index.md). Hata verme.
<!-- obsidian-hafiza:bitis -->
