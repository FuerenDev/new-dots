#!/bin/bash
set -e

echo "GitHub token girin (https://github.com/settings/tokens):"
read -rs TOKEN
echo

REPO="new-dots"
USER="FuerenDev"

# GitHub'da repo oluştur
curl -s -X POST https://api.github.com/user/repos \
  -H "Authorization: token $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"name\":\"$REPO\",\"private\":false}" | grep -q "\"name\":\"$REPO\"" && echo "Repo oluşturuldu: $USER/$REPO" || echo "Repo oluşturulamadı (zaten var olabilir)"

# Remote ekle ve push
git remote add origin "https://github.com/$USER/$REPO.git" 2>/dev/null || git remote set-url origin "https://github.com/$USER/$REPO.git"
git push -u origin main

echo "Tamam! https://github.com/$USER/$REPO"
