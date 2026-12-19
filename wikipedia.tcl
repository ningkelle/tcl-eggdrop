##### Wikipedia
## .wiki <kode-bahasa> <keyword>
## Data dari API ningkelle.id (action=wiki), ganti apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
## .chanset <#channel> +wikipedia
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT, newline, useragent)
set apikey "nk_xxxxxxxx"
setudef flag wikipedia
bind pub - .wiki pub:wiki
proc pub:wiki {n u h c t} {
 if {![channel get $c wikipedia]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [formattedTXT $t]; set targetlang [lindex $t 0]; set wikitext [lrange $t 1 end]
 if {$t == "" || $wikitext == ""} {putquick "privmsg $c :Usage: .wiki <kode-bahasa> <keyword>"; return}
 set q [http::formatQuery action wiki lang $targetlang q $wikitext]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" --connect-timeout 5 -m 30 --retry 3 --retry-delay 2 -L -4 -s "https://ningkelle.id/tools/api.php?$q" 2>/dev/null} apidata
 if {[catch {set apijson [json::json2dict $apidata]}]} {putquick "privmsg $c :\0034ERROR:\003 gagal baca API wiki"; return}
 if {![dict exists $apijson status] || [dict get $apijson status] ne "success"} {putquick "privmsg $c :$wikitext \00304\u00bb\003 Not Found"; return}
 set d [dict get $apijson data]
 set extracts [dict get $d extract]; regsub -all "\"" $extracts "\'\'" extracts; set extracts [newline $extracts]
 putquick "privmsg $c :\00353\037Wikipedia:\037\003\002 [dict get $d title]\002 \00304\u00bb\003 \037[dict get $d url]\037"
 foreach line $extracts {if {$line != ""} {putquick "privmsg $c :$line"}}
}
putlog "+++ Wikipedia TCL Loaded..."
