#!/bin/zsh
# サポート・プライバシーのページに、要ることが書いてあるかと、値段や種類の数がアプリ(otogeshiki-ios)と合うかを確かめる。使い方: zsh check.sh
cd "${0:A:h}"; ng=0
for i in 'id="privacy"' 'id="support"' 'id="privacy-en"' 'id="support-en"' 'id="contact"' 'appkaoritateda@gmail.com' icon.png \
  録音も保存もしません 'never recorded' 'Shazam へ送り' 'Apple’s Shazam' 「ミュージック」 'Music app' ビデオを保存 'Save Video' 10秒 'ten seconds' 買い切り 'one-time purchase' \
  150円 300円 500円 1,000円 引かれません 'stays the same' 購入を復元 'Restore Purchases' 30秒ずつ '30 seconds' 運転する人 'driver must not' 配色9種 '9 palettes' 絵19種 'the 19 ' 光芒と海 'Sunbeams and Sea'; do
  grep -qF -- "$i" index.html || { print "NG: 「$i」がない"; ng=1; }
done
python3 -I - <<'P' || ng=1
import json, re, sys
s = open('index.html').read(); a = '../otogeshiki-ios/Otogeshiki/'
p = {x['productID']: x['displayPrice'] for x in json.load(open(a + 'Products.storekit'))['products']}
lock = open(a + 'Lock.swift').read()
want = {'otogeshiki.full': '1000', 'otogeshiki.colors': '300'}
bad = [k for k, v in p.items() if float(v) != float(want.get(k, 500 if '.pack.' in k else 150))]
if len(p) != 32 or bad: print('NG: 値段がアプリと違う', len(p), bad); sys.exit(1)
if 'static let seconds = 30 ' not in lock: print('NG: ためせる時間が30秒ではない'); sys.exit(1)
P
grep -q '（公開する日）' index.html && print "まだ下書き: 「制定」の日付が入っていない(公開するときに日本語と英語の2か所を直す)"
[ $ng = 0 ] && print "check: PASS" || { print "check: FAIL"; exit 1; }
