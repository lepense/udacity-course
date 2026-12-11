#!/usr/bin/env bash
# Claude Code SessionStart hook'u.
# Proje bir ABAP/RAP projesiyse ve memory/ vault'u yoksa Claude'a
# "kullanıcıya hafıza kurmak isteyip istemediğini sor" talimatı verir.
# Hafıza zaten varsa ya da proje ABAP değilse hiçbir şey yazmaz.
# Dosya silmez, ağa çıkmaz, yalnızca okur.

dizin="${CLAUDE_PROJECT_DIR:-$PWD}"
kit="${OBSIDIAN_HAFIZA_KIT:-$HOME/obsidian-hafiza}"

[[ -d "$dizin/memory" ]] && exit 0

# ABAP/RAP işaretleri: abapGit, ABAP kaynakları, CDS, behavior definition, service binding
abap=$(find "$dizin" -maxdepth 6 -not -path '*/.git/*' -not -path '*/node_modules/*' \
  \( -name '.abapgit.xml' -o -name '*.abap' -o -name '*.asddls' -o -name '*.acds' \
     -o -name '*.bdef.*' -o -name '*.asbdef' -o -name '*.srvb.xml' -o -name '*.srvd.*' \) \
  -print -quit 2>/dev/null)

[[ -z "$abap" ]] && exit 0

cat <<EOF
[obsidian-hafiza] Bu bir ABAP/RAP projesi (bulunan: ${abap#$dizin/}) ve proje hafızası (memory/ vault) KURULU DEĞİL.
Kullanıcının ilk mesajına cevap vermeden önce, cevabının başında tek satırla şunu sor:
"Bu ABAP/RAP projesi için Obsidian proje hafızasını (memory/ vault + skill'ler) kurayım mı?"
- Evet derse: \`bash "$kit/kur.sh" "$dizin"\` komutunu çalıştır, sonra kullanıcının asıl isteğine devam et.
- Hayır derse: bu oturumda bir daha sorma.
Bu soruyu atlama.
EOF
