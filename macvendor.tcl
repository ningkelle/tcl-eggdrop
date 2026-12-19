##### MAC Vendor
## .mac <mac-addr>
## Data dari API ningkelle.id (action=mac), ganti apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT, useragent)
set apikey "nk_xxxxxxxx"
setudef flag macvendor
bind pub - .mac pub:macvendor
proc pub:macvendor {n u h c t} {
 if {![channel get $c macvendor]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [lindex [formattedTXT $t] 0]; if {$t == ""} {putquick "privmsg $c :Usage: .mac <mac-addr>"; return}
 set q [http::formatQuery action mac mac $t]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" --connect-timeout 5 -m 30 --retry 3 --retry-delay 2 -L -4 -s "https://ningkelle.id/tools/api.php?$q" 2>/dev/null} apidata
 if {[catch {set apijson [json::json2dict $apidata]}]} {putquick "privmsg $c :\0034ERROR:\003 gagal baca API mac"; return}
 if {![dict exists $apijson status] || [dict get $apijson status] ne "success"} {
  set errmsg "Vendor tidak ditemukan"
  if {[dict exists $apijson message] && [dict get $apijson message] ne ""} {set errmsg [dict get $apijson message]}
  putquick "privmsg $c :[string toupper $t] \00304\u00bb\003 $errmsg"; return
 }
 putquick "PRIVMSG $c :[string toupper $t] \00304\u00bb\003 [dict get [dict get $apijson data] vendor]"
}
putlog "+++ MAC Vendors TCL Loaded..."
