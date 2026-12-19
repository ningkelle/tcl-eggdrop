##### Waktu Adzan
## .adzan <desa/kel/kec/kota> - Ex: .adzan kebon jeruk
## Data dari API ningkelle.id (action=adzan), ganti apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
## .chanset <#channel> +islam
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT, useragent)
set apikey "nk_xxxxxxxx"
setudef flag islam
bind pub - .adzan pub:adzan
proc pub:adzan {n u h c t} {
 if {![channel get $c islam]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set lokasi [string trim [string tolower [formattedTXT $t]]]
 if {$lokasi eq ""} {set lokasi "jakarta"}
 set q [http::formatQuery action adzan lokasi $lokasi]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" --connect-timeout 5 -m 30 --retry 3 --retry-delay 2 -L -4 -s "https://ningkelle.id/tools/api.php?$q" 2>/dev/null} apidata
 if {[catch {set apijson [json::json2dict $apidata]}]} {putquick "privmsg $c :\0034ERROR:\003 gagal baca API adzan"; return}
 if {![dict exists $apijson status] || [dict get $apijson status] ne "success"} {
  set errmsg "gagal ambil jadwal dari API"
  if {[dict exists $apijson message] && [dict get $apijson message] ne ""} {set errmsg [dict get $apijson message]}
  putquick "privmsg $c :\0034ERROR:\003 $errmsg"; return
 }
 set d [dict get $apijson data]
 set LocalizedName [dict get $d lokasi]
 if {[catch {dict get $d admin1} State]} {set State ""}
 set Country [dict get $d country_code]
 set zonawaktu [dict get $d timezone_abbr]
 set utc [dict get $d utc_offset]; regsub -all {:} $utc "" utc
 if {[catch {dict get $d timings} timings]} {return}
 foreach shalat {Imsak Fajr Dhuhr Asr Maghrib Isha} {
  if {[catch {dict get $timings $shalat} val]} {set val "-"}
  set $shalat $val
 }
 putquick "privmsg $c :$LocalizedName, $State, $Country ($utc) \00304-\003 Imsak: \002$Imsak\002 \0034|\003 Subuh: \002$Fajr\002 \0034|\003 Dzuhur: \002$Dhuhr\002 \0034|\003 Ashar: \002$Asr\002 \0034|\003 Maghrib: \002$Maghrib\002 \0034|\003 Isya: \002$Isha\002 $zonawaktu"
}
putlog "+++ Waktu Adzan TCL Loaded..."
