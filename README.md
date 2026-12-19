# TCL Eggdrop

kumpulan script eggdrop yang gw pake di dalnet, kebanyakan buat channel #fyp sama #bola.
silakan ambil, pake, ubah sesuka lu. kalo rusak ya benerin sendiri wkwk

## cara pake

simpan dulu [serbaserbiserbu.tcl](serbaserbiserbu.tcl) di folder `scripts/`, terus tambahin di config:

```
source scripts/serbaserbiserbu.tcl
```

habis itu baru source script yang lu mau, contoh:

```
source scripts/kurs.tcl
```

tiap script ada keterangan di atasnya, perintahnya apa, apikeynya ganti di mana, flag channelnya apa.
yang pake API ningkelle.id, apikey gratisnya minta lewat https://ningkelle.id/contact/

## isinya

- `accuweather.tcl` — .aw cuaca dari AccuWeather, lumayan lengkap
- `autoadzan.tcl` — pengingat adzan otomatis, lokasi jakarta
- `autonews.tcl` — berita otomatis detik, totabuan, gsmarena
- `cekresi.tcl` — .cekresi lacak paket, sekalian cek tarif
- `chanlimit.tcl` — limit channel ngikutin jumlah member
- `dnslist.tcl` — .dns sama .mx
- `dwhois.tcl` — .dwhois info domain
- `googlesearch.tcl` — .google sama .img
- `infocountry.tcl` — .co info negara
- `infogempa.tcl` — .gempa info gempa dari BMKG
- `ipapi.tcl` — .ip info alamat IP
- `kurs.tcl` — .kurs kurs mata uang
- `liriklagu.tcl` — .lirik lirik lagu
- `macvendor.tcl` — .mac vendor dari mac address
- `hadis.tcl` — .hadis hadits per perawi
- `openweather.tcl` — .wt cuaca dari OpenWeather
- `quran.tcl` — .quran ayat, tafsir, cari, random
- `serbaserbiserbu.tcl` — ini wajib, isinya antiflood sama kawan-kawannya
- `tvmaze.tcl` — .tv info serial, .tvtoday jadwal hari ini
- `sslcheck.tcl` — .ssl cek sertifikat SSL
- `tinyurl.tcl` — .tiny pendekin link
- `waktu-adzan.tcl` — .adzan jadwal shalat
- `wikipedia.tcl` — .wiki ringkasan wikipedia
- `ytinfo.tcl` — info video youtube otomatis dari link
- `youtubesearch.tcl` — .yt cari video youtube
- `zodiak.tcl` — .zodiak ramalan hari ini

## catatan

scriptnya gw ketik manual di notepad, jadi polanya agak acak-acakan. itu emang pola gw.
