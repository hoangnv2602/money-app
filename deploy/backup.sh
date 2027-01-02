#!/bin/sh
# Sao lưu database và ảnh đính kèm, giữ 14 bản gần nhất: ./backup.sh /thư/mục/sao/lưu
set -eu
folder=${1:?Thiếu thư mục sao lưu}
mkdir -p "$folder"
folder=$(cd "$folder" && pwd)
cd "$(dirname "$0")"
umask 077
stamp=$(date +%Y%m%d-%H%M%S)
# Ghi ra tên tạm trước: hỏng giữa chừng thì không để lại một bản trông như đã xong.
docker compose exec -T db pg_dump -U supperapp -Fc supperapp > "$folder/.db.part"
docker compose exec -T api tar -C /photos -cf - . > "$folder/.photos.part"
mv "$folder/.db.part" "$folder/db-$stamp.dump"
mv "$folder/.photos.part" "$folder/photos-$stamp.tar"
for kind in db photos; do
  ls -1t "$folder/$kind"-* | tail -n +15 | while read -r old; do rm -- "$old"; done
done
echo "Xong: $folder/db-$stamp.dump"
