##### Google Custom Search
# .google <keyword> | .google image <keyword> | .img <keyword>
# .chanset #channel +google
# apikey: https://developers.google.com/custom-search/v1/overview
# sEngine: https://programmablesearchengine.google.com/controlpanel/all
# butuh serbaserbiserbu.tcl (antiflood, formattedTXT)

set apikey "1234567890ABCDEFGHIJKLMNOPQRSTUVWQYZ"
set sEngine "1234567890ABCDEFGHIJKLMNOPQRSTUVWQYZ"
setudef flag google
bind pub - .google pub:ggl
bind pub - .img pub:gimg

proc pub:ggl {n u h c t} {
 if {![channel get $c google]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [formattedTXT $t]; if { $t == "" } {putquick "privmsg $c :Usage: .google <keyword> \| .google image <keyword>"; return}
 set gimg [lindex $t 0]; set result ""
 foreach start {1} {
  if {$gimg == "image" || $gimg == "gambar" || $gimg == "img"} {
   set url "https://www.googleapis.com/customsearch/v1?key=$::apikey&cx=$::sEngine&searchType=image&lr=lang_id&[http::formatQuery q $t]&start=$start"
  } else {set url "https://www.googleapis.com/customsearch/v1?key=$::apikey&cx=$::sEngine&lr=lang_id&[http::formatQuery q $t]&start=$start"}
  if {[catch {set gglpage [http::geturl $url -timeout 60000]} error]} {putquick "privmsg $c :\0034ERROR:\003 $error"; return}
  set ggldata [http::data $gglpage]; set response [json::json2dict $ggldata]; http::cleanup $gglpage
  if {[dict exists $response error code]} {if {$start > 1} {break}; putquick "privmsg $c :\0034ERROR:\003 [dict get $response error message]"; return}
  if {$start == 1} {
   set formattedTotalResults [dict get $response searchInformation formattedTotalResults]
   if {$formattedTotalResults == "0"} {putquick "privmsg $c :\037Google:\037 \00359$t\003 \00304\u00bb\003 hasil tidak ditemukan"; return} else {putquick "privmsg $c :\037Google:\037 \00359$t\003 \00304\u00bb\003 \002$formattedTotalResults\002 hasil ditemukan"}
  }
  if {![dict exists $response items]} {break}
  foreach line [dict get $response items] {set title [dict get $line title]; set link [dict get $line link]; set items "\n$link \00304\u00bb\003 $title"; append result $items}
 }
 foreach output [split $result "\n"] {if {$output != ""} {putquick "privmsg $c :$output"}}
}
proc pub:gimg {n u h c t} {
 if {![channel get $c google]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [formattedTXT $t]; if { $t == "" } {putquick "privmsg $c :Usage: .img <keyword>"; return}
 set apikey "1234567890ABCDEFGHIJKLMNOPQRSTUVWQYZ"; set sEngine "1234567890ABCDEFGHIJKLMNOPQRSTUVWQYZ"; set result "";
 foreach start {1} {
  set url "https://www.googleapis.com/customsearch/v1?key=$::apikey&cx=$::sEngine&searchType=image&[http::formatQuery q $t]&start=$start"
  if {[catch {set gglpage [http::geturl $url -timeout 60000]} error]} {putquick "privmsg $c :\0034ERROR:\003 $error"; return}
  set ggldata [http::data $gglpage]; set response [json::json2dict $ggldata]; http::cleanup $gglpage
  if {[dict exists $response error code]} {if {$start > 1} {break}; putquick "privmsg $c :\0034ERROR:\003 [dict get $response error message]"; return}
  if {$start == 1} {
   set formattedTotalResults [dict get $response searchInformation formattedTotalResults]
   if {$formattedTotalResults == "0"} {putquick "privmsg $c :\037Google:\037 \00359$t\003 \00304\u00bb\003 hasil tidak ditemukan"; return} else {putquick "privmsg $c :\037Google:\037 \00359$t\003 \00304\u00bb\003 \002$formattedTotalResults\002 hasil ditemukan"}
  }
  if {![dict exists $response items]} {break}
  foreach line [dict get $response items] {set title [dict get $line title]; set link [dict get $line link]; set items "\n$link \00304\u00bb\003 $title"; append result $items}
 }
 foreach output [split $result "\n"] {if {$output != ""} {putquick "privmsg $c :$output"}}
}
putlog "+++ Google TCL Loaded..."
