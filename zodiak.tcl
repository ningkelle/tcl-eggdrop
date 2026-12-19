##### Zodiak
## .zodiak <nama-zodiak>
## Data dari API ningkelle.id (action=zodiak), ganti apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
## .chanset <#channel> +zodiak
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT, useragent)
set apikey "nk_xxxxxxxx"
setudef flag zodiak
bind pub - .zodiak pub:zdk
bind pub - .zdk pub:zdk
proc pub:zdk {n u h c t} {
 if {![channel get $c zodiak]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [lindex [formattedTXT $t] 0]; set t [string tolower $t]; if {$t == ""} {putquick "privmsg $c :.zdk <zodiak>"; return}
 set q [http::formatQuery action zodiak q $t]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" --connect-timeout 5 -m 30 --retry 3 --retry-delay 2 -L -4 -s "https://ningkelle.id/tools/api.php?$q" 2>/dev/null} apidata
 if {[catch {set apijson [json::json2dict $apidata]}] || ![dict exists $apijson status] || [dict get $apijson status] ne "success"} {putquick "privmsg $c :\00304ERROR:\003 No data found"; return}
 set d [dict get $apijson data]
 putquick "privmsg $c :\002\00363[string toupper $t]\003\002 ([dict get $d tanggal]) \0034-\003 Update: [dict get $d update]"
 putquick "privmsg $c :\002\00353Kesehatan :\003\002 [dict get $d kesehatan]"
 putquick "privmsg $c :\002\00353Love :\003\002 \002\037Single :\037\002 [dict get $d love_single] \002\037Couple :\037\002 [dict get $d love_couple]"
 putquick "privmsg $c :\002\00353Karir :\003\002 [dict get $d karir]"
 putquick "privmsg $c :\002\00353Keuangan :\003\002 [dict get $d keuangan]"
}
putlog "+++ Zodiak TCL Loaded..."
