##### YouTube Search
## .yt <keyword>
## apikey YouTube Data API v3 dari https://developers.google.com/youtube/v3/getting-started, ganti di bawah.
## .chanset <#channel> +youtube
## butuh serbaserbiserbu.tcl (antiflood, formattedTXT, fixemoji)
set apikey "1234567890ABCDEFGHIJKLMNOPQRSTUVWQYZ"
setudef flag youtube
bind pub - .yt pub:ytsearch
proc pub:ytsearch {n u h c t} {
 if {![channel get $c youtube]} {return}; if {[antiflood]} {putquick "notice $n :pelan pelan pak sopir!"; return}
 set t [formattedTXT $t]; if {$t == ""} {putquick "privmsg $c :Usage: .yt <keyword>"; return}
 if {[catch {set ytpage [http::geturl "https://www.googleapis.com/youtube/v3/search?part=snippet&maxResults=5&regionCode=id&safeSearch=none&type=video&key=$::apikey&[http::formatQuery q $t]" -timeout 60000]} error]} {putquick "privmsg $c :\0034ERROR:\003 $error"; return}
 set response [::json::json2dict [http::data $ytpage]]; http::cleanup $ytpage
 if {[dict exists $response error]} {putquick "privmsg $c :\0034ERROR:\003 [dict get $response error message]"; return}
 foreach var {pageInfo items} {set $var [dict get $response $var]}; set totalResults [dict get $pageInfo totalResults]
 if {$totalResults == 0} {putquick "privmsg $c :\037YouTube:\037 \00359$t\003 \0034»»\003 hasil tidak ditemukan"; return}
 putquick "privmsg $c :\037YouTube:\037 \00359$t\003 \0034»»\003 \002$totalResults\002 hasil ditemukan"
 foreach line $items {
  if {![dict exists $line id videoId]} {continue}
  set videoid [dict get $line id videoId]
  set title [fixemoji [dict get $line snippet title]]
  set chtitle [fixemoji [dict get $line snippet channelTitle]]
  putquick "privmsg $c :https://youtu.be/$videoid \0034»»\003 $title \0034-\003 \00353by\003 $chtitle"
 }
}
putlog "+++ YouTube Search TCL Loaded..."
