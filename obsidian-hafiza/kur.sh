#!/usr/bin/env bash
# Obsidian hafıza kitini bir projeye kurar.
#   Kullanım: ./kur.sh /yol/abap-projesi
# Yaptıkları (hepsi hedef projenin içinde, tekrar çalıştırmak güvenli):
#   1. Skill'leri <proje>/.claude/skills/ altına kopyalar (varsa üzerine yazar)
#   2. <proje>/memory/ yoksa vault şablonunu oluşturur (varsa dokunmaz)
#   3. <proje>/CLAUDE.md'ye hafıza kurallarını ekler (zaten varsa günceller)
# Ağ erişimi, hook, sudo veya global ayar değişikliği yoktur.
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HEDEF="${1:-}"
if [[ -z "$HEDEF" || ! -d "$HEDEF" ]]; then
  echo "Kullanım: $0 /yol/proje" >&2; exit 1
fi
HEDEF="$(cd "$HEDEF" && pwd)"

# 1. Skill'ler
mkdir -p "$HEDEF/.claude/skills"
for s in "$KIT"/skills/*/; do
  ad="$(basename "$s")"
  rm -rf "$HEDEF/.claude/skills/$ad"
  cp -r "$s" "$HEDEF/.claude/skills/$ad"
done
echo "✓ Skill'ler: $HEDEF/.claude/skills/ ($(ls "$KIT/skills" | tr '\n' ' '))"

# 2. Vault
if [[ -e "$HEDEF/memory" ]]; then
  echo "• memory/ zaten var, dokunulmadı"
else
  cp -r "$KIT/vault-sablonu" "$HEDEF/memory"
  proje="$(basename "$HEDEF")"
  tarih="$(date +%Y-%m-%d)"
  sed -i.bak "s/{{PROJE}}/$proje/g; s/{{TARIH}}/$tarih/g" "$HEDEF/memory/index.md" "$HEDEF/memory/log.md"
  rm -f "$HEDEF/memory/index.md.bak" "$HEDEF/memory/log.md.bak"
  echo "✓ Vault oluşturuldu: $HEDEF/memory/"
fi

# 3. CLAUDE.md
CM="$HEDEF/CLAUDE.md"
touch "$CM"
if grep -q "obsidian-hafiza:baslangic" "$CM"; then
  # mevcut bloğu yenisiyle değiştir
  awk -v blok="$KIT/claude-md-blogu.md" '
    /obsidian-hafiza:baslangic/ { while ((getline l < blok) > 0) print l; atla=1; next }
    /obsidian-hafiza:bitis/ { atla=0; next }
    !atla { print }' "$CM" > "$CM.tmp" && mv "$CM.tmp" "$CM"
  echo "✓ CLAUDE.md hafıza bloğu güncellendi"
else
  { [[ -s "$CM" ]] && echo; cat "$KIT/claude-md-blogu.md"; } >> "$CM"
  echo "✓ CLAUDE.md'ye hafıza bloğu eklendi"
fi

echo
echo "Bitti. Commit etmeyi unutma: git add .claude/skills memory CLAUDE.md"
