##### TVMaze
## .tv <title/judul> | .tvtoday <kode negara, default KR>
## Data dari API ningkelle.id (action=tv), ganti apikey di bawah.
## Minta apikey gratis: https://ningkelle.id/contact/
## .chanset <#channel> +tv
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT, newline, useragent)
set apikey "nk_xxxxxxxx"
setudef flag tv
bind pub - .tv pub:tvmaze
bind pub - .tvtoday pub:tvtoday
proc pub:tvmaze {n u h c t} {
 if {![channel get $c tv]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set arg [formattedTXT $t]; if {$arg == ""} {putquick "privmsg $c :Usage: .tv <title/judul>"; return}
 set q [http::formatQuery action tv q $arg]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" --connect-timeout 5 -m 30 --retry 3 --retry-delay 2 -L -4 -s "https://ningkelle.id/tools/api.php?$q" 2>/dev/null} apidata
 if {[catch {set apijson [json::json2dict $apidata]}] || ![dict exists $apijson status]} {putquick "privmsg $c :\0034ERROR:\003 halaman gagal dimuat"; return}
 if {[dict get $apijson status] ne "success"} {putquick "privmsg $c :$arg \00304\u00bb\003 Not Found 404"; return}
 set d [dict get $apijson data]
 set runtime [dict get $d runtime]; if {$runtime == "null"} {set runtime "N/A"}
 putquick "privmsg $c :\037Title:\037 [dict get $d name] ([dict get $d premiered]) \0034-\003 \037Genre:\037 [dict get $d genre_display] \0034-\003 \037Runtime:\037 $runtime mins \0034-\003 \037Status:\037 [dict get $d status]"
 putquick "privmsg $c :\037Network:\037 [dict get $d channel] \0034-\003 \037Language:\037 [dict get $d language] \0034-\003 \037Country:\037 [dict get $d country] \0034-\003 \037[dict get $d url]\037"
 set actors [dict get $d actors]
 if {[llength $actors]} {foreach output [newline [join $actors " \002\00304\u007c\003\002 "]] {putquick "privmsg $c :\037Actors:\037 $output"}}
 set next [dict get $d nextepisode]; set prev [dict get $d previousepisode]; set days [join [dict get $d schedule_days] ", "]
 if {$next ne "null" && $prev ne "null"} {putquick "privmsg $c :\037Previous:\037 [dict get $prev code] \([dict get $prev airdate]\) \0034-\003 \037Next:\037 [dict get $next code] \([dict get $next airdate]\) \0034-\003 \037Airtime:\037 $days ([dict get $next airtime_jkt])"}
 if {$next eq "null" && $prev ne "null"} {putquick "privmsg $c :\037Last:\037 [dict get $prev code] \([dict get $prev airdate]\) \0034-\003 \037Airtime:\037 ([dict get $prev airtime_jkt])"}
 if {$next ne "null" && $prev eq "null"} {putquick "privmsg $c :\037Next:\037 [dict get $next code] \([dict get $next airdate]\) \0034-\003 \037Airtime:\037 $days ([dict get $next airtime_jkt])"}
}
proc pub:tvtoday {n u h c t} {
 if {![channel get $c tv]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set country [string toupper [lindex [formattedTXT $t] 0]]; if {$country == ""} {set country "KR"}
 set q [http::formatQuery action tv mode today country $country]
 catch {exec curl -A $::useragent -H "X-API-Key: $::apikey" --connect-timeout 5 -m 30 --retry 3 --retry-delay 2 -L -4 -s "https://ningkelle.id/tools/api.php?$q" 2>/dev/null} apidata
 if {[catch {set apijson [json::json2dict $apidata]}] || ![dict exists $apijson status] || [dict get $apijson status] ne "success"} {putquick "privmsg $c :Schedule \00304\u00bb\003 Not Found"; return}
 putquick "privmsg $c :\00353\037TV & WebTV today:\037\003"
 foreach line [dict get $apijson data items] {putquick "privmsg $c :[dict get $line name] \00304\u00bb\003 [dict get $line genre_display] \0034-\003 [dict get $line code] \0034-\003 [dict get $line airtime_jkt]"}
}
putlog "+++ TVMaze TCL Loaded..."
