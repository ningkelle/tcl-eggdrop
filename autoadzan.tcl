##### Auto Jadwal Adzan
## .chanset <#channel> +autoadzan
## Jadwal dari API ningkelle.id (action=adzan), ganti lokasi di proc dan apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
set apikey "nk_xxxxxxxx"
setudef flag autoadzan
##### Auto Jadwal Adzan (fixed 2026-10-22: anti-freeze)
bind cron - "* * * * *" autoadzan

proc autoadzan {args} {
 set lokasi "Jakarta"
 set time [unixtime]; set adztime [clock format $time -format "%H:%M"]; set jumat [clock format $time -format "%a"]
 # fast-fail max 10 detik, tanpa retry (cron tiap menit, miss sekali gpp)
 # jadwal via api.php (action=adzan, lokasi=jakarta; geocoding + PrayTimes.js di server)
 if {[catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" -s --connect-timeout 3 --max-time 10 "https://ningkelle.id/tools/api.php?action=adzan&lokasi=jakarta" 2>/dev/null} adzandata] || [string trim $adzandata] eq ""} {return}
 if {[catch {json::json2dict $adzandata} adzanjson] || ![dict exists $adzanjson status]} {return}
 if {[dict get $adzanjson status] ne "success"} {return}
 if {[catch {dict get $adzanjson data timings} data]} {return}
 foreach shalat {Fajr Dhuhr Asr Maghrib Isha} {
  if {[catch {dict get $data $shalat} val]} {set val ""}
  set $shalat $val
 }
 # Hari penting saja (dari api.php field hijri.event; kosong kalau bukan hari istimewa).
 # Tanggal Hijriah TIDAK ditampilkan (7 Des 2026, user: kepanjangan).
 # Ada hari penting: " - Isra' Mi'raj" (strip merah). Tidak ada: "" (strip ikut hilang).
 set hariTxt ""
 if {![catch {dict get $adzanjson data hijri} hijri]} {
  if {[catch {dict get $hijri event} hev]} {set hev ""}
  if {$hev ne ""} {set hariTxt " \00304-\003 $hev"}
 }
 foreach chans [channels] {
  if {[channel get $chans autoadzan] == 1} {
   if {$adztime eq $Dhuhr} {if {$jumat eq "Fri"} {putnow "privmsg $chans :Sekarang waktu \002\00304Adzan Jum'at\003\002 untuk wilayah \002$lokasi\002$hariTxt"} else {putnow "privmsg $chans :Sekarang waktu \002\00304Dzuhur\003\002 untuk wilayah \002$lokasi\002$hariTxt"}
   } elseif {$adztime eq $Asr} {putnow "privmsg $chans :Sekarang waktu \002\00304Ashar\003\002 untuk wilayah \002$lokasi\002$hariTxt"
   } elseif {$adztime eq $Maghrib} {putnow "privmsg $chans :Sekarang waktu \002\00304Maghrib\003\002 untuk wilayah \002$lokasi\002$hariTxt"
   } elseif {$adztime eq $Isha} {putnow "privmsg $chans :Sekarang waktu \002\00304Isya\003\002 untuk wilayah \002$lokasi\002$hariTxt"
   } elseif {$adztime eq $Fajr} {putnow "privmsg $chans :Sekarang waktu \002\00304Shubuh\003\002 untuk wilayah \002$lokasi\002$hariTxt"
   } else {return}
  }
 }
}
putlog "+++ AutoAdzan TCL Loaded (anti-freeze)..."

