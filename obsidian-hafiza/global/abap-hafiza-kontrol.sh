#!/usr/bin/env bash
# Claude Code SessionStart hook'u.
# Proje bir SAP (ABAP/RAP veya CAP) projesiyse ve memory/ vault'u yoksa Claude'a
# "kullanıcıya hafıza kurmak isteyip istemediğini sor" talimatı verir.
# Hafıza zaten varsa ya da proje SAP projesi değilse hiçbir şey yazmaz.
# Dosya silmez, ağa çıkmaz, yalnızca okur.

dizin="${CLAUDE_PROJECT_DIR:-$PWD}"
kit="${OBSIDIAN_HAFIZA_KIT:-$HOME/obsidian-hafiza}"

[[ -d "$dizin/memory" ]] && exit 0

# ABAP/RAP: abapGit, ABAP kaynakları, CDS, behavior definition, service binding
# CAP: .cds modelleri, .cdsrc.json, mta.yaml, package.json içinde @sap/cds
abap=$(find "$dizin" -maxdepth 6 -not -path '*/.git/*' -not -path '*/node_modules/*' \
  \( -name '.abapgit.xml' -o -name '*.abap' -o -name '*.asddls' -o -name '*.acds' \
     -o -name '*.bdef.*' -o -name '*.asbdef' -o -name '*.srvb.xml' -o -name '*.srvd.*' \
     -o -name '*.cds' -o -name '.cdsrc.json' -o -name 'mta.yaml' \) \
  -print -quit 2>/dev/null)
if [[ -z "$abap" && -f "$dizin/package.json" ]] && grep -q '"@sap/cds' "$dizin/package.json"; then
  abap="package.json (@sap/cds)"
fi

[[ -z "$abap" ]] && exit 0

cat <<EOF
[obsidian-hafiza] Bu bir SAP (ABAP/RAP/CAP) projesi (bulunan: ${abap#$dizin/}) ve proje hafızası (memory/ vault) KURULU DEĞİL.
Kullanıcının ilk mesajına cevap vermeden önce, cevabının başında tek satırla şunu sor:
"Bu SAP projesi için Obsidian proje hafızasını (memory/ vault + skill'ler) kurayım mı?"
- Evet derse: \`bash "$kit/kur.sh" "$dizin"\` komutunu çalıştır, sonra kullanıcının asıl isteğine devam et.
- Hayır derse: bu oturumda bir daha sorma.
Bu soruyu atlama.
EOF
