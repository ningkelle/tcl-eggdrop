##### Kurs
## .kurs <mata-uang> [mata-uang-target] [jumlah]
## Data dari API ningkelle.id (action=kurs), ganti apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
## Format jumlah ala Indonesia: titik = ribuan (65.000 = 65000), koma = desimal (65.000,28 = 65000.28)
## Contoh: .kurs usd | .kurs usd 65.000 | .kurs usd idr 5
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT, commify, useragent)
set apikey "nk_xxxxxxxx"
setudef flag currency
bind pub - .kurs pub:apikurs
proc pub:apikurs {n u h c t} {
 if {![channel get $c currency]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [string toupper [formattedTXT $t]]; if {$t == ""} {putquick "privmsg $c :.kurs <mata-uang> <mata-uang-target> <jumlah> \0034-\003 .kurs usd idr 5"; return}
 set from [lindex [split $t] 0]; set to [lindex [split $t] 1]; set value [lindex [split $t] 2]; set kursdef "IDR"
 if {$value != ""} {
  if {![regexp {^[0-9]} $value]} {putquick "privmsg $c :\0034ERROR:\003 format salah. Contoh: .kurs usd idr 5"; return}
 } else {set value 1}
 if {[regexp {^[0-9]} $to]} {
  set value $to; set kurs ""; if {$kurs == ""} {set to $kursdef} else {set to $kurs}
 } elseif {$to == ""} {
  set kurs ""; if {$kurs == ""} {set to $kursdef} else {set to $kurs}
 }
 if {$value == "0"} {putquick "privmsg $c :Apa kamu tidak punya uang?"; return}
 if {[regexp {[,]} $to]} {putquick "privmsg $c :\0034ERROR:\003 format salah. Contoh: .kurs usd idr 5.21"; return}
 if {[regexp {^[0-9]} $from]} {putquick "privmsg $c :\0034ERROR:\003 format salah. Contoh: .kurs usd idr 5"; return}
 if {[string equal -nocase $to $from]} {putquick "privmsg $c :\0034ERROR:\003 format salah. Contoh: .kurs usd idr 5"; return}
 set q [http::formatQuery action kurs amount $value from $from to $to]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" --connect-timeout 5 -m 30 --retry 3 --retry-delay 2 -L -4 -s "https://ningkelle.id/tools/api.php?$q" 2>/dev/null} apidata
 if {[catch {set apijson [json::json2dict $apidata]}]} {putquick "privmsg $c :\0034ERROR:\003 gagal baca API kurs"; return}
 if {![dict exists $apijson status] || [dict get $apijson status] ne "success"} {
  set errmsg "gagal ambil kurs dari API"
  if {[dict exists $apijson message] && [dict get $apijson message] ne ""} {set errmsg [dict get $apijson message]}
  putquick "privmsg $c :\0034ERROR:\003 $errmsg"; return
 }
 set d [dict get $apijson data]
 set rate [dict get $d rate_1_unit]
 set amt [dict get $d amount]
 set hasil_raw [dict get $d result]
 set upd [dict get $d last_update]
 set apisuffix " - ningkelle.id"
 if {$upd ne "" && $upd ne "N/A"} {set apisuffix " - ningkelle.id (Update: $upd)"}
 if {$rate >= 0.01} {
  set for_one_disp [commify [expr {double(round(100*$rate))/100}]]
 } else {
  set for_one_disp [string trimright [string trimright [format "%.8f" $rate] "0"] "."]
 }
 if {$hasil_raw >= 1000} {
  set hasil_disp [commify [expr {round($hasil_raw)}]]
 } else {
  set hasil_disp [format "%.2f" $hasil_raw]
 }
 if {$amt == 1} {putquick "privmsg $c :[commify $amt] $from \0034=\003 $for_one_disp $to$apisuffix"} else {
  putquick "privmsg $c :[commify $amt] $from \0034=\003 $hasil_disp $to (1 $from \0034=\003 $for_one_disp $to)$apisuffix"
 }
}
putlog "+++ KURS TCL Loaded..."
