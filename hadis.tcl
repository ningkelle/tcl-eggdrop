# hadis.tcl - .hadis <perawi> [nomor] / all
# butuh serbaserbiserbu.tcl (antiflood, formattedTXT, newline, commify, nokurung)
# aktifin per channel: .chanset #channel +islam
# apikey gratis: https://ningkelle.id/contact/
set apikey "nk_xxxxxxxx"
setudef flag islam
bind pub - .hadis pub:hadits

proc pub:hadits {n u h c t} {
 if {![channel get $c islam]} {return}; if {[antiflood $h]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set perawi [string tolower [lindex [formattedTXT $t] 0]]
 set nohadits [lindex [formattedTXT $t] 1]
 if {$t == ""} {
  putquick "privmsg $c :.hadis <all/perawi> \0034=\003 daftar nama perawi hadits"
  putquick "privmsg $c :.hadis <nama perawi> \0034=\003 informasi tentang jumlah hadits"
  putquick "privmsg $c :.hadis <nama perawi> <no.hadits> \0034=\003 terjemahan hadits"
  return
 }
 if {$t == "all" || $t == "perawi"} {all:perawi $n $c $t; return}
 if {$nohadits == ""} {info:perawi $n $c $t; return}
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" -s --connect-timeout 5 --max-time 30 "https://ningkelle.id/tools/api.php?action=hadis&perawi=$perawi&no=$nohadits" 2>/dev/null} data
 if {[catch {json::json2dict $data} json] || [dict get $json status] ne "success"} {putquick "privmsg $c :\0034ERROR:\003 hadits tidak ditemukan"; return}
 set d [dict get $json data]; set name [dict get $d name]; set number [dict get $d number]
 regsub -all "\"" [dict get $d translation] "''" trans; set trans [newline $trans]
 putquick "privmsg $c :\037\00353Hadits $name No. $number :\003\037"
 foreach line $trans {if {$line != ""} {putquick "privmsg $c :[nokurung $line]"}}
}
proc info:perawi {n c t} {
 set perawi [string tolower [lindex [formattedTXT $t] 0]]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" -s --connect-timeout 5 --max-time 30 "https://ningkelle.id/tools/api.php?action=hadis&perawi=$perawi" 2>/dev/null} data
 if {[catch {json::json2dict $data} json] || [dict get $json status] ne "success"} {putquick "privmsg $c :\0034ERROR:\003 perawi tidak ditemukan"; return}
 set d [dict get $json data]
 putquick "privmsg $c :\037Nama:\037 [dict get $d name] \([dict get $d slug]\) \0034-\003 [commify [dict get $d total]] Hadits"
}
proc all:perawi {n c t} {
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" -s --connect-timeout 5 --max-time 30 "https://ningkelle.id/tools/api.php?action=hadis&mode=all" 2>/dev/null} data
 if {[catch {json::json2dict $data} json] || [dict get $json status] ne "success"} {return}
 foreach line [dict get $json data perawi] {putquick "privmsg $c :\037Nama:\037 [dict get $line name] \([dict get $line slug]\) \0034-\003 [commify [dict get $line total]] Hadits"}
}
